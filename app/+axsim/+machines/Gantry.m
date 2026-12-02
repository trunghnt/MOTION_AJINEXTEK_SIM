classdef Gantry < axsim.Machine
%GANTRY Machine b: Cartesian gantry X / Y / Z (+ X2, the slave of the dual-driven X axis).
%   Axis numbers: 0 = X, 1 = Y, 2 = Z (vertical), 3 = X2.  Positions are mechanical mm from the negative hard stop.
%   Tooling: Z carries a spring-loaded touch probe (axis 2 universal input IN2 = AXM detect signal 6), a glue valve
%   (digital output bit 0) and a laser (digital output bit 1 = continuous, trigger pulses of AxmTrigger* = marks).
%   Work piece: a phone glass 150 x 70 x 1 mm on the table, its top surface slightly tilted (editable).
%   Default parameters: document/PROPOSAL_P1_MACHINES.md section 2 (engineering defaults, not vendor data).
    properties
        tiltXdeg = 0.3          % surface height changes by tan(tilt) per mm of X
        tiltYdeg = 0.2
        surf0 = 2.0             % surface height at the glass centre (X = 200, Y = 150), mm
        glass = [125 275 115 185]  % [x0 x1 y0 y1] mm
        glue = zeros(0, 3)      % [x y z] samples of the glue bead
        laser = zeros(0, 3)
        maxTrail = 30000
        crash = false
        probeOn = false
        valve = false
        laserOn = false
        trigSeen = 0
        lastGlueT = 0
    end
    methods
        function obj = Gantry()
            obj.id = 'gantry'; obj.title = 'b. Gantry XYZ (3 axes + X2 slave)';
            obj.axisNames = {'X', 'Y', 'Z', 'X2'}; obj.axisUnits = {'mm', 'mm', 'mm', 'mm'};
            A = @(ov) axsim.Machine.axisCfg(ov);
            obj.axisCfgs = {A(struct('lead_mm', 20, 'stroke_mm', 400, 'load_kg', 12, 'start_mm', 200, 'home_a_mm', 20, 'home_b_mm', 30)), ...
                            A(struct('lead_mm', 10, 'stroke_mm', 300, 'load_kg', 6, 'start_mm', 150, 'home_a_mm', 20, 'home_b_mm', 30)), ...
                            A(struct('lead_mm', 5, 'stroke_mm', 100, 'load_kg', 2, 'start_mm', 60, 'lim_neg_mm', 1.0, 'home_a_mm', 10, 'home_b_mm', 15, 'vertical', true, 'brake', true)), ...
                            A(struct('lead_mm', 20, 'stroke_mm', 400, 'load_kg', 12, 'start_mm', 200, 'home_a_mm', 20, 'home_b_mm', 30))};
        end
        function z = surfaceZ(obj, x, y)
            z = obj.surf0 + tand(obj.tiltXdeg) * (x - 200) + tand(obj.tiltYdeg) * (y - 150);
        end
        function reset(obj)
            obj.glue = zeros(0, 3); obj.laser = zeros(0, 3); obj.crash = false; obj.trigSeen = 0;
        end
        function tick(obj, board, dt)
            tick@axsim.Machine(obj, board, dt);
            ax = board.axes; x = ax{1}.plant.s; y = ax{2}.plant.s; z = ax{3}.plant.s;
            sz = obj.surfaceZ(x, y);
            % touch probe: closes when the tip is within 0.2 mm of (or below) the surface -> axis 2 universal input IN2
            obj.probeOn = z <= sz + 0.2;
            if obj.probeOn, ax{3}.uniIn = bitor(ax{3}.uniIn, uint32(1)); else, ax{3}.uniIn = bitand(ax{3}.uniIn, bitcmp(uint32(1))); end
            % collision with the glass: tip more than 1.5 mm below the surface inside the glass area (or table level anywhere)
            inGlass = x >= obj.glass(1) && x <= obj.glass(2) && y >= obj.glass(3) && y <= obj.glass(4);
            floorZ = 0; if inGlass, floorZ = sz; end
            if z < floorZ - 1.5 && ~obj.crash
                obj.crash = true; ax{3}.alarmLatched = true; ax{3}.alarmCode = 99; ax{3}.servoReady = false;
            end
            obj.valve = bitand(board.do, uint32(1)) ~= 0; obj.laserOn = bitand(board.do, uint32(2)) ~= 0;
            % glue bead: valve open and tip 0.1 .. 8 mm above the surface (sampled every 5 ms)
            if obj.valve && obj.simTime - obj.lastGlueT >= 0.005 && z >= sz + 0.1 && z <= sz + 8
                obj.append('glue', [x y z]); obj.lastGlueT = obj.simTime;
            end
            if obj.laserOn && obj.simTime - obj.lastGlueT >= 0.005 && inGlass
                obj.append('laser', [x y z]);
            end
            % trigger pulses (AxmTrigger*) fire the laser once at the current X/Y
            ev = board.trigEvents;
            while obj.trigSeen < size(ev, 1)
                obj.trigSeen = obj.trigSeen + 1;
                if inGlass, obj.append('laser', [x y z]); end
            end
            % board.di bit 0 = probe (also readable through AxdiRead*)
            if obj.probeOn, board.di = bitor(board.di, uint32(1)); else, board.di = bitand(board.di, bitcmp(uint32(1))); end
        end
        function append(obj, which, row)
            M = obj.(which); M(end + 1, :) = row;
            if size(M, 1) > obj.maxTrail, M(1:size(M, 1) - obj.maxTrail, :) = []; end
            obj.(which) = M;
        end
        function [a, b] = drainTrail(obj, la, lb)
            a = obj.glue(min(la + 1, size(obj.glue, 1) + 1):end, :); b = obj.laser(min(lb + 1, size(obj.laser, 1) + 1):end, :);
        end
        function s = snapshot(obj, board)
            ax = board.axes;
            s.x = ax{1}.plant.s; s.y = ax{2}.plant.s; s.z = ax{3}.plant.s; s.x2 = ax{4}.plant.s;
            s.surf = obj.surfaceZ(s.x, s.y); s.probe = obj.probeOn; s.crash = obj.crash; s.valve = obj.valve; s.laser = obj.laserOn;
            s.glueN = size(obj.glue, 1); s.laserN = size(obj.laser, 1); s.glass = obj.glass; s.tilt = [obj.tiltXdeg obj.tiltYdeg]; s.surf0 = obj.surf0;
            s.trig = size(board.trigEvents, 1);
        end
        function msg = uiCmd(obj, board, c)
            msg = '';
            switch c.name
                case 'clearTrail', obj.glue = zeros(0, 3); obj.laser = zeros(0, 3); msg = 'Work piece cleaned';
                case 'setTilt', obj.tiltXdeg = c.tx; obj.tiltYdeg = c.ty; msg = 'Surface tilt applied';
                case 'clearCrash', obj.crash = false; msg = 'Collision flag cleared';
                case 'valve', if c.on, board.do = bitor(board.do, uint32(1)); else, board.do = bitand(board.do, bitcmp(uint32(1))); end
                case 'laserBit', if c.on, board.do = bitor(board.do, uint32(2)); else, board.do = bitand(board.do, bitcmp(uint32(2))); end
            end
        end
    end
end
