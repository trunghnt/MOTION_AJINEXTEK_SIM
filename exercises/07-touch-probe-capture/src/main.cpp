// Exercise 07 - Touch-probe signal search and hard position latch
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
    // TODO 1: move X and Y to counter 0 (glass centre) with AxmMoveMultiPos
    // TODO 2: AxmMoveSignalCapture(2, -20.0, 200.0, 6, 1, 1, 1);  waitIdle(2);
    // TODO 3: AxmMoveGetCapturePos(2, &cap);  surface = 60.0 + cap;  print it
    // TODO 4: AxmMovePos(2, 0.0, 100.0, 1000.0, 1000.0)
    AxlClose();
    return 0;
}
