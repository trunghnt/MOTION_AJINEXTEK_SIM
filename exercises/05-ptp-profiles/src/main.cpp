// Exercise 05 - Point-to-point move: trapezoid vs asymmetric S-curve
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
    // TODO: write a helper  double runAndMeasure(long profile)  that
    //   1. sets AxmMotSetProfileMode(0, profile) and (S-curve only) AxmMotSetAccelJerk(0, 50.0)
    //   2. starts AxmMoveStartPos to the other end (200 mm, then back to 0) with 300 mm/s, 1500 mm/s^2 acceleration, 1000 mm/s^2 deceleration
    //   3. samples AxmStatusReadVel every 20 ms until AxmStatusReadInMotion is 0 and returns the largest |dv/dt|
    // Print the result for profile 0 and profile 4, then compare.
    AxlClose();
    return 0;
}
