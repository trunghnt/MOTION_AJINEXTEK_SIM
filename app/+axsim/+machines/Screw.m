classdef Screw < axsim.Machine
%SCREW Machine a: single ball-screw axis pushing an object (the original simulator).
    methods
        function obj = Screw()
            obj.id = 'screw'; obj.title = 'a. Ball-screw axis (1 axis)';
            obj.axisNames = {'Screw'}; obj.axisUnits = {'mm'};
            obj.axisCfgs = {axsim.Config()};
        end
    end
end
