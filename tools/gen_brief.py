#!/usr/bin/env python3
"""Assemble document/AI_TECH_DOC_BRIEF.md from tools/brief_parts/*.md and project data."""
import json, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
P = lambda *a: os.path.join(ROOT, *a)

def read(path):
    with open(path, encoding='utf-8') as f:
        return f.read()

# ---------- directory tree ----------
SKIP_DIRS = {'mingw64', 'build', 'dist', '.git', '__pycache__', 'vendor', 'Ajinextek'}
NOTES = {
    'app': 'Mã MATLAB: package axsim', 'web': 'Giao diện HTML/JS (uihtml)', 'shim': 'Bảng API và mã sinh DLL giả lập',
    'runtime': 'DLL AXL.dll, thư viện nhập, runtime C++', 'template': 'Mẫu dự án C++ cho 4 hệ cơ khí',
    'exercises': '18 bài tập (README + mã mẫu)', 'document': 'Tài liệu vendor và tài liệu dự án',
    'tools': 'Công cụ sinh mã, đóng gói, bộ biên dịch', 'tests': 'Kịch bản kiểm thử', 'lib': 'SDK vendor (header, README)',
    'dist': 'Gói .mlappinstall', 'css': 'Kiểu giao diện', 'js': 'Mô-đun JavaScript', 'data': 'Dữ liệu cheat sheet / mock',
}
def tree(path, depth, prefix=''):
    lines = []
    try:
        names = sorted(os.listdir(path), key=lambda n: (not os.path.isdir(os.path.join(path, n)), n.lower()))
    except OSError:
        return lines
    names = [n for n in names if not (os.path.isdir(os.path.join(path, n)) and n in SKIP_DIRS and depth > 0 and n != 'lib')]
    for i, n in enumerate(names):
        full = os.path.join(path, n)
        last = i == len(names) - 1
        isdir = os.path.isdir(full)
        note = NOTES.get(n, '')
        if n.endswith('.pdf'):
            n = '[COMMAND_MANUAL] AXL_REF.pdf' if 'AXL' in n else '[MOTION_LIBRARY] AXM_REF.pdf'
        lines.append(f"{prefix}{'└── ' if last else '├── '}{n}{'/' if isdir else ''}" + (f"   # {note}" if note else ''))
        if isdir and depth > 1 and n not in ('exercises', 'Ajinextek', 'lib'):
            lines += tree(full, depth - 1, prefix + ('    ' if last else '│   '))
        elif isdir and n == 'exercises':
            subs = [s for s in os.listdir(full) if os.path.isdir(os.path.join(full, s))]
            lines.append(f"{prefix}{'    ' if last else '│   '}└── NN-slug/ ×{len(subs)}   # README.md + main.cpp")
    return lines

def gen_tree():
    out = ['Ajinextek_Sim_v2/'] + tree(ROOT, 3)
    return '\n'.join(out)

# ---------- config table ----------
def gen_config():
    rows = ['| Tham số | Giá trị mặc định | Đơn vị | Nhãn | Ý nghĩa |', '|---|---|---|---|---|']
    pat = re.compile(r'^cfg\.(\w+)\s*=\s*(.+?);\s*%\s*(?:\[(ARCH|ADDED)\]\s*)?(.*)$')
    for line in read(P('app', '+axsim', 'Config.m')).splitlines():
        m = pat.match(line.strip())
        if not m:
            continue
        name, val, tag, desc = m.groups()
        unit = ''
        um = re.search(r',\s*([^,]+)$', desc)
        if um and len(um.group(1)) <= 12:
            unit, desc = um.group(1).strip(), desc[:um.start()]
        rows.append(f"| `{name}` | `{val.strip()}` | {unit} | {tag or ''} | {desc.strip().replace('|', '/')} |")
    return '\n'.join(rows)

# ---------- handlers ----------
def gen_handlers():
    names = sorted(set(re.findall(r'^\s*function\s+(?:\[?[\w,\s]*\]?\s*=\s*)?h_(\w+)\s*\(', read(P('app', '+axsim', 'Board.m')), re.M)))
    if not names:
        names = sorted(set(re.findall(r'\bh_(Ax\w+)', read(P('app', '+axsim', 'Board.m')))))
    groups = {}
    for n in names:
        m = re.match(r'(Axl|Axm[A-Z][a-z]+|Axd[A-Z][a-z]*|Axd|Axa|Axc)', n)
        groups.setdefault(m.group(1) if m else 'Khác', []).append(n)
    rows = ['| Nhóm | Số hàm | Các hàm |', '|---|---|---|']
    for g in sorted(groups):
        rows.append(f"| `{g}*` | {len(groups[g])} | " + ', '.join(f'`{x}`' for x in groups[g]) + ' |')
    return '\n'.join(rows), len(names)

# ---------- stats ----------
def gen_stats(nh):
    total = sum(1 for l in read(P('shim', 'api_table.txt')).splitlines() if l.strip() and not l.startswith('#'))
    return (f"Tổng số hàm trong bảng API của shim: **{total}**; mức 1 có handler riêng: **{nh}**; "
            f"còn lại là mức 2 (lưu/trả thành công) hoặc mức 3 (mã 1054). Cheat sheet có 1126 mục, 182 mục có mô tả từ tài liệu AXM/AXL.")

# ---------- exercises ----------
def gen_exercises():
    items = json.loads(read(P('exercises', 'index.json')))
    mach = {'screw': 'a. Vít me', 'gantry': 'b. Gantry', 'pickup': 'c. Bàn xoay + pick-up', 'scara': 'd. Bàn xoay + SCARA'}
    rows = ['| # | Thư mục | Tên bài | Hệ | Mức |', '|---|---|---|---|---|']
    for it in items:
        rows.append(f"| {it['number']} | `exercises\\{it['id']}` | {it['title'].replace('|', '/')} | {mach.get(it['machine'], it['machine'])} | {it['level']} |")
    return '\n'.join(rows)

def main():
    parts = sorted(f for f in os.listdir(P('tools', 'brief_parts')) if re.match(r'\d\d_.*\.md$', f))
    text = '\n\n'.join(read(P('tools', 'brief_parts', f)).rstrip() for f in parts) + '\n'
    h, nh = gen_handlers()
    for k, v in {'{{TREE}}': gen_tree(), '{{CONFIG_TABLE}}': gen_config(), '{{HANDLERS}}': h,
                 '{{EXERCISES}}': gen_exercises(), '{{STATS}}': gen_stats(nh)}.items():
        text = text.replace(k, v)
    left = re.findall(r'\{\{\w+\}\}', text)
    out = P('document', 'AI_TECH_DOC_BRIEF.md')
    with open(out, 'w', encoding='utf-8', newline='\n') as f:
        f.write(text)
    print('wrote', out, len(text), 'chars; parts:', parts, '; handlers:', nh, '; unresolved:', left)

if __name__ == '__main__':
    main()
