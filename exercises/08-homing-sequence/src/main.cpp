// Exercise 08 - Machine homing: the 5-step sequence of the AXM manual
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
    // Part 1: library routine
    // TODO 1: AxmHomeSetMethod(0, 0, HomeSensor, 0, 100.0, 0.0);  AxmHomeSetVel(0, 80.0, 40.0, 10.0, 5.0, 800.0, 800.0);  AxmHomeSetStart(0);
    // TODO 2: poll AxmHomeGetRate until progress is 100; check AxmHomeGetResult == HOME_SUCCESS; read the counters
    // Part 2: your own sequence (move away first: AxmMovePos(0, 150.0, ...)), signal 4 = home sensor, edge 1 = up (entering), 0 = down (leaving)
    // TODO 3: step 1 AxmMoveSignalSearch(0, -80.0, 800.0, 4, 1, 1)  (fast, negative direction, stop at the up edge)
    // TODO 4: step 2 AxmMoveSignalSearch(0, +40.0, 800.0, 4, 0, 1)  (reverse, until the sensor is left)
    // TODO 5: step 3 AxmMoveSignalSearch(0, -10.0, 800.0, 4, 1, 0)  (slow, up edge again, emergency stop)
    // TODO 6: Z-phase steps (4, 5) with signal 5; then set the counters to 0 and compare with part 1
    AxlClose();
    return 0;
}
