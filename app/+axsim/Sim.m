classdef Sim < handle
%SIM Simulation engine: virtual board + machine + TCP server + wall-clock paced fixed-step loop.
%   Simulated time follows wall-clock time (D9): every timer callback advances the model by as many
%   fixed steps (cfg.dt) as wall time requires; if MATLAB is late it catches up (bounded).
    properties
        cfg
        appRoot
        machine
        board
        server
        tmr
        port = 55200
        t0
        stepCount = 0
        running = false
        maxCatchUp = 200
        lagSteps = 0
        sel = 0                % axis shown in the plots / status table (0-based)
        % telemetry ring buffer of the selected axis (every recEvery steps)
        recEvery = 10
        N = 6000
        buf            % N x 8: t, pos_mm(mech), act, cmd, vel, acc, torque, objPos_mm
        bi = 0; bn = 0; bseq = 0
        prevV = 0
    end
    methods
        function obj = Sim(appRoot, port, machineId)
            if nargin > 1, obj.port = port; end
            if nargin < 3, machineId = 'screw'; end
            obj.appRoot = appRoot;
            obj.cfg = axsim.Config();
            obj.machine = axsim.Machines(machineId);
            obj.board = axsim.Board(obj.cfg, fullfile(appRoot, 'shim', 'api_table.txt'), obj.machine);
            obj.server = axsim.Server(obj.board, obj.port);
            obj.buf = zeros(obj.N, 8);
        end
        function setMachine(obj, id)
            m = axsim.Machines(id);
            obj.machine = m;
            b = axsim.Board(obj.cfg, fullfile(obj.appRoot, 'shim', 'api_table.txt'), m);
            obj.server.board = b; obj.server.pending = {};
            obj.board = b; obj.sel = 0; obj.bi = 0; obj.bn = 0; obj.bseq = 0; obj.prevV = 0;
        end
        function start(obj)
            if obj.running, return; end
            obj.running = true; obj.t0 = tic; obj.stepCount = 0;
            obj.tmr = timer('ExecutionMode', 'fixedRate', 'Period', 0.01, 'BusyMode', 'drop', ...
                'TimerFcn', @(~, ~) obj.onTimer(), 'Name', 'axsim-loop');
            start(obj.tmr);
        end
        function stop(obj)
            obj.running = false;
            if ~isempty(obj.tmr) && isvalid(obj.tmr), stop(obj.tmr); delete(obj.tmr); end
            obj.tmr = [];
        end
        function delete(obj)
            obj.stop();
            try, delete(obj.server); catch, end
        end
        function onTimer(obj)
            dt = obj.cfg.dt;
            target = floor(toc(obj.t0) / dt);
            n = target - obj.stepCount;
            if n > obj.maxCatchUp, obj.lagSteps = obj.lagSteps + (n - obj.maxCatchUp); obj.stepCount = target - obj.maxCatchUp; n = obj.maxCatchUp; end
            for i = 1:n
                obj.stepOnce();
            end
            obj.server.poll();
        end
        function stepOnce(obj)
            obj.board.tick();
            obj.stepCount = obj.stepCount + 1;
            if mod(obj.stepCount, obj.recEvery) == 0, obj.record(); end
        end
        function advance(obj, nSteps)    % deterministic stepping for tests (no wall clock)
            for i = 1:nSteps, obj.stepOnce(); end
        end
        function ax = selAxis(obj), ax = obj.board.axes{obj.sel + 1}; end
        function record(obj)
            ax = obj.selAxis(); p = ax.plant;
            v = p.v; a = (v - obj.prevV) / (obj.recEvery * obj.cfg.dt); obj.prevV = v;
            obj.bi = mod(obj.bi, obj.N) + 1; obj.bn = min(obj.bn + 1, obj.N); obj.bseq = obj.bseq + 1;
            xo = 0; if strcmp(obj.machine.id, 'screw'), xo = p.xo; end
            pos = p.s; if ax.cfg.rotary, pos = p.s - ax.cfg.start_mm; end      % rotary axes: relative to the power-on angle
            obj.buf(obj.bi, :) = [obj.stepCount * obj.cfg.dt, pos, ax.actU, ax.cmdU, v, a, ax.torque, xo];
        end
        function [rows, seq] = drain(obj, lastSeq)
            % returns samples recorded after sequence number lastSeq
            n = obj.bseq - lastSeq; seq = obj.bseq;
            if n <= 0, rows = zeros(0, 8); return; end
            n = min(n, obj.bn);
            idx = mod(obj.bi - n:obj.bi - 1, obj.N) + 1;
            rows = obj.buf(idx, :);
        end
        function s = snapshot(obj)
            ax = obj.selAxis(); p = ax.plant; c = ax.cfg;
            s.t = obj.stepCount * obj.cfg.dt; s.machine = obj.machine.id; s.sel = obj.sel;
            s.axisName = obj.axisName(obj.sel); s.axisUnit = obj.axisUnit(obj.sel);
            s.sMm = p.s; s.objMm = p.xo; s.objW = c.obj_w_mm; s.stroke = c.stroke_mm;
            s.cmd = ax.cmdU; s.act = ax.actU; s.vel = ax.velCmdU; s.torque = ax.torque;
            s.servoOn = ax.servoReady; s.servoCmd = ax.servoOnCmd; s.alarm = ax.alarmLatched; s.alarmCode = ax.alarmCode;
            s.limPos = ax.limPosActive(); s.limNeg = ax.limNegActive(); s.home = ax.homeActive();
            s.inpos = ax.inposOk(); s.inMotion = ax.inMotion(); s.estop = ax.estopInput;
            s.drive = double(ax.driveStatus()); s.endSt = double(ax.endStatus); s.mech = double(ax.mechanical());
            s.homeRes = ax.hmResult; s.homeProg = ax.hmProgress; s.err = ax.cmdU - ax.actU;
            s.unit = ax.unit; s.pulse = ax.pulse; s.kmm = ax.kmm();
            s.opened = obj.board.opened; s.connected = obj.server.connected; s.calls = obj.board.callCount;
            s.lag = obj.lagSteps; s.force = p.force; s.sSensors = [c.lim_neg_mm c.lim_pos_mm c.home_a_mm c.home_b_mm];
            s.di = double(obj.board.di); s.do = double(obj.board.do); s.uniIn = double(ax.uniIn); s.uniOut = double(ax.uniOut);
            n = obj.machine.nPhysical(); A = cell(1, n);
            for i = 1:n
                a = obj.board.axes{i};
                A{i} = struct('name', obj.axisName(i - 1), 'unit', obj.axisUnit(i - 1), 'pos', a.actU, 'mech', a.plant.s, 'cmd', a.cmdU, 'vel', a.velCmdU, ...
                    'servo', a.servoReady, 'alarm', a.alarmLatched, 'limPos', a.limPosActive(), 'limNeg', a.limNegActive(), 'home', a.homeActive(), 'moving', a.inMotion());
            end
            s.axes = A; s.ext = obj.machine.snapshot(obj.board);
        end
        function n = axisName(obj, i)
            if i + 1 <= numel(obj.machine.axisNames), n = obj.machine.axisNames{i + 1}; else, n = sprintf('Axis %d', i); end
        end
        function u = axisUnit(obj, i)
            if i + 1 <= numel(obj.machine.axisUnits), u = obj.machine.axisUnits{i + 1}; else, u = 'unit'; end
        end

        % ================= UI commands (control panel) =================
        function p = uiParams(obj)
            ax = obj.selAxis();
            f = {'unit', 'pulse', 'minVel', 'maxVel', 'profile', 'absrel', 'accelUnit', 'accelJerk', 'limStop', 'limPosLevel', 'limNegLevel', ...
                 'softUse', 'softPos', 'softNeg', 'softStop', 'homeLevel', 'hmDir', 'hmSignal', 'hmZ', 'hmVel', 'hmAcc', 'hmClrTime', 'hmOffset'};
            a = struct();
            for i = 1:numel(f), a.(f{i}) = ax.(f{i}); end
            names = obj.machine.axisNames; units = obj.machine.axisUnits;
            p = struct('axis', a, 'cfg', ax.cfg, 'machine', obj.machine.id, 'sel', obj.sel, 'axisNames', {names}, 'axisUnits', {units});
        end
        function msg = uiCmd(obj, c)
            msg = '';
            try
                if strcmp(c.name, 'selectAxis'), obj.sel = max(0, min(obj.machine.nPhysical() - 1, c.axis)); obj.bi = 0; obj.bn = 0; obj.bseq = 0; return; end
                if isfield(c, 'axis') && c.axis >= 0 && c.axis < obj.board.nAxes, ax = obj.board.axes{c.axis + 1}; else, ax = obj.selAxis(); end
                switch c.name
                    case 'servo', ax.servoOnCmd = logical(c.on);
                    case 'servoAll'
                        for i = 1:obj.machine.nPhysical(), obj.board.axes{i}.servoOnCmd = logical(c.on); end
                    case 'alarmReset', ax.alarmLatched = false; ax.plant.devAlarm = false; ax.plant.clearDeviation(); ax.alarmCode = 0;
                    case 'estopInput'
                        for i = 1:obj.board.nAxes, obj.board.axes{i}.estopInput = logical(c.on); end
                    case 'move'
                        tgt = c.pos; if strcmp(c.mode, 'rel'), tgt = ax.cmdU + c.pos; end
                        rc = ax.startPos(tgt, c.vel, c.acc, c.dec, true); msg = obj.rcText(rc);
                    case 'jog', rc = ax.startVel(c.dir * c.vel, c.acc, c.dec); msg = obj.rcText(rc);
                    case 'jogStop', if strcmp(ax.gkind, 'vel'), ax.decelStop(c.dec); end
                    case 'stop', ax.decelStop(c.dec);
                    case 'estop'
                        for i = 1:obj.board.nAxes
                            a = obj.board.axes{i}; a.emergencyStop(); a.endStatus = bitor(a.endStatus, uint32(1024));
                            if strcmp(a.hmState, 'run'), a.hmState = 'idle'; a.hmResult = hex2dec('11'); a.hmProgress = 100; end
                        end
                        k = obj.board.coords.keys(); for i = 1:numel(k), cd = obj.board.coords(k{i}); cd.abort(true); end
                    case 'home', rc = ax.startHome(); msg = obj.rcText(rc);
                    case 'zero', ax.cmdU = 0; ax.gp = 0; ax.sRef = ax.plant.s; ax.actU = 0;
                    case 'resetObject', ax.plant.resetObject();
                    case 'mpg', obj.board.addMpgCounts(ax.no, c.counts);
                    case 'doBit'
                        m = bitshift(uint32(1), c.bit); if c.on, obj.board.do = bitor(obj.board.do, m); else, obj.board.do = bitand(obj.board.do, bitcmp(m)); end
                    case 'diBit'
                        m = bitshift(uint32(1), c.bit); if c.on, obj.board.di = bitor(obj.board.di, m); else, obj.board.di = bitand(obj.board.di, bitcmp(m)); end
                    case 'setLimits'
                        for f = {'limPosLevel', 'limNegLevel', 'limStop', 'homeLevel', 'softUse', 'softPos', 'softNeg', 'softStop'}, ax.(f{1}) = c.(f{1}); end
                        msg = 'Limit configuration applied';
                    case 'setParams'
                        if c.unit == 0 || c.pulse <= 0, msg = 'Unit and Pulse must be non-zero'; return; end
                        if c.maxVel <= 0, msg = 'Max velocity must be positive'; return; end
                        for f = {'unit', 'pulse', 'profile', 'accelJerk', 'absrel', 'accelUnit', 'maxVel', 'minVel'}, ax.(f{1}) = c.(f{1}); end
                        msg = 'Motion parameters applied';
                    case 'setHome'
                        ax.hmDir = c.hmDir; ax.hmSignal = c.hmSignal; ax.hmZ = c.hmZ; ax.hmVel = c.hmVel(:)'; ax.hmAcc = c.hmAcc(:)';
                        ax.hmClrTime = c.hmClrTime; ax.hmOffset = c.hmOffset; msg = 'Home configuration applied';
                    case 'setCfg', msg = obj.applyCfg(ax, c.cfg);
                    case 'defaultCfg'
                        k = ax.no + 1; if k <= obj.machine.nPhysical(), ax.setCfg(obj.machine.axisCfgs{k}); ax.plant.reset(); end
                        msg = 'Default mechanics restored';
                    otherwise
                        msg = obj.machine.uiCmd(obj.board, c);
                end
            catch ex
                msg = ['Command failed: ' ex.message];
            end
        end
        function msg = applyCfg(obj, ax, in) %#ok<INUSL>
            cfg = ax.cfg; f = fieldnames(in);
            for i = 1:numel(f)
                v = in.(f{i}); if ~isfinite(v), msg = ['Invalid value for ' f{i}]; return; end
                cfg.(f{i}) = v;
            end
            if cfg.lead_mm <= 0 || cfg.stroke_mm <= 50 || cfg.load_kg <= 0 || cfg.pulses_per_rev <= 0 || cfg.obj_kg <= 0
                msg = 'Lead, stroke (> 50), masses and pulses per rev must be positive'; return; end
            if ~cfg.rotary
                cfg.lim_pos_mm = cfg.stroke_mm - 5; cfg.start_mm = min(cfg.start_mm, cfg.stroke_mm / 2);
            end
            ax.setCfg(cfg); ax.plant.derive();
            msg = 'Mechanics applied';
        end
        function t = rcText(~, rc)
            switch rc
                case 0, t = '';
                case 4152, t = 'Axis is already in motion (4152)';
                case 4113, t = 'Invalid velocity (4113)';
                case 4255, t = 'Invalid acceleration/deceleration (4255)';
                case 4254, t = 'Unit is zero (4254)';
                otherwise, t = sprintf('Return code %d', rc);
            end
        end
        function L = recentLog(obj, n)
            L = obj.board.log; if numel(L) > n, L = L(end - n + 1:end); end
        end
    end
end
