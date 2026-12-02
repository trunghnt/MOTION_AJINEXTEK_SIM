# Exercise 03 - Mechanical protection signals, soft limits, servo-on & alarm (Tín hiệu bảo vệ cơ khí, giới hạn mềm, servo on/alarm)

**Machine:** a. Ball-screw axis (select it in the machine list; the exercise selector does this for you).  **Level:** 1 / 4

## Goal

Configure the limit sensors and a software limit, show that a move is stopped by each of them, and handle a servo alarm.

## Acceptance criteria

- `AxmSignalIsServoOn` reports ON after `AxmSignalServoOn`.
- With a soft limit at +120 mm a move to +300 mm stops before 125 mm and `AxmStatusReadStop` shows a soft-limit stop bit (0x10).
- A move toward the +limit (hardware, mechanical 495 mm) stops with end-status bit 0 (0x01) and `AxmSignalReadLimit` reports the + limit active.
- The program leaves the + limit by moving in the negative direction and `AxmSignalReadServoAlarm` reports no alarm.

## API reference (manual pages)

| Function | Where |
|----------|-------|
| `AxmSignalSetLimit` | AXM p. 335 |
| `AxmSignalReadLimit` | AXM p. 340 |
| `AxmSignalSetSoftLimit` | AXM p. 342 |
| `AxmSignalServoOn` | AXM p. 353 |
| `AxmSignalIsServoOn` | AXM p. 356 |
| `AxmSignalReadServoAlarm` | AXM p. 333 |
| `AxmSignalServoAlarmReset` | AXM p. 358 |
| `AxmStatusReadStop` | AXM p. 384 |
| `AxmStatusReadMechanical` | AXM p. 387 |

## Hints

- Limit levels: 0 = B contact (normally closed, the simulator wiring), 1 = A contact, 2 = not used. A wrong level makes the limit permanently active.
- `AxmSignalSetSoftLimit(axis, use, stopMode, selection, positivePos, negativePos)`: selection 0 = command position.
- Home is not done yet, so counter 0 is the power-on position (mechanical 250 mm): the + hardware limit is at counter +245.

## How to work

1. Read the manual pages above and the **Cheat sheet** tab (Vietnamese) in the Code IDE.
2. Fill in the `TODO` blocks of `src/main.cpp`.
3. Press **Build & Run** (F5) and compare the output and the 3-D view with the acceptance criteria.
4. Return codes: 0 success, 4101 invalid axis, 4113 invalid velocity, 4152 already in motion, 4254 unit is zero, 4255 invalid setting, 1054 not supported by the simulator.
