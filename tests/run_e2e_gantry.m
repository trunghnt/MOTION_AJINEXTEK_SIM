root = fileparts(fileparts(mfilename('fullpath'))); addpath(fullfile(root, 'app'));
sim = axsim.Sim(root, 55267, 'gantry'); sim.start();
exe = fullfile(root, 'build', 'e2e_gantry.exe'); out = fullfile(root, 'build', 'e2e_gantry_out.txt'); if exist(out, 'file'), delete(out); end
setenv('AXSIM_PORT', '55267'); setenv('PATH', [fullfile(root, 'build') ';' getenv('PATH')]);
system(sprintf('start /B cmd /c ""%s" > "%s" 2>&1"', exe, out));
t0 = tic; done = false;
while toc(t0) < 150 && ~done
    pause(0.005); drawnow; if exist(out, 'file'), tx = fileread(out); done = contains(tx, 'E2E GANTRY '); end
end
disp(fileread(out)); disp(['server error: ' sim.server.lastError]);
m = sim.machine; fprintf('trigger events=%d (counts per axis %s) glue=%d laser=%d crash=%d\n', size(sim.board.trigEvents,1), mat2str(sim.board.trigCount), size(m.glue,1), size(m.laser,1), m.crash);
fprintf('steps=%d lag=%d calls=%d\n', sim.stepCount, sim.lagSteps, sim.board.callCount); sim.stop(); delete(sim);
