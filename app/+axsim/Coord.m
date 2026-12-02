classdef Coord < handle
%COORD Interpolation coordinate system (AxmContiSetAxisMap, AxmLineMove, AxmCircle*Move, AxmHelix*Move, AxmConti*).
%   Behaviour follows AXM_REF "Interpolation Move API" (p. 504) and "Continuous Interpolation" (p. 545):
%   - axes are mapped to a coordinate system; the lowest mapped axis is the master;
%   - between AxmContiBeginNode and AxmContiEndNode motion calls are only stored in the internal queue,
%     AxmContiStart runs the queue: path velocity is kept across nodes and the move decelerates at the very end;
%   - outside a Begin/End pair a Line/Circle/Helix call starts at once (queue of one node);
%   - path velocity profile = trapezoid on the arc length (+ moving-average S-curve smoothing like single axes).
    properties
        no
        board
        axisIdx = []        % 1-based indices into board.axes, in mapped order (lowest axis number first)
        absrel = 0          % AxmContiSetAbsRelMode: 0 absolute, 1 relative (to the start point of every node)
        registering = false
        queue = {}          % stored nodes
        lastEnd = []        % end point of the last stored node (start of the next one)
        running = false
        qi = 0              % index of the node being executed
        s = 0               % path position (arc length from the start of the queue)
        v = 0               % path velocity
        Ltot = 0
        starts = []         % cumulative arc length at the start of every node
        prevPos = []        % axis positions at the previous tick
        deceling = false
        W = 1; fbuf = 0; fidx = 1; fsum = 0; fidle = 0
        nodeCount = 0
        endBits = uint32(0)
    end
    methods
        function obj = Coord(no, board)
            obj.no = no; obj.board = board;
        end
        function setMap(obj, axisNos)
            obj.axisIdx = sort(axisNos(:)') + 1;
            obj.clear();
        end
        function clear(obj)
            obj.queue = {}; obj.lastEnd = []; obj.registering = false; obj.nodeCount = 0;
        end
        function p = curPos(obj)
            p = zeros(numel(obj.axisIdx), 1);
            for k = 1:numel(obj.axisIdx), p(k) = obj.board.axes{obj.axisIdx(k)}.cmdU; end
        end
        function b = busy(obj), b = obj.running; end
        function m = master(obj), m = obj.axisIdx(1) - 1; end

        % ------------------------------------------------------------ registration
        function rc = begin(obj)
            if obj.running, rc = 4152; return; end
            obj.queue = {}; obj.nodeCount = 0; obj.registering = true; obj.lastEnd = obj.curPos();
            rc = 0;
        end
        function rc = finish(obj), obj.registering = false; rc = 0; end
        function [rc, start] = startPoint(obj)
            rc = 0;
            if isempty(obj.axisIdx), rc = 4255; start = []; return; end
            if obj.registering, start = obj.lastEnd; else, start = obj.curPos(); end
        end
        function rc = addNode(obj, seg, vel, acc, dec)
            if vel <= 0 || acc <= 0 || dec <= 0, rc = 4255; return; end
            if seg.L <= 0, rc = 0; return; end
            seg.vel = abs(vel); seg.acc = acc; seg.dec = dec;
            if obj.registering
                obj.queue{end + 1} = seg; obj.lastEnd = seg.fun(seg.L); obj.nodeCount = obj.nodeCount + 1; rc = 0;
            else
                if obj.running, rc = 4152; return; end
                obj.queue = {seg}; obj.nodeCount = 1; rc = obj.startQueue();
            end
        end

        % ------------------------------------------------------------ node builders
        function [rc, seg] = lineNode(obj, endPos, varargin)
            [rc, p0] = obj.startPoint(); seg = [];
            if rc ~= 0, return; end
            e = endPos(:); n = numel(obj.axisIdx); e = e(1:min(numel(e), n)); e(end + 1:n) = p0(numel(e) + 1:n);
            if obj.absrel == 1, e = p0 + e; end
            L = norm(e - p0);
            seg = struct('type', 'line', 'L', L, 'fun', @(s) p0 + (e - p0) * (s / max(L, eps)), 'p0', p0, 'p1', e);
        end
        function [rc, seg] = arcNode(obj, axesPair, c, e, cw, zIdx, zEnd, mode, aux)
            % mode: 'center' (c = center, e = end), 'point' (c = mid point, e = end, aux = 0 arc / 1 circle),
            %       'radius' (c = radius, e = end, aux = long-distance flag), 'angle' (c = center, e = [], aux = angle in deg)
            [rc, p0] = obj.startPoint(); seg = [];
            if rc ~= 0, return; end
            ia = zeros(1, 2);
            for k = 1:2, f = find(obj.axisIdx == axesPair(k) + 1, 1); if isempty(f), rc = 4255; return; end, ia(k) = f; end
            S = p0(ia); e = e(:);
            if obj.absrel == 1 && ~isempty(e), e = S + e; if ~isempty(c) && ~strcmp(mode, 'radius') && ~strcmp(mode, 'point'), c = S + c(:); end, end
            switch mode
                case 'center'
                    C = c(:); R = norm(S - C); a0 = atan2(S(2) - C(2), S(1) - C(1)); a1 = atan2(e(2) - C(2), e(1) - C(1));
                    sweep = obj.sweepFor(a0, a1, cw, norm(S - e) < 1e-9);
                case 'point'
                    M = c(:); if obj.absrel == 1, M = S + M; end
                    [C, ok] = obj.circle3(S, M, e); if ~ok, rc = 4255; return; end
                    R = norm(S - C); a0 = atan2(S(2) - C(2), S(1) - C(1)); am = atan2(M(2) - C(2), M(1) - C(1)); a1 = atan2(e(2) - C(2), e(1) - C(1));
                    if aux == 1, sweep = 2 * pi * ((mod(am - a0, 2 * pi) <= pi) * 2 - 1); else
                        ccw = mod(am - a0, 2 * pi) < mod(a1 - a0, 2 * pi); if norm(S - e) < 1e-9, ccw = mod(am - a0, 2 * pi) < pi; end
                        sweep = obj.sweepFor(a0, a1, double(~ccw), false);
                    end
                case 'radius'
                    R = abs(c); chord = e - S; d = norm(chord);
                    if d > 2 * R + 1e-9 || d < 1e-12, rc = 4255; return; end
                    mid = S + chord / 2; h = sqrt(max(R^2 - (d / 2)^2, 0)); nrm = [-chord(2); chord(1)] / d;
                    % two candidate centres; the short arc is the one that goes counter-clockwise/clockwise by < 180 deg
                    cand = {mid + h * nrm, mid - h * nrm}; best = [];
                    for q = 1:2
                        C = cand{q}; a0 = atan2(S(2) - C(2), S(1) - C(1)); a1 = atan2(e(2) - C(2), e(1) - C(1));
                        sw = obj.sweepFor(a0, a1, cw, false);
                        isLong = abs(sw) > pi + 1e-9;
                        if isLong == (aux == 1), best = C; break; end
                    end
                    if isempty(best), best = cand{1}; end
                    C = best; a0 = atan2(S(2) - C(2), S(1) - C(1)); a1 = atan2(e(2) - C(2), e(1) - C(1));
                    sweep = obj.sweepFor(a0, a1, cw, false);
                case 'angle'
                    C = c(:); R = norm(S - C); a0 = atan2(S(2) - C(2), S(1) - C(1));
                    sweep = abs(aux) * pi / 180 * (1 - 2 * (cw == 1)) * sign(aux + (aux == 0));
                    a1 = a0 + sweep;
            end
            arcL = R * abs(sweep); dz = 0; z0 = 0;
            if ~isempty(zIdx), z0 = p0(zIdx); if obj.absrel == 1, zEnd = z0 + zEnd; end, dz = zEnd - z0; end
            L = hypot(arcL, dz);
            sgn = sign(sweep);
            fun = @(s) obj.arcPos(p0, ia, C, R, a0, sgn, s, L, zIdx, z0, dz);
            seg = struct('type', 'arc', 'L', L, 'fun', fun, 'p0', p0);
        end
        function sw = sweepFor(~, a0, a1, cw, full)
            if cw == 1, sw = -mod(a0 - a1, 2 * pi); else, sw = mod(a1 - a0, 2 * pi); end
            if full || abs(sw) < 1e-12, sw = (1 - 2 * (cw == 1)) * 2 * pi; end
        end
        function [C, ok] = circle3(~, A, B, Cc)
            d = 2 * (A(1) * (B(2) - Cc(2)) + B(1) * (Cc(2) - A(2)) + Cc(1) * (A(2) - B(2)));
            ok = abs(d) > 1e-12; C = [0; 0];
            if ~ok, return; end
            ux = ((A' * A) * (B(2) - Cc(2)) + (B' * B) * (Cc(2) - A(2)) + (Cc' * Cc) * (A(2) - B(2))) / d;
            uy = ((A' * A) * (Cc(1) - B(1)) + (B' * B) * (A(1) - Cc(1)) + (Cc' * Cc) * (B(1) - A(1))) / d;
            C = [ux; uy];
        end
        function p = arcPos(~, p0, ia, C, R, a0, sgn, s, L, zIdx, z0, dz)
            frac = s / max(L, eps);
            arcL = sqrt(max(L^2 - dz^2, 0)); th = a0 + sgn * (frac * arcL) / R;       % helix: arc share of the path length
            p = p0; p(ia(1)) = C(1) + R * cos(th); p(ia(2)) = C(2) + R * sin(th);
            if ~isempty(zIdx), p(zIdx) = z0 + dz * frac; end
        end

        % ------------------------------------------------------------ execution
        function rc = startQueue(obj, mode, angle)
            if obj.running, rc = 4152; return; end
            if isempty(obj.queue), rc = 0; return; end
            for k = 1:numel(obj.axisIdx)
                a = obj.board.axes{obj.axisIdx(k)};
                if ~a.servoReady && ~a.plant.ideal, rc = 0; end
            end
            obj.starts = zeros(1, numel(obj.queue)); acc = 0;
            for k = 1:numel(obj.queue), obj.starts(k) = acc; acc = acc + obj.queue{k}.L; end
            obj.Ltot = acc; obj.s = 0; obj.v = 0; obj.qi = 1; obj.deceling = false; obj.running = true; obj.endBits = uint32(0);
            obj.prevPos = obj.curPos(); obj.registering = false;
            a1 = obj.board.axes{obj.axisIdx(1)};
            W1 = 1;
            if a1.profile >= 2
                ta = obj.queue{1}.vel / obj.queue{1}.acc; W1 = max(1, min(4000, round(a1.accelJerk / 100 * ta / obj.board.cfg.dt)));
            end
            obj.W = W1; obj.fbuf = zeros(1, W1); obj.fidx = 1; obj.fsum = 0; obj.fidle = W1;
            for k = 1:numel(obj.axisIdx), obj.board.axes{obj.axisIdx(k)}.endStatus = uint32(0); end
            rc = 0;
        end
        function abort(obj, emergency)
            if ~obj.running, return; end
            if emergency
                obj.running = false; obj.v = 0; obj.finishAxes();
            else
                obj.Ltot = min(obj.Ltot, obj.s + obj.v^2 / (2 * obj.queue{obj.qi}.dec)); obj.deceling = true;
            end
        end
        function finishAxes(obj)
            for k = 1:numel(obj.axisIdx)
                a = obj.board.axes{obj.axisIdx(k)}; a.extBusy = false; a.velCmdU = 0;
            end
        end
        function tick(obj, dt)
            if ~obj.running, return; end
            % protection: limits / alarm / E-stop input on any mapped axis end the move
            for k = 1:numel(obj.axisIdx)
                a = obj.board.axes{obj.axisIdx(k)};
                if a.alarmActive(), obj.endBits = bitor(obj.endBits, uint32(256)); obj.abort(true); obj.markEnd(); return; end
                if a.estopInput, obj.endBits = bitor(obj.endBits, uint32(512)); obj.abort(true); obj.markEnd(); return; end
            end
            qn = obj.qi; while qn < numel(obj.queue) && obj.s >= obj.starts(qn) + obj.queue{qn}.L, qn = qn + 1; end
            obj.qi = qn; seg = obj.queue{qn};
            remain = obj.Ltot - obj.s; stopD = obj.v^2 / (2 * seg.dec);
            if obj.deceling || remain <= stopD
                obj.deceling = true;
                if remain <= 1e-9 || obj.v <= 0, ds = remain; obj.v = 0; fin = true;
                else
                    decE = obj.v^2 / (2 * remain); vn = obj.v - decE * dt;
                    if vn <= 0 || vn * dt >= remain, ds = remain; obj.v = 0; fin = true; else, obj.v = vn; ds = obj.v * dt; fin = false; end
                end
            else
                fin = false;
                if obj.v < seg.vel, obj.v = min(obj.v + seg.acc * dt, seg.vel); elseif obj.v > seg.vel, obj.v = max(obj.v - seg.dec * dt, seg.vel); end
                ds = obj.v * dt; if ds >= remain, ds = remain; fin = true; end
            end
            % S-curve smoothing of the path increments
            if obj.W > 1
                obj.fsum = obj.fsum - obj.fbuf(obj.fidx) + ds; obj.fbuf(obj.fidx) = ds;
                obj.fidx = obj.fidx + 1; if obj.fidx > obj.W, obj.fidx = 1; end
                if ds == 0 && fin, obj.fidle = min(obj.fidle + 1, obj.W); else, obj.fidle = 0; end
                dsOut = obj.fsum / obj.W; if obj.fidle >= obj.W, obj.fsum = 0; obj.fbuf(:) = 0; dsOut = 0; end
                obj.s = obj.s + dsOut; drained = fin && obj.fidle >= obj.W;
                if fin && ds > 0, drained = false; end
            else
                obj.s = obj.s + ds; dsOut = ds; drained = fin;
            end
            obj.s = min(obj.s, obj.Ltot);
            qn = obj.qi; while qn < numel(obj.queue) && obj.s >= obj.starts(qn) + obj.queue{qn}.L, qn = qn + 1; end
            seg = obj.queue{qn}; pos = seg.fun(min(obj.s - obj.starts(qn), seg.L));
            for k = 1:numel(obj.axisIdx)
                a = obj.board.axes{obj.axisIdx(k)};
                d = pos(k) - obj.prevPos(k);
                a.extDcmd = d; a.extActive = true; a.extBusy = true;
            end
            obj.prevPos = pos;
            if drained && obj.s >= obj.Ltot - 1e-9
                obj.running = false; obj.finishAxes();
            end
        end
        function markEnd(obj)
            for k = 1:numel(obj.axisIdx), a = obj.board.axes{obj.axisIdx(k)}; a.endStatus = bitor(a.endStatus, obj.endBits); end
        end
    end
end
