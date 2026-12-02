// Injected into every IDE build: unbuffered console so the "Program output" pane shows printf output immediately.
#include <cstdio>
namespace {
struct AxSimRuntimeInit {
    AxSimRuntimeInit() { setvbuf(stdout, nullptr, _IONBF, 0); setvbuf(stderr, nullptr, _IONBF, 0); }
} g_axsimRuntimeInit;
}
