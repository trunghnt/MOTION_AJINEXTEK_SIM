/* Lightweight time-series plots (canvas 2D): position, velocity, acceleration, torque. */
var Plots = (function () {
  var charts = [], windowS = 10, frozen = false;

  function Chart(canvas, o) {
    this.c = canvas; this.o = o; this.t = []; this.v = []; this.max = 20000;
    this.ctx = canvas.getContext('2d');
  }
  Chart.prototype.push = function (t, v) {
    this.t.push(t); this.v.push(v);
    if (this.t.length > this.max) { this.t.splice(0, this.t.length - this.max); this.v.splice(0, this.v.length - this.max); }
  };
  Chart.prototype.clear = function () { this.t = []; this.v = []; };
  function nice(x) { var e = Math.pow(10, Math.floor(Math.log10(x))), f = x / e; return (f < 1.5 ? 1 : f < 3.5 ? 2 : f < 7.5 ? 5 : 10) * e; }
  Chart.prototype.draw = function () {
    var c = this.c, dpr = Math.min(window.devicePixelRatio || 1, 2), w = c.clientWidth, h = c.clientHeight;
    if (!w || !h) return;
    if (c.width !== Math.round(w * dpr) || c.height !== Math.round(h * dpr)) { c.width = Math.round(w * dpr); c.height = Math.round(h * dpr); }
    var g = this.ctx; g.setTransform(dpr, 0, 0, dpr, 0, 0); g.clearRect(0, 0, w, h);
    var L = 52, R = 8, T = 22, B = 18, pw = w - L - R, ph = h - T - B;
    var n = this.t.length, tEnd = n ? this.t[n - 1] : windowS, tBeg = tEnd - windowS;
    var i0 = 0; while (i0 < n && this.t[i0] < tBeg) i0++;
    var lo = Infinity, hi = -Infinity;
    for (var i = Math.max(0, i0 - 1); i < n; i++) { var v = this.v[i]; if (v < lo) lo = v; if (v > hi) hi = v; }
    if (!isFinite(lo)) { lo = -1; hi = 1; }
    if (hi - lo < 1e-9) { lo -= 1; hi += 1; }
    var pad = (hi - lo) * 0.1; lo -= pad; hi += pad;
    var step = nice((hi - lo) / 4), y0 = Math.floor(lo / step) * step, y1 = Math.ceil(hi / step) * step;
    function X(t) { return L + (t - tBeg) / windowS * pw; }
    function Y(v) { return T + (1 - (v - y0) / (y1 - y0)) * ph; }
    g.font = '11px Segoe UI, Arial'; g.textBaseline = 'middle';
    g.strokeStyle = '#e3e8ef'; g.fillStyle = '#6a7687'; g.lineWidth = 1;
    g.textAlign = 'right';
    for (var y = y0; y <= y1 + step * 0.01; y += step) {
      var yy = Math.round(Y(y)) + 0.5; g.beginPath(); g.moveTo(L, yy); g.lineTo(L + pw, yy); g.stroke();
      g.fillText(Math.abs(y) >= 1000 ? y.toFixed(0) : (+y.toPrecision(4)).toString(), L - 5, yy);
    }
    g.textAlign = 'center'; g.textBaseline = 'top';
    for (var k = 0; k <= windowS; k += windowS / 5) {
      var xx = Math.round(L + k / windowS * pw) + 0.5; g.beginPath(); g.moveTo(xx, T); g.lineTo(xx, T + ph); g.stroke();
      g.fillText((tBeg + k).toFixed(1) + 's', xx, T + ph + 3);
    }
    if (y0 < 0 && y1 > 0) { g.strokeStyle = '#9aa6b6'; var z = Math.round(Y(0)) + 0.5; g.beginPath(); g.moveTo(L, z); g.lineTo(L + pw, z); g.stroke(); }
    g.save(); g.beginPath(); g.rect(L, T, pw, ph); g.clip();
    g.strokeStyle = this.o.color; g.lineWidth = 1.6; g.beginPath(); var started = false;
    for (var j = Math.max(0, i0 - 1); j < n; j++) { var px = X(this.t[j]), py = Y(this.v[j]); if (!started) { g.moveTo(px, py); started = true; } else g.lineTo(px, py); }
    g.stroke(); g.restore();
    g.fillStyle = '#1f2733'; g.font = '600 12px Segoe UI, Arial'; g.textAlign = 'left'; g.textBaseline = 'middle';
    g.fillText(this.o.title, L, 10);
    g.fillStyle = this.o.color; g.textAlign = 'right';
    g.fillText((n ? this.v[n - 1].toFixed(this.o.dec) : '--') + ' ' + this.o.unit, w - R, 10);
    g.strokeStyle = '#c4ccd8'; g.strokeRect(L + 0.5, T + 0.5, pw, ph);
  };

  return {
    init: function (host) {
      var defs = [
        { title: 'Carriage position', unit: 'mm', color: '#1f6fd1', dec: 3 },
        { title: 'Velocity', unit: 'mm/s', color: '#1a9d63', dec: 1 },
        { title: 'Acceleration', unit: 'mm/s²', color: '#d9860b', dec: 0 },
        { title: 'Motor torque', unit: 'N·m', color: '#d63b3b', dec: 3 }];
      defs.forEach(function (d) { var cell = document.createElement('div'); cell.className = 'plotcell'; var cv = document.createElement('canvas'); cell.appendChild(cv); host.appendChild(cell); charts.push(new Chart(cv, d)); });
      (function loop() { requestAnimationFrame(loop); if (!frozen) charts.forEach(function (c) { c.draw(); }); })();
    },
    /* rows: [t, s_mm, act, cmd, vel_mm_s, acc, torque, obj] */
    push: function (rows) {
      rows.forEach(function (r) { charts[0].push(r[0], r[1]); charts[1].push(r[0], r[4]); charts[2].push(r[0], r[5]); charts[3].push(r[0], r[6]); });
    },
    clear: function () { charts.forEach(function (c) { c.clear(); }); },
    setWindow: function (s) { windowS = s; },
    setVisible: function (i, on) { if (charts[i]) charts[i].c.parentNode.style.display = on ? '' : 'none'; },
    setUnit: function (u, name) {
      if (!charts.length) return;
      charts[0].o.unit = u; charts[0].o.title = 'Position - ' + name; charts[1].o.unit = u + '/s'; charts[1].o.title = 'Velocity - ' + name;
      charts[2].o.unit = u + '/s\u00b2'; charts[2].o.title = 'Acceleration - ' + name; charts[3].o.title = 'Motor torque - ' + name;
    },
    setFrozen: function (f) { frozen = f; }
  };
})();
