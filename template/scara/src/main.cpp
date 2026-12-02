// Ajinextek AXL starter program for the ROTARY TABLE + SCARA machine (simulated PCI-N804).
// Axes: 0 = rotary table (deg), 1 = J1 (deg), 2 = J2 (deg), 3 = Z (mm, +up), 4 = J4 gripper rotation (deg).
// DO0 = close gripper.  EtherCAT (AxlECat*) is not supported by the simulator: [ECAT-UVERIFIED].
// Follow README.md.  The vendor headers use C++ default arguments: compile as C++.
#include <windows.h>
#include <stdio.h>
#include <math.h>
#include "AXL.h"
#include "AXM.h"
#include "AXD.h"

enum { AX_TABLE = 0, AX_J1 = 1, AX_J2 = 2, AX_Z = 3, AX_J4 = 4 };
static const double L1 = 200.0, L2 = 150.0, RAD2DEG = 180.0 / 3.14159265358979323846;

// Inverse kinematics (elbow selected by 'elbow' = +1 / -1). Returns false if the point is out of reach.
static bool scaraIK(double x, double y, int elbow, double* th1, double* th2) {
    double c2 = (x * x + y * y - L1 * L1 - L2 * L2) / (2.0 * L1 * L2);
    if (c2 < -1.0 || c2 > 1.0) return false;
    double s2 = elbow * sqrt(1.0 - c2 * c2);
    *th2 = atan2(s2, c2) * RAD2DEG;
    *th1 = (atan2(y, x) - atan2(L2 * s2, L1 + L2 * c2)) * RAD2DEG;
    return true;
}
static void waitAll(const long* ax, int n, DWORD timeoutMs = 30000) {
    DWORD t0 = GetTickCount();
    while (GetTickCount() - t0 < timeoutMs) {
        bool busy = false;
        for (int i = 0; i < n; ++i) { DWORD m = 0; AxmStatusReadInMotion(ax[i], &m); busy = busy || m; }
        if (!busy) return;
        Sleep(10);
    }
}
static void moveTo(double x, double y, double zCounter) {
    double t1, t2;
    if (!scaraIK(x, y, +1, &t1, &t2)) { printf("point (%.0f, %.0f) out of reach\n", x, y); return; }
    long ids[3] = {AX_J1, AX_J2, AX_Z}; double pos[3] = {t1, t2, zCounter}, vel[3] = {120.0, 120.0, 150.0}, acc[3] = {600.0, 600.0, 1000.0};
    AxmMoveStartMultiPos(3, ids, pos, vel, acc, acc); waitAll(ids, 3);
}

int main() {
    // ---- STEP 1: initialize ------------------------------------------------------------------------------------------
    if (AxlOpen(7) != AXT_RT_SUCCESS) { printf("AxlOpen failed\n"); return 1; }

    // ---- STEP 2: units: table / J4 = 36 deg per 10000 pulses, J1 / J2 = 7.2 deg per 10000 pulses (1:50 gear), Z = 10 mm ------
    AxmMotSetMoveUnitPerPulse(AX_TABLE, 36.0, 10000); AxmMotSetMoveUnitPerPulse(AX_J4, 36.0, 10000);
    AxmMotSetMoveUnitPerPulse(AX_J1, 7.2, 10000);     AxmMotSetMoveUnitPerPulse(AX_J2, 7.2, 10000);
    AxmMotSetMoveUnitPerPulse(AX_Z, 10.0, 10000);
    for (long a = 0; a < 5; ++a) {
        AxmMotSetMaxVel(a, 600.0); AxmMotSetProfileMode(a, SYM_S_CURVE_MODE); AxmMotSetAbsRelMode(a, POS_ABS_MODE);
        AxmSignalSetLimit(a, EMERGENCY_STOP, LOW, LOW); AxmSignalServoOn(a, ENABLE);
    }
    Sleep(100);

    // ---- STEP 3: pick the piece of station 0 (table at 0 deg -> station 0 at (260, -100) mm) and put it into tray cell (0,0) (210, 100) mm.
    // Z counter 0 = 80 mm (power-on, top); tip height 8 mm = counter -72.
    moveTo(260.0, -100.0, 0.0);                                       // above the station
    moveTo(260.0, -100.0, -72.0);                                     // down
    AxdoWriteOutportBit(0, 0, 1); Sleep(300);                         // close the gripper
    moveTo(260.0, -100.0, 0.0);                                       // up
    moveTo(210.0, 100.0, 0.0);                                        // above tray cell (0,0)
    moveTo(210.0, 100.0, -72.0);
    AxdoWriteOutportBit(0, 0, 0); Sleep(300);                         // release
    moveTo(210.0, 100.0, 0.0);

    // ---- STEP 4: clean up --------------------------------------------------------------------------------------------
    for (long a = 0; a < 5; ++a) AxmSignalServoOn(a, DISABLE);
    AxlClose();
    printf("done\n");
    return 0;
}
