/* Control panel, system-status table and API monitor. */
var Panel = (function () {
  var el = {}, P = { axis: {}, cfg: {} }, jogging = false, snap = null;
  function $(id) { return document.getElementById(id); }
  function h(tag, attrs, html) { var e = document.createElement(tag); for (var k in attrs || {}) e.setAttribute(k, attrs[k]); if (html !== undefined) e.innerHTML = html; return e; }
  function card(title, fold) {
    var c = h('div', { 'class': 'card' + (fold === 'closed' ? ' collapsed' : '') }), t = h('h3', { 'class': 'fold' }, title), b = h('div', { 'class': 'body' });
    t.onclick = function () { c.classList.toggle('collapsed'); }; c.appendChild(t); c.appendChild(b); c.body = b; return c;
  }
  function field(parent, id, label, val, opts) {
    opts = opts || {}; var r = h('div', { 'class': 'fld' + (opts.wide ? ' wide' : '') }), l = h('label', { 'for': id, title: opts.title || label }, label), i;
    if (opts.options) { i = h('select', { id: id }); opts.options.forEach(function (o) { i.appendChild(h('option', { value: o[0] }, o[1])); }); i.value = val; }
    else if (opts.check) { i = h('input', { id: id, type: 'checkbox' }); i.checked = !!val; }
    else { i = h('input', { id: id, type: 'number', step: opts.step || 'any', value: val }); }
    r.appendChild(l); r.appendChild(i); parent.appendChild(r); return i;
  }
  function num(id) { return parseFloat($(id).value); }
  function btn(txt, cls, fn, title) { var b = h('button', { 'class': cls || '', title: title || '' }, txt); b.onclick = fn; return b; }
  function row(parent, btns) { var r = h('div', { 'class': 'btnrow' }); btns.forEach(function (b) { r.appendChild(b); }); parent.appendChild(r); return r; }
  function servoWarn() {
    if (snap && !snap.servoOn) IDE.toast('Servo is OFF: the command counter moves but the mechanics will not. Press Servo ON first (or use Servo ON + Move).');
  }
  function cmd(name, args) { var o = args || {}; o.name = name; if (o.axis === undefined) o.axis = P.sel || 0; Bridge.send('cmd', o); }


  // ---- machine specific cards (gantry / pick-up / SCARA)
  var MachineUI = {
    gantry: function (host) {
      var c = card('Gantry tooling'); host.appendChild(c);
      row(c.body, [btn('Valve ON', '', function () { cmd('valve', { on: true }); }, 'Glue valve = digital output bit 0'), btn('Valve OFF', '', function () { cmd('valve', { on: false }); }),
                   btn('Laser ON', '', function () { cmd('laserBit', { on: true }); }, 'Continuous laser = digital output bit 1'), btn('Laser OFF', '', function () { cmd('laserBit', { on: false }); })]);
      field(c.body, 'gTx', 'Surface tilt about X [deg]', 0.3); field(c.body, 'gTy', 'Surface tilt about Y [deg]', 0.2);
      row(c.body, [btn('Apply tilt', '', function () { cmd('setTilt', { tx: num('gTx'), ty: num('gTy') }); }), btn('Clean glass', '', function () { cmd('clearTrail'); Scene3D.clearTrail(); }),
                   btn('Clear collision', '', function () { cmd('clearCrash'); })]);
      c.body.appendChild(h('div', { 'class': 'note' }, 'Probe = Z axis universal input IN2 (detect signal 6) and DI bit 0. Axes: 0 X, 1 Y, 2 Z, 3 X2 (slave of X).'));
    },
    pickup: function (host) {
      var c = card('Pick-up tooling'); host.appendChild(c);
      row(c.body, [btn('Gripper close', '', function () { cmd('gripper', { on: true }); }, 'Digital output bit 0'), btn('Gripper open', '', function () { cmd('gripper', { on: false }); })]);
      row(c.body, [btn('Restore pieces', '', function () { cmd('resetPieces'); }), btn('Clear collision', '', function () { cmd('clearCrash'); })]);
      c.body.appendChild(h('div', { 'class': 'note' }, 'DO0 = gripper close. DI0 = piece under the arm, DI1 = closed, DI2 = open, DI3 = Z up (safe). Do not lower Z while the table turns.'));
    },
    scara: function (host) {
      var c = card('SCARA tooling'); host.appendChild(c);
      row(c.body, [btn('Gripper close', '', function () { cmd('gripper', { on: true }); }, 'Digital output bit 0'), btn('Gripper open', '', function () { cmd('gripper', { on: false }); })]);
      row(c.body, [btn('Restore pieces / tray', '', function () { cmd('resetPieces'); })]);
      c.body.appendChild(h('div', { 'class': 'note' }, 'Axes: 0 table, 1 J1, 2 J2, 3 Z, 4 J4. L1 = 200 mm, L2 = 150 mm; counters 0 = arm stretched along +X. EtherCAT (AxlECat*) is not supported: [ECAT-UVERIFIED].'));
    }
  };
  function axisCard(host) {
    var names = P.axisNames || [];
    if (names.length < 2) return;
    var c = card('Axis'); host.appendChild(c);
    var seg = h('div', { 'class': 'seg' });
    names.forEach(function (n, i) {
      var b = h('button', { 'class': (i === (P.sel || 0) ? 'on' : '') }, i + ' ' + n);
      b.onclick = function () { P.sel = i; Plots.clear(); cmd('selectAxis', { axis: i }); };
      seg.appendChild(b);
    });
    c.body.appendChild(seg);
    row(c.body, [btn('Servo ON all', '', function () { cmd('servoAll', { on: true }); }), btn('Servo OFF all', '', function () { cmd('servoAll', { on: false }); })]);
    c.body.appendChild(h('div', { 'class': 'note' }, 'The control panel, plots and status table act on the selected axis.'));
  }

  function mpgCard(host) {
    var c = card('MPG hand-wheel', 'closed'); host.appendChild(c);
    var r = [];
    [-10, -1, 1, 10].forEach(function (n) { r.push(btn((n > 0 ? '+' : '') + n, '', function () { cmd('mpg', { counts: n }); }, 'Turn the hand-wheel by ' + n + ' counts (acts on axes enabled with AxmMPGSetEnable)')); });
    row(c.body, r);
    c.body.appendChild(h('div', { 'class': 'note' }, 'Pulses = counts x (numerator + 1) x denominator / 4096 x distance (AxmMPGSetRatio / AxmMPGSetEnable, AXM p. 643-652).'));
  }
  function ioCard(host) {
    var c = card('Digital I/O (module 0)'); host.appendChild(c);
    var r1 = h('div', { 'class': 'iorow' }, '<span class="iol">DI</span>'), r2 = h('div', { 'class': 'iorow' }, '<span class="iol">DO</span>');
    el.di = []; el.do_ = [];
    for (var i = 0; i < 8; i++) {
      (function (i) {
        var a = h('button', { 'class': 'iobit', title: 'DI' + i + ' (click to toggle an input)' }, String(i)); a.onclick = function () { cmd('diBit', { bit: i, on: !a.classList.contains('on') }); }; r1.appendChild(a); el.di.push(a);
        var b = h('button', { 'class': 'iobit out', title: 'DO' + i + ' (click to toggle an output)' }, String(i)); b.onclick = function () { cmd('doBit', { bit: i, on: !b.classList.contains('on') }); }; r2.appendChild(b); el.do_.push(b);
      })(i);
    }
    c.body.appendChild(r1); c.body.appendChild(r2);
  }

  var LEVELS = [[0, 'B contact (NC)'], [1, 'A contact (NO)'], [2, 'Not used']];
  var PROFILES = [[0, 'Symmetric trapezoid'], [1, 'Asymmetric trapezoid'], [3, 'Symmetric S-curve'], [4, 'Asymmetric S-curve']];

  function build() {
    var host = $('panel'), c, a = P.axis;
    var un = (P.axisUnits && P.axisUnits[P.sel || 0]) || 'mm';
    axisCard(host);
    if (P.machine && MachineUI[P.machine]) MachineUI[P.machine](host);
    ioCard(host);
    mpgCard(host);
    // ---- servo / safety
    c = card('Servo & safety'); host.appendChild(c);
    row(c.body, [btn('Servo ON', '', function () { cmd('servo', { on: true }); }), btn('Servo OFF', '', function () { cmd('servo', { on: false }); }), btn('Alarm reset', '', function () { cmd('alarmReset'); })]);
    el.estopIn = btn('E-STOP input: released', '', function () { cmd('estopInput', { on: !el.estopOn }); });
    row(c.body, [el.estopIn]);
    // ---- motion command
    c = card('Motion command'); host.appendChild(c);
    field(c.body, 'mMode', 'Mode', 'abs', { options: [['abs', 'Absolute move'], ['rel', 'Relative move']] });
    field(c.body, 'mPos', 'Position [unit]', 100); field(c.body, 'mVel', 'Velocity [unit/s]', 50);
    field(c.body, 'mAcc', 'Accel [unit/s²]', 500); field(c.body, 'mDec', 'Decel [unit/s²]', 500);
    el.unitHint = h('div', { 'class': 'note' }, 'Unit scale: -'); c.body.appendChild(el.unitHint);
    function moveArgs() { return { mode: $('mMode').value, pos: num('mPos'), vel: num('mVel'), acc: num('mAcc'), dec: num('mDec') }; }
    row(c.body, [btn('Move', 'primary', function () { servoWarn(); cmd('move', moveArgs()); }),
      btn('Servo ON + Move', '', function () { cmd('servo', { on: true }); setTimeout(function () { cmd('move', moveArgs()); }, 150); }, 'Enable the servo, then start the move'),
      btn('Stop', '', function () { cmd('stop', { dec: num('mDec') }); }), btn('E-Stop', 'danger', function () { cmd('estop'); })]);
    var jm = btn('◀ Jog −', '', null), jp = btn('Jog + ▶', '', null);
    [[jm, -1], [jp, 1]].forEach(function (p) {
      var b = p[0], d = p[1], start = function (e) { e.preventDefault(); servoWarn(); cmd('jog', { dir: d, vel: num('mVel'), acc: num('mAcc'), dec: num('mDec') }); }, end = function () { cmd('jogStop', { dec: num('mDec') }); };
      b.onmousedown = start; b.onmouseup = end; b.onmouseleave = function (e) { if (e.buttons) end(); };
    });
    row(c.body, [jm, jp]);
    row(c.body, [btn('Home search', '', function () { servoWarn(); cmd('home'); }), btn('Zero positions', '', function () { cmd('zero'); }, 'Set command and actual counters to 0 (AxmStatusSetCmdPos/SetActPos)')]);
    // ---- limits
    c = card('Limit configuration', 'closed'); host.appendChild(c);
    field(c.body, 'lPos', '+Limit level', a.limPosLevel || 0, { options: LEVELS }); field(c.body, 'lNeg', '−Limit level', a.limNegLevel || 0, { options: LEVELS });
    field(c.body, 'lStop', 'Limit stop mode', a.limStop || 0, { options: [[0, 'Emergency stop'], [1, 'Decel stop']] });
    field(c.body, 'lHome', 'Home sensor level', a.homeLevel == null ? 1 : a.homeLevel, { options: LEVELS });
    field(c.body, 'sUse', 'Soft limit enable', a.softUse || 0, { check: true });
    field(c.body, 'sPos', 'Soft + [unit]', a.softPos || 0); field(c.body, 'sNeg', 'Soft − [unit]', a.softNeg || 0);
    field(c.body, 'sStop', 'Soft limit stop', a.softStop || 0, { options: [[0, 'Emergency stop'], [1, 'Decel stop']] });
    c.body.appendChild(h('div', { 'class': 'note' }, 'Sensors are wired NC (limits) / NO (home); level B/A follows AxmSignalSetLimit.'));
    row(c.body, [btn('Apply', 'primary', function () { cmd('setLimits', { limPosLevel: num('lPos'), limNegLevel: num('lNeg'), limStop: num('lStop'), homeLevel: num('lHome'), softUse: $('sUse').checked ? 1 : 0, softPos: num('sPos'), softNeg: num('sNeg'), softStop: num('sStop') }); })]);
    // ---- motion parameters
    c = card('Motion control parameters', 'closed'); host.appendChild(c);
    field(c.body, 'pUnit', 'Unit [' + un + ']', a.unit || 1); field(c.body, 'pPulse', 'per Pulse [count]', a.pulse || 1);
    field(c.body, 'pProf', 'Velocity profile', a.profile == null ? 4 : a.profile, { options: PROFILES });
    field(c.body, 'pJerk', 'Accel jerk [%]', a.accelJerk || 50);
    field(c.body, 'pAbs', 'Position mode', a.absrel || 0, { options: [[0, 'Absolute'], [1, 'Relative']] });
    field(c.body, 'pAU', 'Accel unit', a.accelUnit || 0, { options: [[0, 'unit/s²'], [1, 'seconds']] });
    field(c.body, 'pMax', 'Max velocity', a.maxVel || 700000); field(c.body, 'pMin', 'Min velocity', a.minVel || 1);
    c.body.appendChild(h('div', { 'class': 'note' }, 'Unit/Pulse: AxmMotSetMoveUnitPerPulse. Power-on default: 1 unit = 1 mm (1 deg), i.e. Unit = lead per motor rev, Pulse = 10000 command pulses per motor rev. A program may change it; the vendor default 1.0/1 means 1 unit = 1 pulse.'));
    row(c.body, [btn('Apply', 'primary', function () { cmd('setParams', { unit: num('pUnit'), pulse: num('pPulse'), profile: num('pProf'), accelJerk: num('pJerk'), absrel: num('pAbs'), accelUnit: num('pAU'), maxVel: num('pMax'), minVel: num('pMin') }); })]);
    // ---- home
    c = card('Home search configuration', 'closed'); host.appendChild(c);
    field(c.body, 'hDir', 'Search direction', a.hmDir || 0, { options: [[0, '− (CCW)'], [1, '+ (CW)']] });
    field(c.body, 'hSig', 'Home signal', a.hmSignal == null ? 4 : a.hmSignal, { options: [[4, 'Home sensor'], [0, '+Limit'], [1, '−Limit']] });
    field(c.body, 'hZ', 'Z-phase', a.hmZ || 0, { options: [[0, 'Not used'], [1, 'Use, + dir'], [2, 'Use, − dir']] });
    var hv = a.hmVel || [100, 100, 20, 1], ha = a.hmAcc || [400, 400];
    field(c.body, 'hV1', 'Vel 1st [unit/s]', hv[0]); field(c.body, 'hV2', 'Vel 2nd', hv[1]); field(c.body, 'hV3', 'Vel 3rd', hv[2]); field(c.body, 'hV4', 'Vel last', hv[3]);
    field(c.body, 'hA1', 'Accel 1st', ha[0]); field(c.body, 'hA2', 'Accel 2nd', ha[1]);
    field(c.body, 'hClr', 'Clear time [ms]', a.hmClrTime == null ? 1000 : a.hmClrTime); field(c.body, 'hOff', 'Offset [unit]', a.hmOffset || 0);
    el.homeHint = h('div', { 'class': 'note' }, ''); c.body.appendChild(el.homeHint);
    row(c.body, [btn('Apply', 'primary', function () { cmd('setHome', { hmDir: num('hDir'), hmSignal: num('hSig'), hmZ: num('hZ'), hmVel: [num('hV1'), num('hV2'), num('hV3'), num('hV4')], hmAcc: [num('hA1'), num('hA2')], hmClrTime: num('hClr'), hmOffset: num('hOff') }); })]);
    // ---- mechanics
    c = card('Mechanics (editable model)', 'closed'); host.appendChild(c);
    var C = P.cfg, defs = [
      ['lead_mm', 'Screw lead [mm/rev]'], ['stroke_mm', 'Stroke [mm]'], ['load_kg', 'Carriage mass [kg]'], ['tau_peak', 'Peak torque [N·m]'], ['rotor_J', 'Rotor inertia [kg·m²]'],
      ['fc', 'Coulomb friction [N]'], ['fv', 'Viscous [N·s/mm]'], ['pulses_per_rev', 'Pulses per rev'], ['kpp', 'Position gain [1/s]'], ['vel_bw', 'Velocity BW [rad/s]'],
      ['err_limit_mm', 'Deviation alarm [mm]'], ['obj_kg', 'Object mass [kg]'], ['obj_mu', 'Object friction μ'], ['obj_x_mm', 'Object start [mm]'], ['obj_w_mm', 'Object width [mm]']];
    defs.forEach(function (d) { field(c.body, 'c_' + d[0], d[1], C[d[0]] == null ? 0 : C[d[0]], { wide: true }); });
    row(c.body, [btn('Apply', 'primary', function () { var o = {}; defs.forEach(function (d) { o[d[0]] = num('c_' + d[0]); }); cmd('setCfg', { cfg: o }); }), btn('Defaults', '', function () { cmd('defaultCfg'); })]);
    // status tables
    $('statusTable').innerHTML = ''; $('miniStatus').innerHTML = ''; el.rows = {};
    function sr(tbl, key, label, led) {
      var tr = h('tr', { 'data-key': key }); tr.appendChild(h('td', {}, label)); var td = h('td', { 'class': 'v' }); tr.appendChild(td); tbl.appendChild(tr);
      var hasLed = led !== undefined; el.rows[tbl.id + key] = { td: td, hasLed: hasLed };
      if (hasLed) td.innerHTML = '<span class="led ' + led + '"></span><span class="txt">-</span>'; else td.textContent = '-';
    }
    ['statusTable', 'miniStatus'].forEach(function (id) {
      var t = $(id);
      sr(t, 'servo', 'Servo ready', ''); sr(t, 'alarm', 'Servo alarm', 'red'); sr(t, 'limPos', '+Limit', 'red'); sr(t, 'limNeg', '−Limit', 'red'); sr(t, 'home', 'Home sensor', ''); sr(t, 'inpos', 'In-position', ''); sr(t, 'busy', 'In motion', 'amber');
      sr(t, 'cmd', 'Command pos [unit]'); sr(t, 'act', 'Actual pos [unit]'); sr(t, 'err', 'Following error'); sr(t, 'vel', 'Cmd velocity [unit/s]'); sr(t, 'tq', 'Torque [N·m]');
      if (id === 'statusTable') { sr(t, 'mech', 'Mechanical (0x)'); sr(t, 'drv', 'Drive status (0x)'); sr(t, 'end', 'End status (0x)'); sr(t, 'hres', 'Home result'); sr(t, 'conv', 'Unit / Pulse'); sr(t, 'force', 'Contact force [N]'); }
    });
  }
  function setRow(key, text, on) {
    ['statusTable', 'miniStatus'].forEach(function (id) {
      var r = el.rows[id + key]; if (!r) return;
      if (r.hasLed) { r.td.querySelector('.led').classList.toggle('on', !!on); r.td.querySelector('.txt').textContent = text; }
      else r.td.textContent = text;
    });
  }
  var HOME_RES = { 0: 'idle', 1: 'SUCCESS', 2: 'searching', 17: 'user break', 18: 'velocity err', 19: 'amp fault', 20: '−limit hit', 21: '+limit hit', 22: 'not detected', 23: 'setting err', 24: 'servo off', 25: 'interlock' };
  function hex(v) { return ('00000000' + (v >>> 0).toString(16)).slice(-8).toUpperCase(); }
  function update(s) {
    snap = s;
    var ul = s.axisUnit || 'unit', k = s.kmm;
    if (el.unitHint) el.unitHint.textContent = 'Unit scale: Unit/Pulse = ' + s.unit + ' / ' + s.pulse + ' -> 1 unit = ' + (+k.toPrecision(4)) + ' ' + ul + (Math.abs(k) < 0.01 ? '  (very small: set Unit/Pulse to 1 unit = 1 ' + ul + ')' : '');
    if (el.homeHint && $('hV1')) { var v1 = num('hV1') * k; el.homeHint.textContent = 'Phase 1 speed = ' + (+v1.toPrecision(3)) + ' ' + ul + '/s' + (v1 < 1 ? '  (very slow: the home search may take many minutes)' : ''); }

    if (s.axes) {
      var t = $('axesTable');
      if (t) {
        var html = '<tr><td>Axis</td><td class="v">position</td><td class="v">state</td></tr>';
        s.axes.forEach(function (a, i) {
          var st = a.alarm ? 'ALARM' : (a.moving ? 'moving' : (a.servo ? 'ready' : 'off'));
          html += '<tr class="' + (i === s.sel ? 'selrow' : '') + '"><td>' + i + ' ' + a.name + '</td><td class="v">' + a.pos.toFixed(2) + ' ' + a.unit + '</td><td class="v">' + st + (a.limPos ? ' +L' : '') + (a.limNeg ? ' -L' : '') + (a.home ? ' H' : '') + '</td></tr>';
        });
        t.innerHTML = html;
      }
    }
    if (el.di) { for (var i = 0; i < 8; i++) { el.di[i].classList.toggle('on', ((s.di >>> i) & 1) === 1); el.do_[i].classList.toggle('on', ((s.do >>> i) & 1) === 1); } }
    setRow('servo', s.servoOn ? 'ready' : (s.servoCmd ? 'starting' : 'off'), s.servoOn);
    setRow('alarm', s.alarm ? 'ALARM ' + s.alarmCode : 'ok', s.alarm);
    setRow('limPos', s.limPos ? 'ACTIVE' : 'clear', s.limPos); setRow('limNeg', s.limNeg ? 'ACTIVE' : 'clear', s.limNeg);
    setRow('home', s.home ? 'ON' : 'off', s.home); setRow('inpos', s.inpos ? 'yes' : 'no', s.inpos); setRow('busy', s.inMotion ? 'moving' : 'idle', s.inMotion);
    setRow('cmd', s.cmd.toFixed(3)); setRow('act', s.act.toFixed(3)); setRow('err', s.err.toFixed(3)); setRow('vel', s.vel.toFixed(2)); setRow('tq', s.torque.toFixed(3));
    setRow('mech', hex(s.mech)); setRow('drv', hex(s.drive)); setRow('end', hex(s.endSt)); setRow('hres', HOME_RES[s.homeRes] || ('0x' + s.homeRes.toString(16)) + (s.homeProg < 100 && s.homeRes == 2 ? ' ' + s.homeProg + '%' : ''));
    setRow('conv', s.unit + ' / ' + s.pulse); setRow('force', s.force.toFixed(1));
    el.estopOn = s.estop; el.estopIn.textContent = 'E-STOP input: ' + (s.estop ? 'PRESSED' : 'released'); el.estopIn.className = s.estop ? 'danger' : '';
    $('bLink').textContent = 'client: ' + (s.connected ? 'connected' : 'none'); $('bLink').className = 'badge ' + (s.connected ? 'ok' : '');
    $('bLib').textContent = 'library: ' + (s.opened ? 'open' : 'closed'); $('bLib').className = 'badge ' + (s.opened ? 'ok' : '');
    $('bClock').textContent = 't = ' + s.t.toFixed(2) + ' s' + (s.lag > 0 ? '  (lag ' + s.lag + ')' : '');
    var u = s.axisUnit || 'unit';
    $('hud').textContent = 'AXIS ' + s.sel + ' ' + (s.axisName || '') + '\nCMD ' + s.cmd.toFixed(3) + '   ACT ' + s.act.toFixed(3) + '   ERR ' + s.err.toFixed(3) + '  [user unit]\nVEL ' + s.vel.toFixed(1) + '  [unit/s]   TORQUE ' + s.torque.toFixed(3) + ' N\u00b7m' + (s.machine === 'screw' ? '   CARRIAGE ' + (s.sMm).toFixed(2) + ' mm' : '   (' + u + ')');
  }
  var lastCount = -1;
  function renderLog(log, count) {
    if (count === lastCount) return; lastCount = count;
    var html = log.slice().reverse().map(function (r) {
      var bad = r[2] !== 0 && !(r[1] === 'AxlClose' || r[1] === 'AxlIsOpened') ;
      return '<div title="tier ' + r[3] + '"><span class="t' + r[3] + '">' + r[0].toFixed(2) + ' ' + r[1] + '</span> <span class="' + (bad ? 'rcbad' : '') + '">' + r[2] + '</span></div>';
    }).join('');
    $('apiLog').innerHTML = html; $('apiLog2').innerHTML = html; $('apiCount').textContent = count + ' calls  (green: full, amber: stored, red: unsupported)';
  }
  function setParams(p) {
    P = p; var host = $('panel'); host.innerHTML = ''; build();
  }
  return { setParams: setParams, update: update, renderLog: renderLog };
})();
