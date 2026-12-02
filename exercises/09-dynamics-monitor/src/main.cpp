// Exercise 09 - Monitor dynamics, following error and the mechanical signal dictionary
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
    // TODO 1: start AxmMoveStartPos(0, 200.0, 300.0, 1500.0, 1500.0)
    // TODO 2: loop every 20 ms until AxmStatusReadInMotion == 0: read vel, cmd, act, pos error, drive status; print one row; keep the max |error|
    // TODO 3: write a function  const char* decodeDrive(DWORD)  that returns "UP", "CONST", "DOWN" or "-" from bits 3, 2, 1
    // TODO 4: after the move print AxmStatusReadStop and AxmStatusReadMechanical decoded bit by bit
    AxlClose();
    return 0;
}
