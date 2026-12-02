// End-to-end test: C++ program using the vendor API, linked against the simulator shim (AXL.dll).
#include <windows.h>
#include <stdio.h>
#include "AXL.h"
#include "AXM.h"
#include "AXD.h"
#include "AXDev.h"
#include <math.h>

static int fails = 0;
#define CHECK(c, ...) do { if (!(c)) { printf("FAIL line %d: ", __LINE__); printf(__VA_ARGS__); printf("\n"); ++fails; } } while (0)

int main() {
    setvbuf(stdout, NULL, _IONBF, 0);
    DWORD rc = AxlOpen(7);
    CHECK(rc == AXT_RT_SUCCESS, "AxlOpen rc=%lu", rc);
    CHECK(AxlIsOpened(), "AxlIsOpened");
    char ver[32] = {0}; AxlGetLibVersion(ver); printf("lib version: %s\n", ver);
    DWORD st = 0; AxmInfoIsMotionModule(&st); CHECK(st == STATUS_EXIST, "motion module");
    long cnt = 0; AxmInfoGetAxisCount(&cnt); CHECK(cnt == 8, "axis count %ld", cnt);
    long b = -1, m = -1; DWORD id = 0; AxmInfoGetAxis(0, &b, &m, &id); printf("axis0 board %ld module %ld id 0x%lx\n", b, m, id);
    CHECK(AxmInfoGetAxis(99, &b, &m, &id) == 4101, "invalid axis");

    // units: 1 unit = 1 mm (1000 pulses)
    CHECK(AxmMotSetMoveUnitPerPulse(0, 1.0, 1000) == 0, "unit/pulse");
    double u = 0; long pl = 0; AxmMotGetMoveUnitPerPulse(0, &u, &pl); CHECK(u == 1.0 && pl == 1000, "get unit %g %ld", u, pl);
    CHECK(AxmMotSetMoveUnitPerPulse(0, 0.0, 1000) == 4254, "unit zero");
    AxmMotSetProfileMode(0, 3); AxmMotSetAbsRelMode(0, 0); AxmMotSetMaxVel(0, 1000);
    AxmSignalSetLimit(0, 0, 0, 0);
    AxmSignalServoOn(0, 1);
    Sleep(100);

    // generic (tier-2) Set/Get store round-trip
    AxmMotSetMinVel(0, 5.0); double mv = 0; AxmMotGetMinVel(0, &mv); CHECK(mv == 5.0, "minvel %g", mv);

    // home: dog at 100..120 mm, search toward negative direction first
    CHECK(AxmHomeSetMethod(0, 0, 4, 0, 100.0, 0.0) == 0, "home method");
    CHECK(AxmHomeSetVel(0, 80, 40, 10, 5, 800, 800) == 0, "home vel");
    CHECK(AxmHomeSetStart(0) == 0, "home start");
    DWORD res = 0, step = 0, main_ = 0; int guard = 0;
    do { Sleep(50); AxmHomeGetRate(0, &main_, &step); if (++guard > 600) break; } while (step < 100);
    AxmHomeGetResult(0, &res); printf("home result 0x%lx (progress %lu)\n", res, step);
    CHECK(res == HOME_SUCCESS, "home result 0x%lx", res);
    double ap = 99, cp = 99; AxmStatusGetActPos(0, &ap); AxmStatusGetCmdPos(0, &cp);
    CHECK(fabs(ap) < 1e-3 && cp == 0.0, "pos after home act=%g cmd=%g", ap, cp);

    // blocking move
    DWORD t0 = GetTickCount();
    rc = AxmMovePos(0, 100.0, 300.0, 3000.0, 3000.0);
    DWORD dt = GetTickCount() - t0; AxmStatusGetActPos(0, &ap);
    printf("AxmMovePos rc=%lu took %lu ms, act=%.4f\n", rc, dt, ap);
    CHECK(rc == 0 && fabs(ap - 100.0) < 0.05 && dt > 300, "blocking move");
    // non-blocking move + status
    AxmMoveStartPos(0, 150.0, 100.0, 1000.0, 1000.0);
    DWORD mo = 0; AxmStatusReadInMotion(0, &mo); CHECK(mo == 1, "in motion");
    CHECK(AxmMoveStartPos(0, 10.0, 100.0, 1000.0, 1000.0) == 4152, "busy -> 4152");
    Sleep(150); DWORD ds = 0; AxmStatusReadMotion(0, &ds); printf("drive status 0x%lx\n", ds);
    AxmMoveSStop(0);
    do { Sleep(20); AxmStatusReadInMotion(0, &mo); } while (mo);
    AxmStatusGetActPos(0, &ap); printf("stopped at %.3f\n", ap); CHECK(ap > 100 && ap < 150, "partial move");
    // push the object (object back face at 300 mm mech; after home mech 0 is near 100 mm? use limit instead)
    AxmMoveToAbsPos(0, 600.0, 200.0, 2000.0, 2000.0);   // beyond +limit (495 mech): must stop at limit
    do { Sleep(20); AxmStatusReadInMotion(0, &mo); } while (mo);
    DWORD mech = 0; AxmStatusReadMechanical(0, &mech); DWORD es = 0; AxmStatusReadStop(0, &es);
    printf("after limit: mechanical 0x%lx end 0x%lx\n", mech, es);
    CHECK((mech & 1) && (es & 1), "+limit emergency stop bits");
    DWORD lp = 0, ln = 0; AxmSignalReadLimit(0, &lp, &ln); CHECK(lp == 1 && ln == 0, "limit read %lu %lu", lp, ln);
    // digital I/O
    AxdoWriteOutportBit(0, 3, 1); DWORD v = 0; AxdoReadOutportDword(0, 0, &v); CHECK(v == 8, "dio out 0x%lx", v);
    CHECK(AxdoWriteOutportBit(5, 0, 1) == 3101, "dio invalid module");
    // tier-3 family
    { DWORD a1, a2, a3; CHECK(AxlECatGetProductInfo(1, &a1, &a2, &a3) == 1054, "tier-3 not supported"); }
    CHECK(AxlClose() == TRUE, "AxlClose");
    printf(fails ? "E2E FAILED (%d)\n" : "E2E PASSED\n", fails);
    return fails ? 1 : 0;
}
