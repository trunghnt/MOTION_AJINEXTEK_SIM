# Rotary table + SCARA robot - starter project

Machine **d**: an indexing rotary table (source of 6 work pieces) and a 4-DOF SCARA robot that places the pieces into a 3 x 2 tray.
Axes: **0 table**, **1 J1**, **2 J2**, **3 Z** (mm, +up), **4 J4** (gripper rotation). Press **Build & Run** (F5).

> The vendor headers use C++ default arguments: write **C++ (`.cpp`)**.
> **[ECAT-UVERIFIED]** The robot is modelled with ordinary AXM axes; EtherCAT functions (`AxlECat*`) are *not* simulated and return `1054`.
> The EtherCAT part of exercise 17 is therefore unverified against real hardware.

## Programming steps (see `src/main.cpp`)

1. **Initialize** - AXL manual p. 8, `AxlOpen`.
2. **Units, servo** - `AxmMotSetMoveUnitPerPulse` (AXM p. 265): J1/J2 = 7.2 deg per 10000 pulses, Z = 10 mm, table/J4 = 36 deg; `AxmSignalSetLimit`, `AxmSignalServoOn`.
3. **Kinematics** - the robot axes are joint angles. Inverse kinematics (L1 = 200 mm, L2 = 150 mm):
   `cos(th2) = (x^2 + y^2 - L1^2 - L2^2) / (2 L1 L2)`, `th2 = +-acos(...)`, `th1 = atan2(y, x) - atan2(L2 sin th2, L1 + L2 cos th2)`.
4. **Move** - `AxmMoveStartMultiPos` / `AxmMoveMultiPos` (AXM p. 474-477) to start all joints together; check `AxmStatusReadInMotion`.
5. **Gripper** - `AxdoWriteOutportBit(0, 0, 1)` closes, `0` opens (150 ms).

## Machine data (defaults, editable in the Simulator tab)

| Item | Value |
|------|-------|
| Robot base | origin of the world frame; counters 0 = J1 0 deg, J2 0 deg (arm stretched along +X); travel +-125 deg |
| Links | L1 = 200 mm, L2 = 150 mm |
| Z | stroke 100 mm, power-on 80 mm (counter 0); pick / place height 8 mm = counter -72 |
| Rotary table | centre (200, -100) mm, 6 stations on a 60 mm radius, station 0 at (260, -100) mm at counter 0 |
| Tray 3 x 2 | cell (row r, column c) centre = (210 + 40 c, 100 + 40 r) mm, r = 0..1, c = 0..2 |
| Gripper | 150 ms; piece must be within 6 mm of the tip, Z at pick height |
