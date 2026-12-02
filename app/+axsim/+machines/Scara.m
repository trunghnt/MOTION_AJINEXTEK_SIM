classdef Scara < axsim.Machine
%SCARA Machine d: indexing rotary table (source of work pieces) + 4-DOF SCARA robot + 3 x 2 tray.
%   Axes: 0 = rotary table (deg), 1 = J1 (deg), 2 = J2 (deg), 3 = Z (mm, +up), 4 = J4 gripper rotation (deg).
%   World frame (mm): robot base at the origin; link 1 = 200 mm, link 2 = 150 mm.  Angles are measured from the power-on
%   position, i.e. axis counters 0 = J1 0 deg, J2 0 deg (arm stretched along +X).  Tool-tip height z = Z position.
%   Rotary table centre (200, -100); station 0 (angle 0) lies at (260, -100).  Tray cell (r, c) centre:
%   x = 210 + 40 c (c = 0..2), y = 100 + 40 r (r = 0..1).
%   Digital output bit 0 = close gripper;  inputs: bit 0 = piece under the pick station, bit 1 = gripper closed.
%   NOTE: EtherCAT (AxlECat*) calls are not supported by the simulator (return 1054, UNVERIFIED in this project).
    properties
        L1 = 200; L2 = 150
        tableC = [200 -100]; tableR = 60
        trayX0 = 210; trayY0 = 100; trayPitch = 40
        pieceAt = [true true true true true true]
        tray = false(2, 3)
        held = false; gripClosed = false; gripCmd = false; gripT = 0
        zPick = 8
        placed = 0; dropped = 0
        crash = false
    end
    methods
        function obj = Scara()
            obj.id = 'scara'; obj.title = 'd. Rotary table + SCARA robot';
            obj.axisNames = {'Table', 'J1', 'J2', 'Z', 'J4'}; obj.axisUnits = {'deg', 'deg', 'deg', 'mm', 'deg'};
            A = @(ov) axsim.Machine.axisCfg(ov);
            r = 36e-3 / (2 * pi); meq = 0.02 / (10^2 * r^2);      % load inertia reflected to the motor through the 1:10 gear
            tbl = A(struct('rotary', true, 'lead_mm', 36, 'stroke_mm', 2e6, 'start_mm', 1e6, 'lim_neg_mm', -1e12, 'lim_pos_mm', 1e12, ...
                'home_a_mm', 1e6 + 10, 'home_b_mm', 1e6 + 14, 'home_period_mm', 360, 'load_kg', meq, 'screw_J', 0, 'fc', 0.5, 'fv', 0.02, 'tau_peak', 3.8));
            tbl.lim_pos_mm = 1e12; tbl.stroke_mm = 2e6;
            % J1 / J2: servo + 1:50 gear -> 7.2 deg per motor rev; travel +-130 deg around the power-on angle
            r2 = 7.2e-3 / (2 * pi);
            j1 = A(struct('lead_mm', 7.2, 'stroke_mm', 260, 'start_mm', 130, 'lim_neg_mm', 5, 'lim_pos_mm', 255, 'load_kg', 0.35 / (50^2 * r2^2), 'screw_J', 0, 'home_a_mm', 135, 'home_b_mm', 140, 'fc', 0.05, 'fv', 0.002, 'tau_peak', 3.8));
            j2 = A(struct('lead_mm', 7.2, 'stroke_mm', 260, 'start_mm', 130, 'lim_neg_mm', 5, 'lim_pos_mm', 255, 'load_kg', 0.12 / (50^2 * r2^2), 'screw_J', 0, 'home_a_mm', 135, 'home_b_mm', 140, 'fc', 0.05, 'fv', 0.002, 'tau_peak', 3.8));
            z = A(struct('lead_mm', 10, 'stroke_mm', 100, 'load_kg', 1.2, 'start_mm', 80, 'vertical', true, 'brake', true, 'home_a_mm', 70, 'home_b_mm', 76));
            j4 = A(struct('rotary', true, 'lead_mm', 36, 'stroke_mm', 2e6, 'start_mm', 1e6, 'lim_neg_mm', -1e12, 'lim_pos_mm', 1e12, 'load_kg', 0.002 / (10^2 * (36e-3 / (2 * pi))^2), 'screw_J', 0, 'fc', 0.02, 'fv', 0.001, 'tau_peak', 1.2, 'home_a_mm', 1e6 + 10, 'home_b_mm', 1e6 + 14, 'home_period_mm', 360));
            j4.lim_pos_mm = 1e12; j4.stroke_mm = 2e6;
            obj.axisCfgs = {tbl, j1, j2, z, j4};
        end
        function reset(obj)
            obj.pieceAt = true(1, 6); obj.tray = false(2, 3); obj.held = false; obj.placed = 0; obj.dropped = 0; obj.crash = false;
        end
        function [th1, th2] = joints(~, board)
            th1 = board.axes{2}.plant.s - board.axes{2}.cfg.start_mm; th2 = board.axes{3}.plant.s - board.axes{3}.cfg.start_mm;   % deg
        end
        function p = tip(obj, board)
            [t1, t2] = obj.joints(board);
            p = [obj.L1 * cosd(t1) + obj.L2 * cosd(t1 + t2), obj.L1 * sind(t1) + obj.L2 * sind(t1 + t2)];
        end
        function xy = stationXY(obj, board, k)
            ax = board.axes{1}; ang = (ax.plant.s - ax.cfg.start_mm) + 60 * k;
            xy = obj.tableC + obj.tableR * [cosd(ang), sind(ang)];
        end
        function tick(obj, board, dt)
            tick@axsim.Machine(obj, board, dt);
            z = board.axes{4}.plant.s; tp = obj.tip(board);
            want = bitand(board.do, uint32(1)) ~= 0;
            if want ~= obj.gripCmd, obj.gripCmd = want; obj.gripT = 0; end
            obj.gripT = obj.gripT + dt; if obj.gripT >= 0.15, obj.gripClosed = obj.gripCmd; end
            low = z <= obj.zPick + 1;
            % piece nearest to the tip among stations / tray cells
            near = -1; dmin = 6;
            for k = 0:5
                if obj.pieceAt(k + 1), d = norm(tp - obj.stationXY(board, k)); if d < dmin, dmin = d; near = k; end, end
            end
            if obj.gripClosed && ~obj.held && low && near >= 0
                obj.held = true; obj.pieceAt(near + 1) = false;
            elseif ~obj.gripClosed && obj.held
                placedOk = false;
                if low
                    for r = 0:1
                        for c = 0:2
                            cxy = [obj.trayX0 + obj.trayPitch * c, obj.trayY0 + obj.trayPitch * r];
                            if ~obj.tray(r + 1, c + 1) && norm(tp - cxy) < 6, obj.tray(r + 1, c + 1) = true; placedOk = true; obj.placed = obj.placed + 1; end
                        end
                    end
                end
                obj.held = false; if ~placedOk, obj.dropped = obj.dropped + 1; end
            end
            di = uint32(0);
            for k = 0:5, if obj.pieceAt(k + 1) && norm(obj.stationXY(board, k) - (obj.tableC + [obj.tableR 0])) < 3, di = bitor(di, uint32(1)); end, end
            if obj.gripClosed, di = bitor(di, uint32(2)); end
            board.di = bitor(bitand(board.di, uint32(hex2dec('FFFFFFFC'))), di);
        end
        function s = snapshot(obj, board)
            [t1, t2] = obj.joints(board); ax = board.axes;
            s.th1 = t1; s.th2 = t2; s.z = ax{4}.plant.s; s.th4 = ax{5}.plant.s - ax{5}.cfg.start_mm; s.tip = obj.tip(board);
            s.angle = ax{1}.plant.s - ax{1}.cfg.start_mm; s.pieceAt = double(obj.pieceAt); s.tray = double(obj.tray); s.held = obj.held; s.grip = obj.gripClosed;
            s.placed = obj.placed; s.dropped = obj.dropped; s.L = [obj.L1 obj.L2]; s.tableC = obj.tableC; s.tableR = obj.tableR;
            s.trayO = [obj.trayX0 obj.trayY0 obj.trayPitch];
        end
        function msg = uiCmd(obj, board, c)
            msg = '';
            switch c.name
                case 'gripper', if c.on, board.do = bitor(board.do, uint32(1)); else, board.do = bitand(board.do, bitcmp(uint32(1))); end
                case 'resetPieces', obj.pieceAt = true(1, 6); obj.tray = false(2, 3); obj.held = false; obj.placed = 0; obj.dropped = 0; msg = 'Work pieces and tray restored';
            end
        end
    end
end
