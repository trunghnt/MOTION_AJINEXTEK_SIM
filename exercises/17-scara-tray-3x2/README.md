# Exercise 17 - Industrial application 3: SCARA 4-DOF placing parts into a 3x2 tray [ECAT-UVERIFIED] (Robot SCARA xếp phôi vào khay 3x2)

**Machine:** d. Rotary table + SCARA (select it in the machine list; the exercise selector does this for you).  **Level:** 4 / 4

## Goal

Pick the six pieces from the rotary table (index the table by 60 deg after each pick) and place them in the 3 x 2 tray, cell by cell, using inverse kinematics. [ECAT-UVERIFIED]: the real SCARA runs over EtherCAT; the EtherCAT part is not simulated and unverified.

## Acceptance criteria

- The inverse kinematics keeps both joints inside +-125 deg and rejects unreachable points.
- All six pieces end in the tray (3-D view: 6 placed, 0 dropped); the table is indexed 60 deg between picks.
- Z only moves down to the pick height (counter -72) above a piece or a tray cell; the gripper closes only at the pick position and opens at the cell.
- Calling `AxlECatGetProductInfo` returns 1054 and the program prints a clear 'EtherCAT not simulated' message (UNVERIFIED).

## API reference (manual pages)

| Function | Where |
|----------|-------|
| `AxmMoveStartMultiPos` | AXM p. 474 |
| `AxmMoveMultiPos` | AXM p. 477 |
| `AxmMovePos` | AXM p. 460 |
| `AxmStatusReadInMotion` | AXM p. 378 |
| `AxdoWriteOutportBit` | header only |
| `AxlECatGetProductInfo` | header only |

## Hints

- Station 0 is at (260, -100) mm at table counter 0; a table move of -60 deg brings the next station there. Tray cell (r, c): x = 210 + 40 c, y = 100 + 40 r.
- IK: cos(th2) = (x^2 + y^2 - L1^2 - L2^2) / (2 L1 L2), th2 = acos(...), th1 = atan2(y, x) - atan2(L2 sin th2, L1 + L2 cos th2); counters are in degrees.
- The starter project of this machine contains `scaraIK()` and `moveTo()`.

## How to work

1. Read the manual pages above and the **Cheat sheet** tab (Vietnamese) in the Code IDE.
2. Fill in the `TODO` blocks of `src/main.cpp`.
3. Press **Build & Run** (F5) and compare the output and the 3-D view with the acceptance criteria.
4. Return codes: 0 success, 4101 invalid axis, 4113 invalid velocity, 4152 already in motion, 4254 unit is zero, 4255 invalid setting, 1054 not supported by the simulator.
