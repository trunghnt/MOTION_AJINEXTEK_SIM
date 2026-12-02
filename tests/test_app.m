% Integration test: full application, IDE check/build/run of the starter project against the simulator.
root = fileparts(fileparts(mfilename('fullpath'))); addpath(root);
lg = fullfile(root,'build','test_app.log'); if isfile(lg), delete(lg); end
P = @(varargin) logline(lg, sprintf(varargin{:}));
home_ = fullfile(tempdir, 'axtest_home'); if isfolder(home_), rmdir(home_,'s'); end; mkdir(home_); setenv('USERPROFILE', home_);
app = AjinextekSim('Port', 55203);
t0 = tic; while ~app.ready && toc(t0) < 30, pause(0.1); drawnow; end
P('UI ready=%d (%.1fs)', app.ready, toc(t0));
app.onIde(struct('op','check'));
t0 = tic; while ~isempty(app.ws.job) && toc(t0) < 120, pause(0.1); drawnow; end
P('check finished: job empty=%d (%.1fs)', isempty(app.ws.job), toc(t0));
app.onIde(struct('op','run'));
t0 = tic; started = false;
while toc(t0) < 100
    pause(0.05); drawnow;
    if ~started && ~isempty(app.ws.proc), started = true; P('program started after %.1fs', toc(t0)); end
    if started && ~app.ws.proc.isAlive(), break; end
end
pause(0.5); drawnow;
P('finished after %.1fs; exit=%d calls=%d', toc(t0), double(app.ws.proc.exitValue()), app.sim.board.callCount);
P('--- output ---\n%s', fileread(fullfile(app.ws.project,'build','run_output.txt')));

for i=1:20, pause(0.1); drawnow; end
try, exportapp(app.fig, fullfile(root,'build','shot_app.png')); P('screenshot saved'); catch e, P('export: %s', e.message); end
delete(app);
function logline(lg, s), f = fopen(lg,'a'); fprintf(f,'%s\n',s); fclose(f); end
