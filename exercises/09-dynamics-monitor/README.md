# Exercise 09 - Monitor dynamics, following error and the mechanical signal dictionary (Giám sát trạng thái động lực học, sai số bám)

**Machine:** a. Ball-screw axis (select it in the machine list; the exercise selector does this for you).  **Level:** 2 / 4

## Goal

While axis 0 performs a move, log velocity, command/actual position, following error and decode the drive-status, end-status and mechanical-signal words.

## Acceptance criteria

- A table with at least 20 rows (time, cmd, act, error, velocity, drive status) is printed during a 300 mm/s move.
- The drive status shows UP (accelerating), CONST and DOWN (decelerating) phases at the right moments.
- After the move the end status and the mechanical word are decoded with names (limit, home, in-position...).
- The maximum following error is reported.

## API reference (manual pages)

| Function | Where |
|----------|-------|
| `AxmStatusReadVel` | AXM p. 390 |
| `AxmStatusGetCmdPos` | AXM p. 402 |
| `AxmStatusGetActPos` | AXM p. 398 |
| `AxmStatusReadPosError` | AXM p. 392 |
| `AxmStatusReadMotion` | AXM p. 382 |
| `AxmStatusReadStop` | AXM p. 384 |
| `AxmStatusReadMechanical` | AXM p. 387 |
| `AxmStatusReadDriveDistance` | AXM p. 394 |

## Hints

- Drive status bits (`AxmStatusReadMotion`): bit0 BUSY, bit1 DOWN, bit2 CONST, bit3 UP, bit5 preset-distance drive, bit15 pulse out.
- Mechanical word (`AxmStatusReadMechanical`): bit0 +limit, bit1 -limit, bit4 alarm, bit5 in-position, bit7 home sensor.

## How to work

1. Read the manual pages above and the **Cheat sheet** tab (Vietnamese) in the Code IDE.
2. Fill in the `TODO` blocks of `src/main.cpp`.
3. Press **Build & Run** (F5) and compare the output and the 3-D view with the acceptance criteria.
4. Return codes: 0 success, 4101 invalid axis, 4113 invalid velocity, 4152 already in motion, 4254 unit is zero, 4255 invalid setting, 1054 not supported by the simulator.
