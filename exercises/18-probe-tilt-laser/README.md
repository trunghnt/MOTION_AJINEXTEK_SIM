# Exercise 18 - Industrial application 4: 3-point touch-probe tilt compensation and position-synchronised laser marking (Dò chạm 3 điểm bù nghiêng & khắc laser)

**Machine:** b. Gantry XYZ (select it in the machine list; the exercise selector does this for you).  **Level:** 4 / 4

## Goal

Measure the glass surface height at three points with the touch probe, compute the tilt plane, then mark a 60 mm line with the laser: the Z axis follows the plane and the laser fires every 2 mm using the trigger output.

## Acceptance criteria

- Three probe measurements (e.g. at (-60,-25), (60,-25), (0,25)) are printed with the surface height of each.
- The plane z = a x + b y + c is computed; the tilt angles are printed and are close to 0.3 deg (X) and 0.2 deg (Y) (+-0.05 deg).
- During the marking line Z follows the plane (the gap tip-surface stays within 0.3 mm): use interpolation of X, Y and Z or short segments.
- The laser marks (red dots) are 2 mm apart along the line (`AxmTriggerSetAbsPeriod`) and the line is straight.

## API reference (manual pages)

| Function | Where |
|----------|-------|
| `AxmMoveSignalCapture` | AXM p. 469 |
| `AxmMoveGetCapturePos` | AXM p. 472 |
| `AxmMoveMultiPos` | AXM p. 477 |
| `AxmContiSetAxisMap` | AXM p. 548 |
| `AxmLineMove` | AXM p. 506 |
| `AxmTriggerSetTimeLevel` | AXM p. 596 |
| `AxmTriggerSetAbsPeriod` | AXM p. 602 |
| `AxmTriggerSetReset` | AXM p. 619 |
| `AxdoWriteOutportBit` | header only |

## Hints

- Probe each point like exercise 7 (Z down at <= 20 mm/s, rising edge of signal 6, actual position), then lift Z before moving in X/Y.
- With surface heights h1, h2, h3 at three points solve the 3x3 system or use differences: a = (h2 - h1) / (x2 - x1) when y1 = y2.
- Use a 3-axis coordinate (X, Y, Z) so that the line and the height change are interpolated together.

## How to work

1. Read the manual pages above and the **Cheat sheet** tab (Vietnamese) in the Code IDE.
2. Fill in the `TODO` blocks of `src/main.cpp`.
3. Press **Build & Run** (F5) and compare the output and the 3-D view with the acceptance criteria.
4. Return codes: 0 success, 4101 invalid axis, 4113 invalid velocity, 4152 already in motion, 4254 unit is zero, 4255 invalid setting, 1054 not supported by the simulator.
