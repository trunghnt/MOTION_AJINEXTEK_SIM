function list = Machines(id)
%MACHINES Registry of the mechanical systems offered by the simulator.
%   Machines()      struct array (id, title, available) for the UI
%   Machines('id')  new axsim.Machine object of that system
if nargin > 0
    switch id
        case 'screw',  list = axsim.machines.Screw();
        case 'gantry', list = axsim.machines.Gantry();
        case 'pickup', list = axsim.machines.Pickup();
        case 'scara',  list = axsim.machines.Scara();
        otherwise, error('axsim:machine', 'Unknown machine "%s"', id);
    end
    return
end
av = @(id) exist(['axsim.machines.' upper(id(1)) id(2:end)], 'class') == 8;
list = struct('id', {}, 'title', {}, 'available', {});
list(end + 1) = struct('id', 'screw',  'title', 'a. Ball-screw axis (1 axis)', 'available', av('screw'));
list(end + 1) = struct('id', 'gantry', 'title', 'b. Gantry XYZ (3 axes + X2 slave)', 'available', av('gantry'));
list(end + 1) = struct('id', 'pickup', 'title', 'c. Rotary table + pick-up axis', 'available', av('pickup'));
list(end + 1) = struct('id', 'scara',  'title', 'd. Rotary table + SCARA robot', 'available', av('scara'));
end
