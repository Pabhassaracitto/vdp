#!/usr/bin/env python3
"""Đo độ phủ Sinhala của một content_si (mặc định: assets/content/content_si.json).

Đếm theo slot nguồn tiếng Việt (cùng định nghĩa slot với checker, tổng 4312),
không đếm khóa lồng mới để tránh vượt 100%. Một slot được tính là Sinhala khi
giá trị tương ứng trong file có ký tự Sinhala (U+0D80–U+0DFF).

Chạy: python3 doc/l10n_evidence/si/measure_candidate.py [đường_dẫn.json]
"""
import json, os, re, sys
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
sys.path.insert(0, os.path.join(ROOT, "tool", "content"))
import check_content_locale as c  # noqa: E402

SINH = re.compile(r"[\u0D80-\u0DFF]")
path = sys.argv[1] if len(sys.argv) > 1 else os.path.join(c.CONTENT, "content_si.json")
si = c.read_json(path)
vi = c.read_json(os.path.join(c.CONTENT, "content_vi.json"))
vie = c.load_vi_entities()
STRUCT = c.STRUCTURAL_KEYS

def leaves(node, p=()):
    if isinstance(node, dict):
        for k, v in node.items():
            if k in STRUCT or k.startswith("_src"):
                continue
            yield from leaves(v, p + (k,))
    elif isinstance(node, list):
        for i, v in enumerate(node):
            yield from leaves(v, p + (i,))
    elif isinstance(node, str):
        yield p, node

def get(node, p):
    for k in p:
        if isinstance(node, dict):
            node = node.get(k)
        elif isinstance(node, list) and isinstance(k, int) and k < len(node):
            node = node[k]
        else:
            return None
    return node

sin = total = 0
for mid, mod in vi["studyModules"].items():
    cur = si.get("studyModules", {}).get(mid, {})
    for p, v in leaves(mod):
        total += 1
        t = get(cur, p)
        if isinstance(t, str) and SINH.search(t):
            sin += 1
for section, entries in vie.items():
    for eid, fields in entries.items():
        cur = (si.get(section, {}) or {}).get(eid) or {}
        for field, val in fields.items():
            items = val if isinstance(val, list) else [val]
            for idx, v in enumerate(items):
                if not isinstance(v, str) or not v.strip():
                    continue
                total += 1
                t = cur.get(field)
                if isinstance(t, list):
                    t = t[idx] if idx < len(t) else None
                if isinstance(t, str) and SINH.search(t):
                    sin += 1
print(f"{os.path.relpath(path, ROOT) if path.startswith(ROOT) else path}")
print(f"Sinhala: {sin}/{total} ({100.0 * sin / total:.1f}%)")
