// Exercise 03 - Mechanical protection signals, soft limits, servo-on & alarm
// Machine: a. Ball-screw axis.  Read README.md first.  Replace every "TODO" so that the program meets the acceptance criteria.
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

int main() {
    // Provided set-up: ball-screw axis 0, 1 unit = 1 mm (1000 pulses per mm), servo on.
    if (AxlOpen(7) != AXT_RT_SUCCESS) { printf("AxlOpen failed\n"); return 1; }
    AxmMotSetMoveUnitPerPulse(0, 1.0, 1000); AxmMotSetMaxVel(0, 1000.0); AxmMotSetAbsRelMode(0, POS_ABS_MODE);
    AxmSignalSetLimit(0, EMERGENCY_STOP, LOW, LOW); AxmSignalServoOn(0, ENABLE); Sleep(100);
    // Axis 0 is ready (see the set-up above). Counter 0 = power-on position.
    // TODO 1: read AxmSignalIsServoOn and print it
    // TODO 2: AxmSignalSetSoftLimit(0, ENABLE, EMERGENCY_STOP, 0, 120.0, -120.0)
    // TODO 3: AxmMoveStartPos(0, 300.0, 200.0, 2000.0, 2000.0); waitIdle(0); print AxmStatusReadStop (expected bit 0x10) and the position
    // TODO 4: disable the soft limit, move to +300 again: the hardware limit must stop it; print AxmSignalReadLimit and AxmStatusReadMechanical
    // TODO 5: move back to 0, read AxmSignalReadServoAlarm; if an alarm is active call AxmSignalServoAlarmReset
    AxlClose();
    return 0;
}
