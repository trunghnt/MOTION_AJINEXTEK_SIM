function out = package_app(version)
%PACKAGE_APP Build dist/AjinextekSim.mlappinstall (MATLAB R2025a).
%   Uses AppsPackagingService (the engine behind matlab.apputil.package) so no manual .prj authoring is needed.
%   Not included: tools/mingw64 (compiler, installed separately, see document/USER_GUIDE.md), tests/, build/.
if nargin < 1, version = '1.0.0'; end
root = fileparts(fileparts(mfilename('fullpath')));
dist = fullfile(root, 'dist'); if ~isfolder(dist), mkdir(dist); end
stage = fullfile(tempdir, 'axsim_pkg'); if isfolder(stage), rmdir(stage, 's'); end
mkdir(stage);
% ---- stage the files (relative layout is preserved by the packager)
copyTree = @(rel) copyfile(fullfile(root, rel), fullfile(stage, rel));
for r = {'app', 'web', 'runtime', 'template', 'exercises'}, mkdir(fullfile(stage, r{1})); copyTree(r{1}); end
mkdir(fullfile(stage, 'shim')); copyfile(fullfile(root, 'shim', 'api_table.txt'), fullfile(stage, 'shim', 'api_table.txt'));
copyfile(fullfile(root, 'AjinextekSim.m'), stage); copyfile(fullfile(root, 'README.md'), stage);
mkdir(fullfile(stage, 'tools')); for f = {'gen_shim.py', 'build_runtime.ps1'}, copyfile(fullfile(root, 'tools', f{1}), fullfile(stage, 'tools')); end
for f = {'axl_shim.cpp', 'axl_shim.def'}, copyfile(fullfile(root, 'shim', f{1}), fullfile(stage, 'shim')); end
sdk = fullfile('lib', 'Ajinextek', 'AXL');
mkdir(fullfile(stage, sdk, 'include')); copyfile(fullfile(root, sdk, 'include'), fullfile(stage, sdk, 'include'));
mkdir(fullfile(stage, sdk, 'binaries', 'x64')); copyfile(fullfile(root, sdk, 'binaries', 'x64'), fullfile(stage, sdk, 'binaries', 'x64'));
copyfile(fullfile(root, sdk, 'README.md'), fullfile(stage, sdk));
mkdir(fullfile(stage, 'document'));
d = dir(fullfile(root, 'document')); for i = 1:numel(d), if ~d(i).isdir, copyfile(fullfile(d(i).folder, d(i).name), fullfile(stage, 'document')); end, end
% ---- project
S = com.mathworks.toolbox.apps.services.AppsPackagingService;
proj = S.createAppsProject(stage, 'AjinextekSim');
S.addMainFile(proj, fullfile(stage, 'AjinextekSim.m'));
files = dir(fullfile(stage, '**', '*')); files = files(~[files.isdir]);
paths = fullfile({files.folder}, {files.name});
paths = paths(~endsWith(paths, {'AjinextekSim.prj', [filesep 'AjinextekSim.m']}));
S.addResourceFile(proj, paths);
S.setVersion(proj, version);
S.setSummary(proj, 'Ball-screw servo simulator with 3-D view and C++ code IDE for the Ajinextek AXL/AXM API');
S.setDescription(proj, ['Simulates one ball-screw axis on a virtual Ajinextek PCI-N804 board. Includes a 3-D model, live plots, ' ...
    'a status table and an IDE that builds C++ programs with MinGW-w64 and runs them against a simulated AXL.dll. See document/USER_GUIDE.md.']);
S.setAuthorName(proj, 'Ajinextek Simulator Project');
S.setOutputFolder(proj, dist);
res = S.validateProject(proj);
if ~res.isSuccess(), error('package_app:invalid', '%s', char(res.getMessage())); end
S.packageProject(proj); pause(0.5);
S.closeProject(proj, false);
out = fullfile(dist, 'AjinextekSim.mlappinstall');
fprintf('created %s (%.1f MB)\n', out, dir(out).bytes / 1e6);
end
