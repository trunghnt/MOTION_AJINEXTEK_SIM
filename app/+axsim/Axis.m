classdef Axis < handle
%AXIS One simulated motion axis of the virtual PCI-N804 board.
%   Behaviour follows the Ajinextek AXM Library Reference (document/*AXM_REF_ENG.pdf):
%     - position/velocity moves, profile modes, Unit/Pulse scaling (AxmMotSetMoveUnitPerPulse)
%     - limit / alarm / in-position signals with A/B-contact levels (AxmSignalSetLimit ...)
%     - status bit layouts: AXT_MOTION_QIDRIVE_STATUS_DEF, QIEND_STATUS_DEF, QIMECHANICAL_SIGNAL_DEF
%     - 4-step home search (AxmHomeSetMethod / AxmHomeSetVel)
%   Pulse generation (trajectory) is done here in user units; the servo/mechanics are in Plant.
    properties
        no
        cfg
        plant
        % ---- motion parameters (AXM_REF defaults) ----
        unit = 1.0; pulse = 1            % AxmMotSetMoveUnitPerPulse (init 1.0 / 1)
        minVel = 1.0; maxVel = 700000.0  % init values per AxmMotSetMinVel / AxmMotSetMaxVel
        profile = 4                      % AxmMotSetProfileMode init 04h (asym. S-curve)
        absrel = 0                       % AxmMotSetAbsRelMode init 00h (absolute)
        accelUnit = 0                    % 0: unit/sec^2, 1: sec
        accelJerk = 50; decelJerk = 50   % %, S-curve section (assumed default, see README)
        % ---- signal setup ----
        limStop = 0; limPosLevel = 0; limNegLevel = 0     % 0 = B contact (NC)  [AxmSignalSetLimit]
        softUse = 0; softStop = 0; softSel = 0; softPos = 0; softNeg = 0
        inposUse = 2; inposBand_mm = 0.01
        alarmUse = 0; alarmLevel = 0
        stopUse = 2; stopLevel = 0; estopInput = false
        homeLevel = 1
        ovMaxVel = 700000.0
        servoOnCmd = false; servoReady = false; servoOnTime = 0
        alarmLatched = false; alarmCode = 0
        uniIn = 0; uniOut = 0
        % ---- counters ----
        cmdU = 0; actU = 0; sRef = 0; velCmdU = 0; accU = 0; torque = 0
        driveDist = 0; lastVelU = 0
        % ---- generator ----
        gmode = 'idle'; gv = 0; gvt = 0; gp = 0; gtgt = 0; gdir = 1
        gacc = 1; gdec = 1; gvmax = 1; gdeceling = false; gphase = 'idle'
        gkind = 'none'   % 'pos' | 'vel' | 'home' | 'search'
        fW = 1; fbuf = 0; fidx = 1; fsum = 0; fidle = 0
        pending = []     % pending move after a stop (position override with direction change)
        endStatus = 0; stopCause = 0
        % ---- home ----
        hmDir = 0; hmSignal = 4; hmZ = 0; hmClrTime = 1000; hmOffset = 0
        hmVel = [100 100 20 1]; hmAcc = [400 400]
        hmResult = 0; hmState = 'idle'; hmProgress = 0; hmLatch = 0; hmWait = 0; hmSign = 1
        % ---- signal search ----
        sgSignal = 4; sgEdge = 1; sgMethod = 0; capPos = 0; sgPrev = false
        % ---- sensors ----
        trigPos = false; trigNeg = false; trigHome = false; zPrev = 0; zCross = false
        simTime = 0
        extActive = false; extDcmd = 0; extBusy = false; lastDcmd = 0
        sgTarget = 0       % AxmMoveSignalCapture lTarget: 0 = command position, 1 = actual position
        store            % generic parameter store (containers.Map), shared with Board
    end
    methods
        function obj = Axis(no, cfg, ideal)
            obj.no = no; obj.cfg = cfg;
            if ~ideal
                % [ADDED] power-on Unit/Pulse of an axis with mechanics: 1 user unit = 1 mm (1 deg for rotary axes), i.e. lead per motor rev
                % over pulses per motor rev. The vendor library default is 1.0/1 (kept for axes without mechanics); a program may override it.
                obj.unit = cfg.lead_mm; obj.pulse = cfg.pulses_per_rev;
            end
            obj.plant = axsim.Plant(cfg, ideal);
            obj.sRef = obj.plant.s;
            obj.zPrev = obj.plant.zIndex();
        end
        function setCfg(obj, cfg)
            obj.cfg = cfg; obj.plant.setCfg(cfg);
        end
        function k = kmm(obj)      % mm per user unit
            k = (obj.cfg.lead_mm / obj.cfg.pulses_per_rev) * obj.pulse / obj.unit;
        end

        % ================= status helpers =================
        function b = genBusy(obj), b = ~strcmp(obj.gmode, 'idle'); end
        function b = pulseBusy(obj), b = obj.genBusy() || obj.fidle < obj.fW || obj.extBusy; end
        function b = inposOk(obj)
            b = abs(obj.plant.st - obj.plant.s) <= obj.inposBand_mm;
        end
        function b = inMotion(obj)
            b = obj.pulseBusy() || strcmp(obj.hmState, 'run') || (obj.inposUse < 2 && ~obj.inposOk());
        end
        function a = active(~, trig, level, wiringNC)
            % level: 0 = B contact (active when the contact opens), 1 = A contact (active when it closes),
            % 2 = not used.  trig = sensor operated.  NC wiring: contact opens when operated; NO: closes.
            switch level
                case {0, 1}
                    levelIsB = (level == 0);
                    if levelIsB == wiringNC, a = trig; else, a = ~trig; end
                otherwise
                    a = false;
            end
        end
        function a = limPosActive(obj), a = obj.active(obj.trigPos, obj.limPosLevel, obj.cfg.lim_wiring_nc); end
        function a = limNegActive(obj), a = obj.active(obj.trigNeg, obj.limNegLevel, obj.cfg.lim_wiring_nc); end
        function a = homeActive(obj), a = obj.active(obj.trigHome, obj.homeLevel, obj.cfg.home_wiring_nc); end
        function a = alarmActive(obj), a = obj.active(obj.alarmLatched, obj.alarmUse, obj.cfg.alarm_wiring_nc); end
        function st = driveStatus(obj)   % AXT_MOTION_QIDRIVE_STATUS_DEF
            st = uint32(0);
            if obj.pulseBusy()
                st = bitor(st, uint32(1));                                  % bit0 BUSY
                switch obj.gphase
                    case 'dec', st = bitor(st, uint32(2));                  % bit1 DOWN
                    case 'const', st = bitor(st, uint32(4));                % bit2 CONST
                    case 'acc', st = bitor(st, uint32(8));                  % bit3 UP
                end
                switch obj.gkind
                    case 'vel', st = bitor(st, uint32(16));                 % bit4 continuous
                    case 'pos', st = bitor(st, uint32(32));                 % bit5 preset distance
                    case 'home', st = bitor(st, uint32(128));               % bit7 home search
                    case 'search', st = bitor(st, uint32(256));             % bit8 signal search
                end
                if obj.gv < 0, st = bitor(st, uint32(2048)); end            % bit11 direction
                st = bitor(st, uint32(32768));                              % bit15 in pulse out
            end
            if obj.inposUse < 2 && ~obj.pulseBusy() && ~obj.inposOk()
                st = bitor(st, uint32(4096));                               % bit12 waiting INP
            end
            if ~obj.pulseBusy() && strcmp(obj.hmState, 'run'), st = bitor(st, uint32(128)); end
        end
        function st = mechanical(obj)    % AXT_MOTION_QIMECHANICAL_SIGNAL_DEF
            st = uint32(0);
            if obj.limPosActive() && obj.limStop == 0, st = bitor(st, uint32(1)); end
            if obj.limNegActive() && obj.limStop == 0, st = bitor(st, uint32(2)); end
            if obj.limPosActive() && obj.limStop == 1, st = bitor(st, uint32(4)); end
            if obj.limNegActive() && obj.limStop == 1, st = bitor(st, uint32(8)); end
            if obj.alarmActive(), st = bitor(st, uint32(16)); end
            if obj.inposOk(), st = bitor(st, uint32(32)); end
            if obj.estopInput, st = bitor(st, uint32(64)); end
            if obj.homeActive(), st = bitor(st, uint32(128)); end
            if obj.zCross, st = bitor(st, uint32(256)); end
        end

        % ================= command primitives =================
        function [acc, dec] = accelValues(obj, vel, a, d)
            if obj.accelUnit == 1   % given as time [s] to reach velocity
                acc = vel / max(a, 1e-9); dec = vel / max(d, 1e-9);
            else
                acc = a; dec = d;
            end
            if obj.profile == 0 || obj.profile == 3 || obj.profile == 2   % symmetric modes use accel for both
                dec = acc;
            end
        end
        function setFilter(obj, vmax, acc)
            W = 1;
            if obj.profile >= 2
                ta = vmax / max(acc, 1e-9);
                W = max(1, round(obj.accelJerk / 100 * ta / obj.cfg.dt));
                W = min(W, 4000);
            end
            obj.fW = W; obj.fbuf = zeros(1, W); obj.fidx = 1; obj.fsum = 0; obj.fidle = W;
        end
        function rc = startPos(obj, pos, vel, a, d, forceAbs)
            if nargin < 6, forceAbs = false; end
            rc = obj.checkMoveArgs(vel, a, d);
            if rc ~= 0, return; end
            if obj.inMotionStrict(), rc = 4152; return; end
            if forceAbs || obj.absrel == 0, tgt = pos; else, tgt = obj.cmdU + pos; end
            obj.beginPos(tgt, vel, a, d, 'pos');
        end
        function beginPos(obj, tgt, vel, a, d, kind)
            [acc, dec] = obj.accelValues(vel, a, d);
            obj.setFilter(vel, acc);
            obj.gp = obj.cmdU; obj.gtgt = tgt; obj.gdir = sign(tgt - obj.cmdU);
            obj.driveDist = abs(tgt - obj.cmdU);
            if obj.gdir == 0, obj.gmode = 'idle'; obj.gkind = 'none'; obj.gv = 0; return; end
            obj.gacc = acc; obj.gdec = dec; obj.gvmax = vel; obj.gdeceling = false;
            obj.gv = 0; obj.gmode = 'pos'; obj.gkind = kind; obj.gphase = 'acc'; obj.endStatus = 0;
            obj.gp = obj.cmdU;
        end
        function rc = startVel(obj, vel, a, d)
            rc = obj.checkMoveArgs(abs(vel), a, d);
            if rc ~= 0, return; end
            if obj.inMotionStrict(), rc = 4152; return; end
            obj.beginVel(vel, a, d, 'vel');
        end
        function beginVel(obj, vel, a, d, kind)
            [acc, dec] = obj.accelValues(abs(vel), a, d);
            obj.setFilter(abs(vel), acc);
            obj.gacc = acc; obj.gdec = dec; obj.gvt = vel; obj.gv = 0;
            obj.gmode = 'vel'; obj.gkind = kind; obj.gphase = 'acc'; obj.endStatus = 0;
            obj.gp = obj.cmdU;
        end
        function rc = checkMoveArgs(obj, vel, a, d)
            rc = 0;
            if obj.unit == 0, rc = 4254; return; end
            if vel <= 0 || vel > obj.maxVel, rc = 4113; return; end
            if a <= 0 || d <= 0, rc = 4255; return; end
        end
        function b = inMotionStrict(obj)
            b = obj.pulseBusy() || strcmp(obj.hmState, 'run');
        end
        function decelStop(obj, dec)
            if ~obj.genBusy(), return; end
            if strcmp(obj.gmode, 'pos') || strcmp(obj.gmode, 'vel')
                if dec <= 0, dec = obj.gdec; end
                obj.gdec = dec; obj.gvt = 0; obj.gmode = 'vel'; obj.gphase = 'dec'; obj.pending = [];
                if strcmp(obj.gkind, 'home'), obj.gkind = 'vel'; end
            end
        end
        function emergencyStop(obj)
            obj.gmode = 'idle'; obj.gv = 0; obj.gvt = 0; obj.gphase = 'idle'; obj.pending = [];
            obj.fbuf(:) = 0; obj.fsum = 0; obj.fidle = obj.fW; obj.velCmdU = 0; obj.gkind = 'none';
        end
        function overrideVel(obj, vel)
            if strcmp(obj.gmode, 'pos'), obj.gvmax = vel; obj.gphase = 'acc';
            elseif strcmp(obj.gmode, 'vel'), obj.gvt = sign(obj.gvt + (obj.gvt == 0)) * vel; end
        end
        function rc = overridePos(obj, tgt)
            if ~strcmp(obj.gmode, 'pos'), rc = 0; return; end
            if sign(tgt - obj.gp) == obj.gdir || obj.gv == 0
                obj.gtgt = tgt; obj.gdir = sign(tgt - obj.gp) + (tgt == obj.gp) * obj.gdir; obj.gdeceling = false;
            else   % direction reversal: stop first, then go
                obj.pending = struct('tgt', tgt, 'vel', obj.gvmax, 'acc', obj.gacc, 'dec', obj.gdec);
                obj.gvt = 0; obj.gmode = 'vel'; obj.gphase = 'dec';
            end
            rc = 0;
        end

        % ================= home search (AxmHomeSetStart) =================
        function rc = startHome(obj)
            if obj.inMotionStrict(), rc = 4152; return; end
            if ~obj.servoReady, obj.hmResult = hex2dec('18'); obj.hmProgress = 100; rc = 0; return; end   % HOME_ERR_SERVO_OFF
            obj.hmSign = 2 * (obj.hmDir ~= 0) - 1;       % lHmDir: 1 = CW = (+), 0 = CCW = (-) [assumption, see README]
            obj.hmResult = 2; obj.hmState = 'run'; obj.hmProgress = 0; obj.hmStep = 1;
            obj.hmSubState = 's1'; obj.hmStartHomeStep();
            rc = 0;
        end
        function hmStartHomeStep(obj)
            % step 1: search toward the home signal at VelFirst
            if obj.homeSigActive() && obj.hmSignal == 4
                obj.hmSubState = 's2'; obj.beginVel(-obj.hmSign * obj.hmVel(2), obj.hmAcc(2), obj.hmAcc(2), 'home'); return
            end
            obj.beginVel(obj.hmSign * obj.hmVel(1), obj.hmAcc(1), obj.hmAcc(1), 'home');
        end
        function a = homeSigActive(obj)
            switch obj.hmSignal
                case 0, a = obj.limPosActive();
                case 1, a = obj.limNegActive();
                otherwise, a = obj.homeActive();
            end
        end
        function finishHome(obj, result)
            obj.emergencyStop(); obj.hmState = 'idle'; obj.hmResult = result; obj.hmProgress = 100;
            if result == 1, obj.endStatus = bitor(obj.endStatus, uint32(131072)); end   % bit17 home success
        end
    end
    properties
        hmStep = 0; hmSubState = 'idle'
    end
    methods
        function homeTick(obj, dt)
            if ~strcmp(obj.hmState, 'run'), return; end
            % abnormal conditions
            if obj.alarmLatched, obj.finishHome(hex2dec('13')); return; end          % HOME_ERR_AMP_FAULT
            if ~obj.servoReady, obj.finishHome(hex2dec('18')); return; end           % HOME_ERR_SERVO_OFF
            if obj.hmSignal ~= 0 && obj.limPosActive() && obj.gv > 0, obj.finishHome(hex2dec('15')); return; end  % POS_LIMIT
            if obj.hmSignal ~= 1 && obj.limNegActive() && obj.gv < 0, obj.finishHome(hex2dec('14')); return; end  % NEG_LIMIT
            sig = obj.homeSigActive();
            switch obj.hmSubState
                case 's1'     % running toward the signal
                    obj.hmProgress = 10;
                    if sig, obj.decelStopHome(obj.hmAcc(1)); obj.hmSubState = 's1stop'; end
                case 's1stop'
                    if ~obj.genBusy() && obj.fidle >= obj.fW
                        obj.beginVel(-obj.hmSign * obj.hmVel(2), obj.hmAcc(2), obj.hmAcc(2), 'home'); obj.hmSubState = 's2';
                    end
                case 's2'     % leave the signal in the opposite direction
                    obj.hmProgress = 35;
                    if ~sig, obj.decelStopHome(obj.hmAcc(2)); obj.hmSubState = 's2stop'; end
                case 's2stop'
                    if ~obj.genBusy() && obj.fidle >= obj.fW
                        obj.beginVel(obj.hmSign * obj.hmVel(3), obj.hmAcc(2), obj.hmAcc(2), 'home'); obj.hmSubState = 's3';
                    end
                case 's3'     % approach again slowly, latch the edge
                    obj.hmProgress = 60;
                    if sig
                        obj.hmLatch = obj.cmdU; obj.decelStopHome(obj.hmAcc(2)); obj.hmSubState = 's3stop';
                    end
                case 's3stop'
                    if ~obj.genBusy() && obj.fidle >= obj.fW
                        if obj.hmZ ~= 0
                            zs = 1; if obj.hmZ == 2, zs = -1; end
                            obj.beginVel(zs * obj.hmVel(4), obj.hmAcc(2), obj.hmAcc(2), 'home'); obj.hmSubState = 'z';
                        else
                            obj.hmGoLatched();
                        end
                    end
                case 'z'      % search Z phase
                    obj.hmProgress = 75;
                    if obj.zCross, obj.hmLatch = obj.hmZLatchPos(); obj.decelStopHome(obj.hmAcc(2)); obj.hmSubState = 'zstop'; end
                case 'zstop'
                    if ~obj.genBusy() && obj.fidle >= obj.fW, obj.hmGoLatched(); end
                case 'ret'    % return to latched edge (+ offset)
                    obj.hmProgress = 90;
                    if ~obj.genBusy() && obj.fidle >= obj.fW
                        obj.hmWait = obj.hmClrTime * 1e-3; obj.hmSubState = 'wait';
                    end
                case 'wait'   % wait HomeClrTime, then clear counters
                    obj.hmWait = obj.hmWait - dt;
                    if obj.hmWait <= 0
                        obj.cmdU = 0; obj.sRef = obj.plant.s; obj.actU = 0; obj.gp = 0;
                        obj.finishHome(1);
                    end
            end
        end
        function decelStopHome(obj, dec)
            obj.gdec = dec; obj.gvt = 0; obj.gmode = 'vel'; obj.gphase = 'dec';
        end
        function p = hmZLatchPos(obj)
            p = obj.cmdU;
        end
        function hmGoLatched(obj)
            tgt = obj.hmLatch + obj.hmOffset;
            if abs(tgt - obj.cmdU) < 1e-9
                obj.hmWait = obj.hmClrTime * 1e-3; obj.hmSubState = 'wait'; obj.gmode = 'idle'; return
            end
            obj.beginPos(tgt, obj.hmVel(4) * 10 + 0 * obj.hmVel(3), obj.hmAcc(2), obj.hmAcc(2), 'home');
            obj.hmSubState = 'ret';
        end

        % ================= signal search (AxmMoveSignalSearch) =================
        function rc = startSearch(obj, vel, a, sig, edge, method, target)
            if nargin > 6, obj.sgTarget = target; else, obj.sgTarget = 0; end
            rc = obj.checkMoveArgs(abs(vel), a, a);
            if rc ~= 0, return; end
            if obj.inMotionStrict(), rc = 4152; return; end
            obj.sgSignal = sig; obj.sgEdge = edge; obj.sgMethod = method; obj.sgPrev = obj.readSignal(sig);
            obj.beginVel(vel, a, a, 'search');
        end
        function s = readSignal(obj, sig)
            switch sig
                case 0, s = obj.limPosActive();
                case 1, s = obj.limNegActive();
                case 4, s = obj.homeActive();
                case 5, s = obj.zCross;
                otherwise, s = bitand(obj.uniIn, bitshift(1, max(sig - 6, 0))) ~= 0;
            end
        end

        % ================= generator step =================
        function step = genStep(obj, dt)
            step = 0;
            switch obj.gmode
                case 'idle'
                    return
                case 'vel'
                    same = (obj.gv * obj.gvt >= 0) && abs(obj.gvt) >= abs(obj.gv);
                    if same, rate = obj.gacc; else, rate = obj.gdec; end
                    dv = obj.gvt - obj.gv;
                    obj.gv = obj.gv + max(min(dv, rate * dt), -rate * dt);
                    if obj.gvt == 0 && abs(obj.gv) < max(obj.gdec * dt, 1e-12)
                        if ~isempty(obj.pending)
                            pd = obj.pending; obj.pending = [];
                            obj.gv = 0; obj.gmode = 'idle';
                            obj.beginPos(pd.tgt, pd.vel, pd.acc, pd.dec, 'pos'); return
                        end
                        obj.gv = 0; obj.gmode = 'idle'; obj.gphase = 'idle'; obj.gkind = 'none';
                    else
                        if abs(obj.gv - obj.gvt) < 1e-9, obj.gphase = 'const';
                        elseif obj.gvt == 0 || (abs(obj.gvt) < abs(obj.gv)), obj.gphase = 'dec';
                        else, obj.gphase = 'acc'; end
                    end
                    step = obj.gv * dt;
                case 'pos'
                    d = obj.gdir; remain = (obj.gtgt - obj.gp) * d; v = abs(obj.gv);
                    stopD = v^2 / (2 * obj.gdec);
                    if obj.gdeceling || remain <= stopD
                        obj.gdeceling = true; obj.gphase = 'dec';
                        if remain <= 1e-9 * max(1, abs(obj.gtgt)) || v <= 0
                            step = remain * d; obj.finishPos(); obj.gp = obj.gp + step; return
                        end
                        decE = v^2 / (2 * remain);
                        vn = v - decE * dt;
                        if vn <= 0 || vn * dt >= remain
                            step = remain * d; obj.finishPos(); obj.gp = obj.gp + step; return
                        end
                        v = vn;
                    else
                        if v < obj.gvmax, v = min(v + obj.gacc * dt, obj.gvmax); obj.gphase = 'acc';
                        elseif v > obj.gvmax, v = max(v - obj.gdec * dt, obj.gvmax); obj.gphase = 'dec';
                        else, obj.gphase = 'const'; end
                    end
                    step = v * dt;
                    if step >= remain
                        step = remain; obj.gp = obj.gp + step * d; obj.finishPos(); step = step * d; return
                    end
                    obj.gv = d * v; step = step * d; obj.gp = obj.gp + step;
            end
            if strcmp(obj.gmode, 'vel'), obj.gp = obj.gp + step; end
        end
        function finishPos(obj)
            obj.gv = 0; obj.gmode = 'idle'; obj.gphase = 'idle'; obj.gkind = 'none'; obj.gdeceling = false;
        end

        % ================= one simulation tick =================
        function tick(obj, dt)
            obj.simTime = obj.simTime + dt;
            p = obj.plant;
            hy = obj.cfg.sensor_hyst_mm;
            obj.trigPos = p.s >= obj.cfg.lim_pos_mm || (obj.trigPos && p.s >= obj.cfg.lim_pos_mm - hy);
            obj.trigNeg = p.s <= obj.cfg.lim_neg_mm || (obj.trigNeg && p.s <= obj.cfg.lim_neg_mm + hy);
            obj.trigHome = p.homeTriggered();
            zi = p.zIndex(); obj.zCross = (zi ~= obj.zPrev); obj.zPrev = zi;
            % servo enable (delay after Servo-ON; drive clears its deviation counter on enable)
            if obj.servoOnCmd && ~obj.alarmLatched
                if ~obj.servoReady
                    obj.servoOnTime = obj.servoOnTime + dt;
                    if obj.servoOnTime >= obj.cfg.servo_on_delay, obj.servoReady = true; p.clearDeviation(); end
                end
            else
                obj.servoReady = false; obj.servoOnTime = 0;
            end
            if p.devAlarm && ~obj.alarmLatched
                obj.alarmLatched = true; obj.alarmCode = 24;    % excessive position deviation (drive alarm code, illustrative)
                obj.servoReady = false;
            end
            obj.protect();
            obj.homeTick(dt);
            % signal search termination
            if strcmp(obj.gkind, 'search') && obj.genBusy() && obj.gvt ~= 0
                s = obj.readSignal(obj.sgSignal); hit = (obj.sgEdge == 1 && s && ~obj.sgPrev) || (obj.sgEdge == 0 && ~s && obj.sgPrev); obj.sgPrev = s;
                if hit
                    if obj.sgTarget == 1, obj.capPos = obj.actU; else, obj.capPos = obj.cmdU; end; obj.endStatus = bitor(obj.endStatus, uint32(262144));   % bit18 signal search exit
                    if obj.sgMethod == 0, obj.emergencyStop(); else, obj.decelStop(obj.gdec); end
                end
            end
            if obj.extActive            % commanded by a coordinate system / gantry / link / MPG this tick
                dcmd = obj.extDcmd; obj.extActive = false;
            else
                dcmd = obj.pulseStep(dt);
            end
            obj.lastDcmd = dcmd;
            obj.cmdU = obj.cmdU + dcmd;
            vPrev = obj.velCmdU; obj.velCmdU = dcmd / dt;
            obj.accU = (obj.velCmdU - vPrev) / dt;
            % servo target moves by the pulses actually output
            p.advance(dt, dcmd * obj.kmm(), obj.servoReady);
            obj.actU = (p.s - obj.sRef) / obj.kmm();
            obj.torque = p.tau;
        end
        function dcmd = pulseStep(obj, dt)
            %PULSESTEP One tick of the trajectory generator + S-curve smoothing; returns the commanded displacement.
            stepIn = obj.genStep(dt);
            % S-curve smoothing: moving average of step stream
            W = obj.fW;
            if W > 1
                obj.fsum = obj.fsum - obj.fbuf(obj.fidx) + stepIn; obj.fbuf(obj.fidx) = stepIn;
                obj.fidx = obj.fidx + 1; if obj.fidx > W, obj.fidx = 1; end
                if stepIn == 0 && ~obj.genBusy(), obj.fidle = min(obj.fidle + 1, W); else, obj.fidle = 0; end
                dcmd = obj.fsum / W;
                if obj.fidle >= W, obj.fsum = 0; obj.fbuf(:) = 0; dcmd = 0; end
            else
                dcmd = stepIn;
                if stepIn == 0 && ~obj.genBusy(), obj.fidle = 1; else, obj.fidle = 0; end
            end
        end
        function protect(obj)
            dirPos = obj.gv > 0 || (strcmp(obj.gmode, 'pos') && obj.gdir > 0);
            dirNeg = obj.gv < 0 || (strcmp(obj.gmode, 'pos') && obj.gdir < 0);
            moving = obj.genBusy() && ~strcmp(obj.hmState, 'run');
            homing = strcmp(obj.hmState, 'run');
            lp = obj.limPosActive() && obj.limPosLevel ~= 2; ln = obj.limNegActive() && obj.limNegLevel ~= 2;
            if moving
                if lp && dirPos, obj.stopBy(1, obj.limStop); end
                if ln && dirNeg, obj.stopBy(2, obj.limStop); end
            end
            if moving && obj.softUse > 0
                if obj.softUse && dirPos && obj.cmdU >= obj.softPos, obj.stopBy(bitshift(1, 4 + obj.softStop * 2), obj.softStop); end
                if obj.softUse && dirNeg && obj.cmdU <= obj.softNeg, obj.stopBy(bitshift(1, 5 + obj.softStop * 2), obj.softStop); end
            end
            if (moving || homing) && obj.alarmActive(), obj.stopBy(256, 0); end
            if (moving || homing) && obj.estopInput, obj.stopBy(512, 0); end
        end
        function stopBy(obj, bits, mode)
            if mode == 1, obj.decelStop(obj.gdec); else, obj.emergencyStop(); end
            obj.endStatus = bitor(obj.endStatus, uint32(bits));
            if strcmp(obj.hmState, 'run')
                obj.hmState = 'idle'; obj.hmResult = hex2dec('20') * 0 + hex2dec('11'); obj.hmProgress = 100;  % HOME_ERR_USER_BREAK
            end
        end
    end
end
