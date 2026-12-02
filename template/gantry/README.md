# Gantry XYZ - starter project

Machine **b**: Cartesian gantry with axes **0 = X**, **1 = Y**, **2 = Z** (vertical, +up) and **3 = X2**, the slave of the dual-driven X axis.
Press **Build & Run** (F5): the program is compiled with MinGW-w64 and run against the simulated PCI-N804 controller.

> The vendor headers (`AXM.h`, ...) use C++ default arguments: write **C++ (`.cpp`)**, not plain C.

## Documents (folder `document/`)

| Document | Use it for |
|----------|-----------|
| AXL Library User Manual (`Base_REF_AXL`) | initialization, axis numbering (`Axl*`) |
| AXM Library Reference (`AXM_REF`) | all `Axm*` functions |

## Programming steps (see `src/main.cpp`)

1. **Initialize and read the configuration** - AXL manual *Library Initialization* (p. 8); `AxlOpen` (p. 23), `AxmInfoGetAxisCount`, `AxmInfoGetAxis` (AXM manual p. 17).
2. **Units and servo** - *Motion Parameter* (AXM p. 21): `AxmMotSetMoveUnitPerPulse` (pulses/mm per axis), `AxmMotSetMaxVel`, `AxmMotSetProfileMode`; *Motion Signal* (p. 31): `AxmSignalSetLimit`, `AxmSignalServoOn`.
3. **Multi-axis PTP** - `AxmMoveStartMultiPos` (returns at the start of pulse output) / `AxmMoveMultiPos` (returns at the end), AXM p. 474-477.
4. **Interpolation** - map the axes with `AxmContiSetAxisMap`, then `AxmLineMove`, `AxmCircleCenterMove` (p. 506, 513); wait with `AxmContiIsMotion` (p. 583).
5. **Continuous interpolation queue** - `AxmContiBeginNode` ... `AxmContiEndNode` ... `AxmContiStart` (p. 560-579).
6. **Touch probe and tools** - `AxmMoveSignalCapture` / `AxmMoveGetCapturePos` (p. 469-472); digital outputs `AxdoWriteOutportBit`.
7. **Gantry / electronic gear** - `AxmGantrySetEnable` (X master, X2 slave), `AxmLinkSetMode` (p. 498, 621).
8. **Clean up** - servo off, `AxlClose()`.

## Machine data (defaults, editable in the Simulator tab)

| Item | Value |
|------|-------|
| Travel X / Y / Z | 400 / 300 / 100 mm (mechanical position from the negative hard stop) |
| Screw lead X, X2 / Y / Z | 20 / 10 / 5 mm per revolution; 10000 command pulses per revolution |
| Power-on position | X = 200, Y = 150, Z = 60 mm (counters start at 0) |
| Limits / home | limit switches 5 mm from the ends (normally closed); home dogs X, Y 20..30 mm, Z 10..15 mm |
| Work piece | phone glass 150 x 70 x 1 mm at the table centre (X = 200, Y = 150); the top surface is tilted 0.3 deg (X) and 0.2 deg (Y) |
| Probe | spring-loaded tip on Z: axis 2 universal input IN2 (detect signal 6) and DI bit 0 |
| Tools | glue valve = digital output bit 0; laser enable = output bit 1; `AxmTrigger*` pulses fire the laser once |

Collision: lowering the tip more than 1.5 mm below the surface raises servo alarm 99 on Z (clear it with *Alarm reset* and *Clear collision*).
Return codes: `0` success, `4152` axis/coordinate already in motion, `4255` invalid setting, `1054` not supported by the simulator.
