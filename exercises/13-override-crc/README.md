# Exercise 13 - Real-time velocity/position override and CRC pulse (Ghi đè vận tốc/vị trí thời gian thực & xung xóa sai lệch CRC)

**Machine:** a. Ball-screw axis (select it in the machine list; the exercise selector does this for you).  **Level:** 3 / 4

## Goal

Change the speed and the target of a running move on the fly, then use the CRC output to clear the drive's deviation counter.

## Acceptance criteria

- A move to +200 mm at 100 mm/s is overridden to 250 mm/s after 0.5 s (`AxmOverrideVel`); the velocity read back confirms it.
- The target is changed to +120 mm during the move (`AxmOverridePos`); the axis stops at 120 mm.
- `AxmOverrideAccelVelDecel` changes acceleration and velocity together once.
- `AxmCrcSetMaskLevel` enables CRC and `AxmCrcSetOutput(0, 1)` / `(0, 0)` is pulsed; the program prints the following error before and after.

## API reference (manual pages)

| Function | Where |
|----------|-------|
| `AxmOverrideVel` | AXM p. 491 |
| `AxmOverridePos` | AXM p. 487 |
| `AxmOverrideAccelVelDecel` | AXM p. 493 |
| `AxmOverrideSetMaxVel` | AXM p. 489 |
| `AxmCrcSetMaskLevel` | AXM p. 633 |
| `AxmCrcGetMaskLevel` | AXM p. 635 |
| `AxmCrcSetOutput` | AXM p. 637 |
| `AxmCrcGetOutput` | AXM p. 639 |

## Hints

- The override velocity must not exceed the axis maximum velocity.
- CRC clears the remaining pulses of the servo drive; use level A contact (1) in this simulator.

## How to work

1. Read the manual pages above and the **Cheat sheet** tab (Vietnamese) in the Code IDE.
2. Fill in the `TODO` blocks of `src/main.cpp`.
3. Press **Build & Run** (F5) and compare the output and the 3-D view with the acceptance criteria.
4. Return codes: 0 success, 4101 invalid axis, 4113 invalid velocity, 4152 already in motion, 4254 unit is zero, 4255 invalid setting, 1054 not supported by the simulator.
