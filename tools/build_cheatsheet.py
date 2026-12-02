#!/usr/bin/env python3
"""Build web/data/cheatsheet.js from:
   - shim/api_table.json        (all SDK functions: signature, group)
   - build/cheat/raw_functions.json  (English source, page numbers)
   - build/cheat/vi_*.json      (Vietnamese translation of the documented functions)
   - app/+axsim/Board.m         (to tag the simulation tier of every function)
"""
import glob, json, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CH = os.path.join(ROOT, "build", "cheat")


def tiers():
    src = open(os.path.join(ROOT, "app", "+axsim", "Board.m"), encoding="utf-8").read()
    t1 = set(re.findall(r"function \[rc, p\] = h_(\w+)\(", src))
    # handlers that delegate (one-line definitions) are matched by the same pattern
    t3 = re.search(r"TIER3 = '([^']+)'", src).group(1)
    return t1, re.compile(t3)


def group(name):
    m = re.match(r"^(Ax[a-z]+)([A-Z][a-z]+)?", name)
    return (m.group(1) + (m.group(2) or "")) if m else "Other"


def sig(f):
    ps = ", ".join("%s %s" % (p["type"], p["name"]) for p in f["params"]) or "void"
    return "%s __stdcall %s(%s)" % (f["ret"], f["name"], ps)


def main():
    api = json.load(open(os.path.join(ROOT, "shim", "api_table.json"), encoding="utf-8"))
    raw = {r["name"]: r for r in json.load(open(os.path.join(CH, "raw_functions.json"), encoding="utf-8"))}
    vi = {}
    for f in sorted(glob.glob(os.path.join(CH, "vi_*.json"))):
        for r in json.load(open(f, encoding="utf-8")):
            vi[r["name"]] = r
    t1, t3 = tiers()
    items, groups = [], set()
    for f in sorted(api, key=lambda x: x["name"]):
        n = f["name"]
        tier = 1 if n in t1 else (3 if t3.search(n) else 2)
        g = group(n); groups.add(g)
        it = {"n": n, "g": g, "t": tier, "sig": sig(f), "params": [{"type": p["type"], "name": p["name"]} for p in f["params"]], "doc": None}
        if n in vi and n in raw:
            v, r = vi[n], raw[n]
            it["doc"] = {"manual": r["manual"], "page": r["page"], "purpose": v["purpose_vi"],
                         "params": [{"type": p.get("type", ""), "name": p["name"], "dir": p.get("dir", ""), "desc": p["desc_vi"]} for p in v["params"]],
                         "returns": [{"code": x["code"], "name": x["name"], "desc": x["desc_vi"]} for x in v["returns"]],
                         "desc": v["desc_vi"], "example": v["example_vi"]}
        items.append(it)
    # corrections where the manual contradicts the official SDK header (AXHS.h): header wins, noted for the learner
    for it in items:
        if it["n"] == "AxlGetLibVersion" and it["doc"]:
            for r in it["doc"]["returns"]:
                if r["code"] == "1053":
                    r["name"] = "AXT_RT_NOT_OPEN"
                    r["desc"] = ("Thư viện chưa được khởi tạo. (Tài liệu AXL ghi mã 1053 với tên AXT_RT_ERROR_VERSION_READ; header AXHS.h "
                                 "định nghĩa 1053 = AXT_RT_NOT_OPEN và AXT_RT_ERROR_VERSION_READ = 1151, nên dùng định nghĩa của header.)")
    covered = sum(1 for i in items if i["doc"])
    missing = [n for n in raw if n not in vi]
    out = {"version": 1, "groups": sorted(groups), "items": items}
    p = os.path.join(ROOT, "web", "data", "cheatsheet.js")
    os.makedirs(os.path.dirname(p), exist_ok=True)
    open(p, "w", encoding="utf-8", newline="\n").write("window.CHEAT=" + json.dumps(out, ensure_ascii=False, separators=(",", ":")) + ";\n")
    print("items:", len(items), "documented:", covered, "translated-missing:", len(missing), missing[:5], "documented-not-in-header:", [n for n in vi if not any(i['n'] == n for i in items)][:5])


if __name__ == "__main__":
    sys.exit(main())
