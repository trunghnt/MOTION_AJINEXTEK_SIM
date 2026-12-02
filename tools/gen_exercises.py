#!/usr/bin/env python3
"""Generate exercises/NN-slug/{meta.json, README.md, src/main.cpp} (18 programming exercises, increasing difficulty).
README texts are English (like the starter projects); titles carry the Vietnamese name requested by the project owner.
API page numbers are looked up automatically in build/cheat/raw_functions.json (manual page of every function)."""
import json, os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "exercises")
RAW = {r["name"]: r for r in json.load(open(os.path.join(ROOT, "build", "cheat", "raw_functions.json"), encoding="utf-8"))}

HEAD = '''// Exercise %(n)s - %(title)s
// Machine: %(mname)s.  Read README.md first.  Replace every "TODO" so that the program meets the acceptance criteria.
// The vendor headers use C++ default arguments: compile as C++.
#include <windows.h>
#include <stdio.h>
#include <math.h>
#include "AXL.h"
#include "AXM.h"
#include "AXD.h"

static void waitIdle(long axis, DWORD timeoutMs = 30000) {          // wait until the pulse output of one axis has finished
    DWORD moving = 1, t0 = GetTickCount();
    while (GetTickCount() - t0 < timeoutMs) { AxmStatusReadInMotion(axis, &moving); if (!moving) return; Sleep(10); }
}
static void waitCoord(long coord, DWORD timeoutMs = 60000) {         // wait until an interpolation / queue has finished
    DWORD moving = 1, t0 = GetTickCount();
    while (GetTickCount() - t0 < timeoutMs) { AxmContiIsMotion(coord, &moving); if (!moving) return; Sleep(10); }
}
'''

SETUP = {
    "none": "",
    "screw": '''    // Provided set-up: ball-screw axis 0, 1 unit = 1 mm (1000 pulses per mm), servo on.
    if (AxlOpen(7) != AXT_RT_SUCCESS) { printf("AxlOpen failed\\n"); return 1; }
    AxmMotSetMoveUnitPerPulse(0, 1.0, 1000); AxmMotSetMaxVel(0, 1000.0); AxmMotSetAbsRelMode(0, POS_ABS_MODE);
    AxmSignalSetLimit(0, EMERGENCY_STOP, LOW, LOW); AxmSignalServoOn(0, ENABLE); Sleep(100);
''',
    "gantry": '''    // Provided set-up: gantry axes 0 X, 1 Y, 2 Z, 3 X2; 1 unit = 1 mm; servos on.
    if (AxlOpen(7) != AXT_RT_SUCCESS) { printf("AxlOpen failed\\n"); return 1; }
    const long pulsesPerMm[4] = {500, 1000, 2000, 500};
    for (long a = 0; a < 4; ++a) {
        AxmMotSetMoveUnitPerPulse(a, 1.0, pulsesPerMm[a]); AxmMotSetMaxVel(a, 1000.0); AxmMotSetProfileMode(a, SYM_S_CURVE_MODE);
        AxmMotSetAbsRelMode(a, POS_ABS_MODE); AxmSignalSetLimit(a, EMERGENCY_STOP, LOW, LOW); AxmSignalServoOn(a, ENABLE);
    }
    Sleep(100);
''',
    "pickup": '''    // Provided set-up: axis 0 rotary table (deg), axis 1 Z (mm, +up); servos on.
    if (AxlOpen(7) != AXT_RT_SUCCESS) { printf("AxlOpen failed\\n"); return 1; }
    AxmMotSetMoveUnitPerPulse(0, 36.0, 10000); AxmMotSetMoveUnitPerPulse(1, 10.0, 10000);
    for (long a = 0; a < 2; ++a) { AxmMotSetMaxVel(a, 600.0); AxmMotSetProfileMode(a, SYM_S_CURVE_MODE); AxmMotSetAbsRelMode(a, POS_ABS_MODE); AxmSignalSetLimit(a, EMERGENCY_STOP, LOW, LOW); AxmSignalServoOn(a, ENABLE); }
    Sleep(100);
''',
    "scara": '''    // Provided set-up: axes 0 table, 1 J1, 2 J2, 3 Z, 4 J4; units in degrees / mm; servos on.
    if (AxlOpen(7) != AXT_RT_SUCCESS) { printf("AxlOpen failed\\n"); return 1; }
    AxmMotSetMoveUnitPerPulse(0, 36.0, 10000); AxmMotSetMoveUnitPerPulse(4, 36.0, 10000);
    AxmMotSetMoveUnitPerPulse(1, 7.2, 10000);  AxmMotSetMoveUnitPerPulse(2, 7.2, 10000); AxmMotSetMoveUnitPerPulse(3, 10.0, 10000);
    for (long a = 0; a < 5; ++a) { AxmMotSetMaxVel(a, 600.0); AxmMotSetProfileMode(a, SYM_S_CURVE_MODE); AxmMotSetAbsRelMode(a, POS_ABS_MODE); AxmSignalSetLimit(a, EMERGENCY_STOP, LOW, LOW); AxmSignalServoOn(a, ENABLE); }
    Sleep(100);
''',
}
MNAME = {"screw": "a. Ball-screw axis", "gantry": "b. Gantry XYZ", "pickup": "c. Rotary table + pick-up", "scara": "d. Rotary table + SCARA"}
LETTER = {"screw": "a", "gantry": "b", "pickup": "c", "scara": "d"}

EX = []
def ex(**k): EX.append(k)

ex(slug="init-axis-info", title="Init the AXL library & query the hardware configuration (Khởi tạo thư viện AXL & truy vấn cấu hình phần cứng)", machine="gantry", setup="none",
   goal="Open the library, verify that a motion module exists and print a table of every axis (board, module position, module ID). Close the library correctly.",
   accept=["`AxlOpen` returns 0 and `AxlIsOpened()` is TRUE.", "The program prints `axes: 8` and one line per axis 0-3 with board number, module position and module ID.",
           "A deliberately invalid axis number (99) is reported with return code 4101 and its text from `AxlGetReturnCodeInfo`.", "`AxlClose()` is called before the program ends."],
   apis=["AxlOpen", "AxlIsOpened", "AxlGetLibVersion", "AxmInfoIsMotionModule", "AxmInfoGetAxisCount", "AxmInfoGetAxis", "AxmInfoGetFirstAxisNo", "AxlGetReturnCodeInfo", "AxlClose"],
   hints=["Always check the return value of `AxlOpen` (0 = `AXT_RT_SUCCESS`).", "`AxmInfoIsMotionModule` writes `STATUS_EXIST` into its output argument when a motion module is present."],
   body='''    // TODO 1: DWORD rc = AxlOpen(7);  check rc == AXT_RT_SUCCESS and AxlIsOpened()
    // TODO 2: print the library version (AxlGetLibVersion needs a char buffer of at least 30 bytes)
    // TODO 3: AxmInfoIsMotionModule(&status);  AxmInfoGetAxisCount(&count);  print "axes: <count>"
    // TODO 4: for axis 0..3 call AxmInfoGetAxis and print board, module position, module ID (hex)
    // TODO 5: call AxmInfoGetAxis(99, ...), print the return code and the text from AxlGetReturnCodeInfo
    // TODO 6: AxlClose();
''')

ex(slug="servo-parameters", title="Servo axis electro-mechanical parameters: Unit/Pulse & velocity limits (Thiết lập thông số cơ-điện trục Servo)", machine="screw", setup="none",
   goal="Configure axis 0 so that 1 user unit = 1 mm, set the velocity limits and prove with the Get functions that the settings are stored.",
   accept=["`AxmMotGetMoveUnitPerPulse` returns Unit 1.0 / Pulse 1000.", "`AxmMotGetMaxVel` returns 800 and `AxmMotGetMinVel` returns 5.",
           "`AxmMotSetMoveUnitPerPulse(0, 0.0, 1000)` is rejected with 4254.", "A move started with a velocity above the maximum returns 4113 and no motion starts."],
   apis=["AxmMotSetMoveUnitPerPulse", "AxmMotGetMoveUnitPerPulse", "AxmMotSetMaxVel", "AxmMotGetMaxVel", "AxmMotSetMinVel", "AxmMotGetMinVel", "AxmMoveStartPos"],
   hints=["The simulated drive outputs 10000 pulses per motor turn and the screw lead is 10 mm, so 1000 pulses = 1 mm.", "Velocity and acceleration units follow Unit/Pulse (mm/s and mm/s^2 here)."],
   body='''    // TODO 1: AxlOpen(7)
    // TODO 2: AxmMotSetMoveUnitPerPulse(0, 1.0, 1000)  and read it back with AxmMotGetMoveUnitPerPulse
    // TODO 3: AxmMotSetMaxVel(0, 800.0); AxmMotSetMinVel(0, 5.0); read both back and print them
    // TODO 4: try an invalid Unit (0.0) and print the return code (expected 4254)
    // TODO 5: AxmMoveStartPos(0, 100.0, 900.0, 1000.0, 1000.0) -> velocity above the maximum, print the return code (expected 4113)
    // TODO 6: AxlClose()
''')

ex(slug="protection-signals", title="Mechanical protection signals, soft limits, servo-on & alarm (Tín hiệu bảo vệ cơ khí, giới hạn mềm, servo on/alarm)", machine="screw", setup="screw",
   goal="Configure the limit sensors and a software limit, show that a move is stopped by each of them, and handle a servo alarm.",
   accept=["`AxmSignalIsServoOn` reports ON after `AxmSignalServoOn`.", "With a soft limit at +120 mm a move to +300 mm stops before 125 mm and `AxmStatusReadStop` shows a soft-limit stop bit (0x10).",
           "A move toward the +limit (hardware, mechanical 495 mm) stops with end-status bit 0 (0x01) and `AxmSignalReadLimit` reports the + limit active.",
           "The program leaves the + limit by moving in the negative direction and `AxmSignalReadServoAlarm` reports no alarm."],
   apis=["AxmSignalSetLimit", "AxmSignalReadLimit", "AxmSignalSetSoftLimit", "AxmSignalServoOn", "AxmSignalIsServoOn", "AxmSignalReadServoAlarm", "AxmSignalServoAlarmReset", "AxmStatusReadStop", "AxmStatusReadMechanical"],
   hints=["Limit levels: 0 = B contact (normally closed, the simulator wiring), 1 = A contact, 2 = not used. A wrong level makes the limit permanently active.",
          "`AxmSignalSetSoftLimit(axis, use, stopMode, selection, positivePos, negativePos)`: selection 0 = command position.",
          "Home is not done yet, so counter 0 is the power-on position (mechanical 250 mm): the + hardware limit is at counter +245."],
   body='''    // Axis 0 is ready (see the set-up above). Counter 0 = power-on position.
    // TODO 1: read AxmSignalIsServoOn and print it
    // TODO 2: AxmSignalSetSoftLimit(0, ENABLE, EMERGENCY_STOP, 0, 120.0, -120.0)
    // TODO 3: AxmMoveStartPos(0, 300.0, 200.0, 2000.0, 2000.0); waitIdle(0); print AxmStatusReadStop (expected bit 0x10) and the position
    // TODO 4: disable the soft limit, move to +300 again: the hardware limit must stop it; print AxmSignalReadLimit and AxmStatusReadMechanical
    // TODO 5: move back to 0, read AxmSignalReadServoAlarm; if an alarm is active call AxmSignalServoAlarmReset
    AxlClose();
''')

ex(slug="axis-io", title="Universal axis I/O: bit and word access (Điều khiển ngõ vào/ra đa năng trên trục)", machine="screw", setup="screw",
   goal="Write and read the universal output bits of axis 0 and read its universal inputs, both bit-wise and as a word.",
   accept=["`AxmSignalWriteOutput(0, 0x05)` makes `AxmSignalReadOutput` return 0x05.", "Bits are switched individually with `AxmSignalWriteOutputBit` and verified with `AxmSignalReadOutputBit`.",
           "Input bit 0 is read with `AxmSignalReadInputBit` and the whole word with `AxmSignalReadInput`.", "The program prints a two-row table (outputs, inputs) with bits 0-3."],
   apis=["AxmSignalWriteOutput", "AxmSignalReadOutput", "AxmSignalWriteOutputBit", "AxmSignalReadOutputBit", "AxmSignalReadInput", "AxmSignalReadInputBit"],
   hints=["Toggle input bits with the DI buttons of the I/O card in the Simulator tab while the program waits.", "Bit numbers start at 0; the word value is the sum of the bit weights."],
   body='''    // TODO 1: AxmSignalWriteOutput(0, 0x05); read it back with AxmSignalReadOutput and print it in hex
    // TODO 2: switch bit 1 on and bit 0 off with AxmSignalWriteOutputBit; print each bit with AxmSignalReadOutputBit
    // TODO 3: print "press a DI button" and poll AxmSignalReadInputBit(0, 0, &on) for 5 s; print the word from AxmSignalReadInput
    // TODO 4: print the bit table (outputs and inputs, bits 0..3)
    AxlClose();
''')

ex(slug="ptp-profiles", title="Point-to-point move: trapezoid vs asymmetric S-curve (Điều khiển dịch chuyển điểm tới điểm)", machine="screw", setup="screw",
   goal="Move axis 0 by the same distance with a symmetric trapezoid and with an asymmetric S-curve profile and compare the acceleration behaviour.",
   accept=["Both moves end at 200 mm (+-0.1 mm).", "The program samples `AxmStatusReadVel` every 20 ms and prints the maximum |acceleration| of each profile.",
           "The S-curve profile shows a clearly lower maximum acceleration step (smoother start) than the trapezoid.", "Profiles are selected with `AxmMotSetProfileMode` (0 = symmetric trapezoid, 4 = asymmetric S-curve)."],
   apis=["AxmMotSetProfileMode", "AxmMotGetProfileMode", "AxmMotSetAccelJerk", "AxmMoveStartPos", "AxmMovePos", "AxmStatusReadVel"],
   hints=["Asymmetric profiles use different acceleration and deceleration values.", "Acceleration = (v[k] - v[k-1]) / dt. Use the same velocity and acceleration values for both profiles."],
   body='''    // TODO: write a helper  double runAndMeasure(long profile)  that
    //   1. sets AxmMotSetProfileMode(0, profile) and (S-curve only) AxmMotSetAccelJerk(0, 50.0)
    //   2. starts AxmMoveStartPos to the other end (200 mm, then back to 0) with 300 mm/s, 1500 mm/s^2 acceleration, 1000 mm/s^2 deceleration
    //   3. samples AxmStatusReadVel every 20 ms until AxmStatusReadInMotion is 0 and returns the largest |dv/dt|
    // Print the result for profile 0 and profile 4, then compare.
    AxlClose();
''')

ex(slug="jog-stop-estop", title="Jog velocity move, decelerating stop and emergency stop (Chạy vận tốc liên tục, MoveStop & EStop)", machine="screw", setup="screw",
   goal="Run axis 0 continuously (jog), stop it with a controlled deceleration, then repeat and stop it with an emergency stop; compare the stopping distance.",
   accept=["`AxmMoveVel` starts the jog at +150 mm/s; after 1.5 s the velocity read back is 150 +-5 mm/s.", "`AxmMoveStop(0, 500.0)` stops the axis smoothly; the stop distance is printed.",
           "`AxmMoveEStop` stops it with the stop distance much shorter; end status bit 0x400 is set.", "`AxmMoveSStop` is used once as the third way to stop."],
   apis=["AxmMoveVel", "AxmMoveStop", "AxmMoveEStop", "AxmMoveSStop", "AxmStatusReadVel", "AxmStatusReadStop", "AxmStatusGetCmdPos"],
   hints=["The velocity sign sets the direction.", "A jog never ends by itself: always stop it before the +limit at counter +245."],
   body='''    // TODO 1: AxmMoveVel(0, +150.0, 1000.0, 1000.0); Sleep(1500); read velocity and position p1
    // TODO 2: AxmMoveStop(0, 500.0); waitIdle(0); print distance = position - p1
    // TODO 3: go back to 0, repeat the jog, then AxmMoveEStop(0); print the stop distance and AxmStatusReadStop
    // TODO 4: repeat once more and stop with AxmMoveSStop(0)
    AxlClose();
''')

ex(slug="touch-probe-capture", title="Touch-probe signal search and hard position latch (Dò tín hiệu chạm & chốt vị trí cứng)", machine="gantry", setup="gantry",
   goal="Lower the Z axis until the touch probe closes, latch the position, and report the height of the glass surface.",
   accept=["Z moves down at <= 20 mm/s and stops after the probe input (axis 2 universal input IN2, detect signal 6) goes active.", "`AxmMoveGetCapturePos` returns the latched actual position (target 1).",
           "The program prints the surface height in mm above the table, computed from the captured counter (Z counter 0 = 60 mm mechanical).", "Z is lifted back to counter 0 afterwards."],
   apis=["AxmMoveSignalCapture", "AxmMoveGetCapturePos", "AxmMoveSignalSearch", "AxmStatusReadInMotion", "AxmMovePos"],
   hints=["`AxmMoveSignalCapture(axis, vel, accel, detectSignal, edge, target, stopMode)`: detectSignal 6 = universal input 2, edge 1 = rising, target 1 = actual position, stopMode 1 = decelerate.",
          "Mechanical Z = 60 + counter, so the surface height = 60 + captured counter (about 2 mm at the glass centre).",
          "Do not drive the tip more than 1.5 mm below the surface: servo alarm 99 (collision)."],
   body='''    // TODO 1: move X and Y to counter 0 (glass centre) with AxmMoveMultiPos
    // TODO 2: AxmMoveSignalCapture(2, -20.0, 200.0, 6, 1, 1, 1);  waitIdle(2);
    // TODO 3: AxmMoveGetCapturePos(2, &cap);  surface = 60.0 + cap;  print it
    // TODO 4: AxmMovePos(2, 0.0, 100.0, 1000.0, 1000.0)
    AxlClose();
''')

ex(slug="homing-sequence", title="Machine homing: the 5-step sequence of the AXM manual (Quy trình dò gốc tọa độ máy nhiều bước)", machine="screw", setup="screw",
   goal="Home axis 0 twice: (1) with the library routine `AxmHomeSetStart`, (2) with your own sequence of `AxmMoveSignalSearch` calls that follows the manual's steps. "
        "NOTE: the AXM manual (Home Search Drive, p. 63-64) describes **5 steps**, not 7: 1 fast search of the home sensor, 2 down-edge search in the reverse direction, 3 up-edge search again, 4 Z-phase down-edge, 5 Z-phase up-edge.",
   accept=["`AxmHomeGetResult` returns `HOME_SUCCESS` (0x01) for the library routine and the counters are 0 afterwards.", "Your manual sequence ends at the same mechanical position (+-0.05 mm) as the library routine.",
           "Each step prints its name, velocity and the detected position.", "The Z-phase option (`AxmHomeSetMethod(..., uZphas = 1)`) is exercised once."],
   apis=["AxmHomeSetMethod", "AxmHomeSetVel", "AxmHomeSetStart", "AxmHomeGetResult", "AxmHomeGetRate", "AxmMoveSignalSearch", "AxmStatusSetCmdPos", "AxmStatusSetActPos"],
   hints=["`lHmDir`: 1 = positive, 0 = negative search direction (manual p. 63). The home dog is at 100..120 mm mechanical; power-on is 250 mm, so search negative.",
          "Velocities (VelFirst, VelSecond, VelThird, VelLast) decrease: 80, 40, 10, 5 mm/s are good values.", "After your manual sequence set both counters to 0 with `AxmStatusSetCmdPos` / `AxmStatusSetActPos`."],
   body='''    // Part 1: library routine
    // TODO 1: AxmHomeSetMethod(0, 0, HomeSensor, 0, 100.0, 0.0);  AxmHomeSetVel(0, 80.0, 40.0, 10.0, 5.0, 800.0, 800.0);  AxmHomeSetStart(0);
    // TODO 2: poll AxmHomeGetRate until progress is 100; check AxmHomeGetResult == HOME_SUCCESS; read the counters
    // Part 2: your own sequence (move away first: AxmMovePos(0, 150.0, ...)), signal 4 = home sensor, edge 1 = up (entering), 0 = down (leaving)
    // TODO 3: step 1 AxmMoveSignalSearch(0, -80.0, 800.0, 4, 1, 1)  (fast, negative direction, stop at the up edge)
    // TODO 4: step 2 AxmMoveSignalSearch(0, +40.0, 800.0, 4, 0, 1)  (reverse, until the sensor is left)
    // TODO 5: step 3 AxmMoveSignalSearch(0, -10.0, 800.0, 4, 1, 0)  (slow, up edge again, emergency stop)
    // TODO 6: Z-phase steps (4, 5) with signal 5; then set the counters to 0 and compare with part 1
    AxlClose();
''')

ex(slug="dynamics-monitor", title="Monitor dynamics, following error and the mechanical signal dictionary (Giám sát trạng thái động lực học, sai số bám)", machine="screw", setup="screw",
   goal="While axis 0 performs a move, log velocity, command/actual position, following error and decode the drive-status, end-status and mechanical-signal words.",
   accept=["A table with at least 20 rows (time, cmd, act, error, velocity, drive status) is printed during a 300 mm/s move.", "The drive status shows UP (accelerating), CONST and DOWN (decelerating) phases at the right moments.",
           "After the move the end status and the mechanical word are decoded with names (limit, home, in-position...).", "The maximum following error is reported."],
   apis=["AxmStatusReadVel", "AxmStatusGetCmdPos", "AxmStatusGetActPos", "AxmStatusReadPosError", "AxmStatusReadMotion", "AxmStatusReadStop", "AxmStatusReadMechanical", "AxmStatusReadDriveDistance"],
   hints=["Drive status bits (`AxmStatusReadMotion`): bit0 BUSY, bit1 DOWN, bit2 CONST, bit3 UP, bit5 preset-distance drive, bit15 pulse out.",
          "Mechanical word (`AxmStatusReadMechanical`): bit0 +limit, bit1 -limit, bit4 alarm, bit5 in-position, bit7 home sensor."],
   body='''    // TODO 1: start AxmMoveStartPos(0, 200.0, 300.0, 1500.0, 1500.0)
    // TODO 2: loop every 20 ms until AxmStatusReadInMotion == 0: read vel, cmd, act, pos error, drive status; print one row; keep the max |error|
    // TODO 3: write a function  const char* decodeDrive(DWORD)  that returns "UP", "CONST", "DOWN" or "-" from bits 3, 2, 1
    // TODO 4: after the move print AxmStatusReadStop and AxmStatusReadMechanical decoded bit by bit
    AxlClose();
''')

ex(slug="multi-axis-ptp", title="Simultaneous multi-axis PTP move (Điều khiển đa trục đồng thời)", machine="gantry", setup="gantry",
   goal="Start X, Y and Z together with one call, compare the blocking and non-blocking variants and verify all axes finish at the right positions.",
   accept=["`AxmMoveStartMultiPos` returns immediately; `AxmStatusReadInMotion` is 1 for all three axes right after the call.", "`AxmMoveMultiPos` returns only after pulse output has finished.",
           "Target (X, Y, Z) = (120, 80, -20) mm counters; final positions are within 0.2 mm.", "A second call while an axis is still moving returns 4152 and starts nothing."],
   apis=["AxmMoveStartMultiPos", "AxmMoveMultiPos", "AxmStatusReadInMotion", "AxmStatusGetActPos"],
   hints=["Arrays: `long ids[3] = {0,1,2}; double pos[3], vel[3], acc[3], dec[3];` and `lArraySize` = 3.", "All axes start together but finish at different times because their distances differ."],
   body='''    // TODO 1: fill the arrays and call AxmMoveStartMultiPos(3, ids, pos, vel, acc, dec); print the return code
    // TODO 2: immediately read AxmStatusReadInMotion for each axis; call AxmMoveStartMultiPos again and print the return code (expected 4152)
    // TODO 3: wait for all axes, print the final positions
    // TODO 4: return to 0 with the blocking AxmMoveMultiPos and measure the time of the call with GetTickCount()
    AxlClose();
''')

ex(slug="interpolation", title="Linear, circular and helical interpolation (Nội suy đường thẳng, cung tròn và đường xoắn ốc 3D)", machine="gantry", setup="gantry",
   goal="Draw a line, a half circle and a helix with the interpolation APIs.",
   accept=["Coordinate system 0 = (X, Y) and 1 = (X, Y, Z) are mapped with `AxmContiSetAxisMap`.", "`AxmLineMove` from (0,0) to (60,40): the maximum deviation from the straight line stays below 1 mm.",
           "`AxmCircleCenterMove` around centre (0,0) from (30,0) to (-30,0) counter-clockwise: radius stays within 30 +-1 mm.", "`AxmHelixCenterMove` with the same arc and Z rising 10 mm ends at (-30, 0, +10)."],
   apis=["AxmContiSetAxisMap", "AxmLineMove", "AxmCircleCenterMove", "AxmCirclePointMove", "AxmCircleRadiusMove", "AxmCircleAngleMove", "AxmHelixCenterMove", "AxmContiIsMotion"],
   hints=["Map the axes in increasing axis order; the lowest axis is the master of the coordinate system.", "Direction: `DIR_CCW` = 0, `DIR_CW` = 1. The arc start is the current position.",
          "`AxmLineMove` returns when the move has started; wait with `AxmContiIsMotion`."],
   body='''    // TODO 1: long m2[2] = {0, 1}; AxmContiSetAxisMap(0, 2, m2);   long m3[3] = {0, 1, 2}; AxmContiSetAxisMap(1, 3, m3);
    // TODO 2: AxmLineMove(0, end, 100.0, 1000.0, 1000.0) to (30, 0) first, then to (60, 40); waitCoord(0)
    // TODO 3: move to the arc start (30, 0); AxmCircleCenterMove(0, axes, centre, end, 100.0, 1000.0, 1000.0, DIR_CCW)
    // TODO 4: AxmHelixCenterMove(1, 0, 0, -30, 0, zEnd, 100.0, 1000.0, 1000.0, DIR_CCW); print the end position
    AxlClose();
''')

ex(slug="conti-queue", title="High-speed continuous interpolation queue / look-ahead (Hàng đợi nội suy liên tục tốc độ cao)", machine="gantry", setup="gantry",
   goal="Store a 6-node path (4 lines + 2 arcs) in the continuous-interpolation queue and run it without stopping between nodes.",
   accept=["`AxmContiBeginNode` / `AxmContiEndNode` bracket the registration; nothing moves before `AxmContiStart`.", "`AxmContiGetNodeNum` returns 6 before the start.",
           "The path velocity does not drop to zero between nodes (sampled with `AxmStatusReadVel`).", "The path ends at its start point (+-0.3 mm); `AxmContiWriteClear` empties the queue afterwards."],
   apis=["AxmContiSetAxisMap", "AxmContiSetAbsRelMode", "AxmContiBeginNode", "AxmContiEndNode", "AxmContiStart", "AxmContiIsMotion", "AxmContiGetNodeNum", "AxmContiGetTotalNodeNum", "AxmContiWriteClear"],
   hints=["`AxmContiStart(coord, profileSet, angle)`: profileSet 0 = speed-specified interpolation, 1 = node accel/decel, 2 = automatic (uses `angle`).",
          "Stop a running queue with `AxmMoveSStop` / `AxmMoveEStop` on the master axis."],
   body='''    // TODO 1: AxmContiSetAxisMap(0, 2, {0, 1}); AxmContiSetAbsRelMode(0, POS_ABS_MODE)
    // TODO 2: AxmContiBeginNode(0); register: line to (40,0), arc (centre (40,10) end (50,10)), line to (50,40), line to (0,40), ... AxmContiEndNode(0)
    // TODO 3: print AxmContiGetNodeNum; AxmContiStart(0, 0, 0);
    // TODO 4: sample AxmStatusReadVel of axis 0 and 1 while AxmContiIsMotion is 1; print the minimum speed seen between the first and last 10 %% of the time
    // TODO 5: AxmContiWriteClear(0)
    AxlClose();
''')

ex(slug="override-crc", title="Real-time velocity/position override and CRC pulse (Ghi đè vận tốc/vị trí thời gian thực & xung xóa sai lệch CRC)", machine="screw", setup="screw",
   goal="Change the speed and the target of a running move on the fly, then use the CRC output to clear the drive's deviation counter.",
   accept=["A move to +200 mm at 100 mm/s is overridden to 250 mm/s after 0.5 s (`AxmOverrideVel`); the velocity read back confirms it.", "The target is changed to +120 mm during the move (`AxmOverridePos`); the axis stops at 120 mm.",
           "`AxmOverrideAccelVelDecel` changes acceleration and velocity together once.", "`AxmCrcSetMaskLevel` enables CRC and `AxmCrcSetOutput(0, 1)` / `(0, 0)` is pulsed; the program prints the following error before and after."],
   apis=["AxmOverrideVel", "AxmOverridePos", "AxmOverrideAccelVelDecel", "AxmOverrideSetMaxVel", "AxmCrcSetMaskLevel", "AxmCrcGetMaskLevel", "AxmCrcSetOutput", "AxmCrcGetOutput"],
   hints=["The override velocity must not exceed the axis maximum velocity.", "CRC clears the remaining pulses of the servo drive; use level A contact (1) in this simulator."],
   body='''    // TODO 1: AxmMoveStartPos(0, 200.0, 100.0, 1000.0, 1000.0); Sleep(500); AxmOverrideVel(0, 250.0); print AxmStatusReadVel
    // TODO 2: Sleep(300); AxmOverridePos(0, 120.0); waitIdle(0); print the position
    // TODO 3: start another move and call AxmOverrideAccelVelDecel(0, 150.0, 800.0, 800.0)
    // TODO 4: AxmCrcSetMaskLevel(0, 1, 0); AxmCrcSetOutput(0, 1); Sleep(50); AxmCrcSetOutput(0, 0); print the following error
    AxlClose();
''')

ex(slug="gantry-link-trigger-mpg", title="Gantry master-slave, electronic gear, trigger output and MPG hand-wheel (Đồng bộ cổng trục, Link, trigger & MPG)", machine="gantry", setup="gantry",
   goal="Synchronise X2 to X with the gantry function, couple Z to Y with an electronic gear, output a trigger every 5 mm and drive X with the MPG hand-wheel.",
   accept=["After `AxmGantrySetEnable(0, 3, ...)` a move of X moves X2 identically (difference < 0.1 mm); `AxmGantryGetEnable` reports ON; `AxmGantrySetDisable` releases it.",
           "`AxmLinkSetMode(1, 2, 0.5)`: moving Y by 20 mm moves Z by 10 mm; `AxmLinkResetMode` removes the gear.", "`AxmTriggerSetTimeLevel` + `AxmTriggerSetAbsPeriod(0, 0, 5.0)` produce one trigger pulse per 5 mm of X (watch the I/O card / counts); `AxmTriggerSetReset` stops them.",
           "`AxmMPGSetEnable` + `AxmMPGSetRatio` enable the hand-wheel: while the program waits, turn the hand-wheel in the Simulator (MPG buttons) and X follows."],
   apis=["AxmGantrySetEnable", "AxmGantryGetEnable", "AxmGantrySetDisable", "AxmLinkSetMode", "AxmLinkGetMode", "AxmLinkResetMode", "AxmTriggerSetTimeLevel", "AxmTriggerSetAbsPeriod", "AxmTriggerSetBlock", "AxmTriggerOnlyAbs", "AxmTriggerSetReset", "AxmMPGSetEnable", "AxmMPGSetRatio", "AxmMPGReset"],
   hints=["Commands to the slave axis are ignored while the gantry is enabled. Use the same units for master and slave.", "The gear ratio multiplies the master's displacement (0.5 = 50 %%).", "`AxmMPGSetEnable(axis, inputMethod, driveMode, distancePerPulse, velocity, accel)`."],
   body='''    // TODO 1: AxmGantrySetEnable(0, 3, 0, 0.0, 0.0); AxmMovePos(0, 80.0, 200.0, 2000.0, 2000.0); print X and X2; AxmGantrySetDisable(0, 3)
    // TODO 2: AxmLinkSetMode(1, 2, 0.5); AxmMovePos(1, 20.0, 100.0, 1000.0, 1000.0); print dY and dZ; AxmLinkResetMode(1)
    // TODO 3: AxmTriggerSetTimeLevel(0, 1000.0, 1, 0, 0); AxmTriggerSetAbsPeriod(0, 0, 5.0); move X by 40 mm; AxmTriggerSetReset(0)
    // TODO 4: AxmMPGSetEnable(0, 0, 0, 0.1, 100.0, 1000.0); AxmMPGSetRatio(0, 0.0, 4095.0); wait 10 s while you turn the hand-wheel; AxmMPGReset(0)
    AxlClose();
''')

ex(slug="glue-dispenser", title="Industrial application 1: CNC glue dispenser for a phone glass outline (Máy tra keo biên dạng kính điện thoại)", machine="gantry", setup="gantry",
   goal="Dispense a continuous glue bead around the outline of the 150 x 70 mm phone glass: a rectangle with 8 mm corner radius, 2 mm inside the glass edge, valve open only while moving along the path.",
   accept=["The path is one continuous-interpolation queue of 4 lines + 4 corner arcs (centre of the glass = X, Y counters (0, 0)).", "Z is lowered to 3 mm above the surface (mechanical 5 mm, counter -55) before the valve opens (digital output bit 0) and lifted afterwards.",
           "The glue bead (orange dots in the 3-D view) is a closed outline; no gap larger than 1 mm and no bead outside the glass.", "The valve is closed at the end and also when an error occurs; the program ends with all servos off."],
   apis=["AxmContiSetAxisMap", "AxmContiBeginNode", "AxmLineMove", "AxmCircleCenterMove", "AxmContiEndNode", "AxmContiStart", "AxmContiIsMotion", "AxdoWriteOutportBit", "AxmMovePos"],
   hints=["Glass half size 75 x 35 mm; the bead path is the rectangle with half size 73 x 33 mm. Corner arcs: radius 8, centres at (+-65, +-25).",
          "Start at (73, -25) going +Y (counter-clockwise).", "Switch the valve on after the Z move and before `AxmContiStart`; switch it off when `AxmContiIsMotion` returns 0."],
   body='''    // Counters: X, Y = 0 at the glass centre; Z counter 0 = 60 mm mechanical, surface at about 2 mm.
    // TODO 1: AxmContiSetAxisMap(0, 2, {0, 1}); move to the start point (73, -25) with AxmMoveMultiPos
    // TODO 2: AxmMovePos(2, -55.0, 100.0, 1000.0, 1000.0)   (tip 3 mm above the surface)
    // TODO 3: AxmContiBeginNode(0); register  line (73,25) -> arc (centre (65,25), end (65,33)) -> line (-65,33) -> arc -> line -> arc -> line -> arc ...; AxmContiEndNode(0)
    // TODO 4: AxdoWriteOutportBit(0, 0, 1);  AxmContiStart(0, 0, 0);  waitCoord(0);  AxdoWriteOutportBit(0, 0, 0)
    // TODO 5: lift Z (counter 0) and go back to (0, 0)
    AxlClose();
''')

ex(slug="rotary-indexer-pick-place", title="Industrial application 2: 6-station rotary indexer with interlocked pick-and-place (Bàn xoay chia độ 6 vị trí & tay gắp liên động)", machine="pickup", setup="pickup",
   goal="Transfer the three pieces (stations 0, 2, 4) to the empty stations next to them (1, 3, 5) with a pick-and-place cycle that respects the mechanical interlock.",
   accept=["Z is never below the safe height (40 mm mechanical = counter -30) while the table moves; no collision alarm (99).", "Every cycle: wait for DI0 (piece present), lower Z, close the gripper and wait for DI1, lift, index the table by -60 deg, lower, open, wait for DI2, lift.",
           "At the end stations 1, 3, 5 hold the pieces and the 3-D view shows 3 placed pieces, 0 dropped.", "Each wait has a timeout and the program stops safely (servo off) if a sensor does not respond."],
   apis=["AxmMovePos", "AxmMoveStartPos", "AxdoWriteOutportBit", "AxdiReadInportBit", "AxmStatusReadInMotion", "AxmStatusReadVel"],
   hints=["Table counter 0 = station 0 under the arm. Station n is under the arm at table angle -60 x n deg.", "Because the first station (0) holds a piece, after the transfer index by -120 deg to reach station 2, and so on.",
          "Write helper functions `pick()` and `place()`; call `waitInput(bit, level, timeout)` for the sensors."],
   body='''    // Z counter 0 = 70 mm (top). Gripper height 8 mm = counter -62. Safe height 40 mm = counter -30.
    // TODO: for (int k = 0; k < 3; ++k) {
    //   - pick():  wait DI0 -> AxmMovePos(1, -62.0, ...) -> DO0 = 1 -> wait DI1 -> AxmMovePos(1, 0.0, ...)      (Z up first)
    //   - AxmMovePos(0, tableTarget, ...)  tableTarget = -60 - 120 * k   (empty station comes under the arm)
    //   - place(): AxmMovePos(1, -62.0, ...) -> DO0 = 0 -> wait DI2 -> AxmMovePos(1, 0.0, ...)
    //   - AxmMovePos(0, -120 * (k + 1), ...)  (next filled station under the arm)
    // }
    AxlClose();
''')

ex(slug="scara-tray-3x2", title="Industrial application 3: SCARA 4-DOF placing parts into a 3x2 tray [ECAT-UVERIFIED] (Robot SCARA xếp phôi vào khay 3x2)", machine="scara", setup="scara",
   goal="Pick the six pieces from the rotary table (index the table by 60 deg after each pick) and place them in the 3 x 2 tray, cell by cell, using inverse kinematics. "
        "[ECAT-UVERIFIED]: the real SCARA runs over EtherCAT; the EtherCAT part is not simulated and unverified.",
   accept=["The inverse kinematics keeps both joints inside +-125 deg and rejects unreachable points.", "All six pieces end in the tray (3-D view: 6 placed, 0 dropped); the table is indexed 60 deg between picks.",
           "Z only moves down to the pick height (counter -72) above a piece or a tray cell; the gripper closes only at the pick position and opens at the cell.", "Calling `AxlECatGetProductInfo` returns 1054 and the program prints a clear 'EtherCAT not simulated' message (UNVERIFIED)."],
   apis=["AxmMoveStartMultiPos", "AxmMoveMultiPos", "AxmMovePos", "AxmStatusReadInMotion", "AxdoWriteOutportBit", "AxlECatGetProductInfo"],
   hints=["Station 0 is at (260, -100) mm at table counter 0; a table move of -60 deg brings the next station there. Tray cell (r, c): x = 210 + 40 c, y = 100 + 40 r.",
          "IK: cos(th2) = (x^2 + y^2 - L1^2 - L2^2) / (2 L1 L2), th2 = acos(...), th1 = atan2(y, x) - atan2(L2 sin th2, L1 + L2 cos th2); counters are in degrees.", "The starter project of this machine contains `scaraIK()` and `moveTo()`."],
   body='''    // Copy scaraIK() and moveTo() from the starter project (template/scara) or write your own.
    // TODO 1: AxlECatGetProductInfo(1, &a, &b, &c) -> print the return code and the message "EtherCAT not simulated [UNVERIFIED]"
    // TODO 2: for (int i = 0; i < 6; ++i) {
    //   pick the piece at station 0:   moveTo(260, -100, 0) -> moveTo(260, -100, -72) -> gripper close -> moveTo(260, -100, 0)
    //   place into cell (i / 3, i % 3):  moveTo(210 + 40 * (i %% 3), 100 + 40 * (i / 3), 0) -> down -> gripper open -> up
    //   index the table: AxmMovePos(0, -60.0 * (i + 1), 120.0, 800.0, 800.0)
    // }
    AxlClose();
''')

ex(slug="probe-tilt-laser", title="Industrial application 4: 3-point touch-probe tilt compensation and position-synchronised laser marking (Dò chạm 3 điểm bù nghiêng & khắc laser)", machine="gantry", setup="gantry",
   goal="Measure the glass surface height at three points with the touch probe, compute the tilt plane, then mark a 60 mm line with the laser: the Z axis follows the plane and the laser fires every 2 mm using the trigger output.",
   accept=["Three probe measurements (e.g. at (-60,-25), (60,-25), (0,25)) are printed with the surface height of each.", "The plane z = a x + b y + c is computed; the tilt angles are printed and are close to 0.3 deg (X) and 0.2 deg (Y) (+-0.05 deg).",
           "During the marking line Z follows the plane (the gap tip-surface stays within 0.3 mm): use interpolation of X, Y and Z or short segments.", "The laser marks (red dots) are 2 mm apart along the line (`AxmTriggerSetAbsPeriod`) and the line is straight."],
   apis=["AxmMoveSignalCapture", "AxmMoveGetCapturePos", "AxmMoveMultiPos", "AxmContiSetAxisMap", "AxmLineMove", "AxmTriggerSetTimeLevel", "AxmTriggerSetAbsPeriod", "AxmTriggerSetReset", "AxdoWriteOutportBit"],
   hints=["Probe each point like exercise 7 (Z down at <= 20 mm/s, rising edge of signal 6, actual position), then lift Z before moving in X/Y.",
          "With surface heights h1, h2, h3 at three points solve the 3x3 system or use differences: a = (h2 - h1) / (x2 - x1) when y1 = y2.", "Use a 3-axis coordinate (X, Y, Z) so that the line and the height change are interpolated together."],
   body='''    // TODO 1: write measure(x, y) -> moves X,Y, probes Z (AxmMoveSignalCapture), lifts Z, returns surface height (60 + capture)
    // TODO 2: h1 = measure(-60,-25); h2 = measure(60,-25); h3 = measure(0, 25); compute a, b, c and the tilt angles; print them
    // TODO 3: move to the line start (-30, 0) at z = plane(-30, 0) + 1.5 mm above the surface
    // TODO 4: AxmContiSetAxisMap(1, 3, {0,1,2}); AxmTriggerSetTimeLevel(0, 1000.0, 1, 0, 0); AxmTriggerSetAbsPeriod(0, 0, 2.0)  (trigger source = X)
    // TODO 5: AxmLineMove(1, {30, 0, zEnd}, 20.0, 500.0, 500.0); waitCoord(1); AxmTriggerSetReset(0); lift Z
    AxlClose();
''')


def page(name):
    r = RAW.get(name)
    return ("%s p. %s" % (r["manual"], r["page"])) if r and r.get("page") else "header only"


def main():
    os.makedirs(OUT, exist_ok=True)
    index = []
    for i, e in enumerate(EX, 1):
        n = "%02d" % i
        d = os.path.join(OUT, "%s-%s" % (n, e["slug"]))
        os.makedirs(os.path.join(d, "src"), exist_ok=True)
        mach = e["machine"]
        meta = {"id": "%s-%s" % (n, e["slug"]), "number": i, "title": e["title"], "machine": mach, "level": 1 + (i - 1) * 4 // 18}
        json.dump(meta, open(os.path.join(d, "meta.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=1)
        rows = "\n".join("| `%s` | %s |" % (a, page(a)) for a in e["apis"])
        readme = "# Exercise %s - %s\n\n**Machine:** %s (select it in the machine list; the exercise selector does this for you).  **Level:** %d / 4\n\n## Goal\n\n%s\n\n## Acceptance criteria\n\n%s\n\n## API reference (manual pages)\n\n| Function | Where |\n|----------|-------|\n%s\n\n## Hints\n\n%s\n\n## How to work\n\n1. Read the manual pages above and the **Cheat sheet** tab (Vietnamese) in the Code IDE.\n2. Fill in the `TODO` blocks of `src/main.cpp`.\n3. Press **Build & Run** (F5) and compare the output and the 3-D view with the acceptance criteria.\n4. Return codes: 0 success, 4101 invalid axis, 4113 invalid velocity, 4152 already in motion, 4254 unit is zero, 4255 invalid setting, 1054 not supported by the simulator.\n" % (
            n, e["title"], MNAME[mach], meta["level"], e["goal"], "\n".join("- " + a for a in e["accept"]), rows, "\n".join("- " + a for a in e["hints"]))
        open(os.path.join(d, "README.md"), "w", encoding="utf-8", newline="\n").write(readme)
        body = e["body"].replace("%%", "%")
        main_cpp = (HEAD % {"n": n, "title": e["title"].split(" (")[0], "mname": MNAME[mach]}) + "\nint main() {\n" + SETUP[e["setup"]] + body + "    return 0;\n}\n"
        open(os.path.join(d, "src", "main.cpp"), "w", encoding="utf-8", newline="\n").write(main_cpp)
        index.append(meta)
    json.dump(index, open(os.path.join(OUT, "index.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    print("exercises:", len(EX))


if __name__ == "__main__":
    main()
