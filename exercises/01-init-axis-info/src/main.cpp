// Exercise 01 - Init the AXL library & query the hardware configuration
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
    // TODO 1: DWORD rc = AxlOpen(7);  check rc == AXT_RT_SUCCESS and AxlIsOpened()
    // TODO 2: print the library version (AxlGetLibVersion needs a char buffer of at least 30 bytes)
    // TODO 3: AxmInfoIsMotionModule(&status);  AxmInfoGetAxisCount(&count);  print "axes: <count>"
    // TODO 4: for axis 0..3 call AxmInfoGetAxis and print board, module position, module ID (hex)
    // TODO 5: call AxmInfoGetAxis(99, ...), print the return code and the text from AxlGetReturnCodeInfo
    // TODO 6: AxlClose();
    return 0;
}
