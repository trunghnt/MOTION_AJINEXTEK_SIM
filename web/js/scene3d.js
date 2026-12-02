/* 3-D model of the single ball-screw axis (procedural, Three.js r147). 1 scene unit = 10 mm. */
var Scene3D = (function () {
  var U = 0.1;                                   // mm -> scene units
  var renderer, scene, camera, controls, canvas, host;
  var screwGroup, couplingGroup, carriage, pusher, objMesh, ledMat = {}, cfg = { lead_mm: 10, stroke_mm: 500, obj_w_mm: 50, lim_neg_mm: 5, lim_pos_mm: 495, home_a_mm: 100, home_b_mm: 120 };
  var state = { s: 250, obj: 300 }, follow = false, built = false, bumpers = [];
  var M = {}, machines = {}, cur = null, curId = '', snap = null, camPreset = { pos: [22, 34, 62], target: [18, 3, 4] };

  function mats() {
    M.alu = new THREE.MeshStandardMaterial({ color: 0xc9ced6, metalness: 0.85, roughness: 0.38 });
    M.aluDark = new THREE.MeshStandardMaterial({ color: 0x8e96a3, metalness: 0.85, roughness: 0.45 });
    M.black = new THREE.MeshStandardMaterial({ color: 0x1c2027, metalness: 0.55, roughness: 0.5 });
    M.steel = new THREE.MeshStandardMaterial({ color: 0xdfe3ea, metalness: 1.0, roughness: 0.22 });
    M.chrome = new THREE.MeshStandardMaterial({ color: 0xf2f4f8, metalness: 1.0, roughness: 0.12 });
    M.motor = new THREE.MeshStandardMaterial({ color: 0x2b313b, metalness: 0.6, roughness: 0.42 });
    M.blue = new THREE.MeshStandardMaterial({ color: 0x2f7fd4, metalness: 0.5, roughness: 0.35 });
    M.obj = new THREE.MeshStandardMaterial({ color: 0xd98c3a, metalness: 0.05, roughness: 0.65 });
    M.bed = new THREE.MeshStandardMaterial({ color: 0x3a424f, metalness: 0.4, roughness: 0.6 });
    M.rubber = new THREE.MeshStandardMaterial({ color: 0x15171b, metalness: 0.0, roughness: 0.9 });
    M.zone = new THREE.MeshStandardMaterial({ color: 0x2aa876, metalness: 0.1, roughness: 0.6, transparent: true, opacity: 0.55 });
    var low = { black: 0.25, motor: 0.35, obj: 0.12, bed: 0.12, rubber: 0.08, zone: 0.1, blue: 0.4 };
    Object.keys(M).forEach(function (k) { M[k].envMapIntensity = low[k] !== undefined ? low[k] : 0.7; });
  }
  function box(w, h, d, m, x, y, z, parent) {
    var o = new THREE.Mesh(new THREE.BoxGeometry(w, h, d), m); o.position.set(x, y, z);
    o.castShadow = true; o.receiveShadow = true; (parent || scene).add(o); return o;
  }
  function cyl(r, len, m, x, y, z, parent, seg) {         // cylinder along +x
    var o = new THREE.Mesh(new THREE.CylinderGeometry(r, r, len, seg || 48), m);
    o.rotation.z = Math.PI / 2; o.position.set(x, y, z); o.castShadow = true; o.receiveShadow = true; (parent || scene).add(o); return o;
  }
  function label(text, x, y, z, sc) {
    var c = document.createElement('canvas'); c.width = 256; c.height = 64;
    var g = c.getContext('2d'); g.font = 'bold 34px Segoe UI, Arial'; g.fillStyle = '#1f2733'; g.textAlign = 'center'; g.textBaseline = 'middle'; g.fillText(text, 128, 34);
    var t = new THREE.CanvasTexture(c); var sp = new THREE.Sprite(new THREE.SpriteMaterial({ map: t, transparent: true, depthWrite: false }));
    sp.position.set(x, y, z); sp.scale.set(4 * (sc || 1), 1 * (sc || 1), 1); scene.add(sp); return sp;
  }
  function led(x, y, z, key) {
    var m = new THREE.MeshStandardMaterial({ color: 0x222831, emissive: 0x000000, roughness: 0.3 });
    var o = new THREE.Mesh(new THREE.SphereGeometry(0.28, 20, 14), m); o.position.set(x, y, z); scene.add(o); ledMat[key] = m; return o;
  }
  function envMap() {
    var es = new THREE.Scene();
    var geo = new THREE.SphereGeometry(50, 32, 16), col = [], pos = geo.attributes.position;
    var top = new THREE.Color(0xc2d6ff), mid = new THREE.Color(0x7d889a), bot = new THREE.Color(0x1b1e24);
    for (var i = 0; i < pos.count; i++) {
      var t = pos.getY(i) / 50, c = t > 0 ? mid.clone().lerp(top, t) : mid.clone().lerp(bot, -t); col.push(c.r, c.g, c.b);
    }
    geo.setAttribute('color', new THREE.Float32BufferAttribute(col, 3));
    es.add(new THREE.Mesh(geo, new THREE.MeshBasicMaterial({ vertexColors: true, side: THREE.BackSide })));
    [[0, 40, 0, 40, 2, 40], [-45, 15, 0, 2, 25, 40], [45, 12, 10, 2, 20, 30]].forEach(function (a) {
      var b = new THREE.Mesh(new THREE.BoxGeometry(a[3], a[4], a[5]), new THREE.MeshBasicMaterial({ color: 0xffffff })); b.position.set(a[0], a[1], a[2]); es.add(b);
    });
    var pm = new THREE.PMREMGenerator(renderer); var tex = pm.fromScene(es, 0.02).texture; pm.dispose(); return tex;
  }

  function buildScrew() {
    var S = cfg.stroke_mm * U, lead = cfg.lead_mm * U;
    // base frame (aluminium extrusion look)
    var x0 = -28, x1 = S + 14;
    box(x1 - x0, 1.4, 15, M.aluDark, (x0 + x1) / 2, 0.7, 0);
    for (var i = -2; i <= 2; i++) box(x1 - x0 - 0.4, 0.12, 0.35, M.black, (x0 + x1) / 2, 1.42, i * 2.8);   // T-slots
    // rails
    [-4.2, 4.2].forEach(function (z) {
      box(S + 17, 0.8, 1.0, M.steel, S / 2 - 4.5, 1.8, z);
      box(S + 17, 0.18, 0.5, M.chrome, S / 2 - 4.5, 2.24, z);
    });
    // fixed-end block + motor
    box(2.6, 4.4, 8, M.black, -13.8, 3.6, 0);
    box(0.5, 6.4, 6.4, M.blue, -15.4, 3.2, 0);                         // flange adapter
    var mot = new THREE.Group(); mot.position.set(-15.4, 3.2, 0); scene.add(mot);
    cyl(3.0, 9.5, M.motor, -4.75, 0, 0, mot, 64).position.set(-4.75, 0, 0);
    cyl(3.15, 0.5, M.blue, -0.6, 0, 0, mot, 64).position.set(-0.6, 0, 0);
    cyl(3.15, 0.5, M.blue, -9.2, 0, 0, mot, 64).position.set(-9.2, 0, 0);
    box(1.4, 1.4, 1.4, M.black, -6.0, 3.3, 0, mot);                    // connector
    cyl(2.0, 1.0, M.black, -10.2, 0, 0, mot, 32).position.set(-10.2, 0, 0);
    // coupling
    couplingGroup = new THREE.Group(); couplingGroup.position.set(-12.3, 3.2, 0); scene.add(couplingGroup);
    cyl(1.45, 3.2, M.alu, 1.1, 0, 0, couplingGroup, 48);
    box(0.3, 3.1, 0.55, M.black, 1.1, 0, 0, couplingGroup).visible = true;
    // floating-end block
    box(2.2, 4.4, 8, M.black, S + 3.2, 3.6, 0);
    box(0.5, 2.6, 2.6, M.alu, S + 1.9, 3.2, 0);
    // ball screw with helical thread
    screwGroup = new THREE.Group(); screwGroup.position.set(0, 3.2, 0); scene.add(screwGroup);
    var L = S + 4 + 12.3 - 1.0, cx = (-11.0 + S + 3) / 2;
    cyl(0.78, L, M.steel, cx, 0, 0, screwGroup, 40);
    var pts = [], turns = L / lead, n = Math.floor(turns * 18);
    for (var k = 0; k <= n; k++) { var t = k / n, a = t * turns * 2 * Math.PI; pts.push(new THREE.Vector3(-11.0 + t * L, 0.86 * Math.sin(a), 0.86 * Math.cos(a))); }
    var thread = new THREE.Mesh(new THREE.TubeGeometry(new THREE.CatmullRomCurve3(pts), n, 0.2, 6, false), M.chrome);
    thread.castShadow = true; screwGroup.add(thread);
    // carriage (moves with s; pusher face at x = s)
    carriage = new THREE.Group(); scene.add(carriage);
    box(10.8, 1.3, 12.2, M.black, -6.6, 5.0, 0, carriage);                 // table
    box(10.8, 0.12, 12.2, M.blue, -6.6, 5.7, 0, carriage);                 // anodised cover strip
    [-4.2, 4.2].forEach(function (z) { box(6.2, 2.6, 1.8, M.black, -7.0, 3.0, z, carriage); box(6.4, 0.5, 2.0, M.alu, -7.0, 4.3, z, carriage); });
    cyl(1.6, 4.4, M.alu, -5.8, 3.2, 0, carriage, 40);                      // nut housing
    box(4.4, 1.6, 3.4, M.aluDark, -5.8, 4.1, 0, carriage);
    box(9.2, 1.2, 2.6, M.black, -5.7, 5.0, 6.6, carriage);                  // pusher arm
    box(1.2, 5.0, 4.4, M.alu, -0.6, 4.0, 10.0, carriage);                   // pusher plate (face at x = 0)
    box(0.15, 4.2, 3.6, M.rubber, 0.05, 4.0, 10.0, carriage);               // rubber pad
    pusher = carriage;
    // object bed + object
    box(S + 22, 0.5, 5.8, M.bed, (x0 + x1) / 2 + 8, 1.65, 10.0);
    box(S + 22, 0.7, 0.4, M.alu, (x0 + x1) / 2 + 8, 2.0, 7.0); box(S + 22, 0.7, 0.4, M.alu, (x0 + x1) / 2 + 8, 2.0, 13.0);
    box(1.2, 3.6, 5.8, M.black, S + 10.9, 3.5, 10.0);                       // end wall
    objMesh = box(cfg.obj_w_mm * U, 4.0, 3.6, M.obj, 0, 4.2, 10.0);
    // sensors + ruler
    var zS = -7.4;
    box(0.9, 0.9, 0.9, M.black, cfg.lim_neg_mm * U, 1.9, zS); led(cfg.lim_neg_mm * U, 2.55, zS, 'limNeg'); label('-LIM', cfg.lim_neg_mm * U, 3.8, zS, 0.8);
    box(0.9, 0.9, 0.9, M.black, cfg.lim_pos_mm * U, 1.9, zS); led(cfg.lim_pos_mm * U, 2.55, zS, 'limPos'); label('+LIM', cfg.lim_pos_mm * U, 3.8, zS, 0.8);
    var hx = (cfg.home_a_mm + cfg.home_b_mm) / 2 * U, hw = (cfg.home_b_mm - cfg.home_a_mm) * U;
    box(hw, 0.12, 1.2, M.zone, hx, 1.46, zS); box(0.9, 0.9, 0.9, M.black, hx, 1.9, zS); led(hx, 2.55, zS, 'home'); label('HOME', hx, 3.8, zS, 0.8);
    for (var mm = 0; mm <= cfg.stroke_mm; mm += 50) {
      box(0.06, 0.12, mm % 100 === 0 ? 1.0 : 0.55, M.steel, mm * U, 1.46, -6.2);
      if (mm % 100 === 0) label(String(mm), mm * U, 0.5, -8.6, 0.8);
    }
    // bumpers
    box(0.5, 2.0, 5, M.rubber, -12.55, 3.0, 0); box(0.5, 2.0, 5, M.rubber, S + 1.2, 3.0, 0);
    built = true;
  }

  function init(c) {
    canvas = c;
    renderer = new THREE.WebGLRenderer({ canvas: canvas, antialias: true, powerPreference: 'high-performance' });
    renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 2));
    renderer.shadowMap.enabled = true; renderer.shadowMap.type = THREE.PCFSoftShadowMap;
    renderer.outputEncoding = THREE.sRGBEncoding; renderer.toneMapping = THREE.ACESFilmicToneMapping; renderer.toneMappingExposure = 1.0;
    scene = new THREE.Scene(); scene.background = new THREE.Color(0xe9eef5); scene.fog = new THREE.Fog(0xe9eef5, 140, 300);
    scene.environment = envMap();
    camera = new THREE.PerspectiveCamera(38, 1, 0.5, 600);
    scene.add(new THREE.HemisphereLight(0xffffff, 0x9aa6b8, 0.6));
    var sun = new THREE.DirectionalLight(0xffffff, 1.5); sun.position.set(40, 70, 45); sun.castShadow = true;
    sun.shadow.mapSize.set(2048, 2048); var sc = sun.shadow.camera; sc.left = -60; sc.right = 60; sc.top = 40; sc.bottom = -40; sc.near = 10; sc.far = 200; sun.shadow.bias = -0.0004;
    scene.add(sun);
    var fill = new THREE.DirectionalLight(0x8fb4ff, 0.6); fill.position.set(-50, 25, -30); scene.add(fill);
    mats(); setMachine('screw');
    camera.position.set(22, 34, 62);
    controls = new THREE.OrbitControls(camera, canvas); controls.target.set(18, 3, 4); controls.enableDamping = true; controls.dampingFactor = 0.08;
    controls.maxPolarAngle = Math.PI * 0.49; controls.minDistance = 8; controls.maxDistance = 200; resetView();
    resize(); new ResizeObserver(resize).observe(canvas.parentElement);
    (function loop() { requestAnimationFrame(loop); draw(); })();
  }
  function resize() {
    var p = canvas.parentElement, w = p.clientWidth, h = p.clientHeight; if (!w || !h) return;
    renderer.setSize(w, h, false); camera.aspect = w / h; camera.updateProjectionMatrix();
  }
  function cylY(r, h, m, x, y, z, parent, seg) {          // vertical cylinder (axis = +y)
    var o = new THREE.Mesh(new THREE.CylinderGeometry(r, r, h, seg || 40), m); o.position.set(x, y, z);
    o.castShadow = true; o.receiveShadow = true; (parent || scene).add(o); return o;
  }
  var core = {
    get THREE() { return THREE; }, get scene() { return scene; }, get M() { return M; }, box: box, cyl: cyl, cylY: cylY, label: label, led: led, U: U,
    clearLeds: function () { ledMat = {}; }, ledMat: function () { return ledMat; }
  };
  function clearScene() {
    for (var i = scene.children.length - 1; i >= 0; i--) {
      var ch = scene.children[i]; if (ch.isLight) continue;
      ch.traverse(function (o) { if (o.geometry) o.geometry.dispose(); if (o.material && o.material.map) o.material.map.dispose(); });
      scene.remove(ch);
    }
    ledMat = {}; built = false;
  }
  function setMachine(id, keepCam) {
    var def = machines[id]; if (!def) return;
    clearScene(); curId = id; cur = def;
    var floor = new THREE.Mesh(new THREE.PlaneGeometry(400, 400), new THREE.MeshStandardMaterial({ color: 0xdfe5ee, roughness: 0.95, metalness: 0.0, envMapIntensity: 0.1 }));
    floor.rotation.x = -Math.PI / 2; floor.position.y = -0.01; floor.receiveShadow = true; scene.add(floor);
    var grid = new THREE.GridHelper(200, 100, 0xb8c2d0, 0xcdd5e0); scene.add(grid);
    def.build(core); built = true;
    if (def.cam) camPreset = def.cam; if (controls && !keepCam) resetView();
  }
  function resetView() { camera.position.set.apply(camera.position, camPreset.pos); controls.target.set.apply(controls.target, camPreset.target); controls.update(); }
  function draw() {
    if (!built || !canvas.parentElement.clientWidth) return;
    var fx = cur && cur.update ? cur.update(snap, core) : null;
    if (follow && fx != null) controls.target.x += (fx - 6 - controls.target.x) * 0.08;
    controls.update(); renderer.render(scene, camera);
  }
  machines.screw = {
    build: function () { buildScrew(); },
    cam: { pos: [22, 34, 62], target: [18, 3, 4] },
    update: function (sn) {
      if (sn) { state.s = sn.sMm; state.obj = sn.objMm; }
      var s = state.s * U; carriage.position.x = s; objMesh.position.x = state.obj * U + cfg.obj_w_mm * U / 2;
      var th = state.s / cfg.lead_mm * 2 * Math.PI; screwGroup.rotation.x = th; couplingGroup.rotation.x = th; return s;
    }
  };
  return {
    init: init, resize: resize, register: function (id, def) { machines[id] = def; }, setMachine: setMachine, core: core,
    setSnap: function (sn) { snap = sn; },
    trail: function (kind, rows) { if (cur && cur.addTrail) cur.addTrail(kind, rows); },
    clearTrail: function () { if (cur && cur.clearTrail) cur.clearTrail(); },
    setState: function (s, o) { state.s = s; state.obj = o; },
    setSensors: function (a) { ['limPos', 'limNeg', 'home'].forEach(function (k) { var m = ledMat[k]; if (!m) return; var on = !!a[k]; m.emissive.setHex(on ? (k === 'home' ? 0x2cff9a : 0xff3030) : 0x000000); m.emissiveIntensity = on ? 2.2 : 0; }); },
    resetView: resetView,
    setFollow: function (f) { follow = f; },
    setCfg: function (c) { var rebuild = JSON.stringify([c.lead_mm, c.stroke_mm, c.obj_w_mm, c.lim_neg_mm, c.lim_pos_mm, c.home_a_mm, c.home_b_mm]) !== JSON.stringify([cfg.lead_mm, cfg.stroke_mm, cfg.obj_w_mm, cfg.lim_neg_mm, cfg.lim_pos_mm, cfg.home_a_mm, cfg.home_b_mm]);
      for (var k in c) cfg[k] = c[k];
      if (rebuild && built && curId === 'screw') { setMachine('screw', true); } }
  };
})();
