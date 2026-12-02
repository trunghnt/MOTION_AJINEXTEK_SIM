// Exercise 16 - Industrial application 2: 6-station rotary indexer with interlocked pick-and-place
// Machine: c. Rotary table + pick-up.  Read README.md first.  Replace every "TODO" so that the program meets the acceptance criteria.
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
    // Provided set-up: axis 0 rotary table (deg), axis 1 Z (mm, +up); servos on.
    if (AxlOpen(7) != AXT_RT_SUCCESS) { printf("AxlOpen failed\n"); return 1; }
    AxmMotSetMoveUnitPerPulse(0, 36.0, 10000); AxmMotSetMoveUnitPerPulse(1, 10.0, 10000);
    for (long a = 0; a < 2; ++a) { AxmMotSetMaxVel(a, 600.0); AxmMotSetProfileMode(a, SYM_S_CURVE_MODE); AxmMotSetAbsRelMode(a, POS_ABS_MODE); AxmSignalSetLimit(a, EMERGENCY_STOP, LOW, LOW); AxmSignalServoOn(a, ENABLE); }
    Sleep(100);
    // Z counter 0 = 70 mm (top). Gripper height 8 mm = counter -62. Safe height 40 mm = counter -30.
    // TODO: for (int k = 0; k < 3; ++k) {
    //   - pick():  wait DI0 -> AxmMovePos(1, -62.0, ...) -> DO0 = 1 -> wait DI1 -> AxmMovePos(1, 0.0, ...)      (Z up first)
    //   - AxmMovePos(0, tableTarget, ...)  tableTarget = -60 - 120 * k   (empty station comes under the arm)
    //   - place(): AxmMovePos(1, -62.0, ...) -> DO0 = 0 -> wait DI2 -> AxmMovePos(1, 0.0, ...)
    //   - AxmMovePos(0, -120 * (k + 1), ...)  (next filled station under the arm)
    // }
    AxlClose();
    return 0;
}
