# Exercise 14 - Gantry master-slave, electronic gear, trigger output and MPG hand-wheel (Đồng bộ cổng trục, Link, trigger & MPG)

**Machine:** b. Gantry XYZ (select it in the machine list; the exercise selector does this for you).  **Level:** 3 / 4

## Goal

Synchronise X2 to X with the gantry function, couple Z to Y with an electronic gear, output a trigger every 5 mm and drive X with the MPG hand-wheel.

## Acceptance criteria

- After `AxmGantrySetEnable(0, 3, ...)` a move of X moves X2 identically (difference < 0.1 mm); `AxmGantryGetEnable` reports ON; `AxmGantrySetDisable` releases it.
- `AxmLinkSetMode(1, 2, 0.5)`: moving Y by 20 mm moves Z by 10 mm; `AxmLinkResetMode` removes the gear.
- `AxmTriggerSetTimeLevel` + `AxmTriggerSetAbsPeriod(0, 0, 5.0)` produce one trigger pulse per 5 mm of X (watch the I/O card / counts); `AxmTriggerSetReset` stops them.
- `AxmMPGSetEnable` + `AxmMPGSetRatio` enable the hand-wheel: while the program waits, turn the hand-wheel in the Simulator (MPG buttons) and X follows.

## API reference (manual pages)

| Function | Where |
|----------|-------|
| `AxmGantrySetEnable` | AXM p. 624 |
| `AxmGantryGetEnable` | AXM p. 627 |
| `AxmGantrySetDisable` | AXM p. 630 |
| `AxmLinkSetMode` | AXM p. 498 |
| `AxmLinkGetMode` | AXM p. 500 |
| `AxmLinkResetMode` | AXM p. 502 |
| `AxmTriggerSetTimeLevel` | AXM p. 596 |
| `AxmTriggerSetAbsPeriod` | AXM p. 602 |
| `AxmTriggerSetBlock` | AXM p. 607 |
| `AxmTriggerOnlyAbs` | AXM p. 616 |
| `AxmTriggerSetReset` | AXM p. 619 |
| `AxmMPGSetEnable` | AXM p. 643 |
| `AxmMPGSetRatio` | AXM p. 648 |
| `AxmMPGReset` | AXM p. 652 |

## Hints

- Commands to the slave axis are ignored while the gantry is enabled. Use the same units for master and slave.
- The gear ratio multiplies the master's displacement (0.5 = 50 %%).
- `AxmMPGSetEnable(axis, inputMethod, driveMode, distancePerPulse, velocity, accel)`.

## How to work

1. Read the manual pages above and the **Cheat sheet** tab (Vietnamese) in the Code IDE.
2. Fill in the `TODO` blocks of `src/main.cpp`.
3. Press **Build & Run** (F5) and compare the output and the 3-D view with the acceptance criteria.
4. Return codes: 0 success, 4101 invalid axis, 4113 invalid velocity, 4152 already in motion, 4254 unit is zero, 4255 invalid setting, 1054 not supported by the simulator.
