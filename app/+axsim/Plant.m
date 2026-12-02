classdef Plant < handle
%PLANT Servo drive + motor + ball screw + carriage + pushed object (1-D, mm / N / N*m).
%   Open-loop board (pulse train) -> servo drive (P position loop + PI velocity loop, torque limit)
%   -> motor -> ball screw -> carriage.  Coordinates: s in [0, stroke] mm, measured from the
%   negative hard stop.  "ideal" mode (axes that have no mechanics attached) follows the
%   servo target exactly.
    properties
        cfg
        ideal = false
        s = 0          % carriage (pusher face) position, mm
        v = 0          % carriage velocity, mm/s
        st = 0         % servo target (integral of command pulses), mm
        tau = 0        % motor torque, N*m
        force = 0      % net contact force on carriage (hard stops + object), N
        integ = 0      % velocity-loop integrator, N*m
        xo = 0         % object back-face position, mm
        vo = 0         % object velocity, m/s
        devAlarm = false
        Jtot = 1e-4
        kv = 0
        ki = 0
    end
    methods
        function obj = Plant(cfg, ideal)
            obj.cfg = cfg;
            if nargin > 1, obj.ideal = ideal; end
            obj.reset();
        end
        function reset(obj)
            c = obj.cfg;
            obj.s = c.start_mm; obj.v = 0; obj.st = obj.s; obj.tau = 0; obj.integ = 0;
            obj.xo = c.obj_x_mm; obj.vo = 0; obj.devAlarm = false; obj.force = 0;
            obj.derive();
        end
        function resetObject(obj)
            obj.xo = obj.cfg.obj_x_mm; obj.vo = 0;
        end
        function setCfg(obj, cfg)
            obj.cfg = cfg; obj.derive();
        end
        function derive(obj)
            c = obj.cfg; r = c.lead_mm * 1e-3 / (2 * pi);
            obj.Jtot = c.rotor_J + c.screw_J + c.load_kg * r^2 / c.eff;
            obj.kv = obj.Jtot * c.vel_bw;
            obj.ki = obj.kv * c.vel_bw / 4;
        end
        function clearDeviation(obj)
            obj.st = obj.s; obj.integ = 0; obj.devAlarm = false;
        end
        function advance(obj, dt, dTarget, servoOn)
            c = obj.cfg;
            if obj.ideal
                obj.st = obj.st + dTarget; obj.s = obj.st; obj.v = dTarget / dt; obj.tau = 0;
                return
            end
            n = c.substeps; h = dt / n; g = 9.81;
            r = c.lead_mm * 1e-3 / (2 * pi);          % m/rad
            vff = dTarget / dt;                        % mm/s
            tauSum = 0; fSum = 0;
            for i = 1:n
                obj.st = obj.st + dTarget / n;
                if servoOn
                    e = obj.st - obj.s;                                  % mm
                    vref = c.kpp * e + c.ff * vff;                       % mm/s
                    ew = (vref - obj.v) * 1e-3 / r;                      % rad/s
                    obj.integ = min(max(obj.integ + obj.ki * ew * h, -c.tau_peak), c.tau_peak);
                    tq = min(max(obj.kv * ew + obj.integ, -c.tau_peak), c.tau_peak);
                else
                    tq = 0; obj.integ = 0;
                end
                if ~servoOn && c.brake && obj.s >= 0, obj.v = 0; tauSum = tauSum + 0; continue; end   % holding brake
                vm = obj.v * 1e-3;                                       % m/s
                F = c.fc * tanh(obj.v / c.vs) + c.fv * obj.v;            % friction, N
                Fc = 0;                                                  % contact forces on carriage
                if obj.s < 0
                    Fc = Fc + c.k_stop * (-obj.s) * 1e-3 + c.c_stop * max(-vm, 0);
                elseif obj.s > c.stroke_mm
                    Fc = Fc - c.k_stop * (obj.s - c.stroke_mm) * 1e-3 - c.c_stop * max(vm, 0);
                end
                Fo = 0;
                if c.has_obj
                    % pusher <-> object (one-way contact: pusher face s against object back face xo)
                    rel = obj.s - obj.xo;
                    Fo = 0;
                    if rel > 0
                        Fo = max(c.k_contact * rel * 1e-3 + c.c_contact * (vm - obj.vo), 0);
                    end
                    % object: friction on surface + end wall
                    Fwall = 0; wallPos = c.stroke_mm + 100;
                    if obj.xo > wallPos
                        Fwall = -c.k_stop * (obj.xo - wallPos) * 1e-3 - c.c_stop * max(obj.vo, 0);
                    end
                    Ffo = c.obj_mu * c.obj_kg * g * tanh(obj.vo / 1e-3);
                    obj.vo = obj.vo + (Fo + Fwall - Ffo) / c.obj_kg * h;
                    obj.xo = obj.xo + obj.vo * h * 1e3;
                end
                Fc = Fc - Fo;
                % carriage: motor torque reflected through the screw
                Fg = 0; if c.vertical, Fg = c.load_kg * g; end        % gravity on a vertical axis (+s is up)
                a = r * (tq - r * (F - Fc + Fg) / c.eff) / obj.Jtot;          % m/s^2
                vm = vm + a * h;
                obj.v = vm * 1e3;
                obj.s = obj.s + obj.v * h;
                tauSum = tauSum + tq; fSum = fSum + Fc;
            end
            obj.tau = tauSum / n; obj.force = fSum / n;
            if servoOn && abs(obj.st - obj.s) > c.err_limit_mm
                obj.devAlarm = true;
            end
        end
        % ---- sensors (physical, NC-wired: "triggered" = beam/contact operated) ----
        function t = limNegTriggered(obj), t = obj.s <= obj.cfg.lim_neg_mm; end
        function t = limPosTriggered(obj), t = obj.s >= obj.cfg.lim_pos_mm; end
        function t = homeTriggered(obj)
            c = obj.cfg;
            if c.home_period_mm > 0
                t = mod(obj.s - c.home_a_mm, c.home_period_mm) <= (c.home_b_mm - c.home_a_mm);
            else
                t = obj.s >= c.home_a_mm && obj.s <= c.home_b_mm;
            end
        end
        function k = zIndex(obj), k = floor((obj.s - obj.cfg.z0_mm) / obj.cfg.lead_mm); end
    end
end
