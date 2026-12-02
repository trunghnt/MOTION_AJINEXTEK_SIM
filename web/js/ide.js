/* Code IDE: project tree, CodeMirror editor, build/problems/program-output panes. */
var IDE = (function () {
  var cm, docs = {}, order = [], current = null, root = '', probs = [], markers = {}, previewOn = false, running = false, selNode = null, nodes = [];
  function $(id) { return document.getElementById(id); }
  function esc(s) { return String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;'); }
  function send(op, d) { d = d || {}; d.op = op; Bridge.send('ide', d); }
  function toast(t) { var e = $('toast'); e.textContent = t; e.classList.remove('hidden'); clearTimeout(toast.t); toast.t = setTimeout(function () { e.classList.add('hidden'); }, 2600); }
  function ask(title, def, body) {
    return new Promise(function (res) {
      $('mTitle').textContent = title; $('mBody').textContent = body || ''; var inp = $('mInput'); inp.value = def || ''; inp.classList.remove('hidden');
      $('modal').classList.remove('hidden'); inp.focus(); inp.select();
      function done(v) { $('modal').classList.add('hidden'); $('mOk').onclick = $('mCancel').onclick = inp.onkeydown = null; res(v); }
      $('mOk').onclick = function () { done(inp.value.trim()); }; $('mCancel').onclick = function () { done(null); };
      inp.onkeydown = function (e) { if (e.key === 'Enter') done(inp.value.trim()); else if (e.key === 'Escape') done(null); };
    });
  }
  function confirmBox(title, body) {
    return new Promise(function (res) {
      $('mTitle').textContent = title; $('mBody').textContent = body; $('mInput').classList.add('hidden'); $('modal').classList.remove('hidden');
      function done(v) { $('modal').classList.add('hidden'); $('mOk').onclick = $('mCancel').onclick = null; res(v); }
      $('mOk').onclick = function () { done(true); }; $('mCancel').onclick = function () { done(false); };
    });
  }
  function modeFor(p) { return /\.(c|cc|cpp|cxx|h|hh|hpp)$/i.test(p) ? 'text/x-c++src' : /\.md$/i.test(p) ? 'markdown' : 'text/plain'; }
  function base(p) { return p.split('/').pop(); }

  function init() {
    cm = CodeMirror.fromTextArea($('editor'), { lineNumbers: true, mode: 'text/x-c++src', theme: 'default', indentUnit: 4, tabSize: 4, indentWithTabs: false,
      matchBrackets: true, autoCloseBrackets: true, styleActiveLine: true, gutters: ['CodeMirror-linenumbers', 'probGutter'],
      extraKeys: { 'Ctrl-S': function () { save(); }, 'F5': function () { run(); }, 'F6': function () { build('build'); }, 'F7': function () { build('check'); }, 'Ctrl-/': 'toggleComment', 'Ctrl-F': 'findPersistent' } });
    cm.on('change', function () { if (current && docs[current]) { docs[current].dirty = true; renderTabs(); } });
    $('bSave').onclick = function () { saveAll(); };
    $('bDock').onclick = function () { var c = document.body.classList.toggle('dock-collapsed'); this.innerHTML = c ? 'Output &#9652;' : 'Output &#9662;'; };
    $('bCheck').onclick = function () { build('check'); }; $('bBuild').onclick = function () { build('build'); }; $('bRun').onclick = run;
    $('bStop').onclick = function () { send('stop'); };
    $('bPreview').onclick = togglePreview;
    $('tRefresh').onclick = function () { send('list'); };
    $('tNewFile').onclick = function () { newNode('file'); }; $('tNewDir').onclick = function () { newNode('dir'); };
    $('tNewProj').onclick = function () { ask('New project', 'MyMotionProject', 'Name of the new project (created under Documents/AjinextekSimProjects):').then(function (n) { if (n) send('newProject', { name: n }); }); };
    $('tOpenProj').onclick = function () { send('openProject'); };
    $('oClear').onclick = function () { var a = document.querySelector('.otab.active').dataset.o; if (a === 'build') $('o-build').textContent = ''; else if (a === 'run') $('o-run').textContent = ''; else setProblems([]); };
    document.querySelectorAll('.otab[data-o]').forEach(function (b) { b.onclick = function () { showOut(b.dataset.o); }; });
    document.addEventListener('keydown', function (e) { if (e.key === 'F5') { e.preventDefault(); run(); } if (e.key === 'F6') { e.preventDefault(); build('build'); } if (e.key === 'F7') { e.preventDefault(); build('check'); } });
    Bridge.on('ideTree', function (d) { root = d.root; $('projLabel').textContent = 'Project: ' + d.name; $('projName').textContent = d.name; $('projName').title = d.root; nodes = d.nodes; renderTree(); });
    Bridge.on('ideFile', function (d) { openDoc(d.path, d.text); });
    Bridge.on('ideSaved', function (d) { if (docs[d.path]) { docs[d.path].dirty = false; renderTabs(); } });
    Bridge.on('ideClosed', function (d) { closeDoc(d.path, true); });
    Bridge.on('ideBuild', onBuild);
    Bridge.on('ideRunOut', function (d) { var o = $('o-run'); o.textContent += d.text; o.scrollTop = o.scrollHeight; });
    Bridge.on('ideRunState', function (d) { running = d.running; var b = $('runState'); b.textContent = d.running ? 'running' : (d.exitCode != null ? 'exited (' + d.exitCode + ')' : 'idle'); b.className = 'badge ' + (d.running ? 'ok' : (d.exitCode ? 'bad' : '')); $('bStop').disabled = !d.running;
      if (d.running) showOut('run'); });
    Bridge.on('ideProject', function (d) { Object.keys(docs).forEach(function (p) { closeDoc(p, true); }); $('o-build').textContent = ''; $('o-run').textContent = ''; setProblems([]); });
    $('bStop').disabled = true;
  }

  function renderTree() {
    var t = $('tree'); t.innerHTML = '';
    nodes.forEach(function (n) {
      var d = document.createElement('div'); d.className = 'node ' + n.type + (selNode === n.path ? ' sel' : ''); d.style.setProperty('--d', n.depth);
      d.innerHTML = '<span class="ic">' + (n.type === 'dir' ? '▸' : '▫') + '</span>' + esc(base(n.path));
      d.onclick = function () { selNode = n.path; if (n.type === 'file') send('open', { path: n.path }); renderTree(); };
      d.ondblclick = function () { if (n.type === 'file') send('open', { path: n.path }); };
      d.oncontextmenu = function (e) { e.preventDefault(); selNode = n.path; ctx(n); };
      t.appendChild(d);
    });
  }
  function ctx(n) {
    ask('Rename / delete', n.path, 'Edit the path to rename, or clear the field and press OK to delete "' + n.path + '".').then(function (v) {
      if (v === null) return;
      if (v === '') { confirmBox('Delete', 'Delete "' + n.path + '"? This cannot be undone.').then(function (ok) { if (ok) send('delete', { path: n.path }); }); }
      else if (v !== n.path) send('rename', { from: n.path, to: v });
    });
  }
  function newNode(kind) {
    var dir = ''; if (selNode) { var n = nodes.filter(function (x) { return x.path === selNode; })[0]; dir = n ? (n.type === 'dir' ? n.path + '/' : n.path.split('/').slice(0, -1).join('/') + (n.path.indexOf('/') >= 0 ? '/' : '')) : ''; }
    ask(kind === 'file' ? 'New file' : 'New folder', dir + (kind === 'file' ? 'newfile.cpp' : 'newfolder'), 'Path relative to the project root:').then(function (p) { if (p) send('new', { kind: kind, path: p }); });
  }
  function renderTabs() {
    var t = $('openTabs'); t.innerHTML = '';
    order.forEach(function (p) {
      var d = document.createElement('div'); d.className = 'otabf' + (p === current ? ' active' : '') + (docs[p].dirty ? ' dirty' : ''); d.textContent = base(p);
      d.title = p; var x = document.createElement('span'); x.className = 'x'; x.textContent = '✕';
      x.onclick = function (e) { e.stopPropagation(); closeDoc(p); }; d.appendChild(x); d.onclick = function () { switchTo(p); }; t.appendChild(d);
    });
  }
  function openDoc(path, text) {
    if (!docs[path]) { docs[path] = { doc: CodeMirror.Doc(text, modeFor(path)), dirty: false }; order.push(path); }
    else if (!docs[path].dirty) docs[path].doc.setValue(text);
    switchTo(path);
  }
  function switchTo(p) {
    current = p; previewOn = false; $('preview').classList.add('hidden'); cm.swapDoc(docs[p].doc); cm.setOption('mode', modeFor(p)); renderTabs(); applyMarkers(); cm.focus();
  }
  function closeDoc(p, force) {
    var go = function () {
      delete docs[p]; order = order.filter(function (x) { return x !== p; });
      if (current === p) { current = order.length ? order[order.length - 1] : null; if (current) switchTo(current); else { cm.swapDoc(CodeMirror.Doc('', 'text/plain')); } }
      renderTabs();
    };
    if (!force && docs[p] && docs[p].dirty) confirmBox('Unsaved changes', 'Close "' + base(p) + '" without saving?').then(function (ok) { if (ok) go(); }); else go();
  }
  function save() { if (current && docs[current]) send('save', { path: current, text: docs[current].doc.getValue() }); }
  function saveAll() { order.forEach(function (p) { if (docs[p].dirty) send('save', { path: p, text: docs[p].doc.getValue() }); }); }
  function build(kind) { openDock(); saveAll(); clearMarkers(); showOut('build'); $('o-build').textContent = kind === 'check' ? 'Checking syntax...\n' : 'Building...\n'; send(kind); }
  function run() { openDock(); saveAll(); clearMarkers(); $('o-run').textContent = ''; showOut('build'); $('o-build').textContent = 'Building...\n'; send('run'); }
  function showOut(o) {
    document.querySelectorAll('.otab[data-o]').forEach(function (b) { b.classList.toggle('active', b.dataset.o === o); });
    ['build', 'problems', 'run'].forEach(function (k) { $('o-' + k).classList.toggle('active', k === o); });
  }
  function colorize(log) {
    return esc(log).split('\n').map(function (l) {
      if (/: (fatal )?error:/.test(l) || /\*\*\* /.test(l) || /^Build FAILED/.test(l)) return '<span class="err">' + l + '</span>';
      if (/: warning:/.test(l)) return '<span class="warn">' + l + '</span>';
      if (/^Build succeeded|^Check passed|^Download/.test(l)) return '<span class="okk">' + l + '</span>'; return l;
    }).join('\n');
  }
  function onBuild(d) { $('o-build').innerHTML = colorize(d.log); setProblems(d.problems || []); if (!d.ok) showOut((d.problems || []).length ? 'problems' : 'build'); else showOut('build'); }
  function setProblems(list) {
    probs = list; var el = $('o-problems'); el.innerHTML = '';
    list.forEach(function (p) {
      var d = document.createElement('div'); d.className = 'prob'; d.innerHTML = '<span class="' + (p.sev === 'error' ? 'err' : 'warn') + '">' + (p.sev === 'error' ? '✖' : '⚠') + '</span> ' + esc(p.msg) + ' <span class="loc">' + esc(p.file) + ':' + p.line + ':' + p.col + '</span>';
      d.onclick = function () { gotoProblem(p); }; el.appendChild(d);
    });
    var c = $('probCount'); c.textContent = list.length; c.className = 'count' + (list.length ? '' : ' zero');
    applyMarkers();
  }
  function gotoProblem(p) {
    if (!docs[p.file]) { send('open', { path: p.file }); setTimeout(function () { gotoProblem(p); }, 250); return; }
    switchTo(p.file); cm.setCursor({ line: Math.max(0, p.line - 1), ch: Math.max(0, p.col - 1) }); cm.focus();
  }
  function clearMarkers() { Object.keys(markers).forEach(function (f) { (markers[f] || []).forEach(function (m) { try { m.doc.removeLineClass(m.line, 'background', m.cls); m.doc.setGutterMarker(m.line, 'probGutter', null); } catch (e) { } }); }); markers = {}; }
  function applyMarkers() {
    clearMarkers();
    probs.forEach(function (p) {
      if (!docs[p.file]) return; var doc = docs[p.file].doc, ln = Math.min(Math.max(0, p.line - 1), doc.lineCount() - 1), cls = p.sev === 'error' ? 'cm-lineerr' : 'cm-linewarn';
      doc.addLineClass(ln, 'background', cls); var g = document.createElement('span'); g.className = p.sev === 'error' ? 'gutterErr' : 'gutterWarn'; g.textContent = '●'; g.title = p.msg; doc.setGutterMarker(ln, 'probGutter', g);
      (markers[p.file] = markers[p.file] || []).push({ doc: doc, line: ln, cls: cls });
    });
  }
  function md(src) {
    var out = [], lines = src.split(/\r?\n/), i = 0, inCode = false, list = null;
    function inline(s) { return esc(s).replace(/`([^`]+)`/g, '<code>$1</code>').replace(/\*\*([^*]+)\*\*/g, '<b>$1</b>').replace(/\*([^*]+)\*/g, '<i>$1</i>').replace(/\[([^\]]+)\]\(([^)]+)\)/g, '<span style="color:#4aa3ff">$1</span>'); }
    function endList() { if (list) { out.push('</' + list + '>'); list = null; } }
    for (; i < lines.length; i++) {
      var l = lines[i];
      if (/^```/.test(l)) { endList(); out.push(inCode ? '</code></pre>' : '<pre><code>'); inCode = !inCode; continue; }
      if (inCode) { out.push(esc(l) + '\n'); continue; }
      var m;
      if ((m = /^(#{1,4})\s+(.*)$/.exec(l))) { endList(); out.push('<h' + m[1].length + '>' + inline(m[2]) + '</h' + m[1].length + '>'); }
      else if ((m = /^\s*[-*]\s+(.*)$/.exec(l))) { if (list !== 'ul') { endList(); out.push('<ul>'); list = 'ul'; } out.push('<li>' + inline(m[1]) + '</li>'); }
      else if ((m = /^\s*\d+[.)]\s+(.*)$/.exec(l))) { if (list !== 'ol') { endList(); out.push('<ol>'); list = 'ol'; } out.push('<li>' + inline(m[1]) + '</li>'); }
      else if (/^>\s?/.test(l)) { endList(); out.push('<blockquote>' + inline(l.replace(/^>\s?/, '')) + '</blockquote>'); }
      else if (/^---+$/.test(l)) { endList(); out.push('<hr>'); }
      else if (l.trim() === '') { endList(); }
      else { endList(); out.push('<p>' + inline(l) + '</p>'); }
    }
    endList(); return out.join('\n');
  }
  function togglePreview() {
    if (!current || !/\.md$/i.test(current)) { var rd = nodes.filter(function (n) { return /(^|\/)README\.md$/i.test(n.path); })[0]; if (rd) { send('open', { path: rd.path }); setTimeout(togglePreview, 300); } return; }
    previewOn = !previewOn; $('preview').classList.toggle('hidden', !previewOn); if (previewOn) $('preview').innerHTML = md(docs[current].doc.getValue());
  }
  function refresh() { if (cm) cm.refresh(); }
  function openPath(p) { send('open', { path: p }); }
  function insert(t) { if (cm) { cm.replaceSelection(t); cm.focus(); } }
  function openDock() { if (window.Layout) { Layout.state().hide.dock = false; Layout.apply(); } else { document.body.classList.remove('dock-collapsed'); } }
  return { openPath: openPath, insert: insert, openDock: openDock, init: init, refresh: refresh, toast: toast, requestList: function () { send('list'); }, md: md };
})();
