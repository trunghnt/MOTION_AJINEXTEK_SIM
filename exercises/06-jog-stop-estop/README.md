# Exercise 06 - Jog velocity move, decelerating stop and emergency stop (Chạy vận tốc liên tục, MoveStop & EStop)

**Machine:** a. Ball-screw axis (select it in the machine list; the exercise selector does this for you).  **Level:** 2 / 4

## Goal

Run axis 0 continuously (jog), stop it with a controlled deceleration, then repeat and stop it with an emergency stop; compare the stopping distance.

## Acceptance criteria

- `AxmMoveVel` starts the jog at +150 mm/s; after 1.5 s the velocity read back is 150 +-5 mm/s.
- `AxmMoveStop(0, 500.0)` stops the axis smoothly; the stop distance is printed.
- `AxmMoveEStop` stops it with the stop distance much shorter; end status bit 0x400 is set.
- `AxmMoveSStop` is used once as the third way to stop.

## API reference (manual pages)

| Function | Where |
|----------|-------|
| `AxmMoveVel` | AXM p. 462 |
| `AxmMoveStop` | AXM p. 480 |
| `AxmMoveEStop` | AXM p. 482 |
| `AxmMoveSStop` | AXM p. 484 |
| `AxmStatusReadVel` | AXM p. 390 |
| `AxmStatusReadStop` | AXM p. 384 |
| `AxmStatusGetCmdPos` | AXM p. 402 |

## Hints

- The velocity sign sets the direction.
- A jog never ends by itself: always stop it before the +limit at counter +245.

## How to work

1. Read the manual pages above and the **Cheat sheet** tab (Vietnamese) in the Code IDE.
2. Fill in the `TODO` blocks of `src/main.cpp`.
3. Press **Build & Run** (F5) and compare the output and the 3-D view with the acceptance criteria.
4. Return codes: 0 success, 4101 invalid axis, 4113 invalid velocity, 4152 already in motion, 4254 unit is zero, 4255 invalid setting, 1054 not supported by the simulator.
