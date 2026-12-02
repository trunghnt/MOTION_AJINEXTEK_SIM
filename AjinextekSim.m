function app = AjinextekSim(varargin)
%AJINEXTEKSIM Launch the Ajinextek Motion Simulator (simulator + C++ code IDE).
%   AjinextekSim            starts the application
%   app = AjinextekSim(...) returns the handle; delete(app) closes it.
%   Name/value options:  'Port' (default 55200)   TCP port used by the simulated AXL.dll
root = fileparts(mfilename('fullpath'));
addpath(fullfile(root, 'app'));
a = axsim.App(root, varargin{:});
if nargout > 0, app = a; end
end
