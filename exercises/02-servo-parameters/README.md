# Exercise 02 - Servo axis electro-mechanical parameters: Unit/Pulse & velocity limits (Thiết lập thông số cơ-điện trục Servo)

**Machine:** a. Ball-screw axis (select it in the machine list; the exercise selector does this for you).  **Level:** 1 / 4

## Goal

Configure axis 0 so that 1 user unit = 1 mm, set the velocity limits and prove with the Get functions that the settings are stored.

## Acceptance criteria

- `AxmMotGetMoveUnitPerPulse` returns Unit 1.0 / Pulse 1000.
- `AxmMotGetMaxVel` returns 800 and `AxmMotGetMinVel` returns 5.
- `AxmMotSetMoveUnitPerPulse(0, 0.0, 1000)` is rejected with 4254.
- A move started with a velocity above the maximum returns 4113 and no motion starts.

## API reference (manual pages)

| Function | Where |
|----------|-------|
| `AxmMotSetMoveUnitPerPulse` | AXM p. 265 |
| `AxmMotGetMoveUnitPerPulse` | AXM p. 269 |
| `AxmMotSetMaxVel` | AXM p. 280 |
| `AxmMotGetMaxVel` | AXM p. 282 |
| `AxmMotSetMinVel` | AXM p. 297 |
| `AxmMotGetMinVel` | AXM p. 299 |
| `AxmMoveStartPos` | AXM p. 457 |

## Hints

- The simulated drive outputs 10000 pulses per motor turn and the screw lead is 10 mm, so 1000 pulses = 1 mm.
- Velocity and acceleration units follow Unit/Pulse (mm/s and mm/s^2 here).

## How to work

1. Read the manual pages above and the **Cheat sheet** tab (Vietnamese) in the Code IDE.
2. Fill in the `TODO` blocks of `src/main.cpp`.
3. Press **Build & Run** (F5) and compare the output and the 3-D view with the acceptance criteria.
4. Return codes: 0 success, 4101 invalid axis, 4113 invalid velocity, 4152 already in motion, 4254 unit is zero, 4255 invalid setting, 1054 not supported by the simulator.
