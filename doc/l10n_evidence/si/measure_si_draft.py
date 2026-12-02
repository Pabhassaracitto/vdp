#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Đo tiến độ dịch Sinhala (si) theo nội dung thực, không đếm chuỗi English.

Tại sao cần: check_content_locale.py tính "translated" = mọi chuỗi không rỗng,
kể cả chuỗi vẫn là English. Con số 3041/4312 (70.5%) vì vậy không phản ánh chữ Sinhala.

Script này phân loại từng slot (cùng định nghĩa slot với checker):
  sinhala      có ký tự Sinhala (U+0D80–U+0DFF)
  numeric      đáp án chỉ là số (ngôn ngữ trung tính, không cần dịch)
  placeholder  chỉ là "—"
  english      vẫn là văn bản Latin/English/Việt: cần dịch hoặc giữ có lý do
  vi_leftover  nguyên văn tiếng Việt: chưa dịch (lỗi)
  missing      slot không có trong draft và không có trong content_si

Không ghi file. Chạy: python3 doc/l10n_evidence/si/measure_si_draft.py
"""
import ast
import glob
import json
import os
import re
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
sys.path.insert(0, os.path.join(ROOT, "tool", "content"))
import check_content_locale as c  # noqa: E402

SINH = re.compile(r"[\u0D80-\u0DFF]")
VI_LETTERS = re.compile(r"[ạảấầẩẫậắằẳẵặẹẻẽếềểễệỉịọỏốồổỗộớờởỡợụủứừửữựỳỵỷỹđơưĂÂĐÊÔƠƯ]")
STRUCT = c.STRUCTURAL_KEYS

SI_MODULE_FILES = sorted(glob.glob(os.path.join(ROOT, "tool", "content", "data_priority_si_study_m*.py")))
DETAIL_FILES = [
    "data_priority_si_detail.py",
    "data_priority_si_detail_notes.py",
    "data_priority_si_detail_b2.py",
    "data_priority_si_detail_vithi.py",
    "data_priority_si_detail_cittas.py",
]


def literal_assign(path, prefix):
    """Trả về (tên, giá trị) của biến đầu tiên có tiền tố `prefix` trong file."""
    tree = ast.parse(open(path, encoding="utf-8").read())
    for node in tree.body:
        if (isinstance(node, ast.Assign) and isinstance(node.targets[0], ast.Name)
                and node.targets[0].id.startswith(prefix)):
            return node.targets[0].id, ast.literal_eval(node.value)
    return None, None


def module_drafts():
    out = {}
    for path in SI_MODULE_FILES:
        name, value = literal_assign(path, "SI_STUDY_")
        if value is None:
            continue
        n = int(re.search(r"_m(\d+)\.py$", path).group(1))
        out[n] = value
    return out


def leaves(node, path=()):
    if isinstance(node, dict):
        for k, v in node.items():
            if k in STRUCT or k.startswith("_src"):
                continue
            yield from leaves(v, path + (k,))
    elif isinstance(node, list):
        for i, v in enumerate(node):
            yield from leaves(v, path + (i,))
    elif isinstance(node, str):
        yield path, node


def classify(text):
    if text is None or not text.strip():
        return "missing"
    if SINH.search(text):
        return "sinhala"
    if re.fullmatch(r"[\d\s.,/]+", text.strip()):
        return "numeric"
    if text.strip() == "—":
        return "placeholder"
    if VI_LETTERS.search(text):
        return "vi_leftover"
    return "english"


def measure_modules(vi, drafts, content_si):
    counts = {}
    detail = []
    for mid, mod in vi["studyModules"].items():
        n = int(re.match(r"M(\d+)_", mid).group(1))
        draft_leaves = dict(leaves(drafts[n])) if n in drafts else {}
        si_mod = content_si.get("studyModules", {}).get(mid, {})
        for path, src in leaves(mod):
            if path in (("title",), ("description",)):
                text = si_mod.get(path[0])  # cấp module: lấy từ content_si
            else:
                text = draft_leaves.get(path)
            cat = classify(text)
            counts[cat] = counts.get(cat, 0) + 1
            if cat in ("english", "vi_leftover", "missing"):
                detail.append((mid, "/".join(map(str, path)), cat, (text or "")[:60]))
    return counts, detail


def measure_entities(vi_entities, content_si):
    import importlib.util

    def load(fname):
        spec = importlib.util.spec_from_file_location(
            "d_" + fname.replace(".", "_"), os.path.join(ROOT, "tool", "content", fname))
        mod = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(mod)
        return mod

    D = {}
    for f in DETAIL_FILES:
        m = load(f)
        for name in dir(m):
            if name.startswith("SI_") and name.isupper() and name != "SI_HELD_NOT_APPLIED":
                D[name] = getattr(m, name)

    def draft_values(section, eid, field):
        g = lambda k: D.get(k, {}).get(eid)  # noqa: E731
        asp = lambda k: (D.get(k, {}).get(eid) or {}).get(field)  # noqa: E731
        table = {
            "cittas": [g("SI_CITTA_DOCTRINAL") if field == "doctrinalNote" else None,
                       g("SI_CITTA_EXAMPLES") if field == "examples" else None],
            "cetasikas": [asp("SI_CETASIKA_ASPECTS")],
            "rupas": [asp("SI_RUPA_ASPECTS"),
                      g("SI_RUPA_DOCTRINAL") if field == "doctrinalNote" else None],
            "kammas": [g("SI_KAMMA_DOCTRINAL") if field == "doctrinalNote" else None,
                       g("SI_KAMMA_EXAMPLES") if field == "examples" else None],
            "paticcas": [asp("SI_PATICCA_ASPECTS"),
                         g("SI_PATICCA_DOCTRINAL") if field == "doctrinalNote" else None,
                         g("SI_PATICCA_EXAMPLES") if field == "examples" else None],
            "paccayas": [asp("SI_PACCAYA_DETAIL"),
                         g("SI_PACCAYA_DOCTRINAL") if field == "doctrinalNote" else None,
                         g("SI_PACCAYA_EXAMPLES") if field == "examples" else None],
            "vithis": [asp("SI_VITHI_ASPECTS"),
                       g("SI_VITHI_DOCTRINAL") if field == "doctrinalNote" else None],
        }
        return [v for v in table.get(section, []) if v]

    counts, detail = {}, []
    for section, entries in vi_entities.items():
        for eid, fields in entries.items():
            cur = (content_si.get(section, {}).get(eid) or {})
            for field, val in fields.items():
                items = val if isinstance(val, list) else [val]
                for idx, v in enumerate(items):
                    if not isinstance(v, str) or not v.strip():
                        continue
                    texts = []
                    if isinstance(cur.get(field), str):
                        texts.append(cur[field])
                    for dv in draft_values(section, eid, field):
                        if isinstance(dv, list):
                            if idx < len(dv):
                                texts.append(dv[idx])
                        elif isinstance(dv, str):
                            texts.append(dv)
                    best = "missing"
                    for t in texts:
                        cat = classify(t)
                        if cat == "sinhala":
                            best = "sinhala"
                            break
                    if best != "sinhala":
                        best = classify(texts[0]) if texts else "missing"
                    counts[best] = counts.get(best, 0) + 1
                    if best != "sinhala":
                        detail.append((section, eid, field, best))
    return counts, detail


def main():
    vi = c.read_json(os.path.join(c.CONTENT, "content_vi.json"))
    vi_entities = c.load_vi_entities()
    content_si = c.read_json(os.path.join(c.CONTENT, "content_si.json"))
    drafts = module_drafts()

    mc, md = measure_modules(vi, drafts, content_si)
    ec, ed = measure_entities(vi_entities, content_si)
    total = c.expected_slots(vi, vi_entities)
    print(f"Tổng slot (định nghĩa checker): {total}")
    print("Module:", json.dumps(mc, ensure_ascii=False, sort_keys=True))
    print("Entity:", json.dumps(ec, ensure_ascii=False, sort_keys=True))
    sin = mc.get("sinhala", 0) + ec.get("sinhala", 0)
    neutral = mc.get("numeric", 0) + mc.get("placeholder", 0) + ec.get("numeric", 0) + ec.get("placeholder", 0)
    print(f"Chữ Sinhala: {sin}/{total} ({100.0 * sin / total:.1f}%)")
    print(f"Trung tính (số, placeholder): {neutral}")
    print(f"Còn English/Việt/thiếu: {total - sin - neutral}")
    for row in md:
        print("  module:", row)
    for row in ed:
        print("  entity:", row)


if __name__ == "__main__":
    main()
