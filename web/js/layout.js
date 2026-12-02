/* Resizable / hideable layout: splitters, View menu, card folding, persistence (localStorage, optional). */
var Layout = (function () {
  var KEY = 'axsim.layout.v1';
  var DEF = { wL: 310, wR: 290, plotsH: 300, wT: 260, wS: 430, dock: 170,
              hide: { left: false, right: false, plots: false, tree: false, side: false, dock: false }, plots: [true, true, true, true] };
  var S = JSON.parse(JSON.stringify(DEF));
  function $(id) { return document.getElementById(id); }
  function load() { try { var j = JSON.parse(localStorage.getItem(KEY) || 'null'); if (j) { for (var k in DEF) if (j[k] !== undefined) S[k] = j[k]; S.hide = Object.assign({}, DEF.hide, j.hide || {}); } } catch (e) { } }
  function save() { try { localStorage.setItem(KEY, JSON.stringify(S)); } catch (e) { } }
  function clamp(v, a, b) { return Math.max(a, Math.min(b, v)); }
  function notify() {
    if (window.Scene3D) Scene3D.resize();
    if (window.IDE) IDE.refresh();
  }
  function apply() {
    var r = document.documentElement.style;
    r.setProperty('--wL', S.wL + 'px'); r.setProperty('--wR', S.wR + 'px'); r.setProperty('--plotsH', S.plotsH + 'px');
    r.setProperty('--wT', S.wT + 'px'); r.setProperty('--wS', S.wS + 'px');
    var b = document.body.classList;
    ['left', 'right', 'plots', 'tree', 'side'].forEach(function (k) { b.toggle('hide-' + k, !!S.hide[k]); });
    b.toggle('dock-collapsed', !!S.hide.dock);
    if (!S.hide.dock) r.setProperty('--dock', S.dock + 'px'); else r.removeProperty('--dock');
    if (window.Plots) S.plots.forEach(function (on, i) { Plots.setVisible(i, on); });
    syncMenu(); notify();
  }
  function syncMenu() {
    var m = $('viewMenu'); if (!m) return;
    m.querySelectorAll('input[data-hide]').forEach(function (c) { c.checked = !S.hide[c.dataset.hide]; });
    m.querySelectorAll('input[data-plot]').forEach(function (c) { c.checked = !!S.plots[+c.dataset.plot]; });
    var d = $('bDock'); if (d) d.innerHTML = S.hide.dock ? 'Output &#9652;' : 'Output &#9662;';
  }
  function drag(sp, fn, cursor) {
    sp.addEventListener('mousedown', function (e) {
      e.preventDefault(); sp.classList.add('drag'); document.body.style.cursor = cursor; document.body.classList.add('dragging');
      function mv(ev) { fn(ev); apply(); }
      function up() { sp.classList.remove('drag'); document.body.style.cursor = ''; document.body.classList.remove('dragging'); window.removeEventListener('mousemove', mv); window.removeEventListener('mouseup', up); save(); }
      window.addEventListener('mousemove', mv); window.addEventListener('mouseup', up);
    });
  }
  function init() {
    load();
    var hm = /hide=([\w,]+)/.exec(location.hash);   // testing aid: #hide=left,plots
    if (hm) hm[1].split(',').forEach(function (k) { S.hide[k] = true; });
    var W = function () { return window.innerWidth; }, H = function () { return window.innerHeight; };
    var sp;
    if ((sp = $('sp1'))) { drag(sp, function (e) { S.hide.left = false; S.wL = clamp(e.clientX, 120, W() * 0.6); }, 'col-resize'); sp.ondblclick = function () { S.hide.left = !S.hide.left; apply(); save(); }; }
    if ((sp = $('sp2'))) { drag(sp, function (e) { S.hide.right = false; S.wR = clamp(W() - e.clientX, 120, W() * 0.6); }, 'col-resize'); sp.ondblclick = function () { S.hide.right = !S.hide.right; apply(); save(); }; }
    if ((sp = $('sp3'))) { drag(sp, function (e) { S.hide.plots = false; S.plotsH = clamp(H() - $('outDock').offsetHeight - e.clientY, 60, H() * 0.8); }, 'row-resize'); sp.ondblclick = function () { S.hide.plots = !S.hide.plots; apply(); save(); }; }
    if ((sp = $('sp4'))) { drag(sp, function (e) { S.hide.tree = false; S.wT = clamp(e.clientX, 100, W() * 0.5); }, 'col-resize'); sp.ondblclick = function () { S.hide.tree = !S.hide.tree; apply(); save(); }; }
    if ((sp = $('sp5'))) { drag(sp, function (e) { S.hide.side = false; S.wS = clamp(W() - e.clientX, 160, W() * 0.7); }, 'col-resize'); sp.ondblclick = function () { S.hide.side = !S.hide.side; apply(); save(); }; }
    if ((sp = $('sp6'))) { drag(sp, function (e) { S.hide.dock = false; S.dock = clamp(H() - e.clientY, 80, H() * 0.8); }, 'row-resize'); sp.ondblclick = function () { S.hide.dock = !S.hide.dock; apply(); save(); }; }
    // View menu
    var btn = $('bView'), menu = $('viewMenu');
    btn.onclick = function (e) { e.stopPropagation(); menu.classList.toggle('hidden'); syncMenu(); };
    document.addEventListener('click', function (e) { if (!menu.contains(e.target) && e.target !== btn) menu.classList.add('hidden'); });
    menu.querySelectorAll('input[data-hide]').forEach(function (c) { c.onchange = function () { S.hide[c.dataset.hide] = !c.checked; apply(); save(); }; });
    menu.querySelectorAll('input[data-plot]').forEach(function (c) { c.onchange = function () { S.plots[+c.dataset.plot] = c.checked; apply(); save(); }; });
    $('vFoldAll').onclick = function () { document.querySelectorAll('.card > h3.fold').forEach(function (h) { h.parentNode.classList.add('collapsed'); }); };
    $('vUnfoldAll').onclick = function () { document.querySelectorAll('.card > h3.fold').forEach(function (h) { h.parentNode.classList.remove('collapsed'); }); };
    $('vReset').onclick = function () { S = JSON.parse(JSON.stringify(DEF)); apply(); save(); };
    $('bDock').onclick = function () { S.hide.dock = !S.hide.dock; apply(); save(); };
    window.addEventListener('resize', notify);
    apply();
    if (/menu=1/.test(location.hash)) { menu.classList.remove('hidden'); }
  }
  return { init: init, apply: apply, state: function () { return S; } };
})();
