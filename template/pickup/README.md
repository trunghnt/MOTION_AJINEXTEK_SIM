# Rotary table + pick-up axis - starter project

Machine **c**: an indexing rotary table with **6 stations** (60 deg apart) and a vertical pick-up axis with a gripper above station 0.
Axes: **0 = rotary table** (degrees, endless), **1 = Z pick-up** (mm, +up). Press **Build & Run** (F5).

> The vendor headers use C++ default arguments: write **C++ (`.cpp`)**.

## Programming steps (see `src/main.cpp`)

1. **Initialize** - AXL manual p. 8, `AxlOpen`.
2. **Units, servo** - `AxmMotSetMoveUnitPerPulse(axis, unit, pulses)` (AXM p. 265): table = 36 deg per 10000 pulses, Z = 10 mm per 10000 pulses; limits and `AxmSignalServoOn` (AXM p. 31).
3. **Pick-and-place** - `AxmMovePos` (AXM p. 457-460); gripper = digital output bit 0 (`AxdoWriteOutportBit`), sensors = digital inputs (`AxdiReadInportBit`).
4. **Mechanical interlock** - never lower Z below the safe height (40 mm) while the table is turning: the gripper crashes and Z raises servo alarm 99.

## Machine data (defaults, editable in the Simulator tab)

| Item | Value |
|------|-------|
| Rotary table | servo 200 W, gear 1:10 (36 deg per motor revolution), 6 stations, station n is under the arm at table angle -60 x n deg |
| Z pick-up | stroke 80 mm, lead 10 mm, power-on 70 mm (counter 0); gripper picks / places at 8 mm (counter -62) |
| Gripper | 150 ms to close/open; DO0 = close; DI1 = closed, DI2 = open |
| Pieces | stations 0, 2, 4 hold a piece at start; stations 1, 3, 5 are empty |
| Sensors | DI0 = piece under the arm, DI3 = Z up (safe) |

Counters start at 0 at power-on (table angle 0, Z 70 mm). Rotating the table by -60 deg brings the next station under the arm.
