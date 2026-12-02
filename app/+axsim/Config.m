function cfg = Config(ov)
%CONFIG Default physical parameters of the simulated ball-screw axis.
%   Values marked [ARCH] come from document/ARCHITECTURE.md (section 4, approved by the owner).
%   Values marked [ADDED] are additional engineering defaults needed by the model; they are
%   NOT vendor data and every one of them is editable from the simulator UI.
cfg.dt            = 1e-3;     % [ARCH] simulation step, s
cfg.substeps      = 4;        % [ADDED] physics sub-steps per simulation step
cfg.lead_mm       = 10;       % [ARCH] ball-screw lead, mm/rev
cfg.stroke_mm     = 500;      % [ARCH] stroke, mm
cfg.load_kg       = 5;        % [ARCH] carriage + pusher mass, kg
cfg.rated_W       = 400;      % [ARCH] servo rated power, W
cfg.rated_rpm     = 3000;     % [ARCH] servo rated speed, rpm
cfg.tau_rated     = 400 / (3000 * 2 * pi / 60);   % rated torque = P / omega, N*m
cfg.tau_peak      = 3 * 400 / (3000 * 2 * pi / 60);% [ADDED] peak torque = 3 x rated
cfg.enc_bits      = 20;       % [ARCH] encoder resolution, bit/rev
cfg.fc            = 0.1;      % [ARCH] Coulomb friction, N
cfg.fv            = 0.01;     % [ARCH] viscous friction, N*s/mm
cfg.vs            = 1;        % [ADDED] Coulomb smoothing velocity, mm/s
cfg.rotor_J       = 0.5e-4;   % [ADDED] servo rotor inertia, kg*m^2
cfg.screw_J       = 0.74e-4;  % [ADDED] screw inertia (20 mm dia x 600 mm steel), kg*m^2
cfg.eff           = 0.9;      % [ADDED] screw efficiency
cfg.pulses_per_rev= 10000;    % [ADDED] command pulses per motor rev (drive electronic gear)
cfg.kpp           = 40;       % [ADDED] servo position-loop gain, 1/s
cfg.vel_bw        = 300;      % [ADDED] servo velocity-loop bandwidth, rad/s
cfg.ff            = 1.0;      % [ADDED] velocity feed-forward ratio
cfg.err_limit_mm  = 10;       % [ADDED] excessive-deviation alarm threshold, mm
cfg.start_mm      = 250;      % [ADDED] power-on carriage position (mechanical), mm
cfg.lim_neg_mm    = 5;        % [ADDED] -limit sensor trips at/below this position, mm
cfg.lim_pos_mm    = 495;      % [ADDED] +limit sensor trips at/above this position, mm
cfg.home_a_mm     = 100;      % [ADDED] home dog start, mm
cfg.home_b_mm     = 120;      % [ADDED] home dog end, mm
cfg.z0_mm         = 0;        % [ADDED] encoder Z-phase origin (one Z per lead), mm
cfg.sensor_hyst_mm = 0.5;     % [ADDED] limit-switch hysteresis (release distance), mm
cfg.lim_wiring_nc = true;     % [ADDED] limit sensors wired normally-closed (B contact default of AxmSignalSetLimit)
cfg.home_wiring_nc= false;    % [ADDED] home sensor wired normally-open
cfg.alarm_wiring_nc = true;   % [ADDED] servo alarm output wired normally-closed
cfg.k_stop        = 1e6;      % [ADDED] hard-stop stiffness, N/m
cfg.c_stop        = 2000;     % [ADDED] hard-stop damping, N*s/m
cfg.has_obj       = true;     % [ADDED] false: no pushed object (machines other than the ball-screw one)
cfg.obj_kg        = 2;        % [ADDED] pushed object mass, kg
cfg.obj_mu        = 0.3;      % [ADDED] object/surface friction coefficient
cfg.obj_x_mm      = 300;      % [ADDED] object back-face start position, mm
cfg.obj_w_mm      = 50;       % [ADDED] object width, mm
cfg.k_contact     = 2e5;      % [ADDED] pusher/object contact stiffness, N/m
cfg.c_contact     = 200;      % [ADDED] pusher/object contact damping, N*s/m
cfg.home_period_mm = 0;       % [ADDED] >0: periodic home mark (rotary axes: one mark per period)
cfg.vertical      = false;    % [ADDED] true: gravity acts on the axis (+ position is up)
cfg.brake         = false;    % [ADDED] true: holding brake when the servo is off
cfg.rotary        = false;    % [ADDED] true: endless axis (no hard stops / limits), unit = degrees
cfg.servo_on_delay= 0.02;     % [ADDED] servo ready delay after Servo-ON, s
if nargin > 0 && ~isempty(ov)
    f = fieldnames(ov);
    for i = 1:numel(f), cfg.(f{i}) = ov.(f{i}); end
end
end
