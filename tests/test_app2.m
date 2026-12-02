% Integration test v2: machine switch + exercise opening + build/run of an exercise through the IDE back-end.
root = fileparts(fileparts(mfilename('fullpath'))); addpath(root);
lg = fullfile(root, 'build', 'test_app2.log'); if isfile(lg), delete(lg); end
P = @(varargin) logline(lg, sprintf(varargin{:}));
home_ = fullfile(tempdir, 'axtest_home2'); if isfolder(home_), rmdir(home_, 's'); end; mkdir(home_); setenv('USERPROFILE', home_);
app = AjinextekSim('Port', 55291);
t0 = tic; while ~app.ready && toc(t0) < 30, pause(0.1); drawnow; end
P('UI ready=%d (%.1fs)', app.ready, toc(t0));
m = axsim.Machines(); P('machines: %s', strjoin(cellfun(@(a, b) sprintf('%s=%d', a, b), {m.id}, {m.available}, 'UniformOutput', false), ' '));
ex = app.ws.exercises(); P('exercises: %d', numel(ex));
% open exercise 11 (gantry): project is created, machine switched
app.openExercise('11-interpolation');
P('machine=%s project=%s axes=%d', app.sim.machine.id, app.ws.project, app.sim.machine.nPhysical());
P('README exists=%d main.cpp exists=%d', isfile(fullfile(app.ws.project, 'README.md')), isfile(fullfile(app.ws.project, 'src', 'main.cpp')));
snap = app.sim.snapshot(); P('snapshot axes=%d ext fields=%d', numel(snap.axes), numel(fieldnames(snap.ext)));
app.onIde(struct('op', 'run'));
t0 = tic; started = false;
while toc(t0) < 120
    pause(0.05); drawnow;
    if ~started && ~isempty(app.ws.proc), started = true; P('program started after %.1fs', toc(t0)); end
    if started && ~app.ws.proc.isAlive(), break; end
end
P('exercise program exit=%d calls=%d', double(app.ws.proc.exitValue()), app.sim.board.callCount);
% switch to every machine and make sure snapshots work
for id = {'screw', 'pickup', 'scara', 'gantry'}
    app.setMachine(id{1}); pause(0.3); drawnow; s = app.sim.snapshot(); P('machine %s: axes=%d ok', id{1}, numel(s.axes));
end
delete(app); P('finished');
function logline(lg, s), f = fopen(lg, 'a'); fprintf(f, '%s\n', s); fclose(f); end
