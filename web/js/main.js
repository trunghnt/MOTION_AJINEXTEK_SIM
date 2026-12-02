/* Wiring: tabs, frame updates from MATLAB, and a standalone mock mode (plain browser, no MATLAB). */
(function () {
  function $(id) { return document.getElementById(id); }
  var seenReady = false;

  // ---- view switching
  document.querySelectorAll('.tab').forEach(function (b) {
    b.onclick = function () {
      document.querySelectorAll('.tab').forEach(function (x) { x.classList.toggle('active', x === b); });
      document.querySelectorAll('.view').forEach(function (v) { v.classList.toggle('active', v.id === 'view-' + b.dataset.view); });
      if (b.dataset.view === 'ide') { IDE.refresh(); IDE.requestList(); } else Scene3D.resize();
    };
  });

  Scene3D.init($('gl'));
  var mm = /^#cheat=(\w+)/.exec(location.hash); if (mm) setTimeout(function () { document.querySelector('.tab[data-view=ide]').click(); var it = (window.CHEAT.items || []).filter(function (x) { return x.n === mm[1]; })[0]; if (it) Cheat.show(it); }, 1200);
  if (/^#ide/.test(location.hash)) setTimeout(function () { document.querySelector('.tab[data-view=ide]').click(); setTimeout(function () { Bridge.send('ide', { op: 'open', path: 'src/main.cpp' }); }, 400); }, 900); Plots.init($('plots')); Panel.setParams({ axis: {}, cfg: {} }); IDE.init(); Layout.init();
  $('btnView').onclick = Scene3D.resetView;
  $('btnFollow').onclick = function () { var on = !this.classList.contains('on'); this.classList.toggle('on', on); Scene3D.setFollow(on); };
  $('btnObj').onclick = function () { Bridge.send('cmd', { name: 'resetObject' }); };

  var curMachine = '', lastUnit = '';
  Bridge.on('params', function (p) {
    if (p.machine && p.machine !== curMachine) { curMachine = p.machine; Scene3D.setMachine(curMachine); Plots.clear(); document.body.classList.toggle('m-screw', curMachine === 'screw'); }
    if (p.machine && $('machineSel').querySelector('option[value=' + p.machine + ']')) $('machineSel').value = p.machine;
    if (curMachine === 'screw') Scene3D.setCfg(p.cfg);
    Panel.setParams(p);
  });
  Bridge.on('frame', function (d) {
    var s = d.snap; if (s.axisUnit && s.axisUnit !== lastUnit + '|' + s.axisName) { Plots.setUnit(s.axisUnit, s.axisName || ''); lastUnit = s.axisUnit + '|' + s.axisName; }
    Panel.update(s); Panel.renderLog(d.log, s.calls);
    Scene3D.setSnap(s);
    if (curMachine === 'screw') Scene3D.setSensors({ limPos: s.limPos, limNeg: s.limNeg, home: s.home });
    if (d.trail) { if (d.trail.reset) Scene3D.clearTrail(); Scene3D.trail('glue', d.trail.glue); Scene3D.trail('laser', d.trail.laser); }
    if (d.rows && d.rows.length) Plots.push(d.rows);
  });
  Bridge.on('machines', function (d) {
    var sel = $('machineSel'); sel.innerHTML = '';
    d.list.forEach(function (m) { var o = document.createElement('option'); o.value = m.id; o.textContent = m.title + (m.available ? '' : '  (coming soon)'); o.disabled = !m.available; sel.appendChild(o); });
    sel.value = d.current;
  });
  $('machineSel').onchange = function () { Bridge.send('cmd', { name: 'machine', id: this.value }); };
  Bridge.on('exercises', function (d) {
    var sel = $('exSel'); sel.innerHTML = '<option value="">Exercises...</option>';
    d.list.forEach(function (e) { var o = document.createElement('option'); o.value = e.id; o.textContent = ('0' + e.number).slice(-2) + '  [' + 'abcd'['screw gantry pickup scara'.split(' ').indexOf(e.machine)] + ']  ' + e.title.split(' (')[0]; sel.appendChild(o); });
  });
  $('exSel').onchange = function () { if (this.value) { Bridge.send('cmd', { name: 'exercise', id: this.value }); this.value = ''; } };
  Bridge.on('openFile', function (d) { IDE.openPath(d.path); });
  Bridge.on('toast', function (d) { IDE.toast(d.text); });

  // ---- mock mode: lets the page be previewed in a normal browser
  Bridge.on('mockStart', function () {
    document.title += ' (mock)'; var t = 0, rows = [];
    var cfg = { lead_mm: 10, stroke_mm: 500, load_kg: 5, tau_peak: 3.82, rotor_J: 0.5e-4, fc: 0.1, fv: 0.01, pulses_per_rev: 10000, kpp: 40, vel_bw: 300, err_limit_mm: 10, obj_kg: 2, obj_mu: 0.3, obj_x_mm: 300, obj_w_mm: 50, lim_neg_mm: 5, lim_pos_mm: 495, home_a_mm: 100, home_b_mm: 120 };
    var mm2 = /machine=(\w+)/.exec(location.hash), mid = mm2 ? mm2[1] : 'screw';
    var NAMES = { screw: ['Screw'], gantry: ['X', 'Y', 'Z', 'X2'], pickup: ['Table', 'Z pick-up'], scara: ['Table', 'J1', 'J2', 'Z', 'J4'] };
    Bridge.emit('params', { machine: mid, sel: 0, axisNames: NAMES[mid], axisUnits: NAMES[mid].map(function () { return 'mm'; }), axis: { unit: 1, pulse: 1000, profile: 4, accelJerk: 50, maxVel: 700000, minVel: 1 }, cfg: cfg });
    var MF = (window.MOCK_FRAMES || {})[mid]; if (MF) Bridge.emit('params', MF.params);
    var tree = [{ path: 'README.md', type: 'file', depth: 0 }, { path: 'src', type: 'dir', depth: 0 }, { path: 'src/main.cpp', type: 'file', depth: 1 }];
    var mockFiles = { 'README.md': '# Demo project\n\n1. Read the manual\n2. Write code\n\n```cpp\nAxlOpen(7);\n```', 'src/main.cpp': '#include "AXL.h"\n#include "AXM.h"\n\nint main() {\n    AxlOpen(7);\n    return 0;\n}\n' };
    Bridge.emit('machines', { list: [{ id: 'screw', title: 'a. Ball-screw axis (1 axis)', available: true }, { id: 'gantry', title: 'b. Gantry XYZ (3 axes)', available: false }], current: 'screw' });
    Bridge.mockHandler = function (name, d) {
      if (name === 'ide' && d.op === 'list') Bridge.emit('ideTree', { root: 'C:/demo', name: 'demo', nodes: tree });
      if (name === 'ide' && d.op === 'open') Bridge.emit('ideFile', { path: d.path, text: mockFiles[d.path] || '' });
      if (name === 'ide' && d.op === 'build') Bridge.emit('ideBuild', { ok: false, log: 'src/main.cpp:5:5: error: expected \';\' before \'return\'\nBuild FAILED', problems: [{ file: 'src/main.cpp', line: 5, col: 5, sev: 'error', msg: "expected ';' before 'return'" }] });
    };
    var seq = 0, log = [];
    setInterval(function () {
      var rowsNew = [];
      for (var k = 0; k < 3; k++) { t += 0.01; var s = 250 + 200 * Math.sin(t * 0.8), v = 160 * Math.cos(t * 0.8), a = -128 * Math.sin(t * 0.8); rowsNew.push([t, s, s - 250, s - 250, v, a, 0.12 * Math.cos(t * 0.8) + 0.05, 300]); }
      if (Math.random() < 0.05) log.push([t, ['AxmMoveStartPos', 'AxmStatusReadInMotion', 'AxmHomeSetStart', 'AxlECatGetMasterInfo'][seq % 4], seq % 4 === 3 ? 1054 : 0, [1, 1, 1, 3][seq++ % 4]]);
      var s2 = rowsNew[rowsNew.length - 1][1];
      var ext = {}, sn = { t: t, sMm: s2, objMm: Math.max(300, s2), servoOn: true, servoCmd: true, alarm: false, alarmCode: 0, limPos: false, limNeg: false, home: s2 > 100 && s2 < 120, inpos: true, inMotion: true, estop: false, cmd: s2 - 250, act: s2 - 250, vel: rowsNew[2][4], torque: rowsNew[2][6], err: 0.002, mech: 0x20, drive: 0x8025, endSt: 0, homeRes: 1, homeProg: 100, unit: 1, pulse: 1000, connected: true, opened: true, calls: seq, lag: 0, force: 0, di: 5, do: 3, sel: 0 };
      var w = Math.sin(t * 0.8);
      if (mid === 'gantry') ext = { x: 200 + 100 * w, y: 150 + 60 * Math.cos(t * 0.8), z: 12 + 10 * (w > 0 ? 1 : 0), x2: 200 + 100 * w + 1.5, surf: 2, probe: false, crash: false, valve: w > 0, laser: false, glass: [125, 275, 115, 185], tilt: [0.3, 0.2], surf0: 2 };
      if (mid === 'pickup') ext = { angle: (t * 20) % 360, z: 8 + 30 * (w + 1), pieceAt: [1, 0, 1, 0, 1, 0], held: w > 0.5, grip: w > 0.2, crash: false, under: 0 };
      if (mid === 'scara') ext = { th1: 40 * w, th2: 60 + 30 * Math.cos(t * 0.8), z: 20 + 20 * (w + 1), th4: t * 30 % 360, tip: [250, 50], angle: (t * 10) % 360, pieceAt: [1, 1, 1, 1, 1, 1], tray: [[1, 1, 0], [0, 0, 0]], held: false, grip: false, L: [200, 150] };
      sn.machine = mid; sn.ext = ext; sn.axes = NAMES[mid].map(function (n, q) { return { name: n, unit: 'mm', pos: 10 * q + w * 5, servo: true, alarm: false, moving: q === 0, limPos: false, limNeg: false, home: false }; });
      var fr = { rows: rowsNew, log: log.slice(-40), snap: sn };
      if (MF) { fr = JSON.parse(JSON.stringify(MF.frame)); fr.rows = rowsNew; fr.log = log.slice(-40); fr.snap.t = t; fr.snap.connected = true; fr.snap.opened = true; fr.snap.calls = seq; }
      var zm = /z=(-?\d+)/.exec(location.hash); if (zm && fr.snap.ext && fr.snap.ext.z !== undefined) fr.snap.ext.z = +zm[1];     // testing aid: #z=8
      if (mid === 'gantry' && Math.random() < 0.7) fr.trail = { glue: [[200 + 100 * w, 150 + 60 * Math.cos(t * 0.8), 5]], laser: [] };
      Bridge.emit('frame', fr);
    }, 30);
  });
})();
