// Ajinextek AXL starter program for the GANTRY XYZ machine (runs on the simulated PCI-N804).
// Axes: 0 = X, 1 = Y, 2 = Z (vertical, +up), 3 = X2 (slave of X).  Follow README.md, STEP 1 ... 7.
// The vendor headers use C++ default arguments: compile as C++.
#include <windows.h>
#include <stdio.h>
#include <math.h>
#include "AXL.h"
#include "AXM.h"
#include "AXD.h"

enum { AX_X = 0, AX_Y = 1, AX_Z = 2, AX_X2 = 3 };

static void waitCoord(long coord, DWORD timeoutMs = 60000) {         // interpolation finished?
    DWORD moving = 1, t0 = GetTickCount();
    while (GetTickCount() - t0 < timeoutMs) { AxmContiIsMotion(coord, &moving); if (!moving) return; Sleep(10); }
}

int main() {
    // ---- STEP 1: initialize the library and read the hardware configuration ----------------------------------
    if (AxlOpen(7) != AXT_RT_SUCCESS) { printf("AxlOpen failed\n"); return 1; }
    long axes = 0; AxmInfoGetAxisCount(&axes);
    printf("axes on the board: %ld\n", axes);
    for (long a = 0; a < 4; ++a) {
        long board = -1, module = -1; DWORD id = 0;
        AxmInfoGetAxis(a, &board, &module, &id);
        printf("axis %ld: board %ld, module %ld, module ID 0x%02lX\n", a, board, module, id);
    }

    // ---- STEP 2: units. Pulses per mm: X, X2 = 500 (20 mm lead), Y = 1000 (10 mm), Z = 2000 (5 mm) ----------
    const long pulsesPerMm[4] = {500, 1000, 2000, 500};
    for (long a = 0; a < 4; ++a) {
        AxmMotSetMoveUnitPerPulse(a, 1.0, pulsesPerMm[a]);          // 1 unit = 1 mm
        AxmMotSetMaxVel(a, 1000.0);
        AxmMotSetProfileMode(a, SYM_S_CURVE_MODE);
        AxmMotSetAbsRelMode(a, POS_ABS_MODE);
        AxmSignalSetLimit(a, EMERGENCY_STOP, LOW, LOW);             // limit switches are normally closed (B contact)
        AxmSignalServoOn(a, ENABLE);
    }
    Sleep(100);

    // ---- STEP 3: multi-axis point-to-point move (X and Y start together) ---------------------------------------
    long   ids[2] = {AX_X, AX_Y};
    double pos[2] = {100.0, 60.0}, vel[2] = {200.0, 200.0}, acc[2] = {2000.0, 2000.0};
    AxmMoveMultiPos(2, ids, pos, vel, acc, acc);                    // returns when pulse output has finished

    // ---- STEP 4: linear and circular interpolation (coordinate system 0 = X,Y) ------------------------------------
    long map[2] = {AX_X, AX_Y};
    AxmContiSetAxisMap(0, 2, map);
    double end1[2] = {140.0, 60.0};
    AxmLineMove(0, end1, 100.0, 1000.0, 1000.0); waitCoord(0);
    long cax[2] = {AX_X, AX_Y}; double centre[2] = {140.0, 40.0}, end2[2] = {120.0, 40.0};
    AxmCircleCenterMove(0, cax, centre, end2, 100.0, 1000.0, 1000.0, DIR_CCW); waitCoord(0);

    // ---- STEP 5: results -------------------------------------------------------------------------------------------
    double x = 0, y = 0; AxmStatusGetActPos(AX_X, &x); AxmStatusGetActPos(AX_Y, &y);
    printf("tool at X = %.3f mm, Y = %.3f mm\n", x, y);

    // ---- STEP 6: touch probe (exercise 7) and glue valve = digital output bit 0 (exercise 15) -------------------
    // AxmMoveSignalCapture(AX_Z, -20.0, 200.0, 6 /*IN2 = probe*/, 1 /*rising edge*/, 1 /*actual position*/, 1);
    // AxdoWriteOutportBit(0, 0, 1);

    // ---- STEP 7: back to the start, switch the servos off ---------------------------------------------------------
    double home0[2] = {0.0, 0.0}; AxmMoveMultiPos(2, ids, home0, vel, acc, acc);
    for (long a = 0; a < 4; ++a) AxmSignalServoOn(a, DISABLE);
    AxlClose();
    printf("done\n");
    return 0;
}
