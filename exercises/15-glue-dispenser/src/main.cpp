// Exercise 15 - Industrial application 1: CNC glue dispenser for a phone glass outline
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
    // Counters: X, Y = 0 at the glass centre; Z counter 0 = 60 mm mechanical, surface at about 2 mm.
    // TODO 1: AxmContiSetAxisMap(0, 2, {0, 1}); move to the start point (73, -25) with AxmMoveMultiPos
    // TODO 2: AxmMovePos(2, -55.0, 100.0, 1000.0, 1000.0)   (tip 3 mm above the surface)
    // TODO 3: AxmContiBeginNode(0); register  line (73,25) -> arc (centre (65,25), end (65,33)) -> line (-65,33) -> arc -> line -> arc -> line -> arc ...; AxmContiEndNode(0)
    // TODO 4: AxdoWriteOutportBit(0, 0, 1);  AxmContiStart(0, 0, 0);  waitCoord(0);  AxdoWriteOutportBit(0, 0, 0)
    // TODO 5: lift Z (counter 0) and go back to (0, 0)
    AxlClose();
    return 0;
}
