# Exercise 15 - Industrial application 1: CNC glue dispenser for a phone glass outline (Máy tra keo biên dạng kính điện thoại)

**Machine:** b. Gantry XYZ (select it in the machine list; the exercise selector does this for you).  **Level:** 4 / 4

## Goal

Dispense a continuous glue bead around the outline of the 150 x 70 mm phone glass: a rectangle with 8 mm corner radius, 2 mm inside the glass edge, valve open only while moving along the path.

## Acceptance criteria

- The path is one continuous-interpolation queue of 4 lines + 4 corner arcs (centre of the glass = X, Y counters (0, 0)).
- Z is lowered to 3 mm above the surface (mechanical 5 mm, counter -55) before the valve opens (digital output bit 0) and lifted afterwards.
- The glue bead (orange dots in the 3-D view) is a closed outline; no gap larger than 1 mm and no bead outside the glass.
- The valve is closed at the end and also when an error occurs; the program ends with all servos off.

## API reference (manual pages)

| Function | Where |
|----------|-------|
| `AxmContiSetAxisMap` | AXM p. 548 |
| `AxmContiBeginNode` | AXM p. 560 |
| `AxmLineMove` | AXM p. 506 |
| `AxmCircleCenterMove` | AXM p. 513 |
| `AxmContiEndNode` | AXM p. 564 |
| `AxmContiStart` | AXM p. 579 |
| `AxmContiIsMotion` | AXM p. 583 |
| `AxdoWriteOutportBit` | header only |
| `AxmMovePos` | AXM p. 460 |

## Hints

- Glass half size 75 x 35 mm; the bead path is the rectangle with half size 73 x 33 mm. Corner arcs: radius 8, centres at (+-65, +-25).
- Start at (73, -25) going +Y (counter-clockwise).
- Switch the valve on after the Z move and before `AxmContiStart`; switch it off when `AxmContiIsMotion` returns 0.

## How to work

1. Read the manual pages above and the **Cheat sheet** tab (Vietnamese) in the Code IDE.
2. Fill in the `TODO` blocks of `src/main.cpp`.
3. Press **Build & Run** (F5) and compare the output and the 3-D view with the acceptance criteria.
4. Return codes: 0 success, 4101 invalid axis, 4113 invalid velocity, 4152 already in motion, 4254 unit is zero, 4255 invalid setting, 1054 not supported by the simulator.
