# Ajinextek Motion Simulator (MATLAB R2025a) - Architecture

Status: approved by the project owner (decisions D1-D12 below). Language of the UI: English.

## 1. Decisions (all confirmed by the project owner)

| ID | Decision |
|----|----------|
| D1 | User C/C++ code is compiled to an EXE that links an AXL **shim** DLL; the shim forwards every call to MATLAB over TCP (localhost). |
| D2 | Compiler: MinGW-w64 (WinLibs GCC) installed standalone in `tools/mingw64`; invoked directly with `gcc`, not through `mex`. |
| D3 | UI: `uihtml` hosting HTML/JS (Three.js for 3D, CodeMirror for the editor). |
| D4 | Simulation core: pure MATLAB, fixed step driven by a timer (step = 1 ms). |
| D5 | Target: PCI Ajinextek board family, simulated; one physical ball-screw axis; code goes to the simulator only. |
| D6 | Servo motor, default parameters (section 4), editable in the UI. |
| D7 | API coverage: all groups, in three fidelity tiers (section 5). |
| D8 | Packaging: `.mlappinstall` (target machine has MATLAB R2025a). |
| D9 | Simulated time follows wall-clock time; each tick advances exactly one fixed step, with catch-up when the timer is late. |
| D10 | Open-source web libraries are downloaded and pinned for offline use. |
| D11 | 3D model is built procedurally (no CAD input available). |
| D12 | Torque plot comes from the motor model. |

## 2. Layered architecture

```
User C/C++ (IDE)  -- gcc -->  user_prog.exe  -- links -->  axl_shim.dll
                                                                |  TCP 127.0.0.1 (line-delimited JSON)
MATLAB:  tcpserver -> Dispatcher -> VirtualBoard (params/signals/status per axis)
                                      -> TrajectoryGenerator (trapezoid / S-curve)
                                      -> ServoDrive -> Motor -> BallScrew -> Table+Load
         Timer (1 ms step) -> SharedState -> uihtml (3D, plots, status, control panel)
```

Principles: vendor function names/signatures are preserved (code is portable to real hardware by linking the real `AXL.lib`);
the shim is generated from the vendor headers (`tools/gen_shim.py`), never hand-edited; the backend is behind an interface
so a hardware backend could be added later.

## 3. Sources

- Vendor headers: `lib/Ajinextek/AXL/include/c-cpp/*.h` (AXL SDK 5.1.0.3, see `lib/Ajinextek/AXL/README.md`).
- Vendor manuals: `document/*Base_REF_AXL_ENG.pdf`, `document/*AXM_REF_ENG.pdf`.
- README of the SDK states that no virtual board exists and recommends a mock behind an application-owned interface.

## 4. Default physical parameters (engineering defaults, NOT vendor data; editable in UI)

| Parameter | Default |
|-----------|---------|
| Ball-screw lead | 10 mm/rev |
| Stroke | 500 mm |
| Load mass | 5 kg |
| Servo motor | 400 W, 3000 rpm |
| Encoder | 20 bit (1,048,576 counts/rev) |
| Coulomb friction / viscous | 0.1 N / 0.01 N.s/mm |
| Simulation step | 1 ms |

## 5. API fidelity tiers

1. Full simulation: library init, info, motion parameters, signals/levels, status, home search, position/velocity move, override, stop, digital I/O.
2. Accept and store: interrupt, trigger, CRC, MPG, gantry, virtual axis, interpolation (single-axis degenerate cases), analog.
3. Unsupported: hardware-specific modules; returns a documented error code.

## 6. Roadmap

M0 compiler + header compile test; M1 shim generator + TCP + init/info; M2 trajectory + plant; M3 tier-1 functions + tests;
M4 simulator UI; M5 code IDE; M6 tier-2/3; M7 packaging + user guide.

## 7. Version 2 additions (P0-P3, all approved by the project owner)

- `axsim.Machine` abstraction (`+axsim/+machines/{Screw,Gantry,Pickup,Scara}`): per-axis configuration, tooling logic, snapshot for the 3-D scene.
- `axsim.Coord`: interpolation coordinate systems (line, circle, helix, continuous queue) feeding per-tick displacements to the axes
  (`Axis.extDcmd`); gantry / electronic gear / MPG use the same mechanism; trigger engine and CRC in `axsim.Board`.
- Shim generator: array length of interpolation calls = axes of the coordinate system (`axsim_coord_size`).
- Web UI: toolbar and output dock shared by both tabs, machine selector, exercise selector, cheat sheet (data from `tools/extract_cheatsheet.py` + `tools/build_cheatsheet.py`).
- Exercises: `tools/gen_exercises.py` -> `exercises/NN-slug/{meta.json,README.md,src/main.cpp}`.
- Open points: automatic grading (not requested yet), home sequence of the board firmware (the 5-step description of the manual is used), EtherCAT (unsupported, `[ECAT-UVERIFIED]`).
