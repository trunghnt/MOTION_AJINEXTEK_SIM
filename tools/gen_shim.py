#!/usr/bin/env python3
"""Generate the AXL simulation shim from the vendor headers.

Dev-time tool (end users do not need Python; generated files are shipped).
Input : lib/Ajinextek/AXL/include/c-cpp/*.h   (AXL SDK 5.1.0.3)
Output: shim/axl_shim.cpp, shim/axl_shim.def, shim/api_table.json

Every exported function keeps the vendor name and signature. The body serialises
the arguments (text, one request line), sends them to the MATLAB simulator over
TCP and writes the reply into the output pointers.
"""
import glob, json, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
INC = os.path.join(ROOT, "lib", "Ajinextek", "AXL", "include", "c-cpp")
OUT = os.path.join(ROOT, "shim")

INT_TYPES = {"long", "DWORD", "WORD", "BYTE", "int", "BOOL", "unsigned char",
             "IPCOMMAND", "QICOMMAND", "short", "unsigned long", "unsigned int"}
DBL_TYPES = {"double", "float"}
PTR_ELEM = {"long": "long", "DWORD": "DWORD", "WORD": "WORD", "BYTE": "BYTE", "int": "int",
            "BOOL": "BOOL", "unsigned char": "unsigned char", "double": "double",
            "LPDWORD": "DWORD", "short": "short"}
STR_IN_NAMES = re.compile(r"^(szFile|szUserLog)")
TIER3 = re.compile(r"^(AxlM3|AxlECat|AxlSet(SendBoard|Lock)|AxlGetLock|AxlSetDataFlash|AxlGetDataFlash)|BitOffset|FirmwareUpdate|FoeUpload|FirmwareVersion|CommandData|SetCommand")
COUNT_NAME = re.compile(r"(Num|Size|Count|Cnt|Len|Length)$")


def strip_comments(t):
    t = re.sub(r"/\*.*?\*/", "", t, flags=re.S)
    return re.sub(r"//[^\n]*", "", t)


def parse_param(raw, idx):
    p = re.sub(r"\s+", " ", raw.split("=")[0]).strip()
    m = re.match(r"^(.*?[\s\*])(\w+)(\s*\[\s*\d*\s*\])?$", p)
    if m and m.group(1).strip() not in ("const", "unsigned", "struct"):
        ty, name, arr = m.group(1).strip(), m.group(2), bool(m.group(3))
    else:
        ty, name, arr = p, "p%d" % idx, False
    ty = re.sub(r"\s*\*\s*", "*", ty)          # "DWORD *" -> "DWORD*"
    if arr:
        ty += "*"
    return ty, name


def classify(ty, name):
    if ty in INT_TYPES:
        return {"kind": "int"}
    if ty in DBL_TYPES:
        return {"kind": "dbl"}
    if ty in ("char*", "PTCHAR", "const char*"):
        return {"kind": "str_in" if STR_IN_NAMES.match(name) else "str_out"}
    if ty.endswith("*") and ty[:-1].strip() in PTR_ELEM:
        return {"kind": "ptr", "elem": PTR_ELEM[ty[:-1].strip()]}
    if ty == "LPDWORD":
        return {"kind": "ptr", "elem": "DWORD"}
    return {"kind": "opaque"}


def parse():
    funcs, seen = [], set()
    for f in sorted(glob.glob(os.path.join(INC, "*.h"))):
        grp = os.path.basename(f)[:-2]
        t = strip_comments(open(f, encoding="latin-1").read())
        for m in re.finditer(r"([A-Za-z_][\w \*]*?)\s+__stdcall\s+(\w+)\s*\(([^)]*)\)\s*;", t, re.S):
            ret, name, plist = m.group(1).strip(), m.group(2), m.group(3)
            if name in seen:
                continue
            seen.add(name)
            params = []
            raw = [x for x in plist.split(",") if x.strip() and x.strip() != "void"]
            for i, r in enumerate(raw):
                ty, pn = parse_param(r, i)
                d = {"name": pn, "type": ty}
                d.update(classify(ty, pn))
                params.append(d)
            # Tier-3 families (EtherCAT, M3, flash/firmware, bit-offset PDO access): never marshal
            # pointers (element counts there are bits/bytes, marshalling them could over-read memory).
            if TIER3.search(name):
                for p in params:
                    if p["kind"] in ("ptr", "str_out", "str_in"):
                        p["kind"] = "opaque"
            # array detection: pointer elems + one count-like int param
            counts = [p for p in params if p["kind"] == "int" and COUNT_NAME.search(p["name"])]
            if len(counts) == 1:
                for p in params:
                    if p["kind"] == "ptr":
                        p["count"] = counts[0]["name"]
            # interpolation APIs: array length = axes of the coordinate system (not passed by the vendor API)
            if re.match(r"^AxmCircle(Center|Point|Radius|Angle)Move$", name):
                for p in params:
                    if p["kind"] == "ptr":
                        p["count"] = "2"
            elif name in ("AxmLineMove", "AxmLineMoveEx2"):
                for p in params:
                    if p["kind"] == "ptr":
                        p["count"] = "axsim_coord_size(lCoord)"
            # strings with explicit size
            for p in params:
                if p["kind"] == "str_out" and counts:
                    p["count"] = counts[0]["name"]
            funcs.append({"name": name, "group": grp, "ret": ret, "params": params})
    return funcs


def gen_body(fn):
    L = []
    pn = fn["params"]
    if fn["name"] == "AxmContiSetAxisMap":
        L.append("    if (lCoord >= 0 && lCoord < 64) g_coordSize[lCoord] = lSize;")
    L.append('    Msg m("%s");' % fn["name"])
    for p in pn:
        n, k = p["name"], p["kind"]
        if k == "int":
            L.append("    m.i((long long)%s);" % n)
        elif k == "dbl":
            L.append("    m.d((double)%s);" % n)
        elif k == "ptr":
            cnt = "std::max(1LL,(long long)%s)" % p["count"] if "count" in p else "1"
            L.append("    long long n_%s = %s;" % (n, cnt))
            L.append("    m.pi<%s>(%s, n_%s);" % (p["elem"], n, n))
        elif k == "str_in":
            L.append("    m.s_in(%s);" % n)
        elif k == "str_out":
            L.append("    m.s_in(%s ? %s : \"\");" % (n, n))
        # opaque: not transmitted
    L.append("    Reply r; if (!m.send(r)) return (%s)AXSIM_COMM_ERROR;" % fn["ret"])
    L.append("    unsigned long rc_ = r.rc();")
    for p in pn:
        n, k = p["name"], p["kind"]
        if k == "ptr":
            L.append("    r.pi<%s>(%s, n_%s);" % (p["elem"], n, n))
        elif k == "str_out":
            lim = "(%s)" % p["count"] if "count" in p else "0"
            L.append("    r.s_out(%s, (long long)%s);" % (n, lim))
    L.append("    return (%s)rc_;" % fn["ret"])
    return "\n".join(L)


def sig(fn):
    ps = ", ".join("%s %s" % (p["type"], p["name"]) for p in fn["params"]) or "void"
    return "%s __stdcall %s(%s)" % (fn["ret"], fn["name"], ps)


PRELUDE = r'''// AUTO-GENERATED by tools/gen_shim.py -- do not edit.
// AXL simulation shim: same exported names/signatures as the Ajinextek AXL SDK 5.1.0.3.
#include <winsock2.h>
#include <ws2tcpip.h>
#include <windows.h>
#include <algorithm>
#include <string>
#include <cstdio>
#include <cstdlib>
#include <cstring>
''' + "\n".join('#include "%s"' % h for h in ["AXHS.h", "AXL.h", "AXDev.h", "AXM.h", "AXD.h", "AXA.h", "AXC.h", "AXP.h", "AXS.h"]) + r'''

#define AXSIM_COMM_ERROR 1001u
static long g_coordSize[64];
static long axsim_coord_size(long c) { return (c >= 0 && c < 64 && g_coordSize[c] > 0) ? g_coordSize[c] : 2; }   /* AXT_RT_OPEN_ERROR: simulator not reachable */

namespace {
SOCKET g_sock = INVALID_SOCKET;
CRITICAL_SECTION g_cs;
bool g_cs_init = false;
std::string g_rx;

bool ensure_connected() {
    if (g_sock != INVALID_SOCKET) return true;
    WSADATA w; if (WSAStartup(MAKEWORD(2, 2), &w) != 0) return false;
    const char* ps = getenv("AXSIM_PORT");
    int port = ps ? atoi(ps) : 55200;
    SOCKET s = socket(AF_INET, SOCK_STREAM, IPPROTO_TCP);
    if (s == INVALID_SOCKET) return false;
    sockaddr_in a; memset(&a, 0, sizeof a);
    a.sin_family = AF_INET; a.sin_port = htons((u_short)port);
    inet_pton(AF_INET, "127.0.0.1", &a.sin_addr);
    if (connect(s, (sockaddr*)&a, sizeof a) != 0) {
        closesocket(s);
        static bool warned = false;
        if (!warned) { warned = true; fprintf(stderr, "[AXL shim] cannot reach simulator on 127.0.0.1:%d\n", port); }
        return false;
    }
    BOOL nd = TRUE; setsockopt(s, IPPROTO_TCP, TCP_NODELAY, (const char*)&nd, sizeof nd);
    DWORD to = 10000; setsockopt(s, SOL_SOCKET, SO_RCVTIMEO, (const char*)&to, sizeof to);
    g_sock = s; g_rx.clear();
    return true;
}

struct Lock {
    Lock() { if (!g_cs_init) { InitializeCriticalSection(&g_cs); g_cs_init = true; } EnterCriticalSection(&g_cs); }
    ~Lock() { LeaveCriticalSection(&g_cs); }
};

struct Reply {
    std::string line; size_t pos = 0;
    bool next(std::string& t) {
        while (pos < line.size() && line[pos] == ' ') ++pos;
        if (pos >= line.size()) return false;
        size_t e = line.find(' ', pos); if (e == std::string::npos) e = line.size();
        t = line.substr(pos, e - pos); pos = e; return true;
    }
    unsigned long rc() { std::string t; return next(t) ? strtoul(t.c_str(), nullptr, 10) : 1001ul; }
    template <class T> void pi(T* p, long long n) {
        for (long long k = 0; k < n; ++k) {
            std::string t; if (!next(t)) return;
            if (p) { if (sizeof(T) == sizeof(double) && (std::is_floating_point<T>::value)) p[k] = (T)strtod(t.c_str(), nullptr);
                     else p[k] = (T)strtod(t.c_str(), nullptr); }
        }
    }
    void s_out(char* dst, long long size) {
        std::string t; if (!next(t)) return;
        if (!dst) return;
        std::string v;
        if (t != "-") for (size_t i = 0; i + 1 < t.size(); i += 2) v += (char)strtol(t.substr(i, 2).c_str(), nullptr, 16);
        size_t lim = size > 0 ? (size_t)size - 1 : 28;   /* 28: fits the smallest buffer shown in the vendor manual (30 chars) */
        if (v.size() > lim) v.resize(lim);
        memcpy(dst, v.c_str(), v.size() + 1);
    }
};

struct Msg {
    std::string s;
    explicit Msg(const char* name) : s(name) {}
    void i(long long v) { char b[32]; snprintf(b, sizeof b, " %lld", v); s += b; }
    void d(double v) { char b[40]; snprintf(b, sizeof b, " %.17g", v); s += b; }
    template <class T> void pi(const T* p, long long n) {
        i(p ? n : 0);
        for (long long k = 0; p && k < n; ++k) { if (std::is_floating_point<T>::value) d((double)p[k]); else i((long long)p[k]); }
    }
    void s_in(const char* str) {
        s += ' '; if (!str || !*str) { s += '-'; return; }
        char b[4]; for (const unsigned char* c = (const unsigned char*)str; *c; ++c) { snprintf(b, sizeof b, "%02x", *c); s += b; }
    }
    bool send(Reply& r) {
        Lock lk;
        if (!ensure_connected()) return false;
        s += '\n';
        if (::send(g_sock, s.c_str(), (int)s.size(), 0) != (int)s.size()) { closesocket(g_sock); g_sock = INVALID_SOCKET; return false; }
        for (;;) {
            size_t e = g_rx.find('\n');
            if (e != std::string::npos) { r.line = g_rx.substr(0, e); g_rx.erase(0, e + 1); return true; }
            char b[4096]; int n = recv(g_sock, b, sizeof b, 0);
            if (n <= 0) { closesocket(g_sock); g_sock = INVALID_SOCKET; return false; }
            g_rx.append(b, n);
        }
    }
};
} // namespace

#include <type_traits>
extern "C" {
'''


def main():
    funcs = parse()
    os.makedirs(OUT, exist_ok=True)
    with open(os.path.join(OUT, "axl_shim.cpp"), "w", encoding="utf-8", newline="\n") as f:
        f.write(PRELUDE)
        for fn in funcs:
            f.write("\n%s {\n%s\n}\n" % (sig(fn), gen_body(fn)))
        f.write("\n} // extern \"C\"\n")
    with open(os.path.join(OUT, "axl_shim.def"), "w", newline="\n") as f:
        f.write("LIBRARY AXL\nEXPORTS\n")
        for fn in funcs:
            f.write("    %s\n" % fn["name"])
    with open(os.path.join(OUT, "api_table.json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump(funcs, f, indent=1)
    # compact table for the MATLAB side: name<TAB>group<TAB>ret<TAB>kind,name,elem,count;...
    with open(os.path.join(OUT, "api_table.txt"), "w", encoding="utf-8", newline="\n") as f:
        for fn in funcs:
            ps = ";".join("%s,%s,%s,%s" % (p["kind"], p["name"], p.get("elem", ""), p.get("count", "")) for p in fn["params"])
            f.write("%s\t%s\t%s\t%s\n" % (fn["name"], fn["group"], fn["ret"], ps))
    arr = [(x["name"], [(p["name"], p.get("count")) for p in x["params"] if p["kind"] in ("ptr", "str_out") and "count" in p]) for x in funcs]
    arr = [a for a in arr if a[1]]
    kinds = {}
    for x in funcs:
        for p in x["params"]:
            kinds[p["kind"]] = kinds.get(p["kind"], 0) + 1
    print("functions:", len(funcs), "param kinds:", kinds)
    print("array/size-bound functions:", len(arr))
    for a in arr:
        print("  ", a[0], a[1])


if __name__ == "__main__":
    sys.exit(main())
