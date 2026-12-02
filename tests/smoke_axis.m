% Headless smoke test of Axis/Plant (no server).
addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'app'));
cfg = axsim.Config();
ax = axsim.Axis(0, cfg, false);
ax.unit = 1; ax.pulse = 1000;          % 1 unit = 1 mm
ax.servoOnCmd = true;
for i = 1:100, ax.tick(cfg.dt); end
fprintf('servoReady=%d s=%.3f\n', ax.servoReady, ax.plant.s);
% absolute move to 50 mm at 200 mm/s, 2000 mm/s^2
ax.absrel = 0;
rc = ax.startPos(50, 200, 2000, 2000);
t = 0; n = 0; pk = 0; tpk = 0;
while ax.inMotion() && n < 20000
    ax.tick(cfg.dt); n = n + 1; pk = max(pk, abs(ax.torque));
end
for i = 1:300, ax.tick(cfg.dt); end
fprintf('rc=%d move done in %d ms: cmd=%.4f act=%.4f s=%.3f peakTau=%.3f Nm\n', rc, n, ax.cmdU, ax.actU, ax.plant.s, pk);
