// Exercise 17 - Industrial application 3: SCARA 4-DOF placing parts into a 3x2 tray [ECAT-UVERIFIED]
// Machine: d. Rotary table + SCARA.  Read README.md first.  Replace every "TODO" so that the program meets the acceptance criteria.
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
    // Provided set-up: axes 0 table, 1 J1, 2 J2, 3 Z, 4 J4; units in degrees / mm; servos on.
    if (AxlOpen(7) != AXT_RT_SUCCESS) { printf("AxlOpen failed\n"); return 1; }
    AxmMotSetMoveUnitPerPulse(0, 36.0, 10000); AxmMotSetMoveUnitPerPulse(4, 36.0, 10000);
    AxmMotSetMoveUnitPerPulse(1, 7.2, 10000);  AxmMotSetMoveUnitPerPulse(2, 7.2, 10000); AxmMotSetMoveUnitPerPulse(3, 10.0, 10000);
    for (long a = 0; a < 5; ++a) { AxmMotSetMaxVel(a, 600.0); AxmMotSetProfileMode(a, SYM_S_CURVE_MODE); AxmMotSetAbsRelMode(a, POS_ABS_MODE); AxmSignalSetLimit(a, EMERGENCY_STOP, LOW, LOW); AxmSignalServoOn(a, ENABLE); }
    Sleep(100);
    // Copy scaraIK() and moveTo() from the starter project (template/scara) or write your own.
    // TODO 1: AxlECatGetProductInfo(1, &a, &b, &c) -> print the return code and the message "EtherCAT not simulated [UNVERIFIED]"
    // TODO 2: for (int i = 0; i < 6; ++i) {
    //   pick the piece at station 0:   moveTo(260, -100, 0) -> moveTo(260, -100, -72) -> gripper close -> moveTo(260, -100, 0)
    //   place into cell (i / 3, i % 3):  moveTo(210 + 40 * (i % 3), 100 + 40 * (i / 3), 0) -> down -> gripper open -> up
    //   index the table: AxmMovePos(0, -60.0 * (i + 1), 120.0, 800.0, 800.0)
    // }
    AxlClose();
    return 0;
}
