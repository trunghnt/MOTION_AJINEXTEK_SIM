/* 3-D scenes of the mechanical systems b (gantry), c (rotary table + pick-up), d (rotary table + SCARA).
   Scene units: 1 unit = 10 mm.  Scene axes: x = machine X, z = machine Y (depth), y = height.  Update functions receive
   the simulator snapshot (snap.ext = machine data, snap.axes = per-axis summary). */
(function () {
  var D2R = Math.PI / 180;

  // ======================================================================= b. GANTRY XYZ
  (function () {
    var G = {};
    Scene3D.register('gantry', {
      cam: { pos: [24, 32, 66], target: [20, 3, 15] },
      build: function (c) {
        var M = c.M, box = c.box, cyl = c.cyl, cylY = c.cylY, T = c.THREE;
        G = {};
        box(54, 1.2, 40, M.aluDark, 20, -0.6, 15);                                   // machine bed
        box(50, 0.15, 36, M.bed, 20, 0.08, 15);                                      // work table
        box(52, 0.8, 1.2, M.alu, 20, 0.4, -4); box(52, 0.8, 1.2, M.alu, 20, 0.4, 34);   // X rails (front / back)
        // bridge (moves along X); the two feet follow X and X2 separately so a gantry skew is visible
        G.bridge = new T.Group(); c.scene.add(G.bridge);
        G.footA = new T.Group(); G.footB = new T.Group(); c.scene.add(G.footA); c.scene.add(G.footB);
        box(3, 9, 3, M.black, 0, 4.5, 0, G.footA); box(3.6, 0.8, 3.6, M.alu, 0, 0.6, 0, G.footA);
        box(3, 9, 3, M.black, 0, 4.5, 0, G.footB); box(3.6, 0.8, 3.6, M.alu, 0, 0.6, 0, G.footB);
        G.beam = box(3, 2.4, 40, M.alu, 0, 10.2, 15, G.bridge);                       // Y beam (spans z = -5 .. 35)
        box(3.2, 0.3, 40, M.blue, 0, 11.5, 15, G.bridge);
        // Y carriage + Z column
        G.carriage = new T.Group(); G.bridge.add(G.carriage);
        box(4.4, 3.4, 5, M.black, 0, 10.2, 0, G.carriage);
        G.zcol = new T.Group(); G.carriage.add(G.zcol);                                // moves with Z (tip at y = z)
        box(1.8, 9, 1.8, M.alu, 0, 5.2, 0, G.zcol); box(0.9, 0.9, 2.6, M.blue, 0, 9.4, 0, G.zcol);
        G.nozzle = cylY(0.25, 1.4, M.steel, 0, 0.9, 0, G.zcol, 20);                    // glue nozzle / probe tip
        G.probe = cylY(0.12, 1.2, M.chrome, 0.7, 0.8, 0, G.zcol, 16);
        G.laserHead = cylY(0.45, 1.6, M.motor, -0.8, 1.4, 0, G.zcol, 24);
        G.beamMat = new T.MeshBasicMaterial({ color: 0xff2020, transparent: true, opacity: 0.0 });
        G.beamMesh = new T.Mesh(new T.CylinderGeometry(0.05, 0.05, 6, 8), G.beamMat); G.beamMesh.position.set(-0.8, -1.6, 0); G.zcol.add(G.beamMesh);
        // glass (tilt shown 8x)
        G.glass = new T.Group(); c.scene.add(G.glass); G.glassMesh = box(15, 0.2, 7, M.chrome, 0, 0.2, 0, G.glass);
        G.glassMesh.material = new T.MeshStandardMaterial({ color: 0x9fc3e6, metalness: 0.2, roughness: 0.15, transparent: true, opacity: 0.75, envMapIntensity: 0.6 });
        // trail points
        G.maxN = 30000;
        function pts(color, size) {
          var g = new T.BufferGeometry(); g.setAttribute('position', new T.BufferAttribute(new Float32Array(G.maxN * 3), 3)); g.setDrawRange(0, 0);
          var p = new T.Points(g, new T.PointsMaterial({ color: color, size: size, sizeAttenuation: true })); p.frustumCulled = false; c.scene.add(p); return { geo: g, pts: p, n: 0 };
        }
        G.glue = pts(0xe08a00, 0.28); G.laser = pts(0xd02020, 0.22);
        // sensors / labels
        c.label('0', 0, 0.5, -6.2, 0.7); c.label('400 mm', 40, 0.5, -6.2, 0.7);
        G.crashLabel = c.label('COLLISION', 20, 8, 15, 2.2); G.crashLabel.visible = false;
      },
      addTrail: function (kind, rows) {
        var t = G[kind]; if (!t || !rows || !rows.length) return; var a = t.geo.attributes.position;
        rows.forEach(function (r) { if (t.n >= G.maxN) return; a.setXYZ(t.n++, r[0] * 0.1, (r[2]) * 0.1 + 0.32, r[1] * 0.1); });
        a.needsUpdate = true; t.geo.setDrawRange(0, t.n);
      },
      clearTrail: function () { ['glue', 'laser'].forEach(function (k) { if (G[k]) { G[k].n = 0; G[k].geo.setDrawRange(0, 0); } }); },
      update: function (snap) {
        if (!snap || !snap.ext || snap.machine !== 'gantry') return null;
        var e = snap.ext, x = e.x * 0.1, y = e.y * 0.1, z = e.z * 0.1;
        G.bridge.position.x = x; G.carriage.position.z = y;
        G.footA.position.set(x, 0, -4); G.footB.position.set(e.x2 * 0.1, 0, 34);
        G.beam.position.z = 15;
        G.zcol.position.y = z - 0.2;
        G.glass.position.set(20, 0, 15); G.glass.rotation.set(e.tilt[1] * 8 * D2R, 0, -e.tilt[0] * 8 * D2R);
        G.nozzle.material.emissive.setHex(e.valve ? 0xe08a00 : 0x000000); G.nozzle.material.emissiveIntensity = e.valve ? 1.5 : 0;
        G.probe.material.emissive.setHex(e.probe ? 0x20ff80 : 0x000000); G.probe.material.emissiveIntensity = e.probe ? 2 : 0;
        G.beamMat.opacity = e.laser ? 0.9 : 0;
        G.crashLabel.visible = !!e.crash;
        return x;
      }
    });
  })();

  // ======================================================================= c. ROTARY TABLE + PICK-UP
  // Table top (disc) is at world y = 2.2, pieces stand on it (2.35 .. 4.85).  The Z slide is a column OUTSIDE the table (x = 14.5)
  // whose carriage carries a horizontal arm; the gripper hangs under the arm end above station 0 (x = 8).  Finger bottom = 2.2 + z/10.
  (function () {
    var G = {};
    Scene3D.register('pickup', {
      cam: { pos: [18, 24, 34], target: [5, 4, 0] },
      build: function (c) {
        var M = c.M, box = c.box, cylY = c.cylY, T = c.THREE;
        G = { pieces: [] };
        box(40, 1.0, 30, M.aluDark, 6, -0.5, 0); box(10, 1.2, 8, M.black, 0, 0.6, 0);
        // rotary table
        G.table = new T.Group(); c.scene.add(G.table); G.table.position.y = 1.2;
        cylY(10.5, 1.0, M.alu, 0, 0.5, 0, G.table, 64); cylY(10.6, 0.15, M.blue, 0, 1.05, 0, G.table, 64);
        for (var k = 0; k < 6; k++) {
          var a = k * 60 * D2R, px = 8 * Math.cos(a), pz = -8 * Math.sin(a);
          cylY(1.8, 0.12, M.black, px, 1.1, pz, G.table, 32);                         // station pad
          G.pieces.push(cylY(1.0, 2.5, M.obj, px, 2.4, pz, G.table, 28));
        }
        // fixed Z column outside the table (x from 13.3 to 15.7) with a guide rail on its front face
        box(2.4, 20, 2.8, M.black, 14.5, 10, 0); box(0.5, 18, 1.2, M.steel, 13.0, 10, 0); box(3.4, 0.8, 3.8, M.alu, 14.5, 20.4, 0);
        // moving carriage: local origin = gripper axis at finger-bottom level
        G.zs = new T.Group(); c.scene.add(G.zs);
        box(1.6, 3.0, 3.0, M.alu, 6.5, 4.4, 0, G.zs);                                // carriage block on the column
        box(6.6, 1.0, 1.8, M.aluDark, 3.2, 4.4, 0, G.zs);                            // horizontal arm
        box(1.6, 1.4, 3.2, M.motor, 0, 2.9, 0, G.zs);                                // gripper body
        G.fingerA = box(0.3, 2.0, 0.5, M.chrome, 0, 1.0, 1.0, G.zs); G.fingerB = box(0.3, 2.0, 0.5, M.chrome, 0, 1.0, -1.0, G.zs);
        G.held = cylY(1.0, 2.5, M.obj, 0, 0.9, 0, G.zs, 28); G.held.visible = false;
        G.crashLabel = c.label('COLLISION', 4, 14, 0, 2.2); G.crashLabel.visible = false;
      },
      update: function (snap) {
        if (!snap || !snap.ext || snap.machine !== 'pickup') return null;
        var e = snap.ext;
        G.table.rotation.y = e.angle * D2R;
        for (var k = 0; k < 6; k++) G.pieces[k].visible = !!e.pieceAt[k];
        G.zs.position.set(8, 2.2 + e.z * 0.1, 0);                                     // finger bottom height
        var g = e.grip ? 0.55 : 1.15; G.fingerA.position.z = g; G.fingerB.position.z = -g;
        G.held.visible = !!e.held; G.crashLabel.visible = !!e.crash;
        return 4;
      }
    });
  })();

  // ======================================================================= d. ROTARY TABLE + SCARA
  // Arm height 13.9 (pedestal 12 + joint).  The Z quill slides through the end of link 2; the hand hangs under it:
  // finger bottom = 1.0 + z/10 (table top 0.9).  The rod between arm and hand is stretched every frame so it never floats.
  (function () {
    var G = {}, ARM = 13.9;
    Scene3D.register('scara', {
      cam: { pos: [38, 38, 34], target: [18, 5, 0] },
      build: function (c) {
        var M = c.M, box = c.box, cylY = c.cylY, T = c.THREE;
        G = { pieces: [], trayP: [] };
        box(60, 1.0, 44, M.aluDark, 18, -0.5, 0);
        cylY(3.2, 12, M.black, 0, 6, 0); cylY(2.4, 0.4, M.blue, 0, 12.2, 0);            // robot pedestal
        G.j1 = new T.Group(); G.j1.position.y = 12.4; c.scene.add(G.j1);
        box(20, 1.4, 2.6, M.alu, 10, 0.7, 0, G.j1); cylY(1.6, 1.8, M.steel, 0, 0.9, 0, G.j1, 32);   // link 1 (200 mm)
        G.j2 = new T.Group(); G.j2.position.set(20, 1.5, 0); G.j1.add(G.j2);
        box(15, 1.2, 2.2, M.aluDark, 7.5, 0.5, 0, G.j2); cylY(1.4, 1.6, M.steel, 0, 0.5, 0, G.j2, 32);  // link 2 (150 mm)
        G.tip = new T.Group(); G.tip.position.set(15, 0, 0); G.j2.add(G.tip);             // tip frame: local y = 0 at the arm centre line
        cylY(0.9, 1.4, M.black, 0, 0.1, 0, G.tip, 24);                                      // Z housing on the arm end
        G.quill = cylY(0.35, 1, M.chrome, 0, -3, 0, G.tip, 20);                             // rod (scaled every frame)
        G.hand = new T.Group(); G.tip.add(G.hand);
        box(1.4, 1.0, 1.4, M.motor, 0, 2.9, 0, G.hand);                                     // hand body (J4 rotates it)
        G.fa = box(0.25, 2.0, 0.4, M.steel, 0.5, 1.0, 0, G.hand); G.fb = box(0.25, 2.0, 0.4, M.steel, -0.5, 1.0, 0, G.hand);
        G.held = cylY(1.0, 2.5, M.obj, 0, 0.9, 0, G.hand, 28); G.held.visible = false;
        // rotary table centre (200,-100) mm -> scene (20, 0, -10)
        G.table = new T.Group(); G.table.position.set(20, 0, -10); c.scene.add(G.table);
        cylY(7.2, 0.8, M.alu, 0, 0.4, 0, G.table, 64); cylY(7.3, 0.12, M.blue, 0, 0.85, 0, G.table, 64);
        for (var k = 0; k < 6; k++) {
          var a = k * 60 * D2R, px = 6 * Math.cos(a), pz = 6 * Math.sin(a);            // machine y = scene z; angle from +x towards +z
          cylY(1.5, 0.1, M.black, px, 0.9, pz, G.table, 28); G.pieces.push(cylY(1.0, 2.5, M.obj, px, 2.2, pz, G.table, 28));
        }
        // tray 3 x 2: cell (r, c) centre (21 + 4c, 10 + 4r) units
        box(14, 0.6, 10, M.bed, 25, 0.3, 14);
        for (var r = 0; r < 2; r++) for (var cc = 0; cc < 3; cc++) {
          var tx = 21 + 4 * cc, tz = 10 + 4 * r; box(3.2, 0.12, 3.2, M.black, tx, 0.62, tz);
          var pp = cylY(1.0, 2.5, M.obj, tx, 1.9, tz, c.scene, 28); pp.visible = false; G.trayP.push(pp);
        }
        G.crashLabel = c.label('REACH ERROR', 18, 16, 0, 2); G.crashLabel.visible = false;
      },
      update: function (snap) {
        if (!snap || !snap.ext || snap.machine !== 'scara') return null;
        var e = snap.ext;
        G.j1.rotation.y = -e.th1 * D2R; G.j2.rotation.y = -e.th2 * D2R; G.hand.rotation.y = -e.th4 * D2R;
        var handY = 1.0 + e.z * 0.1 - ARM;                                              // finger-bottom level in tip coordinates
        G.hand.position.y = handY;
        var top = 0.4, bottom = handY + 3.4, len = Math.max(0.05, top - bottom);        // rod from the arm down to the hand body
        G.quill.scale.y = len; G.quill.position.y = (top + bottom) / 2;
        G.table.rotation.y = -e.angle * D2R;
        for (var k = 0; k < 6; k++) G.pieces[k].visible = !!e.pieceAt[k];
        for (var r = 0; r < 2; r++) for (var cc = 0; cc < 3; cc++) G.trayP[r * 3 + cc].visible = !!e.tray[r][cc];
        var g = e.grip ? 0.3 : 0.7; G.fa.position.x = g; G.fb.position.x = -g; G.held.visible = !!e.held;
        var reach = Math.hypot(e.tip[0], e.tip[1]); G.crashLabel.visible = reach > e.L[0] + e.L[1] + 1;
        return 18;
      }
    });
  })();
})();
