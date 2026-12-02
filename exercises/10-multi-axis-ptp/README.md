# Exercise 10 - Simultaneous multi-axis PTP move (Điều khiển đa trục đồng thời)

**Machine:** b. Gantry XYZ (select it in the machine list; the exercise selector does this for you).  **Level:** 3 / 4

## Goal

Start X, Y and Z together with one call, compare the blocking and non-blocking variants and verify all axes finish at the right positions.

## Acceptance criteria

- `AxmMoveStartMultiPos` returns immediately; `AxmStatusReadInMotion` is 1 for all three axes right after the call.
- `AxmMoveMultiPos` returns only after pulse output has finished.
- Target (X, Y, Z) = (120, 80, -20) mm counters; final positions are within 0.2 mm.
- A second call while an axis is still moving returns 4152 and starts nothing.

## API reference (manual pages)

| Function | Where |
|----------|-------|
| `AxmMoveStartMultiPos` | AXM p. 474 |
| `AxmMoveMultiPos` | AXM p. 477 |
| `AxmStatusReadInMotion` | AXM p. 378 |
| `AxmStatusGetActPos` | AXM p. 398 |

## Hints

- Arrays: `long ids[3] = {0,1,2}; double pos[3], vel[3], acc[3], dec[3];` and `lArraySize` = 3.
- All axes start together but finish at different times because their distances differ.

## How to work

1. Read the manual pages above and the **Cheat sheet** tab (Vietnamese) in the Code IDE.
2. Fill in the `TODO` blocks of `src/main.cpp`.
3. Press **Build & Run** (F5) and compare the output and the 3-D view with the acceptance criteria.
4. Return codes: 0 success, 4101 invalid axis, 4113 invalid velocity, 4152 already in motion, 4254 unit is zero, 4255 invalid setting, 1054 not supported by the simulator.
