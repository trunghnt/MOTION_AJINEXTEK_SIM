// Ajinextek AXL starter program for the ROTARY TABLE + PICK-UP machine (simulated PCI-N804).
// Axes: 0 = rotary table (degrees), 1 = Z pick-up (mm, +up).  Digital I/O module 0: DO0 = close gripper,
// DI0 = piece under the pick-up station, DI1 = gripper closed, DI2 = gripper open, DI3 = Z up (safe).
// Follow README.md.  The vendor headers use C++ default arguments: compile as C++.
#include <windows.h>
#include <stdio.h>
#include "AXL.h"
#include "AXM.h"
#include "AXD.h"

enum { AX_TABLE = 0, AX_Z = 1 };
static void waitIdle(long axis, DWORD timeoutMs = 30000) {
    DWORD moving = 1, t0 = GetTickCount();
    while (GetTickCount() - t0 < timeoutMs) { AxmStatusReadInMotion(axis, &moving); if (!moving) return; Sleep(10); }
}
static bool waitInput(long bit, DWORD level, DWORD timeoutMs = 2000) {
    DWORD v = !level, t0 = GetTickCount();
    while (GetTickCount() - t0 < timeoutMs) { AxdiReadInportBit(0, bit, &v); if (v == level) return true; Sleep(10); }
    return false;
}

int main() {
    // ---- STEP 1: initialize ------------------------------------------------------------------------------------------
    if (AxlOpen(7) != AXT_RT_SUCCESS) { printf("AxlOpen failed\n"); return 1; }

    // ---- STEP 2: units: table 1 unit = 1 degree (36 deg per 10000 pulses), Z 1 unit = 1 mm (10 mm per 10000 pulses)
    AxmMotSetMoveUnitPerPulse(AX_TABLE, 36.0, 10000);
    AxmMotSetMoveUnitPerPulse(AX_Z, 10.0, 10000);
    for (long a = 0; a < 2; ++a) {
        AxmMotSetMaxVel(a, 600.0); AxmMotSetProfileMode(a, SYM_S_CURVE_MODE); AxmMotSetAbsRelMode(a, POS_ABS_MODE);
        AxmSignalSetLimit(a, EMERGENCY_STOP, LOW, LOW); AxmSignalServoOn(a, ENABLE);
    }
    Sleep(100);

    // ---- STEP 3: one transfer cycle: pick the piece of station 0, index the table by -60 deg, place it on station 1.
    // Power-on: table counter 0 = station 0 under the arm; Z counter 0 = 70 mm (top, safe), gripper height 8 mm = counter -62.
    if (!waitInput(0, 1)) printf("no piece under the arm\n");
    AxmMovePos(AX_Z, -62.0, 100.0, 1000.0, 1000.0);                  // lower the gripper (table is stopped: interlock respected)
    AxdoWriteOutportBit(0, 0, 1);                                     // close the gripper
    waitInput(1, 1);                                                  // wait for the "closed" sensor
    AxmMovePos(AX_Z, 0.0, 100.0, 1000.0, 1000.0);                    // lift (Z above the safe height: DI3 = 1)
    AxmMovePos(AX_TABLE, -60.0, 120.0, 800.0, 800.0);                // index the table, station 1 comes under the arm
    AxmMovePos(AX_Z, -62.0, 100.0, 1000.0, 1000.0);
    AxdoWriteOutportBit(0, 0, 0);                                     // open: the piece is placed on station 1
    waitInput(2, 1);
    AxmMovePos(AX_Z, 0.0, 100.0, 1000.0, 1000.0);

    // ---- STEP 4: clean up --------------------------------------------------------------------------------------------
    for (long a = 0; a < 2; ++a) AxmSignalServoOn(a, DISABLE);
    AxlClose();
    printf("done\n");
    return 0;
}
