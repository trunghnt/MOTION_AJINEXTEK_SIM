# Ajinextek motion starter project

This project runs on the **simulated PCI-N804 controller** (8 pulse-output axes, axis 0 = one ball-screw axis).
Press **Build & Run** (F5): the program is compiled with MinGW-w64 and downloaded to the simulator.
The same source can later be linked against the vendor `AXL.lib` for real hardware.

> The vendor headers (`AXM.h`, ...) use C++ default arguments: write **C++ (`.cpp`)**, not plain C.

## Documents (folder `document/` of the simulator package)

| Document | Use it for |
|----------|-----------|
| `[COMMAND_MANUAL] ... Base_REF_AXL_ENG.pdf` (AXL Library User Manual) | library initialization, axis/channel numbering, `Axl*` functions |
| `[MOTION_LIBRARY] ... AXM_REF_ENG.pdf` (AXM Library Reference) | all `Axm*` motion functions |

## Programming steps

Read the chapter, then write the matching code (see `src/main.cpp`, STEP 1 ... 9).

1. **Initialize the library** - AXL manual, *AXL Overview > Library Initialization* (p. 8) and *Methods to allot axis number* (p. 17);
   reference pages `AxlOpen` (p. 23), `AxlIsOpened` (p. 28), `AxlClose` (p. 27).
2. **Verify the motion module and axes** - AXM manual, *Initialization And Exiting* (p. 17);
   `AxmInfoIsMotionModule`, `AxmInfoGetAxisCount`, `AxmInfoGetAxis`.
3. **Set the motion parameters** - AXM manual, *Motion Parameter* (p. 21), API list *Motion Parameter Setting API* (p. 238):
   `AxmMotSetMoveUnitPerPulse` (units per pulse), `AxmMotSetMaxVel`, `AxmMotSetMinVel`, `AxmMotSetProfileMode`, `AxmMotSetAbsRelMode`.
4. **Configure the signals** - AXM manual, *Motion Signal* (p. 31), *Input And Output Level Setting API* (p. 309):
   limit sensors (`AxmSignalSetLimit`), servo alarm (`AxmSignalSetServoAlarm`), in-position (`AxmSignalSetInpos`), then `AxmSignalServoOn`.
5. **Home search** - AXM manual, *Home Search Drive* (p. 61), *Home Search API* (p. 416):
   `AxmHomeSetMethod`, `AxmHomeSetVel`, `AxmHomeSetStart`, `AxmHomeGetRate`, `AxmHomeGetResult`.
6. **Move** - *Position Move API* (p. 455): `AxmMoveStartPos` (returns when pulse output starts), `AxmMovePos` (returns when it ends), `AxmMoveVel` (jog).
7. **Monitor** - *Checking Status API* (p. 377): `AxmStatusReadInMotion`, `AxmStatusReadMotion`, `AxmStatusReadStop`,
   `AxmStatusReadMechanical`, `AxmStatusGetCmdPos`, `AxmStatusGetActPos`.
8. **Stop / override** - `AxmMoveStop`, `AxmMoveSStop`, `AxmMoveEStop`; *Position / Velocity Override Move API* (p. 486): `AxmOverrideVel`, `AxmOverridePos`.
9. **Clean up** - `AxmSignalServoOn(axis, DISABLE)`, then `AxlClose()`.

## Simulated machine (defaults, editable in the Simulator tab)

| Item | Value |
|------|-------|
| Axis 0 | servo + ball screw, lead 10 mm, stroke 500 mm (mechanical position 0 ... 500 mm) |
| Command pulses | 10000 per motor revolution = 0.001 mm per pulse; use `AxmMotSetMoveUnitPerPulse(axis, 1.0, 1000)` for units of mm |
| Power-on position | 250 mm (counters start at 0) |
| Limit sensors | -limit at 5 mm, +limit at 495 mm, wired normally-closed (B contact, the `AxmSignalSetLimit` default) |
| Home sensor | dog between 100 mm and 120 mm, normally open (A contact) |
| Pushed object | 2 kg block starting at 300 mm in front of the pusher |
| Axes 1-7 | ideal axes without mechanics (their counters follow the commands exactly) |

## Return codes

`0` = `AXT_RT_SUCCESS`. Others used by the simulator: `1002` already open, `1053` library not open, `1054` not supported by the simulator,
`4101` invalid axis, `4113` invalid velocity, `4152` axis already in motion, `4254` unit is zero, `4255` invalid setting.
The *API monitor* shows every call with its return code and fidelity tier (green: simulated, amber: parameters stored only, red: unsupported).

## Tips

- Check the **Problems** tab after *Check* (F7) or *Build* (F6); click a problem to jump to the line.
- *Program output* shows what your program prints; *Stop* terminates it (the axis keeps its state, like a real controller).
