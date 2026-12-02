// Ajinextek AXL starter program (runs on the simulated PCI-N804 controller).
// Follow README.md: each STEP below corresponds to a step of the guide.
// NOTE: the vendor headers use C++ default arguments, so this must be compiled as C++ (not C).
#include <windows.h>
#include <stdio.h>
#include <math.h>
#include "AXL.h"
#include "AXM.h"

#define AXIS 0

// Wait until the axis finishes pulse output (AxmStatusReadInMotion == 0). Returns false on timeout.
static bool waitMotionDone(long axis, DWORD timeoutMs) {
    DWORD t0 = GetTickCount(), moving = 1;
    while (GetTickCount() - t0 < timeoutMs) {
        AxmStatusReadInMotion(axis, &moving);
        if (!moving) return true;
        Sleep(10);
    }
    return false;
}

int main() {
    // ---- STEP 1: initialize the library (AXL manual: Library Initialization) ------------------
    DWORD rc = AxlOpen(7);                                   // IRQ is assigned automatically on PCI boards
    if (rc != AXT_RT_SUCCESS) { printf("AxlOpen failed: %lu\n", rc); return 1; }

    // ---- STEP 2: verify the motion module and the axis (AXM manual: Initialization And Exiting)
    DWORD exist = 0; long axes = 0;
    AxmInfoIsMotionModule(&exist);
    AxmInfoGetAxisCount(&axes);
    printf("motion module: %s, axes: %ld\n", exist == STATUS_EXIST ? "present" : "missing", axes);

    // ---- STEP 3: motion parameters (AXM manual: Motion Parameter) -------------------------------
    // Make 1 user unit = 1 mm: the simulated axis outputs 1000 pulses per mm (10000 pulses/rev, 10 mm lead).
    AxmMotSetMoveUnitPerPulse(AXIS, 1.0, 1000);
    AxmMotSetMaxVel(AXIS, 1000.0);                           // mm/s
    AxmMotSetProfileMode(AXIS, SYM_S_CURVE_MODE);            // velocity profile
    AxmMotSetAbsRelMode(AXIS, POS_ABS_MODE);                 // absolute positioning

    // ---- STEP 4: signals (AXM manual: Motion Signal) ---------------------------------------------
    AxmSignalSetLimit(AXIS, EMERGENCY_STOP, LOW, LOW);       // limit sensors: B contact (normally closed)
    AxmSignalServoOn(AXIS, ENABLE);
    Sleep(100);                                              // wait for the servo drive to become ready

    // ---- STEP 5: home search (AXM manual: Home Search Drive) ------------------------------------
    AxmHomeSetMethod(AXIS, 0 /*negative direction*/, HomeSensor, 0 /*no Z phase*/, 100.0 /*ms*/, 0.0 /*offset*/);
    AxmHomeSetVel(AXIS, 80.0, 40.0, 10.0, 5.0, 800.0, 800.0);
    AxmHomeSetStart(AXIS);
    DWORD step = 0, mainStep = 0, result = 0;
    do { Sleep(50); AxmHomeGetRate(AXIS, &mainStep, &step); } while (step < 100);
    AxmHomeGetResult(AXIS, &result);
    printf("home search result: 0x%02lX (%s)\n", result, result == HOME_SUCCESS ? "SUCCESS" : "FAILED");
    if (result != HOME_SUCCESS) { AxlClose(); return 2; }

    // ---- STEP 6: position move (AXM manual: Position Move API) ---------------------------------
    AxmMoveStartPos(AXIS, 150.0 /*mm*/, 200.0 /*mm/s*/, 2000.0 /*mm/s^2*/, 2000.0);

    // ---- STEP 7: monitor the status (AXM manual: Checking Status API) -------------------------
    DWORD t0 = GetTickCount();
    while (GetTickCount() - t0 < 5000) {
        double cmd = 0, act = 0; DWORD moving = 0;
        AxmStatusGetCmdPos(AXIS, &cmd); AxmStatusGetActPos(AXIS, &act); AxmStatusReadInMotion(AXIS, &moving);
        printf("cmd %8.3f  act %8.3f mm  %s\n", cmd, act, moving ? "moving" : "done");
        if (!moving) break;
        Sleep(200);
    }

    // ---- STEP 8: stop / override / emergency stop (see README.md) --------------------------------
    waitMotionDone(AXIS, 3000);
    AxmMoveStartPos(AXIS, 0.0, 300.0, 3000.0, 3000.0);
    waitMotionDone(AXIS, 5000);

    // ---- STEP 9: clean up --------------------------------------------------------------------------
    AxmSignalServoOn(AXIS, DISABLE);
    AxlClose();
    printf("done\n");
    return 0;
}
