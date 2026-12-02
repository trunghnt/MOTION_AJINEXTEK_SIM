// Exercise 11 - Linear, circular and helical interpolation
// Machine: b. Gantry XYZ.  Read README.md first.  Replace every "TODO" so that the program meets the acceptance criteria.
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
    // Provided set-up: gantry axes 0 X, 1 Y, 2 Z, 3 X2; 1 unit = 1 mm; servos on.
    if (AxlOpen(7) != AXT_RT_SUCCESS) { printf("AxlOpen failed\n"); return 1; }
    const long pulsesPerMm[4] = {500, 1000, 2000, 500};
    for (long a = 0; a < 4; ++a) {
        AxmMotSetMoveUnitPerPulse(a, 1.0, pulsesPerMm[a]); AxmMotSetMaxVel(a, 1000.0); AxmMotSetProfileMode(a, SYM_S_CURVE_MODE);
        AxmMotSetAbsRelMode(a, POS_ABS_MODE); AxmSignalSetLimit(a, EMERGENCY_STOP, LOW, LOW); AxmSignalServoOn(a, ENABLE);
    }
    Sleep(100);
    // TODO 1: long m2[2] = {0, 1}; AxmContiSetAxisMap(0, 2, m2);   long m3[3] = {0, 1, 2}; AxmContiSetAxisMap(1, 3, m3);
    // TODO 2: AxmLineMove(0, end, 100.0, 1000.0, 1000.0) to (30, 0) first, then to (60, 40); waitCoord(0)
    // TODO 3: move to the arc start (30, 0); AxmCircleCenterMove(0, axes, centre, end, 100.0, 1000.0, 1000.0, DIR_CCW)
    // TODO 4: AxmHelixCenterMove(1, 0, 0, -30, 0, zEnd, 100.0, 1000.0, 1000.0, DIR_CCW); print the end position
    AxlClose();
    return 0;
}
