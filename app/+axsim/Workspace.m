classdef Workspace < handle
%WORKSPACE Backend of the Code IDE: project files, g++ build/check, run on the simulated controller.
%   Build tool: MinGW-w64 g++ (tools/mingw64, or AXSIM_MINGW, or g++ on PATH).
%   The program links runtime/libAXL.dll.a and loads runtime/AXL.dll = the simulator shim, so the very same
%   source can later be linked against the vendor's AXL.lib for real hardware.
    properties
        root = ''            % app root (contains runtime/, lib/, tools/, template/)
        project = ''         % current project directory
        projectsDir = ''
        job = []             % running build job
        proc = []            % running program (java.lang.Process)
        runOut = ''
        runPos = 0
        port = 55200
        lastRunState = false
        gxx = ''
        machine = 'screw'
        baseDir = ''
    end
    methods
        function obj = Workspace(appRoot, port)
            obj.root = appRoot;
            if nargin > 1, obj.port = port; end
            docs = fullfile(getenv('USERPROFILE'), 'Documents');
            if ~isfolder(docs), docs = tempdir; end
            obj.baseDir = fullfile(docs, 'AjinextekSimProjects');
            obj.gxx = obj.findCompiler();
            obj.setMachine('screw');
        end
        function setMachine(obj, id)
            %SETMACHINE Projects are kept per mechanical system: Documents/AjinextekSimProjects/<machine>/<project>.
            obj.stopProgram();
            obj.machine = id;
            obj.projectsDir = fullfile(obj.baseDir, id);
            if ~isfolder(obj.projectsDir), mkdir(obj.projectsDir); end
            d = dir(obj.projectsDir); d = d([d.isdir] & ~startsWith({d.name}, '.'));
            if isempty(d)
                obj.newProject('Starter');
            else
                [~, i] = max([d.datenum]); obj.project = fullfile(obj.projectsDir, d(i).name);
            end
        end

        % ---------------------------------------------------------------- paths / compiler
        function p = incDir(obj), p = fullfile(obj.root, 'lib', 'Ajinextek', 'AXL', 'include', 'c-cpp'); end
        function p = rtDir(obj), p = fullfile(obj.root, 'runtime'); end
        function g = findCompiler(obj)
            g = '';
            c = {getenv('AXSIM_MINGW'), fullfile(obj.root, 'tools', 'mingw64')};
            for i = 1:numel(c)
                if ~isempty(c{i}) && isfile(fullfile(c{i}, 'bin', 'g++.exe')), g = fullfile(c{i}, 'bin', 'g++.exe'); return; end
            end
            [st, out] = system('where g++');
            if st == 0, l = splitlines(strtrim(out)); g = strtrim(l{1}); end
        end
        function name = projectName(obj), [~, name] = fileparts(obj.project); end
        function abs = safe(obj, rel)
            rel = strrep(char(rel), '\', '/');
            if isempty(rel) || startsWith(rel, '/') || contains(rel, '..') || contains(rel, ':')
                error('axsim:path', 'Invalid path: %s', rel);
            end
            abs = fullfile(obj.project, strrep(rel, '/', filesep));
        end

        % ---------------------------------------------------------------- projects
        function newProject(obj, name)
            name = regexprep(strtrim(name), '[^\w\- ]', '_');
            if isempty(name), error('axsim:name', 'Empty project name'); end
            dest = fullfile(obj.projectsDir, name);
            if isfolder(dest), error('axsim:exists', 'Project "%s" already exists', name); end
            copyfile(fullfile(obj.root, 'template', obj.machine), dest);
            obj.project = dest;
        end
        function openProject(obj, dirPath)
            if ~isfolder(dirPath), error('axsim:open', 'Folder not found'); end
            obj.project = dirPath;
        end

        % ---------------------------------------------------------------- exercises
        function list = exercises(obj)
            % Exercises shipped in <root>/exercises (index.json written by tools/gen_exercises.py).
            f = fullfile(obj.root, 'exercises', 'index.json'); list = struct('id', {}, 'number', {}, 'title', {}, 'machine', {}, 'level', {});
            if ~isfile(f), return; end
            d = jsondecode(fileread(f));
            for i = 1:numel(d), list(end + 1) = struct('id', d(i).id, 'number', d(i).number, 'title', d(i).title, 'machine', d(i).machine, 'level', d(i).level); end %#ok<AGROW>
        end
        function openExercise(obj, id)
            src = fullfile(obj.root, 'exercises', id);
            if ~isfolder(src), error('axsim:exercise', 'Exercise "%s" not found', id); end
            m = jsondecode(fileread(fullfile(src, 'meta.json')));
            obj.setMachine(m.machine);
            name = ['Ex' strrep(id, '-', '_')];
            dest = fullfile(obj.projectsDir, name);
            if ~isfolder(dest)
                mkdir(dest); copyfile(fullfile(src, 'README.md'), dest); copyfile(fullfile(src, 'src'), fullfile(dest, 'src'));
            end
            obj.project = dest;
        end

        % ---------------------------------------------------------------- file tree / file ops
        function nodes = listTree(obj)
            nodes = struct('path', {}, 'type', {}, 'depth', {});
            nodes = obj.walk(obj.project, '', 0, nodes);
        end
        function nodes = walk(obj, absDir, rel, depth, nodes)
            d = dir(absDir); d = d(~ismember({d.name}, {'.', '..'}));
            skip = {'build', '.git'};
            d = d(~ismember({d.name}, skip));
            dirs = d([d.isdir]); files = d(~[d.isdir]);
            [~, i] = sort(lower({dirs.name})); dirs = dirs(i); [~, i] = sort(lower({files.name})); files = files(i);
            for k = 1:numel(dirs)
                r = [rel dirs(k).name]; nodes(end + 1) = struct('path', r, 'type', 'dir', 'depth', depth); %#ok<AGROW>
                nodes = obj.walk(fullfile(absDir, dirs(k).name), [r '/'], depth + 1, nodes);
            end
            for k = 1:numel(files)
                nodes(end + 1) = struct('path', [rel files(k).name], 'type', 'file', 'depth', depth); %#ok<AGROW>
            end
        end
        function t = readFile(obj, rel)
            f = obj.safe(rel); fid = fopen(f, 'r', 'n', 'UTF-8'); if fid < 0, error('axsim:read', 'Cannot read %s', rel); end
            t = fread(fid, '*char')'; fclose(fid);
        end
        function writeFile(obj, rel, text)
            f = obj.safe(rel); d = fileparts(f); if ~isfolder(d), mkdir(d); end
            fid = fopen(f, 'w', 'n', 'UTF-8'); if fid < 0, error('axsim:write', 'Cannot write %s', rel); end
            fwrite(fid, unicode2native(char(text), 'UTF-8'), 'uint8'); fclose(fid);
        end
        function newNode(obj, kind, rel)
            f = obj.safe(rel);
            if exist(f, 'file') || isfolder(f), error('axsim:exists', '"%s" already exists', rel); end
            if strcmp(kind, 'dir'), mkdir(f); else, obj.writeFile(rel, ''); end
        end
        function renameNode(obj, from, to)
            a = obj.safe(from); b = obj.safe(to);
            if exist(b, 'file') || isfolder(b), error('axsim:exists', '"%s" already exists', to); end
            d = fileparts(b); if ~isfolder(d), mkdir(d); end
            movefile(a, b);
        end
        function deleteNode(obj, rel)
            f = obj.safe(rel);
            if isfolder(f), rmdir(f, 's'); else, delete(f); end
        end
        function srcs = sources(obj)
            srcs = {};
            for ext = {'*.cpp', '*.cc', '*.cxx'}
                d = dir(fullfile(obj.project, '**', ext{1}));
                d = d(~contains({d.folder}, [filesep 'build']));
                srcs = [srcs, fullfile({d.folder}, {d.name})]; %#ok<AGROW>
            end
        end

        % ---------------------------------------------------------------- build (asynchronous)
        function msg = startBuild(obj, kind)
            msg = '';
            if ~isempty(obj.job), msg = 'A build is already running'; return; end
            if isempty(obj.gxx) || ~isfile(obj.gxx)
                msg = ['No C++ compiler found. Install MinGW-w64 into tools\mingw64 (see INSTALL.md), set AXSIM_MINGW, or put g++ on PATH.']; return; end
            srcs = obj.sources();
            if isempty(srcs), msg = 'The project has no .cpp source files'; return; end
            bdir = fullfile(obj.project, 'build'); if ~isfolder(bdir), mkdir(bdir); end
            args = {'-std=c++17', '-Wall', '-Wextra', '-fdiagnostics-color=never', '-I', obj.incDir()};
            inc = fullfile(obj.project, 'include'); if isfolder(inc), args = [args, {'-I', inc}]; end
            args = [args, {'-I', fullfile(obj.project, 'src')}];
            exe = fullfile(bdir, 'app.exe');
            all = [srcs, {fullfile(obj.rtDir(), 'axsim_runtime.cpp')}];
            if strcmp(kind, 'check')
                args = [args, {'-fsyntax-only'}, all];
            else
                copyfile(fullfile(obj.rtDir(), 'AXL.dll'), fullfile(bdir, 'AXL.dll'));
                args = [args, {'-g', '-O0'}, all, {'-L', obj.rtDir(), '-lAXL', '-static-libgcc', '-static-libstdc++', '-o', exe}];
            end
            out = fullfile(bdir, 'build_log.txt'); if isfile(out), delete(out); end
            cmd = java.util.ArrayList(); cmd.add(obj.gxx); for i = 1:numel(args), cmd.add(args{i}); end
            pb = java.lang.ProcessBuilder(cmd); pb.directory(java.io.File(obj.project)); pb.redirectErrorStream(true);
            pb.redirectOutput(java.io.File(out));
            env = pb.environment(); env.put('PATH', [fileparts(obj.gxx) ';' char(env.get('Path'))]);
            obj.job = struct('kind', kind, 'proc', pb.start(), 'out', out, 'cmd', [obj.gxx ' ' strjoin(args, ' ')], 't', tic);
        end
        function res = pollBuild(obj)
            res = [];
            if isempty(obj.job) || obj.job.proc.isAlive(), return; end
            rc = double(obj.job.proc.exitValue()); txt = '';
            if isfile(obj.job.out), txt = fileread(obj.job.out); end
            probs = obj.parseProblems(txt);
            ok = rc == 0; nerr = sum(strcmp({probs.sev}, 'error'));
            if strcmp(obj.job.kind, 'check')
                tail = ternary(ok, sprintf('Check passed (%d warnings) in %.1f s', numel(probs), toc(obj.job.t)), sprintf('Build FAILED: %d error(s)', nerr));
            else
                tail = ternary(ok, sprintf('Build succeeded in %.1f s  ->  build\\app.exe', toc(obj.job.t)), sprintf('Build FAILED: %d error(s)', nerr));
            end
            res = struct('kind', obj.job.kind, 'ok', ok, 'log', [txt newline tail], 'problems', probs);
            obj.job = [];
        end
        function probs = parseProblems(obj, txt)
            probs = struct('file', {}, 'line', {}, 'col', {}, 'sev', {}, 'msg', {});
            t = regexp(txt, '^(.+?):(\d+):(\d+): (fatal error|error|warning): (.*)$', 'tokens', 'lineanchors');
            for i = 1:numel(t)
                f = t{i}{1}; sev = t{i}{4}; if strcmp(sev, 'fatal error'), sev = 'error'; end
                probs(end + 1) = struct('file', obj.relPath(f), 'line', str2double(t{i}{2}), 'col', str2double(t{i}{3}), 'sev', sev, 'msg', t{i}{5}); %#ok<AGROW>
            end
            % link errors without file:line
            if ~any(strcmp({probs.sev}, 'error')) && contains(txt, 'undefined reference')
                m = regexp(txt, 'undefined reference to `([^'']+)''', 'tokens');
                for i = 1:numel(m)
                    probs(end + 1) = struct('file', 'build', 'line', 1, 'col', 1, 'sev', 'error', 'msg', ['undefined reference to ' m{i}{1}]); %#ok<AGROW>
                end
            end
        end
        function r = relPath(obj, f)
            f = strrep(f, '\', '/'); p = [strrep(obj.project, '\', '/') '/'];
            if startsWith(lower(f), lower(p)), r = f(numel(p) + 1:end); else, r = f; end
        end

        % ---------------------------------------------------------------- run
        function ok = startProgram(obj)
            exe = fullfile(obj.project, 'build', 'app.exe'); ok = isfile(exe);
            if ~ok, return; end
            obj.stopProgram();
            out = fullfile(obj.project, 'build', 'run_output.txt'); if isfile(out), delete(out); end
            cmd = java.util.ArrayList(); cmd.add(exe);
            pb = java.lang.ProcessBuilder(cmd); pb.directory(java.io.File(fullfile(obj.project, 'build')));
            pb.redirectErrorStream(true); pb.redirectOutput(java.io.File(out));
            env = pb.environment(); env.put('AXSIM_PORT', num2str(obj.port));
            obj.proc = pb.start(); obj.runOut = out; obj.runPos = 0;
        end
        function stopProgram(obj)
            if ~isempty(obj.proc)
                try, if obj.proc.isAlive(), obj.proc.destroyForcibly(); end, catch, end
            end
        end
        function [text, running, exitCode] = pollProgram(obj)
            text = ''; running = false; exitCode = [];
            if isempty(obj.proc), return; end
            running = obj.proc.isAlive();
            if ~isempty(obj.runOut) && isfile(obj.runOut)
                fid = fopen(obj.runOut, 'r'); fseek(fid, obj.runPos, 'bof'); b = fread(fid, inf, '*char')'; obj.runPos = ftell(fid); fclose(fid);
                text = b;
            end
            if ~running, exitCode = double(obj.proc.exitValue()); end
        end
        function delete(obj)
            obj.stopProgram();
            try, if ~isempty(obj.job), obj.job.proc.destroyForcibly(); end, catch, end
        end
    end
end

function r = ternary(c, a, b)
if c, r = a; else, r = b; end
end
