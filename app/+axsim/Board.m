classdef Board < handle
%BOARD Virtual Ajinextek PCI-N804 (8 open-loop pulse axes) + one digital I/O module.
%   Dispatches every AXL API call received from the shim.
%   Fidelity tiers (document/ARCHITECTURE.md section 5):
%     tier 1  explicit handlers h_<ApiName> below (real behaviour, documented return codes)
%     tier 2  generic Set<X>/Get<X> parameter store + accept-and-return-success for the rest
%     tier 3  hardware-specific families -> AXT_RT_NOT_SUPPORT_VERSION (1054)
    properties
        cfg
        axes            % cell array of axsim.Axis (8)
        opened = false
        api             % struct: name -> entry (see loadTable)
        handlers        % containers.Map name -> method name
        store           % containers.Map generic parameter store
        di = uint32(0); do = uint32(0)
        nAxes = 8
        log = {}        % recent API calls {time, name, rc, tier}
        logMax = 300
        callCount = 0
        pendingBlock = {}   % blocking calls awaiting completion {axisNo, token}
        irq = 7
        machine
        coords          % containers.Map coordinate number -> axsim.Coord
        gantry = struct('master', {}, 'slave', {}, 'homeUse', {}, 'offset', {}, 'range', {}, 'on', {})
        links = struct('master', {}, 'slave', {}, 'ratio', {})
        trig                % per-axis trigger output setup
        trigEvents = zeros(0, 3)   % [time axis position] of every trigger pulse
        trigCount
        mpg
        crc
    end
    properties (Constant)
        TIER3 = '^(AxlM3|AxlECat|AxlScan|AxlRescan|AxlGetExternal|AxlSetSendBoard|AxlSetLock|AxlGetLock|.*FirmwareUpdate|.*FoeUpload|.*Firmware|AxsPort|AxsInfo)'
        NOT_OPEN = 1053; NOT_SUPPORT = 1054; INVALID_AXIS = 4101; INVALID_MODULE = 3101
    end
    methods
        function obj = Board(cfg, tablePath, machine)
            obj.cfg = cfg;
            if nargin < 3, machine = axsim.Machines('screw'); end
            obj.machine = machine;
            obj.axes = cell(1, obj.nAxes);
            for i = 1:obj.nAxes
                if i <= machine.nPhysical()
                    obj.axes{i} = axsim.Axis(i - 1, machine.axisCfgs{i}, false);      % physical axis with mechanics
                else
                    obj.axes{i} = axsim.Axis(i - 1, cfg, true);                        % ideal axis (counters follow commands)
                end
            end
            obj.coords = containers.Map('KeyType', 'double', 'ValueType', 'any');
            obj.trig = repmat(obj.newTrig(), 1, obj.nAxes); obj.trigCount = zeros(1, obj.nAxes);
            obj.mpg = repmat(obj.newMpg(), 1, obj.nAxes);
            obj.crc = repmat(struct('level', 2, 'method', 0, 'out', false), 1, obj.nAxes);
            obj.store = containers.Map('KeyType', 'char', 'ValueType', 'any');
            obj.loadTable(tablePath);
            obj.handlers = containers.Map('KeyType', 'char', 'ValueType', 'char');
            ml = metaclass(obj).MethodList;
            for k = 1:numel(ml)
                n = ml(k).Name;
                if startsWith(n, 'h_'), obj.handlers(n(3:end)) = n; end
            end
            machine.onAttach(obj);
        end
        function loadTable(obj, path)
            txt = fileread(path);
            lines = splitlines(strtrim(txt));
            obj.api = struct();
            for i = 1:numel(lines)
                f = strsplit(lines{i}, char(9), 'CollapseDelimiters', false);
                e.name = f{1}; e.group = f{2}; e.ret = f{3};
                if numel(f) >= 4 && ~isempty(f{4})
                    ps = strsplit(f{4}, ';');
                    e.params = cell(1, numel(ps));
                    for j = 1:numel(ps)
                        q = strsplit(ps{j}, ',', 'CollapseDelimiters', false);
                        e.params{j} = struct('kind', q{1}, 'name', q{2}, 'elem', q{3}, 'count', q{4});
                    end
                else
                    e.params = {};
                end
                obj.api.(e.name) = e;
            end
        end
        function setCfg(obj, cfg)
            obj.cfg = cfg;
            for i = 1:obj.nAxes, obj.axes{i}.setCfg(cfg); end
        end
        function onDisconnect(obj)
            obj.opened = false;      % the client process is gone: library state is released, the hardware keeps its state
        end

        % ============================================================== dispatch
        function [rc, p, tier] = dispatch(obj, name, p)
            obj.callCount = obj.callCount + 1;
            if ~isfield(obj.api, name)
                rc = obj.NOT_SUPPORT; tier = 3; obj.record(name, rc, tier, p); return
            end
            e = obj.api.(name);
            openFns = {'AxlOpen', 'AxlOpenNoReset', 'AxlIsOpened', 'AxlClose'};
            if ~obj.opened && ~any(strcmp(name, openFns))
                rc = obj.NOT_OPEN; tier = 1;
                if isempty(regexp(name, '^Ax[lmdac]', 'once')), rc = 0; end
                obj.record(name, rc, tier, p); return
            end
            if ~isempty(obj.gantry) && ~isempty(e.params) && strcmp(e.params{1}.name, 'lAxisNo') && isfield(p, 'lAxisNo') ...
                    && ~isempty(regexp(name, '^Axm(Move|Home|Override)', 'once')) && obj.isSlave(p.lAxisNo)
                rc = 0; tier = 1;          % commands to a gantry slave are ignored (AXM_REF p. 621)
            elseif obj.handlers.isKey(name)
                [rc, p] = obj.(obj.handlers(name))(e, p); tier = 1;
            elseif ~isempty(regexp(name, obj.TIER3, 'once'))
                rc = obj.NOT_SUPPORT; tier = 3;
            else
                [rc, p] = obj.generic(e, p); tier = 2;
            end
            obj.record(name, rc, tier, p);
        end
        function record(obj, name, rc, tier, ~)
            obj.log{end + 1} = {obj.axes{1}.simTime, name, rc, tier};
            if numel(obj.log) > obj.logMax, obj.log(1:numel(obj.log) - obj.logMax) = []; end
        end

        % ============================================================== generic (tier 2)
        function [rc, p] = generic(obj, e, p)
            rc = 0; name = e.name;
            isSet = contains(name, 'Set'); isGet = contains(name, 'Get') || contains(name, 'Read');
            fam = regexprep(name, '(Set|Get|Read)', 'X', 'once');
            ps = e.params; key0 = '0'; first = 0;
            if ~isempty(ps) && strcmp(ps{1}.kind, 'int'), key0 = sprintf('%g', p.(ps{1}.name)); first = 1; end
            key = [fam ':' key0];
            if isSet && ~isGet
                vals = [];
                for j = first + 1:numel(ps)
                    if any(strcmp(ps{j}.kind, {'int', 'dbl'})), vals(end + 1) = p.(ps{j}.name); end %#ok<AGROW>
                end
                obj.store(key) = vals;
            else
                vals = []; if obj.store.isKey(key), vals = obj.store(key); end
                k = 0;
                for j = first + 1:numel(ps)
                    q = ps{j};
                    if strcmp(q.kind, 'ptr')
                        k = k + 1; n = numel(p.(q.name)); v = zeros(1, n);
                        if k <= numel(vals) && ~isempty(vals), v(1) = vals(k); end
                        p.(q.name) = v;
                    elseif strcmp(q.kind, 'str_out')
                        p.(q.name) = '';
                    end
                end
            end
        end

        % ============================================================== helpers
        function [ax, rc] = axisOf(obj, p, e)
            n = p.(e.params{1}.name); ax = []; rc = 0;
            if n < 0 || n >= obj.nAxes || n ~= fix(n), rc = 4101; return; end
            ax = obj.axes{n + 1};
        end
        function [rc, p] = bound(obj, e, p, props, isSet)
            % generic property binding: positional mapping between API parameters and Axis properties
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            ps = e.params(2:end);
            if isSet
                k = 0;
                for j = 1:numel(ps)
                    if any(strcmp(ps{j}.kind, {'int', 'dbl'})), k = k + 1; if k <= numel(props), ax.(props{k}) = p.(ps{j}.name); end; end
                end
            else
                k = 0;
                for j = 1:numel(ps)
                    if strcmp(ps{j}.kind, 'ptr'), k = k + 1; if k <= numel(props), p.(ps{j}.name) = ax.(props{k}); end; end
                end
            end
        end
        function p = out(~, e, idx, val, p)    % write scalar to the idx-th pointer parameter
            k = 0;
            for j = 1:numel(e.params)
                if strcmp(e.params{j}.kind, 'ptr')
                    k = k + 1; if k == idx, p.(e.params{j}.name) = val; return; end
                end
            end
        end

        % ============================================================== AXL (library)
        function [rc, p] = h_AxlOpen(obj, ~, p)
            if obj.opened, rc = 1002; return; end           % AXT_RT_OPEN_ALREADY
            obj.opened = true; rc = 0;
        end
        function [rc, p] = h_AxlOpenNoReset(obj, e, p), [rc, p] = obj.h_AxlOpen(e, p); end
        function [rc, p] = h_AxlClose(obj, ~, p), rc = double(obj.opened); obj.opened = false; end
        function [rc, p] = h_AxlIsOpened(obj, ~, p), rc = double(obj.opened); end
        function [rc, p] = h_AxlGetBoardCount(~, ~, p), p.lpBoardCount = 1; rc = 0; end
        function [rc, p] = h_AxlGetLibVersion(~, ~, p), p.szVersion = '5.1.0.3'; rc = 0; end
        function [rc, p] = h_AxlInterruptEnable(~, ~, p), rc = 0; end
        function [rc, p] = h_AxlInterruptDisable(~, ~, p), rc = 0; end
        function [rc, p] = h_AxlGetReturnCodeInfo(~, ~, p)
            c = p.dwReturnCode; m = containers.Map('KeyType', 'double', 'ValueType', 'char');
            m(0) = 'Success'; m(1001) = 'Library open error'; m(1002) = 'Library already open'; m(1053) = 'Library not open';
            m(1054) = 'Not supported by simulator'; m(3101) = 'Invalid module number'; m(4053) = 'Axis not initialized';
            m(4101) = 'Invalid axis number'; m(4113) = 'Invalid velocity'; m(4152) = 'Axis in motion';
            m(4158) = 'Invalid position'; m(4253) = 'Velocity out of bound'; m(4254) = 'Unit is zero'; m(4255) = 'Invalid setting';
            if m.isKey(c), s = m(c); else, s = 'Unknown code'; end
            p.szReturnInfo = s; p.lpRecivedSize = numel(s); rc = 0;
        end

        % ============================================================== AXM info
        function [rc, p] = h_AxmInfoIsMotionModule(~, ~, p), p.upStatus = 1; rc = 0; end     % STATUS_EXIST
        function [rc, p] = h_AxmInfoGetAxisCount(obj, ~, p), p.lpAxisCount = obj.nAxes; rc = 0; end
        function [rc, p] = h_AxmInfoGetAxis(obj, e, p)
            [~, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            n = p.lAxisNo; p.lpBoardNo = 0; p.lpModulePos = floor(n / 4); p.upModuleID = 6;   % AXT_SMC_4V04 (CAMC-QI, 4 axes)
        end
        function [rc, p] = h_AxmInfoGetAxisEx(obj, e, p)
            [~, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            p.upModuleSubID = 0; p.szModuleName = 'SMC-4V04 (PCI-N804 SIM)'; p.szModuleDescription = 'Ajinextek simulator';
        end
        function [rc, p] = h_AxmInfoIsInvalidAxisNo(obj, e, p), [~, rc] = obj.axisOf(p, e); end
        function [rc, p] = h_AxmInfoGetAxisStatus(obj, e, p), [~, rc] = obj.axisOf(p, e); if rc == 0, rc = 1; else, rc = 0; end, end
        function [rc, p] = h_AxmInfoGetFirstAxisNo(~, ~, p)
            p.lpAxisNo = 4 * p.lModulePos; rc = 0;
            if p.lBoardNo ~= 0 || p.lModulePos < 0 || p.lModulePos > 1, rc = 1102; p.lpAxisNo = -1; end   % AXT_RT_INVALID_MODULE_POS
        end
        function [rc, p] = h_AxmInfoGetBoardFirstAxisNo(obj, e, p), [rc, p] = obj.h_AxmInfoGetFirstAxisNo(e, p); end

        % ============================================================== AXM motion parameters (bound to Axis properties)
        function [rc, p] = h_AxmMotSetMoveUnitPerPulse(obj, e, p)
            if p.dUnit == 0, [~, rc] = obj.axisOf(p, e); if rc == 0, rc = 4254; end, return; end
            [rc, p] = obj.bound(e, p, {'unit', 'pulse'}, true);
        end
        function [rc, p] = h_AxmMotGetMoveUnitPerPulse(obj, e, p), [rc, p] = obj.bound(e, p, {'unit', 'pulse'}, false); end
        function [rc, p] = h_AxmMotSetMinVel(obj, e, p), [rc, p] = obj.bound(e, p, {'minVel'}, true); end
        function [rc, p] = h_AxmMotGetMinVel(obj, e, p), [rc, p] = obj.bound(e, p, {'minVel'}, false); end
        function [rc, p] = h_AxmMotSetMaxVel(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            if p.dVel <= 0, rc = 4113; return; end
            if ax.inMotionStrict(), rc = 4152; return; end
            ax.maxVel = p.dVel;
        end
        function [rc, p] = h_AxmMotGetMaxVel(obj, e, p), [rc, p] = obj.bound(e, p, {'maxVel'}, false); end
        function [rc, p] = h_AxmMotSetAbsRelMode(obj, e, p), [rc, p] = obj.bound(e, p, {'absrel'}, true); end
        function [rc, p] = h_AxmMotGetAbsRelMode(obj, e, p), [rc, p] = obj.bound(e, p, {'absrel'}, false); end
        function [rc, p] = h_AxmMotSetProfileMode(obj, e, p), [rc, p] = obj.bound(e, p, {'profile'}, true); end
        function [rc, p] = h_AxmMotGetProfileMode(obj, e, p), [rc, p] = obj.bound(e, p, {'profile'}, false); end
        function [rc, p] = h_AxmMotSetAccelUnit(obj, e, p), [rc, p] = obj.bound(e, p, {'accelUnit'}, true); end
        function [rc, p] = h_AxmMotGetAccelUnit(obj, e, p), [rc, p] = obj.bound(e, p, {'accelUnit'}, false); end
        function [rc, p] = h_AxmMotSetAccelJerk(obj, e, p), [rc, p] = obj.bound(e, p, {'accelJerk'}, true); end
        function [rc, p] = h_AxmMotGetAccelJerk(obj, e, p), [rc, p] = obj.bound(e, p, {'accelJerk'}, false); end
        function [rc, p] = h_AxmMotSetDecelJerk(obj, e, p), [rc, p] = obj.bound(e, p, {'decelJerk'}, true); end
        function [rc, p] = h_AxmMotGetDecelJerk(obj, e, p), [rc, p] = obj.bound(e, p, {'decelJerk'}, false); end

        % ============================================================== AXM signals
        function [rc, p] = h_AxmSignalSetLimit(obj, e, p), [rc, p] = obj.bound(e, p, {'limStop', 'limPosLevel', 'limNegLevel'}, true); end
        function [rc, p] = h_AxmSignalGetLimit(obj, e, p), [rc, p] = obj.bound(e, p, {'limStop', 'limPosLevel', 'limNegLevel'}, false); end
        function [rc, p] = h_AxmSignalReadLimit(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            p.upPositiveStatus = double(ax.limPosActive()); p.upNegativeStatus = double(ax.limNegActive());
        end
        function [rc, p] = h_AxmSignalSetSoftLimit(obj, e, p), [rc, p] = obj.bound(e, p, {'softUse', 'softStop', 'softSel', 'softPos', 'softNeg'}, true); end
        function [rc, p] = h_AxmSignalGetSoftLimit(obj, e, p), [rc, p] = obj.bound(e, p, {'softUse', 'softStop', 'softSel', 'softPos', 'softNeg'}, false); end
        function [rc, p] = h_AxmSignalReadSoftLimit(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            p.upPositiveStatus = double(ax.softUse > 0 && ax.cmdU >= ax.softPos);
            p.upNegativeStatus = double(ax.softUse > 0 && ax.cmdU <= ax.softNeg);
        end
        function [rc, p] = h_AxmSignalSetInpos(obj, e, p), [rc, p] = obj.bound(e, p, {'inposUse'}, true); end
        function [rc, p] = h_AxmSignalGetInpos(obj, e, p), [rc, p] = obj.bound(e, p, {'inposUse'}, false); end
        function [rc, p] = h_AxmSignalReadInpos(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            p.upStatus = double(ax.inposOk());
        end
        function [rc, p] = h_AxmSignalSetServoAlarm(obj, e, p), [rc, p] = obj.bound(e, p, {'alarmUse'}, true); end
        function [rc, p] = h_AxmSignalGetServoAlarm(obj, e, p), [rc, p] = obj.bound(e, p, {'alarmUse'}, false); end
        function [rc, p] = h_AxmSignalReadServoAlarm(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            p.upStatus = double(ax.alarmActive());
        end
        function [rc, p] = h_AxmSignalServoAlarmReset(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            if p.uOnOff, ax.alarmLatched = false; ax.plant.devAlarm = false; ax.plant.clearDeviation(); ax.alarmCode = 0; end
        end
        function [rc, p] = h_AxmSignalSetStop(obj, e, p), [rc, p] = obj.bound(e, p, {'stopUse', 'stopLevel'}, true); end
        function [rc, p] = h_AxmSignalGetStop(obj, e, p), [rc, p] = obj.bound(e, p, {'stopUse', 'stopLevel'}, false); end
        function [rc, p] = h_AxmSignalReadStop(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            p.upStatus = double(ax.estopInput);
        end
        function [rc, p] = h_AxmSignalServoOn(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            ax.servoOnCmd = p.uOnOff ~= 0;
        end
        function [rc, p] = h_AxmSignalIsServoOn(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            p.upOnOff = double(ax.servoOnCmd);
        end
        function [rc, p] = h_AxmSignalReadInput(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            p.upValue = double(ax.uniIn);
        end
        function [rc, p] = h_AxmSignalReadInputBit(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            p.upOn = double(bitand(ax.uniIn, bitshift(1, p.lBitNo)) ~= 0);
        end
        function [rc, p] = h_AxmSignalWriteOutput(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            ax.uniOut = p.uValue;
        end
        function [rc, p] = h_AxmSignalWriteOutputBit(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            m = bitshift(1, p.lBitNo);
            if p.uOnOff, ax.uniOut = bitor(ax.uniOut, m); else, ax.uniOut = bitand(ax.uniOut, bitcmp(uint32(m))); end
        end
        function [rc, p] = h_AxmSignalReadOutput(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            p.upValue = double(ax.uniOut);
        end
        function [rc, p] = h_AxmSignalReadOutputBit(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            p.upOnOff = double(bitand(ax.uniOut, bitshift(1, p.lBitNo)) ~= 0);
        end

        % ============================================================== AXM status
        function [rc, p] = h_AxmStatusReadInMotion(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            p.upStatus = double(ax.inMotion());
        end
        function [rc, p] = h_AxmStatusReadMotion(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            p.upStatus = double(ax.driveStatus());
        end
        function [rc, p] = h_AxmStatusReadStop(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            v = double(ax.endStatus); if ax.gv < 0, v = bitor(v, 2^28); end
            p.upStatus = v;
        end
        function [rc, p] = h_AxmStatusReadMechanical(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            p.upStatus = double(ax.mechanical());
        end
        function [rc, p] = h_AxmStatusReadVel(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            p.dpVel = ax.velCmdU;
        end
        function [rc, p] = h_AxmStatusReadPosError(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            p.dpError = ax.cmdU - ax.actU;
        end
        function [rc, p] = h_AxmStatusReadDriveDistance(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            p.dpUnit = ax.driveDist;
        end
        function [rc, p] = h_AxmStatusReadTorque(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            p.pdTorque = ax.torque;     % N*m (not described in the supplied manual)
        end
        function [rc, p] = h_AxmStatusReadServoAlarm(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            p.upAlarmCode = ax.alarmCode;
        end
        function [rc, p] = h_AxmStatusSetActPos(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            ax.sRef = ax.plant.s - p.dPos * ax.kmm(); ax.actU = p.dPos;
        end
        function [rc, p] = h_AxmStatusGetActPos(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            p.dpPos = ax.actU;
        end
        function [rc, p] = h_AxmStatusSetCmdPos(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            ax.cmdU = p.dPos; ax.gp = p.dPos;
        end
        function [rc, p] = h_AxmStatusGetCmdPos(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            p.dpPos = ax.cmdU;
        end

        % ============================================================== AXM home
        function [rc, p] = h_AxmHomeSetMethod(obj, e, p), [rc, p] = obj.bound(e, p, {'hmDir', 'hmSignal', 'hmZ', 'hmClrTime', 'hmOffset'}, true); end
        function [rc, p] = h_AxmHomeGetMethod(obj, e, p), [rc, p] = obj.bound(e, p, {'hmDir', 'hmSignal', 'hmZ', 'hmClrTime', 'hmOffset'}, false); end
        function [rc, p] = h_AxmHomeSetVel(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            if ax.inMotionStrict(), rc = 4152; return; end
            v = [p.dVelFirst p.dVelSecond p.dVelThird p.dVelLast];
            if any(v <= 0) || any(v > ax.maxVel), rc = 4253; return; end
            ax.hmVel = v; ax.hmAcc = [p.dAccFirst p.dAccSecond];
        end
        function [rc, p] = h_AxmHomeGetVel(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            p.dpVelFirst = ax.hmVel(1); p.dpVelSecond = ax.hmVel(2); p.dpVelThird = ax.hmVel(3); p.dpVelLast = ax.hmVel(4);
            p.dpAccFirst = ax.hmAcc(1); p.dpAccSecond = ax.hmAcc(2);
        end
        function [rc, p] = h_AxmHomeSetSignalLevel(obj, e, p), [rc, p] = obj.bound(e, p, {'homeLevel'}, true); end
        function [rc, p] = h_AxmHomeGetSignalLevel(obj, e, p), [rc, p] = obj.bound(e, p, {'homeLevel'}, false); end
        function [rc, p] = h_AxmHomeReadSignal(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            p.upStatus = double(ax.homeActive());
        end
        function [rc, p] = h_AxmHomeSetStart(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            rc = ax.startHome();
        end
        function [rc, p] = h_AxmHomeGetResult(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            p.upHomeResult = ax.hmResult;
        end
        function [rc, p] = h_AxmHomeGetRate(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            p.upHomeMainStepNumber = 0; p.upHomeStepNumber = ax.hmProgress;
        end

        % ============================================================== AXM move
        function [rc, p] = h_AxmMoveStartPos(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            rc = ax.startPos(p.dPos, p.dVel, p.dAccel, p.dDecel);
        end
        function [rc, p] = h_AxmMoveStartPosEx(obj, e, p), [rc, p] = obj.h_AxmMoveStartPos(e, p); end
        function [rc, p] = h_AxmMoveToAbsPos(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            rc = ax.startPos(p.dPos, p.dVel, p.dAccel, p.dDecel, true);
        end
        function [rc, p] = h_AxmMovePos(obj, e, p)
            [rc, p] = obj.h_AxmMoveStartPos(e, p);
            if rc == 0, p.pending__ = p.lAxisNo; end        % reply is deferred until pulse output has finished
        end
        function [rc, p] = h_AxmMoveVel(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            rc = ax.startVel(p.dVel, p.dAccel, p.dDecel);
        end
        function [rc, p] = h_AxmMoveStop(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            obj.stopCoords(ax.no, false);
            ax.decelStop(p.dDecel); ax.endStatus = bitor(ax.endStatus, uint32(2048));
        end
        function [rc, p] = h_AxmMoveStopEx(obj, e, p), [rc, p] = obj.h_AxmMoveStop(e, p); end
        function [rc, p] = h_AxmMoveEStop(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            obj.stopCoords(ax.no, true);
            ax.emergencyStop(); ax.endStatus = bitor(ax.endStatus, uint32(1024));
            if strcmp(ax.hmState, 'run'), ax.hmState = 'idle'; ax.hmResult = hex2dec('11'); ax.hmProgress = 100; end
        end
        function [rc, p] = h_AxmMoveSStop(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            obj.stopCoords(ax.no, false);
            ax.decelStop(ax.gdec); ax.endStatus = bitor(ax.endStatus, uint32(2048));
        end
        function [rc, p] = h_AxmMoveSignalSearch(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            rc = ax.startSearch(p.dVel, p.dAccel, p.lDetectSignal, p.lSignalEdge, p.lSignalMethod, 0);
        end
        function [rc, p] = h_AxmOverrideVel(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            if p.dOverrideVel <= 0 || p.dOverrideVel > ax.maxVel, rc = 4113; return; end
            ax.overrideVel(p.dOverrideVel);
        end
        function [rc, p] = h_AxmOverrideSetMaxVel(obj, e, p), [rc, p] = obj.bound(e, p, {'ovMaxVel'}, true); end
        function [rc, p] = h_AxmOverrideAccelVelDecel(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            if p.dOverrideVelocity <= 0 || p.dMaxAccel <= 0 || p.dMaxDecel <= 0, rc = 4255; return; end
            ax.gacc = p.dMaxAccel; ax.gdec = p.dMaxDecel; ax.overrideVel(p.dOverrideVelocity);
        end
        function [rc, p] = h_AxmOverridePos(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            if ax.absrel == 0, tgt = p.dOverridePos; else, tgt = ax.cmdU + p.dOverridePos; end
            rc = ax.overridePos(tgt);
        end

        % ============================================================== AXD digital I/O (1 module, 32 in / 32 out)
        function [rc, p] = h_AxdInfoGetModuleCount(~, ~, p), p.lpModuleCount = 1; rc = 0; end
        function [rc, p] = h_AxdInfoGetInputCount(obj, ~, p), rc = 0; if p.lModuleNo ~= 0, rc = obj.INVALID_MODULE; else, p.lpCount = 32; end, end
        function [rc, p] = h_AxdInfoGetOutputCount(obj, ~, p), rc = 0; if p.lModuleNo ~= 0, rc = obj.INVALID_MODULE; else, p.lpCount = 32; end, end
        function [rc, p] = h_AxdiReadInportBit(obj, ~, p), rc = obj.dioChk(p); if rc == 0, p.upValue = double(bitand(obj.di, bitshift(uint32(1), p.lOffset)) ~= 0); end, end
        function [rc, p] = h_AxdiReadInportWord(obj, ~, p), rc = obj.dioChk(p); if rc == 0, p.upValue = double(bitand(bitshift(obj.di, -16 * p.lOffset), uint32(65535))); end, end
        function [rc, p] = h_AxdiReadInportDword(obj, ~, p), rc = obj.dioChk(p); if rc == 0, p.upValue = double(obj.di); end, end
        function [rc, p] = h_AxdoReadOutportBit(obj, ~, p), rc = obj.dioChk(p); if rc == 0, p.upValue = double(bitand(obj.do, bitshift(uint32(1), p.lOffset)) ~= 0); end, end
        function [rc, p] = h_AxdoReadOutportWord(obj, ~, p), rc = obj.dioChk(p); if rc == 0, p.upValue = double(bitand(bitshift(obj.do, -16 * p.lOffset), uint32(65535))); end, end
        function [rc, p] = h_AxdoReadOutportDword(obj, ~, p), rc = obj.dioChk(p); if rc == 0, p.upValue = double(obj.do); end, end
        function [rc, p] = h_AxdoWriteOutportBit(obj, ~, p)
            rc = obj.dioChk(p); if rc ~= 0, return; end
            m = bitshift(uint32(1), p.lOffset);
            if p.uValue, obj.do = bitor(obj.do, m); else, obj.do = bitand(obj.do, bitcmp(m)); end
        end
        function [rc, p] = h_AxdoWriteOutportWord(obj, ~, p)
            rc = obj.dioChk(p); if rc ~= 0, return; end
            sh = 16 * p.lOffset; m = bitshift(uint32(65535), sh);
            obj.do = bitor(bitand(obj.do, bitcmp(m)), bitshift(bitand(uint32(p.uValue), uint32(65535)), sh));
        end
        function [rc, p] = h_AxdoWriteOutportDword(obj, ~, p), rc = obj.dioChk(p); if rc == 0, obj.do = uint32(p.uValue); end, end
        function rc = dioChk(obj, p)
            rc = 0; if p.lModuleNo ~= 0, rc = obj.INVALID_MODULE; end
        end

        % ============================================================== multi-axis moves (AXM_REF: Position Move API)
        function [rc, p] = h_AxmMoveStartMultiPos(obj, e, p)
            [rc, p] = obj.multiPos(p, false);
        end
        function [rc, p] = h_AxmMoveMultiPos(obj, e, p)
            [rc, p] = obj.multiPos(p, true);
        end
        function [rc, p] = multiPos(obj, p, block)
            n = p.lArraySize; ids = p.lpAxisNo; rc = 0;
            for k = 1:n
                if ids(k) < 0 || ids(k) >= obj.nAxes, rc = 4101; return; end
                a = obj.axes{ids(k) + 1};
                if a.inMotionStrict(), rc = 4152; return; end          % nothing is started unless all axes are free
            end
            for k = 1:n
                if obj.isSlave(ids(k)), continue; end
                r = obj.axes{ids(k) + 1}.startPos(p.dpPos(k), p.dpVel(k), p.dpAccel(k), p.dpDecel(k));
                if r ~= 0 && rc == 0, rc = r; end
            end
            if rc == 0 && block, p.pending__ = ids(1:n); end
        end
        function [rc, p] = h_AxmMoveStartMultiVel(obj, e, p)
            n = p.lArraySize; ids = p.lpAxesNo; rc = 0;
            for k = 1:n, if ids(k) < 0 || ids(k) >= obj.nAxes, rc = 4101; return; end, end
            for k = 1:n
                r = obj.axes{ids(k) + 1}.startVel(p.dpVel(k), p.dpAccel(k), p.dpDecel(k)); if r ~= 0 && rc == 0, rc = r; end
            end
        end

        % ============================================================== signal capture (touch probe)
        function [rc, p] = h_AxmMoveSignalCapture(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            rc = ax.startSearch(p.dVel, p.dAccel, p.lDetectSignal, p.lSignalEdge, p.lSignalMethod, p.lTarget);
        end
        function [rc, p] = h_AxmMoveGetCapturePos(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            p.dpCapPotition = ax.capPos;
        end

        % ============================================================== interpolation (AXM_REF p. 504, 545)
        function c = coordOf(obj, no, create)
            if nargin < 3, create = false; end
            if obj.coords.isKey(no), c = obj.coords(no); elseif create, c = axsim.Coord(no, obj); obj.coords(no) = c; else, c = []; end
        end
        function [rc, p] = h_AxmContiSetAxisMap(obj, e, p)
            rc = 0; n = p.lSize; ids = p.lpAxesNo(1:n);
            if p.lCoord < 0 || p.lCoord > 63 || any(ids < 0 | ids >= obj.nAxes), rc = 4101; return; end
            c = obj.coordOf(p.lCoord, true); if c.busy(), rc = 4152; return; end
            c.setMap(ids);
        end
        function [rc, p] = h_AxmContiGetAxisMap(obj, e, p)
            c = obj.coordOf(p.lCoord); rc = 0;
            if isempty(c), p.lpSize = 0; return; end
            p.lpSize = numel(c.axisIdx); k = numel(p.lpAxesNo); v = zeros(1, k); v(1:min(k, numel(c.axisIdx))) = c.axisIdx(1:min(k, numel(c.axisIdx))) - 1; p.lpAxesNo = v;
        end
        function [rc, p] = h_AxmContiSetAbsRelMode(obj, e, p)
            c = obj.coordOf(p.lCoord, true); c.absrel = p.uAbsRelMode; rc = 0;
        end
        function [rc, p] = h_AxmContiGetAbsRelMode(obj, e, p)
            c = obj.coordOf(p.lCoord, true); p.upAbsRelMode = c.absrel; rc = 0;
        end
        function [rc, p] = h_AxmContiBeginNode(obj, e, p), c = obj.coordOf(p.lCoord); rc = obj.needCoord(c); if rc == 0, rc = c.begin(); end, end
        function [rc, p] = h_AxmContiEndNode(obj, e, p), c = obj.coordOf(p.lCoord); rc = obj.needCoord(c); if rc == 0, rc = c.finish(); end, end
        function [rc, p] = h_AxmContiWriteClear(obj, e, p), c = obj.coordOf(p.lCoord); rc = obj.needCoord(c); if rc == 0, c.clear(); end, end
        function [rc, p] = h_AxmContiStart(obj, e, p)
            c = obj.coordOf(p.lCoord); rc = obj.needCoord(c); if rc == 0, rc = c.startQueue(p.dwProfileset, p.lAngle); end
        end
        function [rc, p] = h_AxmContiIsMotion(obj, e, p), c = obj.coordOf(p.lCoord); rc = obj.needCoord(c); if rc == 0, p.upInMotion = double(c.busy()); end, end
        function [rc, p] = h_AxmContiGetNodeNum(obj, e, p)
            c = obj.coordOf(p.lCoord); rc = obj.needCoord(c);
            if rc == 0, if c.busy(), p.lpNodeNum = max(0, numel(c.queue) - c.qi + 1); else, p.lpNodeNum = numel(c.queue); end, end
        end
        function [rc, p] = h_AxmContiGetTotalNodeNum(obj, e, p), c = obj.coordOf(p.lCoord); rc = obj.needCoord(c); if rc == 0, p.lpNodeNum = c.nodeCount; end, end
        function [rc, p] = h_AxmContiReadFree(obj, e, p), c = obj.coordOf(p.lCoord); rc = obj.needCoord(c); if rc == 0, p.upQueueFree = double(numel(c.queue) < 100); end, end
        function [rc, p] = h_AxmContiReadIndex(obj, e, p), c = obj.coordOf(p.lCoord); rc = obj.needCoord(c); if rc == 0, p.lpQueueIndex = c.qi; end, end
        function rc = needCoord(obj, c)
            rc = 0; if isempty(c) || isempty(c.axisIdx), rc = 4255; end
            if rc == 0 && any(arrayfun(@(i) obj.isSlave(i - 1), c.axisIdx)), rc = 0; end
        end
        function [rc, p] = h_AxmLineMove(obj, e, p)
            c = obj.coordOf(p.lCoord); rc = obj.needCoord(c); if rc ~= 0, return; end
            [rc, seg] = c.lineNode(p.dpEndPos); if rc ~= 0, return; end
            rc = c.addNode(seg, p.dVel, p.dAccel, p.dDecel);
        end
        function [rc, p] = h_AxmLineMoveEx2(obj, e, p), [rc, p] = obj.h_AxmLineMove(e, p); end
        function [rc, p] = h_AxmCircleCenterMove(obj, e, p)
            c = obj.coordOf(p.lCoord); rc = obj.needCoord(c); if rc ~= 0, return; end
            [rc, seg] = c.arcNode(p.lAxisNo, p.dCenterPos, p.dEndPos, p.uCWDir, [], 0, 'center', 0); if rc ~= 0, return; end
            rc = c.addNode(seg, p.dVel, p.dAccel, p.dDecel);
        end
        function [rc, p] = h_AxmCirclePointMove(obj, e, p)
            c = obj.coordOf(p.lCoord); rc = obj.needCoord(c); if rc ~= 0, return; end
            [rc, seg] = c.arcNode(p.lAxisNo, p.dMidPos, p.dEndPos, 0, [], 0, 'point', p.lArcCircle); if rc ~= 0, return; end
            rc = c.addNode(seg, p.dVel, p.dAccel, p.dDecel);
        end
        function [rc, p] = h_AxmCircleRadiusMove(obj, e, p)
            c = obj.coordOf(p.lCoord); rc = obj.needCoord(c); if rc ~= 0, return; end
            [rc, seg] = c.arcNode(p.lAxisNo, p.dRadius, p.dEndPos, p.uCWDir, [], 0, 'radius', p.uShortDistance); if rc ~= 0, return; end
            rc = c.addNode(seg, p.dVel, p.dAccel, p.dDecel);
        end
        function [rc, p] = h_AxmCircleAngleMove(obj, e, p)
            c = obj.coordOf(p.lCoord); rc = obj.needCoord(c); if rc ~= 0, return; end
            [rc, seg] = c.arcNode(p.lAxisNo, p.dCenterPos, [], p.uCWDir, [], 0, 'angle', p.dAngle); if rc ~= 0, return; end
            rc = c.addNode(seg, p.dVel, p.dAccel, p.dDecel);
        end
        % helical: the arc lies in the first two mapped axes, the third mapped axis moves linearly (AxmHelix*Move)
        function [rc, p] = helix(obj, p, mode, c1, e, cw, aux)
            c = obj.coordOf(p.lCoord); rc = obj.needCoord(c); if rc ~= 0, return; end
            if numel(c.axisIdx) < 3, rc = 4255; return; end
            [rc, seg] = c.arcNode(c.axisIdx(1:2) - 1, c1, e, cw, 3, p.dZPos, mode, aux); if rc ~= 0, return; end
            rc = c.addNode(seg, p.dVel, p.dAccel, p.dDecel);
        end
        function [rc, p] = h_AxmHelixCenterMove(obj, e, p), [rc, p] = obj.helix(p, 'center', [p.dCenterXPos; p.dCenterYPos], [p.dEndXPos; p.dEndYPos], p.uCWDir, 0); end
        function [rc, p] = h_AxmHelixPointMove(obj, e, p), [rc, p] = obj.helix(p, 'point', [p.dMidXPos; p.dMidYPos], [p.dEndXPos; p.dEndYPos], 0, 0); end
        function [rc, p] = h_AxmHelixRadiusMove(obj, e, p), [rc, p] = obj.helix(p, 'radius', p.dRadius, [p.dEndXPos; p.dEndYPos], p.uCWDir, p.uShortDistance); end
        function [rc, p] = h_AxmHelixAngleMove(obj, e, p), [rc, p] = obj.helix(p, 'angle', [p.dCenterXPos; p.dCenterYPos], [], p.uCWDir, p.dAngle); end

        % ============================================================== gantry / electronic gear (AXM_REF p. 498, 621)
        function t = isSlave(obj, axisNo)
            t = false;
            for k = 1:numel(obj.gantry), if obj.gantry(k).on && obj.gantry(k).slave == axisNo, t = true; return; end, end
        end
        function [rc, p] = h_AxmGantrySetEnable(obj, e, p)
            m = p.lMasterAxisNo; s = p.lSlaveAxisNo; rc = 0;
            if m < 0 || m >= obj.nAxes || s < 0 || s >= obj.nAxes || m == s, rc = 4101; return; end
            if obj.axes{m + 1}.inMotionStrict() || obj.axes{s + 1}.inMotionStrict(), rc = 4152; return; end
            g = struct('master', m, 'slave', s, 'homeUse', p.uSlHomeUse, 'offset', p.dSlOffset, 'range', p.dSlOffsetRange, 'on', true);
            k = find([obj.gantry.master] == m, 1); if isempty(k), obj.gantry(end + 1) = g; else, obj.gantry(k) = g; end
            % synchronise the slave counters with the master (+ offset); no motion is generated
            ma = obj.axes{m + 1}; sl = obj.axes{s + 1};
            sl.cmdU = ma.cmdU + p.dSlOffset; sl.gp = sl.cmdU; sl.sRef = sl.plant.s - (ma.actU + p.dSlOffset) * sl.kmm(); sl.actU = ma.actU + p.dSlOffset;
        end
        function [rc, p] = h_AxmGantryGetEnable(obj, e, p)
            m = p.lMasterAxisNo; rc = 0; k = find([obj.gantry.master] == m, 1);
            if isempty(k), p.upSlHomeUse = 0; p.dpSlOffset = 0; p.dpSlORange = 0; p.upGatryOn = 0; return; end
            g = obj.gantry(k); p.upSlHomeUse = g.homeUse; p.dpSlOffset = g.offset; p.dpSlORange = g.range; p.upGatryOn = double(g.on);
        end
        function [rc, p] = h_AxmGantrySetDisable(obj, e, p)
            rc = 0; k = find([obj.gantry.master] == p.lMasterAxisNo & [obj.gantry.slave] == p.lSlaveAxisNo, 1);
            if ~isempty(k), obj.gantry(k).on = false; end
        end
        function [rc, p] = h_AxmLinkSetMode(obj, e, p)
            m = p.lMasterAxisNo; s = p.lSlaveAxisNo; rc = 0;
            if m < 0 || m >= obj.nAxes || s < 0 || s >= obj.nAxes || m == s, rc = 4101; return; end
            if p.dSlaveRatio < 0, rc = 4255; return; end
            k = find([obj.links.master] == m, 1); g = struct('master', m, 'slave', s, 'ratio', p.dSlaveRatio);
            if isempty(k), obj.links(end + 1) = g; else, obj.links(k) = g; end
        end
        function [rc, p] = h_AxmLinkGetMode(obj, e, p)
            rc = 0; k = find([obj.links.master] == p.lMasterAxisNo, 1);
            if isempty(k), p.lpSlaveAxisNo = 0; p.dpGearRatio = 0; else, p.lpSlaveAxisNo = obj.links(k).slave; p.dpGearRatio = obj.links(k).ratio; end
        end
        function [rc, p] = h_AxmLinkResetMode(obj, e, p)
            rc = 0; obj.links([obj.links.master] == p.lMasterAxisNo) = [];
        end

        % ============================================================== trigger output, MPG, CRC (AXM_REF p. 595 - 652)
        function [rc, p] = h_AxmTriggerSetTimeLevel(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            obj.trig(ax.no + 1).time = p.dTrigTime; obj.trig(ax.no + 1).level = p.uTriggerLevel;
        end
        function [rc, p] = h_AxmTriggerSetAbsPeriod(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            t = obj.trig(ax.no + 1); t.mode = 'period'; t.period = abs(p.dPos); t.method = p.uMethod; t.next = NaN; t.on = true; obj.trig(ax.no + 1) = t;
        end
        function [rc, p] = h_AxmTriggerSetBlock(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            t = obj.trig(ax.no + 1); t.mode = 'block'; t.start = p.dStartPos; t.stop = p.dEndPos; t.period = abs(p.dPeriodPos); t.next = NaN; t.on = true; obj.trig(ax.no + 1) = t;
        end
        function [rc, p] = h_AxmTriggerOnlyAbs(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            t = obj.trig(ax.no + 1); t.mode = 'list'; t.list = sort(p.dpTrigPos(1:p.lTrigNum)); t.idx = 1; t.on = true; t.prev = ax.actU; obj.trig(ax.no + 1) = t;
        end
        function [rc, p] = h_AxmTriggerOneShot(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            obj.fireTrigger(ax);
        end
        function [rc, p] = h_AxmTriggerSetReset(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            obj.trig(ax.no + 1) = obj.newTrig();
        end
        function t = newTrig(~)
            t = struct('on', false, 'mode', '', 'time', 1000, 'level', 1, 'method', 0, 'period', 0, 'start', 0, 'stop', 0, 'next', NaN, 'list', [], 'idx', 1, 'prev', NaN);
        end
        function fireTrigger(obj, ax)
            obj.trigEvents(end + 1, :) = [obj.axes{1}.simTime, ax.no, ax.actU];
            obj.trigCount(ax.no + 1) = obj.trigCount(ax.no + 1) + 1;
        end
        function trigTick(obj)
            for i = 1:obj.nAxes
                t = obj.trig(i); if ~t.on, continue; end
                a = obj.axes{i}; pos = a.actU;
                if isnan(t.prev), t.prev = pos; end
                switch t.mode
                    case 'period'
                        if isnan(t.next), t.next = t.prev + t.period * sign(pos - t.prev + (pos == t.prev)); end
                        while t.period > 0 && ((pos >= t.next && t.next >= t.prev) || (pos <= t.next && t.next <= t.prev)) && abs(pos - t.prev) > 0
                            obj.fireTrigger(a); t.next = t.next + t.period * sign(t.next - t.prev + (t.next == t.prev));
                        end
                    case 'block'
                        lo = min(t.start, t.stop); hi = max(t.start, t.stop);
                        if isnan(t.next), t.next = t.start; end
                        dirn = sign(t.stop - t.start) + (t.stop == t.start);
                        while t.period > 0 && ((dirn > 0 && pos >= t.next && t.next <= hi) || (dirn < 0 && pos <= t.next && t.next >= lo)) && abs(pos - t.prev) > 0
                            obj.fireTrigger(a); t.next = t.next + dirn * t.period;
                        end
                    case 'list'
                        while t.idx <= numel(t.list) && ((t.prev <= t.list(t.idx) && pos >= t.list(t.idx)) || (t.prev >= t.list(t.idx) && pos <= t.list(t.idx)))
                            obj.fireTrigger(a); t.idx = t.idx + 1;
                        end
                end
                t.prev = pos; obj.trig(i) = t;
            end
        end
        function [rc, p] = h_AxmMPGSetEnable(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            m = obj.mpg(ax.no + 1); m.on = true; m.dist = p.dMPGPos; m.vel = p.dVel; m.acc = p.dAccel; m.q = 0; obj.mpg(ax.no + 1) = m;
        end
        function [rc, p] = h_AxmMPGSetRatio(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            m = obj.mpg(ax.no + 1); m.num = p.uMPGnumerator; m.den = p.uMPGdenominator; obj.mpg(ax.no + 1) = m;
        end
        function [rc, p] = h_AxmMPGGetRatio(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            p.upMPGnumerator = obj.mpg(ax.no + 1).num; p.upMPGdenominator = obj.mpg(ax.no + 1).den;
        end
        function [rc, p] = h_AxmMPGReset(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            obj.mpg(ax.no + 1) = obj.newMpg();
        end
        function m = newMpg(~)
            m = struct('on', false, 'dist', 0, 'vel', 100, 'acc', 1000, 'num', 0, 'den', 4095, 'q', 0);
        end
        function addMpgCounts(obj, axisNo, counts)
            % MPG hand-wheel counts -> pulses: MPG PULSE = (Numerator + 1) * Denominator / 4096 per count (AXM_REF p. 648)
            m = obj.mpg(axisNo + 1); if ~m.on, return; end
            ratio = (m.num + 1) * m.den / 4096; d = m.dist; if d == 0, d = 1; end
            m.q = m.q + counts * ratio * d; obj.mpg(axisNo + 1) = m;
        end
        function mpgTick(obj, dt)
            for i = 1:obj.nAxes
                m = obj.mpg(i); if ~m.on || m.q == 0, continue; end
                a = obj.axes{i}; step = sign(m.q) * min(abs(m.q), max(m.vel, 1) * dt);
                a.extDcmd = step; a.extActive = true; a.extBusy = true; m.q = m.q - step; obj.mpg(i) = m;
            end
        end
        function [rc, p] = h_AxmCrcSetMaskLevel(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            obj.crc(ax.no + 1).level = p.uLevel; obj.crc(ax.no + 1).method = p.uMethod;
        end
        function [rc, p] = h_AxmCrcGetMaskLevel(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            p.upLevel = obj.crc(ax.no + 1).level; p.upMethod = obj.crc(ax.no + 1).method;
        end
        function [rc, p] = h_AxmCrcSetOutput(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            obj.crc(ax.no + 1).out = p.uOnOff ~= 0;
            if p.uOnOff && obj.crc(ax.no + 1).level ~= 2, ax.plant.clearDeviation(); end   % remaining-pulse clear: drive deviation counter reset
        end
        function [rc, p] = h_AxmCrcGetOutput(obj, e, p)
            [ax, rc] = obj.axisOf(p, e); if rc ~= 0, return; end
            p.upOnOff = double(obj.crc(ax.no + 1).out);
        end

        function stopCoords(obj, axisNo, emergency)
            % AxmMoveSStop / AxmMoveEStop on the master axis of a coordinate system stop the interpolation (AXM_REF p. 579)
            k = obj.coords.keys();
            for i = 1:numel(k)
                c = obj.coords(k{i}); if c.busy() && c.master() == axisNo, c.abort(emergency); end
            end
        end

        % ============================================================== time stepping
        function tick(obj)
            dt = obj.cfg.dt;
            for i = 1:obj.nAxes, obj.axes{i}.extBusy = false; end
            kk = obj.coords.keys(); for i = 1:numel(kk), cd = obj.coords(kk{i}); cd.tick(dt); end
            obj.mpgTick(dt);
            % masters (and free axes) first, then gantry / gear followers with the master's displacement of this tick
            fol = false(1, obj.nAxes);
            for k = 1:numel(obj.gantry), if obj.gantry(k).on, fol(obj.gantry(k).slave + 1) = true; end, end
            for k = 1:numel(obj.links), fol(obj.links(k).slave + 1) = true; end
            for i = 1:obj.nAxes, if ~fol(i), obj.axes{i}.tick(dt); end, end
            for k = 1:numel(obj.gantry)
                g = obj.gantry(k); if ~g.on, continue; end
                m = obj.axes{g.master + 1}; sl = obj.axes{g.slave + 1};
                sl.extDcmd = m.lastDcmd; sl.extActive = true; sl.extBusy = m.pulseBusy(); sl.servoOnCmd = m.servoOnCmd;
            end
            for k = 1:numel(obj.links)
                g = obj.links(k); m = obj.axes{g.master + 1}; sl = obj.axes{g.slave + 1};
                sl.extDcmd = m.lastDcmd * g.ratio; sl.extActive = true; sl.extBusy = m.pulseBusy();
            end
            for i = 1:obj.nAxes, if fol(i), obj.axes{i}.tick(dt); end, end
            obj.trigTick();
            obj.machine.tick(obj, dt);
        end
        function done = blockDone(obj, axisNo)
            done = true;
            for k = 1:numel(axisNo)
                ax = obj.axes{axisNo(k) + 1}; done = done && ~ax.pulseBusy() && ~strcmp(ax.hmState, 'run');
            end
        end
    end
end
