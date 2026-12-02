# Exercise 16 - Industrial application 2: 6-station rotary indexer with interlocked pick-and-place (Bàn xoay chia độ 6 vị trí & tay gắp liên động)

**Machine:** c. Rotary table + pick-up (select it in the machine list; the exercise selector does this for you).  **Level:** 4 / 4

## Goal

Transfer the three pieces (stations 0, 2, 4) to the empty stations next to them (1, 3, 5) with a pick-and-place cycle that respects the mechanical interlock.

## Acceptance criteria

- Z is never below the safe height (40 mm mechanical = counter -30) while the table moves; no collision alarm (99).
- Every cycle: wait for DI0 (piece present), lower Z, close the gripper and wait for DI1, lift, index the table by -60 deg, lower, open, wait for DI2, lift.
- At the end stations 1, 3, 5 hold the pieces and the 3-D view shows 3 placed pieces, 0 dropped.
- Each wait has a timeout and the program stops safely (servo off) if a sensor does not respond.

## API reference (manual pages)

| Function | Where |
|----------|-------|
| `AxmMovePos` | AXM p. 460 |
| `AxmMoveStartPos` | AXM p. 457 |
| `AxdoWriteOutportBit` | header only |
| `AxdiReadInportBit` | header only |
| `AxmStatusReadInMotion` | AXM p. 378 |
| `AxmStatusReadVel` | AXM p. 390 |

## Hints

- Table counter 0 = station 0 under the arm. Station n is under the arm at table angle -60 x n deg.
- Because the first station (0) holds a piece, after the transfer index by -120 deg to reach station 2, and so on.
- Write helper functions `pick()` and `place()`; call `waitInput(bit, level, timeout)` for the sensors.

## How to work

1. Read the manual pages above and the **Cheat sheet** tab (Vietnamese) in the Code IDE.
2. Fill in the `TODO` blocks of `src/main.cpp`.
3. Press **Build & Run** (F5) and compare the output and the 3-D view with the acceptance criteria.
4. Return codes: 0 success, 4101 invalid axis, 4113 invalid velocity, 4152 already in motion, 4254 unit is zero, 4255 invalid setting, 1054 not supported by the simulator.
