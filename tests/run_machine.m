function run_machine(machine, exeName, port, timeoutS)
%RUN_MACHINE Start the simulator with a machine, run a compiled test program against it and print its output + machine state.
root = fileparts(fileparts(mfilename('fullpath'))); addpath(fullfile(root, 'app'));
if nargin < 4, timeoutS = 120; end
sim = axsim.Sim(root, port, machine); sim.start();
exe = fullfile(root, 'build', [exeName '.exe']); out = fullfile(root, 'build', [exeName '_out.txt']);
if exist(out, 'file'), delete(out); end
setenv('AXSIM_PORT', num2str(port)); setenv('PATH', [fullfile(root, 'build') ';' getenv('PATH')]);
system(sprintf('start /B cmd /c ""%s" > "%s" 2>&1"', exe, out));
t0 = tic; done = false;
while toc(t0) < timeoutS && ~done
    pause(0.005); drawnow; if exist(out, 'file'), tx = fileread(out); done = contains(tx, 'done') || contains(tx, 'FAILED') || contains(tx, 'PASSED'); end
end
pause(0.3);
fprintf('--- %s on machine %s (%.1f s) ---\n%s\n', exeName, machine, toc(t0), fileread(out));
e = sim.machine.snapshot(sim.board); disp(e);
for i = 1:sim.machine.nPhysical()
    a = sim.board.axes{i};
    fprintf('axis %d (%s): servoReady=%d alarm=%d code=%d end=0x%x act=%.3f cmd=%.3f mech=%.3f\n', i - 1, sim.machine.axisNames{i}, a.servoReady, a.alarmLatched, a.alarmCode, a.endStatus, a.actU, a.cmdU, a.plant.s);
end
fprintf('server error: "%s"  calls=%d lag=%d\n', sim.server.lastError, sim.board.callCount, sim.lagSteps);
sim.stop(); delete(sim);
end
