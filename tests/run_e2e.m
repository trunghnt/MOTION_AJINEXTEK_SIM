% Runs the simulator headless and the compiled C++ test program against it.
root = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(root, 'app'));
sim = axsim.Sim(root, 55353); sim.start();
exe = fullfile(root, 'build', 'e2e_main.exe'); out = fullfile(root, 'build', 'e2e_out.txt');
if exist(out, 'file'), delete(out); end
setenv('AXSIM_PORT', '55353'); setenv('PATH', [fullfile(root, 'build') ';' getenv('PATH')]);
system(sprintf('start /B cmd /c ""%s" > "%s" 2>&1"', exe, out));
t0 = tic; done = false;
while toc(t0) < 90 && ~done
    pause(0.005); drawnow;
    if exist(out, 'file'), tx = fileread(out); done = contains(tx, 'E2E '); end
end
disp(fileread(out)); disp(['server error: ' sim.server.lastError]);
fprintf('steps=%d lag=%d calls=%d\n', sim.stepCount, sim.lagSteps, sim.board.callCount);
sim.stop(); delete(sim);
