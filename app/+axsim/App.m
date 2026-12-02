classdef App < handle
%APP Main window: one uifigure hosting web/app.html (uihtml) + MATLAB back-end (simulator, IDE workspace).
    properties
        root
        fig
        html
        sim
        ws
        tmr
        lastSeq = 0
        pendingRun = false
        runWasRunning = false
        ready = false
        lastLogCount = -1
        trailG = 0
        trailL = 0
    end
    methods
        function obj = App(root, varargin)
            p = inputParser; addParameter(p, 'Port', 55200); addParameter(p, 'Visible', true); parse(p, varargin{:});
            obj.root = root;
            obj.sim = axsim.Sim(root, p.Results.Port);
            obj.ws = axsim.Workspace(root, p.Results.Port);
            obj.fig = uifigure('Name', 'Ajinextek Motion Simulator', 'Position', [60 60 1600 900], 'Visible', p.Results.Visible, ...
                'CloseRequestFcn', @(~, ~) obj.close());
            obj.html = uihtml(obj.fig, 'Position', [0 0 1600 900], 'HTMLSource', fullfile(root, 'web', 'app.html'), ...
                'HTMLEventReceivedFcn', @(~, e) obj.onEvent(e));
            obj.fig.AutoResizeChildren = 'off'; obj.fig.SizeChangedFcn = @(~, ~) obj.resize();
            obj.resize();
            obj.sim.start();
            obj.tmr = timer('ExecutionMode', 'fixedSpacing', 'Period', 0.033, 'BusyMode', 'drop', 'TimerFcn', @(~, ~) obj.onTimer(), 'Name', 'axsim-ui');
            start(obj.tmr);
        end
        function resize(obj)
            if isvalid(obj.fig), p = obj.fig.Position; obj.html.Position = [0 0 p(3) p(4)]; end
        end
        function close(obj)
            try, stop(obj.tmr); delete(obj.tmr); catch, end
            try, delete(obj.ws); catch, end
            try, delete(obj.sim); catch, end
            try, delete(obj.fig); catch, end
        end
        function delete(obj)
            if ~isempty(obj.fig) && isvalid(obj.fig), obj.close(); end
        end
        function send(obj, name, data)
            if isvalid(obj.html), sendEventToHTMLSource(obj.html, name, data); end
        end
        function toast(obj, text)
            if ~isempty(text), obj.send('toast', struct('text', text)); end
        end

        % ------------------------------------------------------------ events from the page
        function onEvent(obj, e)
            name = e.HTMLEventName; d = e.HTMLEventData;
            try
                switch name
                    case 'ready'
                        obj.ready = true; obj.send('machines', struct('list', {num2cell(axsim.Machines())}, 'current', obj.ws.machine));
                        obj.send('exercises', struct('list', {num2cell(obj.ws.exercises())}));
                        obj.send('params', obj.sim.uiParams()); obj.sendTree();
                    case 'cmd'
                        if strcmp(d.name, 'machine'), obj.setMachine(d.id); return; end
                        if strcmp(d.name, 'exercise'), obj.openExercise(d.id); return; end
                        msg = obj.sim.uiCmd(d); obj.toast(msg);
                        if ismember(d.name, {'setLimits', 'setParams', 'setHome', 'setCfg', 'defaultCfg', 'selectAxis'}), obj.send('params', obj.sim.uiParams()); end
                    case 'ide'
                        obj.onIde(d);
                end
            catch ex
                obj.toast(['Error: ' ex.message]);
            end
        end
        function setMachine(obj, id)
            m = axsim.Machines(); k = find(strcmp({m.id}, id), 1);
            if isempty(k) || ~m(k).available, obj.toast('This mechanical system is not available yet'); return; end
            obj.sim.setMachine(id); obj.ws.setMachine(id);
            obj.lastSeq = 0; obj.trailG = 0; obj.trailL = 0;
            obj.send('ideProject', struct()); obj.sendTree();
            obj.send('params', obj.sim.uiParams());
            obj.toast(['Machine: ' m(k).title]);
        end
        function openExercise(obj, id)
            ex = obj.ws.exercises(); k = find(strcmp({ex.id}, id), 1);
            if isempty(k), obj.toast('Exercise not found'); return; end
            obj.sim.setMachine(ex(k).machine);
            obj.lastSeq = 0; obj.trailG = 0; obj.trailL = 0;
            obj.ws.openExercise(id);
            obj.send('machines', struct('list', {num2cell(axsim.Machines())}, 'current', obj.ws.machine));
            obj.send('ideProject', struct()); obj.sendTree(); obj.send('params', obj.sim.uiParams());
            obj.send('openFile', struct('path', 'README.md'));
            obj.toast(['Exercise ' sprintf('%02d', ex(k).number) ' opened (machine ' ex(k).machine ')']);
        end
        function sendTree(obj)
            obj.send('ideTree', struct('root', obj.ws.project, 'name', obj.ws.projectName(), 'nodes', {obj.ws.listTree()}));
        end
        function onIde(obj, d)
            ws = obj.ws;
            switch d.op
                case 'list', obj.sendTree();
                case 'open', obj.send('ideFile', struct('path', d.path, 'text', ws.readFile(d.path)));
                case 'save', ws.writeFile(d.path, d.text); obj.send('ideSaved', struct('path', d.path));
                case 'new', ws.newNode(d.kind, d.path); obj.sendTree(); if strcmp(d.kind, 'file'), obj.send('ideFile', struct('path', d.path, 'text', '')); end
                case 'rename', ws.renameNode(d.from, d.to); obj.send('ideClosed', struct('path', d.from)); obj.sendTree();
                case 'delete', ws.deleteNode(d.path); obj.send('ideClosed', struct('path', d.path)); obj.sendTree();
                case 'newProject', ws.newProject(d.name); obj.send('ideProject', struct()); obj.sendTree(); obj.toast(['Project created: ' ws.projectName()]);
                case 'openProject'
                    p = uigetdir(ws.projectsDir, 'Open project folder');
                    if ischar(p) && ~isequal(p, 0), ws.openProject(p); obj.send('ideProject', struct()); obj.sendTree(); end
                case {'build', 'check'}
                    obj.startBuild(d.op, false);
                case 'run'
                    obj.startBuild('build', true);
                case 'stop'
                    ws.stopProgram();
            end
        end
        function startBuild(obj, kind, thenRun)
            msg = obj.ws.startBuild(kind);
            if ~isempty(msg)
                obj.send('ideBuild', struct('ok', false, 'log', msg, 'problems', {{}})); obj.pendingRun = false; return
            end
            obj.pendingRun = thenRun;
        end

        % ------------------------------------------------------------ periodic UI update
        function onTimer(obj)
            if ~obj.ready || ~isvalid(obj.html), return; end
            try
                [rows, obj.lastSeq] = obj.sim.drain(obj.lastSeq);
                snap = obj.sim.snapshot();
                L = obj.sim.recentLog(60);
                lg = cell(1, numel(L));
                for i = 1:numel(L), lg{i} = {L{i}{1}, L{i}{2}, L{i}{3}, L{i}{4}}; end
                fr = struct('snap', snap, 'rows', {num2cell(rows, 2)}, 'log', {lg});     % rows as a list (a single row must stay an array of arrays)
                m = obj.sim.machine;
                if isprop(m, 'glue')
                    reset = size(m.glue, 1) < obj.trailG || size(m.laser, 1) < obj.trailL;
                    if reset, obj.trailG = 0; obj.trailL = 0; end
                    [tg, tl] = m.drainTrail(obj.trailG, obj.trailL);
                    if reset || ~isempty(tg) || ~isempty(tl)
                        fr.trail = struct('reset', reset, 'glue', {num2cell(tg, 2)}, 'laser', {num2cell(tl, 2)});
                        obj.trailG = obj.trailG + size(tg, 1); obj.trailL = obj.trailL + size(tl, 1);
                    end
                end
                obj.send('frame', fr);
                res = obj.ws.pollBuild();
                if ~isempty(res)
                    obj.send('ideBuild', struct('ok', res.ok, 'log', res.log, 'problems', {num2cell(res.problems)}));
                    if res.ok && obj.pendingRun
                        obj.ws.startProgram(); obj.send('ideRunState', struct('running', true, 'exitCode', [])); obj.runWasRunning = true;
                    end
                    obj.pendingRun = false;
                end
                [txt, running, code] = obj.ws.pollProgram();
                if ~isempty(txt), obj.send('ideRunOut', struct('text', txt)); end
                if obj.runWasRunning && ~running
                    obj.runWasRunning = false; obj.send('ideRunState', struct('running', false, 'exitCode', code));
                end
            catch ex
                warning('axsim:ui', '%s', ex.message);
            end
        end
    end
end
