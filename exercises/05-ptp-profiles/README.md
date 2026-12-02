# Exercise 05 - Point-to-point move: trapezoid vs asymmetric S-curve (Điều khiển dịch chuyển điểm tới điểm)

**Machine:** a. Ball-screw axis (select it in the machine list; the exercise selector does this for you).  **Level:** 1 / 4

## Goal

Move axis 0 by the same distance with a symmetric trapezoid and with an asymmetric S-curve profile and compare the acceleration behaviour.

## Acceptance criteria

- Both moves end at 200 mm (+-0.1 mm).
- The program samples `AxmStatusReadVel` every 20 ms and prints the maximum |acceleration| of each profile.
- The S-curve profile shows a clearly lower maximum acceleration step (smoother start) than the trapezoid.
- Profiles are selected with `AxmMotSetProfileMode` (0 = symmetric trapezoid, 4 = asymmetric S-curve).

## API reference (manual pages)

| Function | Where |
|----------|-------|
| `AxmMotSetProfileMode` | AXM p. 288 |
| `AxmMotGetProfileMode` | AXM p. 291 |
| `AxmMotSetAccelJerk` | AXM p. 301 |
| `AxmMoveStartPos` | AXM p. 457 |
| `AxmMovePos` | AXM p. 460 |
| `AxmStatusReadVel` | AXM p. 390 |

## Hints

- Asymmetric profiles use different acceleration and deceleration values.
- Acceleration = (v[k] - v[k-1]) / dt. Use the same velocity and acceleration values for both profiles.

## How to work

1. Read the manual pages above and the **Cheat sheet** tab (Vietnamese) in the Code IDE.
2. Fill in the `TODO` blocks of `src/main.cpp`.
3. Press **Build & Run** (F5) and compare the output and the 3-D view with the acceptance criteria.
4. Return codes: 0 success, 4101 invalid axis, 4113 invalid velocity, 4152 already in motion, 4254 unit is zero, 4255 invalid setting, 1054 not supported by the simulator.
