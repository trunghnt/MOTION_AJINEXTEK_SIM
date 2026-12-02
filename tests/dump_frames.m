% Runs the compiled starter programs on every machine and writes the final simulator state as web/data/mock_frames.js,
% so the web UI (mock mode, #machine=<id>) can be inspected with REAL data layouts (arrays, flags, units).
root = fileparts(fileparts(mfilename('fullpath'))); addpath(fullfile(root, 'app'));
jobs = {'gantry', 'tpl_gantry', 55401; 'pickup', 'tpl_pickup', 55402; 'scara', 'tpl_scara', 55403};
out = struct();
for k = 1:size(jobs, 1)
    id = jobs{k, 1}; exe = fullfile(root, 'build', [jobs{k, 2} '.exe']); port = jobs{k, 3};
    sim = axsim.Sim(root, port, id); sim.start();
    setenv('AXSIM_PORT', num2str(port)); setenv('PATH', [fullfile(root, 'build') ';' getenv('PATH')]);
    o = fullfile(root, 'build', [jobs{k, 2} '_dump.txt']); if exist(o, 'file'), delete(o); end
    system(sprintf('start /B cmd /c ""%s" > "%s" 2>&1"', exe, o));
    t0 = tic; done = false;
    while toc(t0) < 90 && ~done, pause(0.01); drawnow; if exist(o, 'file'), done = contains(fileread(o), 'done'); end, end
    pause(0.5); drawnow;
    if strcmp(id, 'gantry')                                   % leave some work on the glass for the 3-D view
        sim.machine.append('glue', [200 150 3]); sim.machine.append('glue', [205 150 3]); sim.machine.append('laser', [210 155 3]);
    end
    out.(id) = struct('params', sim.uiParams(), 'frame', struct('snap', sim.snapshot(), 'rows', {{}}, 'log', {{}}));
    sim.stop(); delete(sim);
end
js = ['window.MOCK_FRAMES=' jsonencode(out) ';' newline];
fid = fopen(fullfile(root, 'web', 'data', 'mock_frames.js'), 'w'); fwrite(fid, js, 'char'); fclose(fid);
disp('mock_frames.js written');
