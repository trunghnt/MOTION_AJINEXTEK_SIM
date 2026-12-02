// End-to-end test of the gantry machine: multi-axis moves, interpolation, queue, gantry/link, probe capture, trigger.
#include <windows.h>
#include <stdio.h>
#include <math.h>
#include "AXL.h"
#include "AXM.h"
#include "AXD.h"
#include "AXDev.h"

static int fails = 0;
#define CHECK(c, ...) do { if (!(c)) { printf("FAIL line %d: ", __LINE__); printf(__VA_ARGS__); printf("\n"); ++fails; } } while (0)
static void waitIdle(long axis, int ms = 20000) { DWORD m = 1; DWORD t0 = GetTickCount(); while (GetTickCount() - t0 < (DWORD)ms) { AxmStatusReadInMotion(axis, &m); if (!m) return; Sleep(10); } }
static void waitCoord(long c, int ms = 12000) { DWORD m = 1; DWORD t0 = GetTickCount(); while (GetTickCount() - t0 < (DWORD)ms) { DWORD rc = AxmContiIsMotion(c, &m); if (rc) { printf("IsMotion rc=%lu\n", rc); return; } if (!m) return; Sleep(10); } }
static double act(long a) { double p = 0; AxmStatusGetActPos(a, &p); return p; }

int main() {
    setvbuf(stdout, NULL, _IONBF, 0);
    CHECK(AxlOpen(7) == AXT_RT_SUCCESS, "open");
    long n = 0; AxmInfoGetAxisCount(&n); CHECK(n == 8, "axes %ld", n);
    const double ppmm[4] = {500, 1000, 2000, 500};
    for (long a = 0; a < 4; ++a) {
        AxmMotSetMoveUnitPerPulse(a, 1.0, (long)ppmm[a]); AxmMotSetMaxVel(a, 2000); AxmMotSetProfileMode(a, SYM_S_CURVE_MODE);
        AxmMotSetAbsRelMode(a, POS_ABS_MODE); AxmSignalSetLimit(a, EMERGENCY_STOP, LOW, LOW); AxmSignalServoOn(a, ENABLE);
    }
    Sleep(100);

    // --- multi-axis PTP (blocking and non-blocking)
    long ax2[2] = {0, 1}; double p2[2] = {60, 40}, v2[2] = {200, 200}, a2[2] = {2000, 2000};
    CHECK(AxmMoveMultiPos(2, ax2, p2, v2, a2, a2) == 0, "multi pos");
    CHECK(fabs(act(0) - 60) < 1.0 && fabs(act(1) - 40) < 1.0, "multi pos result %.3f %.3f", act(0), act(1));
    p2[0] = 0; p2[1] = 0; CHECK(AxmMoveStartMultiPos(2, ax2, p2, v2, a2, a2) == 0, "start multi");
    DWORD mo = 0; AxmStatusReadInMotion(0, &mo); CHECK(mo, "x moving"); waitIdle(0); waitIdle(1); Sleep(100);
    CHECK(fabs(act(0)) < 0.2 && fabs(act(1)) < 0.2, "back to 0: %.3f %.3f", act(0), act(1));

    // --- linear interpolation XY
    long map[2] = {0, 1}; CHECK(AxmContiSetAxisMap(0, 2, map) == 0, "axis map");
    double e1[2] = {50, 30}; CHECK(AxmLineMove(0, e1, 100, 1000, 1000) == 0, "line"); Sleep(30);
    DWORD im = 0; AxmContiIsMotion(0, &im); CHECK(im, "interp busy"); waitCoord(0); Sleep(100);
    CHECK(fabs(act(0) - 50) < 0.2 && fabs(act(1) - 30) < 0.2, "line end %.3f %.3f", act(0), act(1));
    double e0[2] = {0, 0}; AxmLineMove(0, e0, 100, 1000, 1000); double maxdev = 0;
    for (int i = 0; i < 40; ++i) { Sleep(25); double x = act(0), y = act(1); double d = fabs(y * 50.0 - x * 30.0) / hypot(50, 30); if (d > maxdev) maxdev = d; }
    waitCoord(0); Sleep(100);
    printf("line straightness max deviation %.3f mm\n", maxdev); CHECK(maxdev < 3.0, "straightness");

    // --- circle (centre, end, CCW)
    double s0[2] = {30, 0}; AxmLineMove(0, s0, 150, 2000, 2000); waitCoord(0); Sleep(100);
    double c0[2] = {0, 0}, ce[2] = {-30, 0}; long cax[2] = {0, 1};
    CHECK(AxmCircleCenterMove(0, cax, c0, ce, 100, 1000, 1000, DIR_CCW) == 0, "circle");
    double rmax = 0, rmin = 1e9;
    for (int i = 0; i < 80; ++i) { Sleep(30); double r = hypot(act(0), act(1)); if (r > rmax) rmax = r; if (r < rmin) rmin = r; DWORD b; AxmContiIsMotion(0, &b); if (!b) break; }
    waitCoord(0); Sleep(100); printf("circle radius range %.3f..%.3f end %.3f %.3f\n", rmin, rmax, act(0), act(1));
    CHECK(rmin > 28.0 && rmax < 32.0, "radius constant"); CHECK(fabs(act(0) + 30) < 0.3 && fabs(act(1)) < 0.3, "circle end");

    // --- continuous interpolation queue: two lines and an arc
    CHECK(AxmContiBeginNode(0) == 0, "begin");
    double q1[2] = {-30, 30}; AxmLineMove(0, q1, 120, 1500, 1500); double q2[2] = {0, 30}; AxmLineMove(0, q2, 120, 1500, 1500);
    double cc[2] = {0, 0}, ce2[2] = {30, 0}; AxmCircleCenterMove(0, cax, cc, ce2, 120, 1500, 1500, DIR_CW);
    CHECK(AxmContiEndNode(0) == 0, "end"); long nodes = 0; AxmContiGetNodeNum(0, &nodes); CHECK(nodes == 3, "nodes %ld", nodes);
    CHECK(AxmContiStart(0, 0, 0) == 0, "conti start"); waitCoord(0); Sleep(100);
    printf("queue end %.3f %.3f\n", act(0), act(1)); CHECK(fabs(act(0) - 30) < 0.3 && fabs(act(1)) < 0.3, "queue end position");

    // --- helix XYZ: map 3 axes, centre (0,0), end (-30,0), z +10
    long m3[3] = {0, 1, 2}; AxmContiSetAxisMap(1, 3, m3);
    double zb = act(2); CHECK(AxmHelixCenterMove(1, 0, 0, -30, 0, zb + 10, 100, 1000, 1000, DIR_CCW) == 0, "helix"); waitCoord(1); Sleep(150);
    printf("helix end %.3f %.3f z=%.3f (z0=%.3f)\n", act(0), act(1), act(2), zb); CHECK(fabs(act(0) + 30) < 0.3 && fabs(act(2) - zb - 10) < 0.3, "helix end");

    // --- gantry: X2 follows X
    CHECK(AxmGantrySetEnable(0, 3, 0, 0.0, 0.0) == 0, "gantry on");
    CHECK(AxmMovePos(0, 80, 200, 2000, 2000) == 0, "gantry move"); Sleep(150);
    printf("gantry X=%.3f X2=%.3f\n", act(0), act(3)); CHECK(fabs(act(0) - act(3)) < 0.1 && fabs(act(3) - 80) < 0.3, "slave follows");
    DWORD gon = 0, hu = 0; double go = 0, gr = 0; AxmGantryGetEnable(0, &hu, &go, &gr, &gon); CHECK(gon == 1, "gantry on flag");
    AxmGantrySetDisable(0, 3);

    // --- electronic gear: Y (master) -> Z (slave) ratio 0.5
    CHECK(AxmLinkSetMode(1, 2, 0.5) == 0, "link"); double z1 = act(2), y1 = act(1); AxmMovePos(1, y1 + 20, 100, 1000, 1000); Sleep(200);
    printf("link dY=%.3f dZ=%.3f\n", act(1) - y1, act(2) - z1); CHECK(fabs((act(2) - z1) - 0.5 * (act(1) - y1)) < 0.2, "gear ratio"); AxmLinkResetMode(1);

    // --- touch probe: Z moves down until the probe closes (axis 2, universal input IN2 = detect signal 6)
    AxmMovePos(0, 0, 200, 2000, 2000); AxmMovePos(1, 0, 200, 2000, 2000);
    double zc = act(2);
    DWORD crc = AxmMoveSignalCapture(2, -20, 200, 6, 1, 1, 1); CHECK(crc == 0, "capture start %lu", crc); DWORD im2 = 0; AxmStatusReadInMotion(2, &im2); printf("capture started, inMotion=%lu z=%.3f\n", im2, act(2)); waitIdle(2); Sleep(100); DWORD es2 = 0, mc2 = 0; AxmStatusReadStop(2, &es2); AxmStatusReadMechanical(2, &mc2); printf("after capture: end=0x%lx mech=0x%lx z=%.3f\n", es2, mc2, act(2));
    double cap = 0; AxmMoveGetCapturePos(2, &cap); printf("probe captured at %.3f (z start %.3f)\n", cap, zc);
    CHECK(cap < -55 && cap > -60, "capture position plausible (%.3f)", cap);

    // --- trigger: pulse every 5 mm of X
    AxmMovePos(2, zc, 200, 1000, 1000);
    AxmTriggerSetTimeLevel(0, 1000.0, 1, 0, 0); AxmTriggerSetAbsPeriod(0, 0, 5.0);
    AxmMovePos(0, 40, 100, 1000, 1000); AxmTriggerSetReset(0);
    // --- digital outputs: glue valve
    AxdoWriteOutportBit(0, 0, 1); Sleep(50); AxdoWriteOutportBit(0, 0, 0);
    DWORD dv = 0; AxdiReadInportBit(0, 0, &dv); printf("probe di bit0 = %lu\n", dv);
    AxlClose();
    printf(fails ? "E2E GANTRY FAILED (%d)\n" : "E2E GANTRY PASSED\n", fails);
    return fails ? 1 : 0;
}
