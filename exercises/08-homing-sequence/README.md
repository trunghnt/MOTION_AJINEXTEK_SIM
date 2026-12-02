# Exercise 08 - Machine homing: the 5-step sequence of the AXM manual (Quy trình dò gốc tọa độ máy nhiều bước)

**Machine:** a. Ball-screw axis (select it in the machine list; the exercise selector does this for you).  **Level:** 2 / 4

## Goal

Home axis 0 twice: (1) with the library routine `AxmHomeSetStart`, (2) with your own sequence of `AxmMoveSignalSearch` calls that follows the manual's steps. NOTE: the AXM manual (Home Search Drive, p. 63-64) describes **5 steps**, not 7: 1 fast search of the home sensor, 2 down-edge search in the reverse direction, 3 up-edge search again, 4 Z-phase down-edge, 5 Z-phase up-edge.

## Acceptance criteria

- `AxmHomeGetResult` returns `HOME_SUCCESS` (0x01) for the library routine and the counters are 0 afterwards.
- Your manual sequence ends at the same mechanical position (+-0.05 mm) as the library routine.
- Each step prints its name, velocity and the detected position.
- The Z-phase option (`AxmHomeSetMethod(..., uZphas = 1)`) is exercised once.

## API reference (manual pages)

| Function | Where |
|----------|-------|
| `AxmHomeSetMethod` | AXM p. 426 |
| `AxmHomeSetVel` | AXM p. 432 |
| `AxmHomeSetStart` | AXM p. 438 |
| `AxmHomeGetResult` | AXM p. 445 |
| `AxmHomeGetRate` | AXM p. 450 |
| `AxmMoveSignalSearch` | AXM p. 467 |
| `AxmStatusSetCmdPos` | AXM p. 400 |
| `AxmStatusSetActPos` | AXM p. 396 |

## Hints

- `lHmDir`: 1 = positive, 0 = negative search direction (manual p. 63). The home dog is at 100..120 mm mechanical; power-on is 250 mm, so search negative.
- Velocities (VelFirst, VelSecond, VelThird, VelLast) decrease: 80, 40, 10, 5 mm/s are good values.
- After your manual sequence set both counters to 0 with `AxmStatusSetCmdPos` / `AxmStatusSetActPos`.

## How to work

1. Read the manual pages above and the **Cheat sheet** tab (Vietnamese) in the Code IDE.
2. Fill in the `TODO` blocks of `src/main.cpp`.
3. Press **Build & Run** (F5) and compare the output and the 3-D view with the acceptance criteria.
4. Return codes: 0 success, 4101 invalid axis, 4113 invalid velocity, 4152 already in motion, 4254 unit is zero, 4255 invalid setting, 1054 not supported by the simulator.
