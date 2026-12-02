# Exercise 07 - Touch-probe signal search and hard position latch (Dò tín hiệu chạm & chốt vị trí cứng)

**Machine:** b. Gantry XYZ (select it in the machine list; the exercise selector does this for you).  **Level:** 2 / 4

## Goal

Lower the Z axis until the touch probe closes, latch the position, and report the height of the glass surface.

## Acceptance criteria

- Z moves down at <= 20 mm/s and stops after the probe input (axis 2 universal input IN2, detect signal 6) goes active.
- `AxmMoveGetCapturePos` returns the latched actual position (target 1).
- The program prints the surface height in mm above the table, computed from the captured counter (Z counter 0 = 60 mm mechanical).
- Z is lifted back to counter 0 afterwards.

## API reference (manual pages)

| Function | Where |
|----------|-------|
| `AxmMoveSignalCapture` | AXM p. 469 |
| `AxmMoveGetCapturePos` | AXM p. 472 |
| `AxmMoveSignalSearch` | AXM p. 467 |
| `AxmStatusReadInMotion` | AXM p. 378 |
| `AxmMovePos` | AXM p. 460 |

## Hints

- `AxmMoveSignalCapture(axis, vel, accel, detectSignal, edge, target, stopMode)`: detectSignal 6 = universal input 2, edge 1 = rising, target 1 = actual position, stopMode 1 = decelerate.
- Mechanical Z = 60 + counter, so the surface height = 60 + captured counter (about 2 mm at the glass centre).
- Do not drive the tip more than 1.5 mm below the surface: servo alarm 99 (collision).

## How to work

1. Read the manual pages above and the **Cheat sheet** tab (Vietnamese) in the Code IDE.
2. Fill in the `TODO` blocks of `src/main.cpp`.
3. Press **Build & Run** (F5) and compare the output and the 3-D view with the acceptance criteria.
4. Return codes: 0 success, 4101 invalid axis, 4113 invalid velocity, 4152 already in motion, 4254 unit is zero, 4255 invalid setting, 1054 not supported by the simulator.
