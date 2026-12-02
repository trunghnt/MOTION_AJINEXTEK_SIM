// Exercise 13 - Real-time velocity/position override and CRC pulse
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
    // TODO 1: AxmMoveStartPos(0, 200.0, 100.0, 1000.0, 1000.0); Sleep(500); AxmOverrideVel(0, 250.0); print AxmStatusReadVel
    // TODO 2: Sleep(300); AxmOverridePos(0, 120.0); waitIdle(0); print the position
    // TODO 3: start another move and call AxmOverrideAccelVelDecel(0, 150.0, 800.0, 800.0)
    // TODO 4: AxmCrcSetMaskLevel(0, 1, 0); AxmCrcSetOutput(0, 1); Sleep(50); AxmCrcSetOutput(0, 0); print the following error
    AxlClose();
    return 0;
}
