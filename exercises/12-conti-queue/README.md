# Exercise 12 - High-speed continuous interpolation queue / look-ahead (Hàng đợi nội suy liên tục tốc độ cao)

**Machine:** b. Gantry XYZ (select it in the machine list; the exercise selector does this for you).  **Level:** 3 / 4

## Goal

Store a 6-node path (4 lines + 2 arcs) in the continuous-interpolation queue and run it without stopping between nodes.

## Acceptance criteria

- `AxmContiBeginNode` / `AxmContiEndNode` bracket the registration; nothing moves before `AxmContiStart`.
- `AxmContiGetNodeNum` returns 6 before the start.
- The path velocity does not drop to zero between nodes (sampled with `AxmStatusReadVel`).
- The path ends at its start point (+-0.3 mm); `AxmContiWriteClear` empties the queue afterwards.

## API reference (manual pages)

| Function | Where |
|----------|-------|
| `AxmContiSetAxisMap` | AXM p. 548 |
| `AxmContiSetAbsRelMode` | AXM p. 554 |
| `AxmContiBeginNode` | AXM p. 560 |
| `AxmContiEndNode` | AXM p. 564 |
| `AxmContiStart` | AXM p. 579 |
| `AxmContiIsMotion` | AXM p. 583 |
| `AxmContiGetNodeNum` | AXM p. 587 |
| `AxmContiGetTotalNodeNum` | AXM p. 591 |
| `AxmContiWriteClear` | AXM p. 576 |

## Hints

- `AxmContiStart(coord, profileSet, angle)`: profileSet 0 = speed-specified interpolation, 1 = node accel/decel, 2 = automatic (uses `angle`).
- Stop a running queue with `AxmMoveSStop` / `AxmMoveEStop` on the master axis.

## How to work

1. Read the manual pages above and the **Cheat sheet** tab (Vietnamese) in the Code IDE.
2. Fill in the `TODO` blocks of `src/main.cpp`.
3. Press **Build & Run** (F5) and compare the output and the 3-D view with the acceptance criteria.
4. Return codes: 0 success, 4101 invalid axis, 4113 invalid velocity, 4152 already in motion, 4254 unit is zero, 4255 invalid setting, 1054 not supported by the simulator.
