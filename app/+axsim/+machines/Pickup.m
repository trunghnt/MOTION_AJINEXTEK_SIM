classdef Pickup < axsim.Machine
%PICKUP Machine c: indexing rotary table (6 stations) + vertical pick-up axis with a gripper.
%   Axis 0 = rotary table (degrees, endless, 1:10 gear -> 36 deg per motor rev), axis 1 = Z pick-up (mm, +up).
%   Digital I/O module 0:  output bit 0 = close gripper;  input bit 0 = work piece under the pick-up station,
%   bit 1 = gripper closed, bit 2 = gripper open, bit 3 = Z up (safe height).
%   Mechanical interlock: lowering Z below the safe height while the table turns crashes the gripper (axis 1 alarm 99).
%   Stations are numbered 0..5 counter-clockwise, 60 deg apart; station 0 is under the arm when the table angle is 0.
    properties
        pieceAt = [true false true false true false]   % work piece on station i (0..5)
        held = false            % work piece in the gripper
        gripClosed = false      % gripper state (0 open / 1 closed), moves with a delay
        gripT = 0               % time since the last gripper command, s
        gripCmd = false
        crash = false
        zSafe = 40              % mm: Z must be above this while the table moves
        zPick = 8               % mm: gripper tip height at which a piece is taken / released
        tableSpeedLimit = 2     % deg/s: above this the table counts as "moving"
        dropped = 0
        placed = 0
    end
    methods
        function obj = Pickup()
            obj.id = 'pickup'; obj.title = 'c. Rotary table + pick-up axis';
            obj.axisNames = {'Table', 'Z pick-up'}; obj.axisUnits = {'deg', 'mm'};
            A = @(ov) axsim.Machine.axisCfg(ov);
            % rotary table: endless axis, 36 deg per motor rev (1:10), load inertia 0.02 kg m^2 expressed as equivalent mass
            r = 36e-3 / (2 * pi); meq = 0.02 / (10^2 * r^2);      % load inertia reflected to the motor through the 1:10 gear
            tbl = A(struct('rotary', true, 'lead_mm', 36, 'stroke_mm', 2e6, 'start_mm', 1e6, 'lim_neg_mm', -1e12, 'lim_pos_mm', 1e12, ...
                'home_a_mm', 1e6 + 10, 'home_b_mm', 1e6 + 14, 'home_period_mm', 360, 'load_kg', meq, 'screw_J', 0, 'fc', 0.5, 'fv', 0.02, 'tau_peak', 3.8, 'z0_mm', 0));
            tbl.lim_pos_mm = 1e12; tbl.stroke_mm = 2e6;
            zax = A(struct('lead_mm', 10, 'stroke_mm', 80, 'load_kg', 1.5, 'start_mm', 70, 'vertical', true, 'brake', true, 'home_a_mm', 60, 'home_b_mm', 66));
            obj.axisCfgs = {tbl, zax};
        end
        function reset(obj)
            obj.pieceAt = [true false true false true false]; obj.held = false; obj.crash = false; obj.dropped = 0; obj.placed = 0;
        end
        function a = tableAngle(~, board)
            ax = board.axes{1}; a = mod(ax.plant.s - ax.cfg.start_mm, 360);        % 0 deg at power-on / home reference
        end
        function st = stationUnderArm(obj, board)
            a = obj.tableAngle(board); k = mod(round(a / 60), 6); err = a - 60 * round(a / 60);
            st = -1; if abs(err) <= 2, st = mod(6 - k, 6); end          % station index whose centre is under the arm
        end
        function tick(obj, board, dt)
            tick@axsim.Machine(obj, board, dt);
            tb = board.axes{1}; zx = board.axes{2}; z = zx.plant.s; moving = abs(tb.plant.v) > obj.tableSpeedLimit;
            % --- mechanical interlock
            if z < obj.zSafe && moving && ~obj.crash
                obj.crash = true; zx.alarmLatched = true; zx.alarmCode = 99; zx.servoReady = false;
            end
            % --- gripper (output bit 0): 150 ms to close / open
            want = bitand(board.do, uint32(1)) ~= 0;
            if want ~= obj.gripCmd, obj.gripCmd = want; obj.gripT = 0; end
            obj.gripT = obj.gripT + dt;
            if obj.gripT >= 0.15, obj.gripClosed = obj.gripCmd; end
            st = obj.stationUnderArm(board);
            atPick = z <= obj.zPick + 1 && st >= 0;
            if obj.gripClosed && ~obj.held && atPick && obj.pieceAt(st + 1)
                obj.held = true; obj.pieceAt(st + 1) = false;                 % take the piece
            elseif ~obj.gripClosed && obj.held && atPick
                if ~obj.pieceAt(st + 1), obj.pieceAt(st + 1) = true; obj.held = false; obj.placed = obj.placed + 1;   % put it on an empty station
                else, obj.held = false; obj.dropped = obj.dropped + 1; end
            elseif ~obj.gripClosed && obj.held
                obj.held = false; obj.dropped = obj.dropped + 1;               % opened in the air: piece falls
            end
            % --- sensors on the digital input module
            di = uint32(0);
            if st >= 0 && obj.pieceAt(st + 1), di = bitor(di, uint32(1)); end
            if obj.gripClosed && obj.gripT >= 0.15, di = bitor(di, uint32(2)); end
            if ~obj.gripClosed && obj.gripT >= 0.15 || (~obj.gripCmd && ~obj.gripClosed), di = bitor(di, uint32(4)); end
            if z >= obj.zSafe, di = bitor(di, uint32(8)); end
            board.di = bitor(bitand(board.di, uint32(hex2dec('FFFFFFF0'))), di);
        end
        function s = snapshot(obj, board)
            s.angle = obj.tableAngle(board); s.z = board.axes{2}.plant.s; s.pieceAt = double(obj.pieceAt);
            s.held = obj.held; s.grip = obj.gripClosed; s.crash = obj.crash; s.under = obj.stationUnderArm(board);
            s.placed = obj.placed; s.dropped = obj.dropped; s.zSafe = obj.zSafe;
        end
        function msg = uiCmd(obj, board, c)
            msg = '';
            switch c.name
                case 'gripper', if c.on, board.do = bitor(board.do, uint32(1)); else, board.do = bitand(board.do, bitcmp(uint32(1))); end
                case 'clearCrash', obj.crash = false; msg = 'Collision flag cleared';
                case 'resetPieces', obj.pieceAt = [true false true false true false]; obj.held = false; msg = 'Work pieces restored';
            end
        end
    end
end
