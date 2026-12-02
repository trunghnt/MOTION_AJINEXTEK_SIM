# Ajinextek Motion Simulator - installation, integration and usage

Target: MATLAB R2025a (Windows x64). Simulates one ball-screw servo axis on a virtual PCI-N804 board and lets you
write, build and run C++ code that uses the Ajinextek AXL/AXM API against it.

## 1. Installation

1. Install `AjinextekSim.mlappinstall` (double-click it in MATLAB's Current Folder, or `matlab.apputil.install('AjinextekSim.mlappinstall')`).
   The app appears in the MATLAB **Apps** tab.
2. C++ compiler (needed only for the *Code IDE*): MinGW-w64 GCC. Choose one:
   - **Portable (used during development):** download a WinLibs x86_64 *posix-seh-ucrt* build
     (https://winlibs.com, https://github.com/brechtsanders/winlibs_mingw), extract it so that `g++.exe` is at
     `<app folder>\tools\mingw64\bin\g++.exe`, or point the environment variable `AXSIM_MINGW` to the extracted `mingw64` folder.
   - **MathWorks Add-On:** *Home > Add-Ons > MATLAB Support for MinGW-w64 C/C++/Fortran Compiler*, then put its `bin` folder on PATH.
   - Any `g++` found on PATH is also accepted.
   Licensing: MATLAB's add-on is free for licensed MATLAB users; WinLibs/MinGW-w64 are open source (GPL with GCC Runtime Library Exception).
   Programs you compile are not covered by the GPL (see the licence files shipped with the toolchain).
3. Allow MATLAB through the firewall if asked: the simulator listens on `127.0.0.1:55200` (loopback only).

## 2. Starting

```matlab
AjinextekSim            % from the installed app folder, or click the app icon
```

Two tabs: **Simulator** and **Code IDE**.

## 3. Simulator tab

- **Left - control panel**: servo on/off, alarm reset, E-STOP input; absolute/relative move, jog, stop, emergency stop, home search;
  limit configuration (A/B contact levels, stop mode, soft limits); motion parameters (Unit/Pulse, profile, jerk, velocity limits);
  home-search parameters; editable mechanics (lead, stroke, masses, friction, servo gains, pushed object ...).
- **Center**: 3-D model (drag to orbit, wheel to zoom, *Follow* tracks the carriage) and plots of position, velocity,
  acceleration and motor torque (last 10 s).
- **Right**: system status (signals, counters, status words of `AxmStatusReadMechanical/Motion/Stop`, home result) and the **API monitor**
  showing the last calls received from your program with the return code and fidelity tier.

Simulated time follows the wall clock (step 1 ms); if MATLAB is busy it catches up (the `lag` counter in the header shows skipped steps).

### Physical model (defaults)

Pulses -> servo drive (P position loop with velocity feed-forward + PI velocity loop, torque limit) -> motor -> ball screw ->
carriage with Coulomb/viscous friction -> pusher -> 2 kg object sliding with friction. Hard stops at both ends. Defaults are listed in
`document/ARCHITECTURE.md` section 4 and in `app/+axsim/Config.m` (values tagged `[ADDED]` are engineering defaults, not vendor data).

## 4. Code IDE tab

- Project tree (right-click a node to rename/delete), tabs, CodeMirror editor (C++ highlighting, brackets, search `Ctrl-F`, comment `Ctrl-/`).
- **Check** (F7) syntax-only compile, **Build** (F6), **Build & Run** (F5) = compile, "download" to the simulated controller and run.
  Errors appear in *Problems* and as markers in the editor; click one to jump to the line. *Program output* shows your `printf` output;
  **Stop** terminates the program (the simulated axis keeps its state, like a real controller).
- Projects live in `Documents\AjinextekSimProjects`. A new project is a copy of `template\` with `README.md` (step-by-step guide to the
  Ajinextek documents) and a working `src\main.cpp`.
- Headers must be compiled as **C++** (the vendor headers use default arguments).

## 5. Integration with your own code

Your program links `runtime\libAXL.dll.a` and loads `runtime\AXL.dll`, the **simulated** AXL (same exported names and signatures as the
vendor AXL 5.1.0.3). To run the same source on real hardware, link the vendor `lib\Ajinextek\AXL\binaries\x64\link\AXL.lib` and ship the vendor
`AXL.dll` (and install the Ajinextek driver) instead - no source change. Outside the IDE you can build with:

```
g++ -std=c++17 -I <app>\lib\Ajinextek\AXL\include\c-cpp main.cpp -L <app>\runtime -lAXL -o app.exe
set AXSIM_PORT=55200      (optional; default 55200)
```
and run `app.exe` next to `AXL.dll` while the simulator is open.

Protocol (for other languages): the shim sends one text line per call to `127.0.0.1:55200` and waits for one reply line; see
`tools/gen_shim.py` and `app/+axsim/Server.m`. `shim/api_table.txt` lists every function with its parameter kinds.

## 6. Fidelity tiers

| Tier | What it covers |
|------|----------------|
| 1 - simulated | `AxlOpen/Close/IsOpened/GetBoardCount/GetLibVersion/GetReturnCodeInfo`, `AxmInfo*`, `AxmMot*` (unit/pulse, velocities, profile, abs/rel, jerk), `AxmSignal*` (limits, soft limits, servo on, alarm, in-position, stop, I/O), `AxmStatus*`, `AxmHome*`, `AxmMove*` (position, velocity, stop, E-stop, signal search), `AxmOverride*`, `Axdi/Axdo` (1 module, 32 in / 32 out) |
| 2 - stored | every other `Set<X>/Get<X>` pair keeps its values (generic store); other calls return success without effect (interrupt, trigger, CRC, MPG, gantry, interpolation, compensation, analog ...) |
| 3 - unsupported | EtherCAT/M3/firmware/flash/serial families: return `1054` |

## 7. Known limits and assumptions

- One mechanical axis; axes 1-7 are ideal (counters follow commands).
- Module identification (2 x `AXT_SMC_4V04` per PCI-N804) and the direction code of `AxmHomeSetMethod` (1 = positive, 0 = negative) are
  assumptions to verify against hardware.
- Default S-curve jerk of 50 % is an assumed default (the manual lists only the unit).
- `AxmStatusReadTorque` is not described in the supplied manual; the simulator returns motor torque in N.m.
- Home search follows the 4-step scheme of `AxmHomeSetVel`; the exact firmware sequence of the real board may differ.
- Moves issued while an axis is busy return `4152` (`AXT_RT_MOTION_ERROR_IN_MOTION`).

## 8. Mechanical systems, exercises and cheat sheet (version 2)

### 8.1 Machines (selector at the top of the window)

Each machine has its own Simulator view (3-D model, control panel for the selected axis, I/O card, all-axes table) and its own
Code IDE projects (`Documents\AjinextekSimProjects\<machine>\`) with a starter `README.md` and `src/main.cpp`.

| Machine | Axes | Tooling / I-O |
|---------|------|---------------|
| a. Ball-screw axis | 0 screw | pushed object; axis universal I/O |
| b. Gantry XYZ | 0 X, 1 Y, 2 Z (vertical), 3 X2 (slave of X) | touch probe on Z (axis 2 IN2 = detect signal 6, DI0), glue valve DO0, laser DO1, trigger-fired laser marks, tilted phone glass |
| c. Rotary table + pick-up | 0 table (deg), 1 Z | gripper DO0; DI0 piece present, DI1 closed, DI2 open, DI3 Z up; mechanical interlock (crash alarm 99) |
| d. Rotary table + SCARA | 0 table, 1 J1, 2 J2, 3 Z, 4 J4 | gripper DO0; 3 x 2 tray; EtherCAT not simulated `[ECAT-UVERIFIED]` |

Machine data and defaults: `document/PROPOSAL_P1_MACHINES.md` (engineering defaults, editable in the Mechanics card where available).

### 8.2 Additional API behaviour (tier 1)

Multi-axis moves (`AxmMoveStartMultiPos/MultiPos/StartMultiVel`), signal capture (`AxmMoveSignalCapture/GetCapturePos`), interpolation
(`AxmLineMove`, `AxmCircle{Center,Point,Radius,Angle}Move`, `AxmHelix*Move`), continuous queue (`AxmConti*`), `AxmGantry*`, `AxmLink*`
(electronic gear), `AxmTrigger*`, `AxmMPG*`, `AxmCrc*`. Behaviour follows AXM_REF p. 469-652; where the manual is silent the assumption is stated in the code comments.

### 8.3 Exercises

The **Exercises** list in the toolbar contains 18 programming exercises of increasing difficulty. Selecting one switches to its machine,
creates a project `Ex<NN>_<name>` and opens its `README.md` (goal, acceptance criteria, manual pages, hints) and `src/main.cpp` with `TODO` blocks.
Exercise 8 follows the **5-step** home sequence of the AXM manual (Home Search Drive p. 63-64), not 7 steps.
Automatic grading is not implemented (README + starter code only).

### 8.4 Cheat sheet

Code IDE, right panel: 1,126 functions of the SDK; 182 of them (documented in AXL/AXM manuals) have a Vietnamese description: signature, purpose,
variables (direction, meaning), return codes, description, example and manual page; the others show the signature only. The tag shows the simulation
tier. Where the manual contradicts the SDK header (e.g. `AxlGetLibVersion` return code 1053) the header is used and the entry says so.
The translation was produced by a language model from the extracted manual text and has not been proof-read function by function.

### 8.5 Toolbar

Save / Check / Build / Build & Run / Stop work from both tabs; build and program output appear in the Output dock (collapse with *Output*).

### 8.6 Layout: resize, hide, fold

- **Splitters:** drag the thin bars between the control panel / 3-D view / status column, between the 3-D view and the plots, between the file tree /
  editor / cheat sheet, and above the Output dock. **Double-click** a splitter to hide or show the panel next to it.
- **View menu** (toolbar): show/hide each panel, each of the four plots and the Output dock; *Collapse all / Expand all* folds every card; *Reset layout*.
- Cards fold by clicking their title. The layout is remembered between sessions (browser storage of the embedded page; if it is unavailable the defaults are used).
- Plots and the HUD follow the selected axis and show its unit (mm or deg).
