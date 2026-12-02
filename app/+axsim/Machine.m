classdef Machine < handle
%MACHINE Base class of a mechanical system (axes, tooling, work-piece logic).
%   A machine supplies the per-axis physical configuration (Config overrides), the I/O wiring seen by the
%   user program (digital I/O module bits, axis universal inputs) and the data the 3-D scene needs.
    properties
        id = ''
        title = ''
        axisNames = {}      % one name per physical axis
        axisUnits = {}      % 'mm' or 'deg'
        axisCfgs = {}       % per-axis Config structs (physical axes)
        simTime = 0
    end
    methods
        function n = nPhysical(obj), n = numel(obj.axisCfgs); end
        function onAttach(obj, board), end                 %#ok<INUSD>
        function tick(obj, board, dt), obj.simTime = obj.simTime + dt; end   %#ok<INUSD>
        function s = snapshot(obj, board), s = struct(); end %#ok<INUSD>
        function msg = uiCmd(obj, board, c), msg = ''; end   %#ok<INUSD>
        function reset(obj), end
        function [a, b] = drainTrail(obj, la, lb), a = zeros(0, 3); b = zeros(0, 3); end %#ok<INUSD>
    end
    methods (Static)
        function cfg = axisCfg(ov)
            % Config for a machine axis: no pushed object (that belongs to the ball-screw machine only)
            cfg = axsim.Config(); cfg.has_obj = false;
            f = fieldnames(ov);
            for i = 1:numel(f), cfg.(f{i}) = ov.(f{i}); end
            cfg.lim_pos_mm = min(cfg.lim_pos_mm, cfg.stroke_mm - 5);
        end
    end
end
