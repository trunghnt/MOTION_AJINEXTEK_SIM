% Verifies the .mlappinstall on a clean install: files laid out, app starts, IDE builds with an external compiler.
root = fileparts(fileparts(mfilename('fullpath')));
lg = fullfile(root,'build','test_install.log'); if isfile(lg), delete(lg); end
P = @(varargin) logline(lg, sprintf(varargin{:}));
setenv('AXSIM_MINGW', fullfile(root,'tools','mingw64'));
home_ = fullfile(tempdir, 'axinst_home'); if isfolder(home_), rmdir(home_,'s'); end; mkdir(home_); setenv('USERPROFILE', home_);
info0 = matlab.apputil.getInstalledAppInfo; P('apps before: %d', numel(info0));
matlab.apputil.install(fullfile(root,'dist','AjinextekSim.mlappinstall'));
info = matlab.apputil.getInstalledAppInfo; m = info(strcmp({info.name}, 'AjinextekSim')); 
P('installed: %s  loc=%s', m(1).name, m(1).location);
loc = m(1).location; d = dir(fullfile(loc, '**', 'AjinextekSim.m')); P('main at: %s', d(1).folder);
appRoot = d(1).folder;
need = {'app/+axsim/App.m','web/app.html','web/vendor/three/three.min.js','runtime/AXL.dll','template/README.md','shim/api_table.txt','lib/Ajinextek/AXL/include/c-cpp/AXM.h','document/USER_GUIDE.md'};
for i = 1:numel(need), P('%-50s %d', need{i}, isfile(fullfile(appRoot, strrep(need{i},'/',filesep)))); end
addpath(appRoot);
app = AjinextekSim('Port', 55204);
t0 = tic; while ~app.ready && toc(t0) < 30, pause(0.1); drawnow; end
P('ready=%d compiler=%s', app.ready, app.ws.gxx);
app.onIde(struct('op','run'));
t0 = tic; started = false;
while toc(t0) < 100
    pause(0.05); drawnow;
    if ~started && ~isempty(app.ws.proc), started = true; end
    if started && ~app.ws.proc.isAlive(), break; end
end
pause(0.5); P('program exit=%d', double(app.ws.proc.exitValue()));
P('output tail: %s', strrep(strtrim(fileread(fullfile(app.ws.project,'build','run_output.txt'))), newline, ' | '));
delete(app); rmpath(appRoot);
matlab.apputil.uninstall(m(1).id); P('uninstalled');
function logline(lg, s), f = fopen(lg,'a'); fprintf(f,'%s\n',s); fclose(f); end
