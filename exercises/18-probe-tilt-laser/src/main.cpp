// Exercise 18 - Industrial application 4: 3-point touch-probe tilt compensation and position-synchronised laser marking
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
    // TODO 1: write measure(x, y) -> moves X,Y, probes Z (AxmMoveSignalCapture), lifts Z, returns surface height (60 + capture)
    // TODO 2: h1 = measure(-60,-25); h2 = measure(60,-25); h3 = measure(0, 25); compute a, b, c and the tilt angles; print them
    // TODO 3: move to the line start (-30, 0) at z = plane(-30, 0) + 1.5 mm above the surface
    // TODO 4: AxmContiSetAxisMap(1, 3, {0,1,2}); AxmTriggerSetTimeLevel(0, 1000.0, 1, 0, 0); AxmTriggerSetAbsPeriod(0, 0, 2.0)  (trigger source = X)
    // TODO 5: AxmLineMove(1, {30, 0, zEnd}, 20.0, 500.0, 500.0); waitCoord(1); AxmTriggerSetReset(0); lift Z
    AxlClose();
    return 0;
}
