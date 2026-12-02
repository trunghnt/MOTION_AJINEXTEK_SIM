#!/usr/bin/env python3
"""Extract per-function documentation from the two vendor manuals (PDF -> text with pdftotext -layout).

Output: build/cheat/raw_functions.json  (one record per documented function, English source text)
Source pages come from each manual's table of contents ("AxmXxx ..... 457").
Dev-time only.
"""
import json, os, re, subprocess, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DOC = os.path.join(ROOT, "document")
OUT = os.path.join(ROOT, "build", "cheat")
NOISE = re.compile(r"AJINEXTEK CO\.,LTD\.|Library User Manual|^\s*Rev\.\s*2\.0\s*$|^\s*\d+\s*$|Motion Command Function List|Library User Manual Rev")
HEAD = re.compile(r"^\s*(Axm|Axl)\w+\s*$")


def pdf_text(pdf):
    import shutil
    tag = "AXL" if "Base_REF_AXL" in pdf else "AXM"
    local = os.path.join(OUT, tag + ".pdf")          # ASCII file name (the vendor file names contain odd characters)
    shutil.copyfile(pdf, local)
    out = os.path.join(OUT, tag + ".txt")
    subprocess.run(["pdftotext", "-layout", local, out], check=True)
    return open(out, encoding="utf-8", errors="replace").read().split("\n")


def clean(lines):
    return [l.rstrip() for l in lines if not NOISE.search(l)]


def between(lines, start_pat, end_pats):
    s = None
    for i, l in enumerate(lines):
        if s is None and re.match(start_pat, l):
            s = i + 1
        elif s is not None and any(re.match(p, l) for p in end_pats):
            return clean(lines[s:i])
    return clean(lines[s:]) if s is not None else []


def dedent(lines):
    ind = [len(l) - len(l.lstrip()) for l in lines if l.strip()]
    k = min(ind) if ind else 0
    return [l[k:] for l in lines]


def toc_pages(lines):
    pages = {}
    for l in lines[:900]:
        m = re.match(r"^\s*((?:Axm|Axl)\w+)\s*\.{3,}\s*(\d+)\s*$", l)
        if m:
            pages[m.group(1)] = int(m.group(2))
    return pages


def parse(pdf, manual):
    lines = pdf_text(pdf)
    pages = toc_pages(lines)
    heads = []
    for i, l in enumerate(lines):
        if HEAD.match(l):
            j = i + 1
            while j < len(lines) and not lines[j].strip():
                j += 1
            if j < len(lines) and re.match(r"^\s*Purpose\s*$", lines[j]):
                heads.append((i, l.strip()))
    recs = []
    for k, (i, name) in enumerate(heads):
        e = heads[k + 1][0] if k + 1 < len(heads) else len(lines)
        sec = lines[i + 1:e]
        purpose = between(sec, r"^\s*Purpose\s*$", [r"^\s*Format\s*$"])
        fmt = between(sec, r"^\s*Format\s*$", [r"^\s*Parameters\s*$", r"^\s*Return Values\s*$"])
        cpp = []
        take = False
        for l in fmt:
            if re.match(r"^\s*C\+\+\s*$", l):
                take = True; continue
            if re.match(r"^\s*(Visual Basic|Delphi|C#)\s*$", l):
                take = False
            if take:
                cpp.append(l.strip())
        params = between(sec, r"^\s*Parameters\s*$", [r"^\s*Return Values\s*$", r"^\s*Description\s*$"])
        rets = between(sec, r"^\s*Return Values\s*$", [r"^\s*Description\s*$", r"^\s*Example\s*$"])
        desc = between(sec, r"^\s*Description\s*$", [r"^\s*Example\s*$"])
        ex = between(sec, r"^\s*Example\s*$", [r"^\s*Visual Basic\s*$"])
        ex = [l for l in ex if not re.match(r"^\s*C\+\+\s*$", l)]
        recs.append({
            "name": name, "manual": manual, "page": pages.get(name),
            "purpose": " ".join(x.strip() for x in purpose if x.strip()),
            "prototype": " ".join(cpp),
            "params_raw": "\n".join(dedent(params)),
            "returns_raw": "\n".join(dedent(rets)),
            "description_raw": "\n".join(dedent(desc)),
            "example_cpp": "\n".join(dedent(ex)),
        })
    return recs


def main():
    os.makedirs(OUT, exist_ok=True)
    recs = []
    for f in sorted(os.listdir(DOC)):
        if f.lower().endswith(".pdf"):
            manual = "AXL" if "Base_REF_AXL" in f else "AXM"
            recs += parse(os.path.join(DOC, f), manual)
    json.dump(recs, open(os.path.join(OUT, "raw_functions.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    print("functions:", len(recs), "with page:", sum(1 for r in recs if r["page"]), "with example:", sum(1 for r in recs if r["example_cpp"]))
    # split into batches for translation
    n = 6; size = (len(recs) + n - 1) // n
    for b in range(n):
        json.dump(recs[b * size:(b + 1) * size], open(os.path.join(OUT, "batch_%d.json" % b), "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    print("batches:", n, "size:", size)


if __name__ == "__main__":
    sys.exit(main())
