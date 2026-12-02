# Exercise 11 - Linear, circular and helical interpolation (Nội suy đường thẳng, cung tròn và đường xoắn ốc 3D)

**Machine:** b. Gantry XYZ (select it in the machine list; the exercise selector does this for you).  **Level:** 3 / 4

## Goal

Draw a line, a half circle and a helix with the interpolation APIs.

## Acceptance criteria

- Coordinate system 0 = (X, Y) and 1 = (X, Y, Z) are mapped with `AxmContiSetAxisMap`.
- `AxmLineMove` from (0,0) to (60,40): the maximum deviation from the straight line stays below 1 mm.
- `AxmCircleCenterMove` around centre (0,0) from (30,0) to (-30,0) counter-clockwise: radius stays within 30 +-1 mm.
- `AxmHelixCenterMove` with the same arc and Z rising 10 mm ends at (-30, 0, +10).

## API reference (manual pages)

| Function | Where |
|----------|-------|
| `AxmContiSetAxisMap` | AXM p. 548 |
| `AxmLineMove` | AXM p. 506 |
| `AxmCircleCenterMove` | AXM p. 513 |
| `AxmCirclePointMove` | AXM p. 521 |
| `AxmCircleRadiusMove` | AXM p. 529 |
| `AxmCircleAngleMove` | AXM p. 537 |
| `AxmHelixCenterMove` | AXM p. 656 |
| `AxmContiIsMotion` | AXM p. 583 |

## Hints

- Map the axes in increasing axis order; the lowest axis is the master of the coordinate system.
- Direction: `DIR_CCW` = 0, `DIR_CW` = 1. The arc start is the current position.
- `AxmLineMove` returns when the move has started; wait with `AxmContiIsMotion`.

## How to work

1. Read the manual pages above and the **Cheat sheet** tab (Vietnamese) in the Code IDE.
2. Fill in the `TODO` blocks of `src/main.cpp`.
3. Press **Build & Run** (F5) and compare the output and the 3-D view with the acceptance criteria.
4. Return codes: 0 success, 4101 invalid axis, 4113 invalid velocity, 4152 already in motion, 4254 unit is zero, 4255 invalid setting, 1054 not supported by the simulator.
