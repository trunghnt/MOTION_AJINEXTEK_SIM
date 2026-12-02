// Exercise 02 - Servo axis electro-mechanical parameters: Unit/Pulse & velocity limits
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
    // TODO 1: AxlOpen(7)
    // TODO 2: AxmMotSetMoveUnitPerPulse(0, 1.0, 1000)  and read it back with AxmMotGetMoveUnitPerPulse
    // TODO 3: AxmMotSetMaxVel(0, 800.0); AxmMotSetMinVel(0, 5.0); read both back and print them
    // TODO 4: try an invalid Unit (0.0) and print the return code (expected 4254)
    // TODO 5: AxmMoveStartPos(0, 100.0, 900.0, 1000.0, 1000.0) -> velocity above the maximum, print the return code (expected 4113)
    // TODO 6: AxlClose()
    return 0;
}
