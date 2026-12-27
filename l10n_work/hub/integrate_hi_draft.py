#!/usr/bin/env python3
"""Integrate Hindi hub proposals into content_hi.json as a DRAFT layer.

Scope (explicit user instruction, branch arena/afe84871-vdp):
  * Every Hindi value that the hub can supply (existing content_hi.json values
    plus all proposal values) is written into assets/content/content_hi.json,
    so the Hindi content locale is usable now.
  * EVERYTHING is labelled draft: top-level translationStatus="draft", every
    studyModules entry translationStatus="draft" + needsReview=true.
    Nothing is marked reviewed (reviewed_count stays 0).
  * Existing non-empty values in content_hi.json are never overwritten.
  * The 8 intentional gaps (paccayas PC_02/03/11/12/15/16, keyTerm meanings
    TERM_TONG_SO_TS_M15, TERM_TUOI_THO_TROI_M16) stay ABSENT, not filled.
  * Structural keys (id, type, sourceRefs, pali, term) are copied from
    content_en.json, the same way the builders do. Pāḷi is never changed.
  * Backs up the original content_hi.json first (sha256 verified).

Usage:
  python3 l10n_work/hub/integrate_hi_draft.py            # dry run, prints summary
  python3 l10n_work/hub/integrate_hi_draft.py --apply    # backup + write content_hi.json

Does NOT run build_full_catalogs.py, does NOT touch builders, fallback,
registry, tests or other locales.
"""
import copy
import hashlib
import json
import os
import shutil
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import hi_hub as H  # noqa: E402  (same directory; reuses the hub's readers)

ORIGINAL_MD5 = "2c24956e63a044ca436c29926173eb4b"
BACKUP_DIR = os.path.join(H.ROOT, "l10n_work/hub/backup")
BACKUP_PATH = os.path.join(BACKUP_DIR, "content_hi.before_draft_2c24956e.json")
STRUCT = {"id", "type", "sourceRefs", "pali", "term"}


def md5(path):
    with open(path, "rb") as f:
        return hashlib.md5(f.read()).hexdigest()


def sha256(path):
    with open(path, "rb") as f:
        return hashlib.sha256(f.read()).hexdigest()


def materialize(en, add):
    """Turn a hub patch node (str keys for indices) into a content node.

    Scalars: the proposal string. Dicts: keep structural keys from EN plus the
    translated keys. Lists: one item per EN index, in EN order.
    """
    if not isinstance(en, (dict, list)):
        return add
    if isinstance(en, list):
        if not isinstance(add, dict):
            add = {}
        out = []
        for i, en_item in enumerate(en):
            a = add.get(str(i))
            if isinstance(en_item, dict):
                item = materialize(en_item, a or {})
                out.append(item)
            else:
                if a is None:
                    raise ValueError(f"hole in scalar list at index {i}")
                out.append(a)
        return out
    out = {}
    add = add or {}
    for k, en_child in en.items():
        if k in STRUCT:
            out[k] = copy.deepcopy(en_child)
            # sourceRefs are kept byte-identical to the source (check H2 forbids
            # altering them), including the source "note" field.
        elif k in add:
            out[k] = materialize(en_child, add[k])
    return out


def prune_empty(node):
    """Drop empty dict/list values that carry no translated content."""
    if isinstance(node, dict):
        res = {}
        for k, v in node.items():
            v2 = prune_empty(v)
            if v2 is None or (isinstance(v2, (dict, list)) and len(v2) == 0):
                continue
            res[k] = v2
        return res
    if isinstance(node, list):
        return [prune_empty(x) for x in node]
    return node


def deep_fill(target, addition):
    """Add keys from `addition` into `target` without overwriting filled values."""
    for k, v in addition.items():
        if k not in target or target[k] in (None, "", [], {}):
            target[k] = v
        elif isinstance(target[k], dict) and isinstance(v, dict):
            deep_fill(target[k], v)
    return target


def build(EN, HI, P):
    patch = H.build_patch(EN, HI, P)  # only leaves HI lacks AND a proposal supplies
    out = copy.deepcopy(HI)
    for top, add in patch.items():
        mat = materialize(EN[top], add)
        if top == "studyModules":
            for mid, mod_add in add.items():
                mat_mod = materialize(EN["studyModules"][mid], mod_add)
                existing = out.setdefault("studyModules", {}).setdefault(mid, {})
                deep_fill(existing, prune_empty(mat_mod))
        else:
            if isinstance(mat, dict):
                existing = out.setdefault(top, {})
                deep_fill(existing, prune_empty(mat))
    # sourceRefs are the audit trail and the Vietnamese source is authoritative
    # (check_content_locale H2 compares against content_vi.json, as the builders
    # do). Re-copy sourceRefs from the VI source by id; EN notes may differ.
    VI = json.load(open(os.path.join(H.ROOT, "assets/content/content_vi.json"), encoding="utf-8"))
    for mid, mod in out.get("studyModules", {}).items():
        vmod = VI["studyModules"].get(mid, {})
        for key in ("lessonSections", "reviewCards", "quizSeeds"):
            vitems = {it["id"]: it for it in vmod.get(key, [])}
            for item in mod.get(key, []):
                v = vitems.get(item.get("id"))
                if v is not None and "sourceRefs" in v:
                    item["sourceRefs"] = copy.deepcopy(v["sourceRefs"])
    # Draft labelling: everything is draft, nothing reviewed.
    out["translationStatus"] = "draft"
    for mid, mod in out.get("studyModules", {}).items():
        mod["translationStatus"] = "draft"
        mod["needsReview"] = True
    out["lessonTranslationStatus"] = "partial"
    out["lessonTranslationNote"] = (
        "DRAFT Hindi layer: all values are unreviewed machine-assisted drafts "
        "(translationStatus=draft, needsReview=true). Nothing is reviewed yet. "
        "Eight intentional gaps remain absent: paccayas PC_02, PC_03, PC_11, "
        "PC_12, PC_15, PC_16 and keyTerm meanings TERM_TONG_SO_TS_M15, "
        "TERM_TUOI_THO_TROI_M16. Missing values are omitted, never copied from "
        "English or Vietnamese."
    )
    return out


def leaves_count(o):
    return sum(1 for _ in H.leaves(o))


def main():
    apply = "--apply" in sys.argv
    if md5(H.HI_PATH) != ORIGINAL_MD5:
        print("ABORT: content_hi.json md5 differs from expected baseline", file=sys.stderr)
        return 2
    EN = json.load(open(H.EN_PATH, encoding="utf-8"))
    HI = json.load(open(H.HI_PATH, encoding="utf-8"))
    P, _ = H.load_proposals()
    P.pop("__errors__", None)

    new = build(EN, HI, P)

    # Verify: nothing previously filled was changed.
    META = {"translationStatus", "lessonTranslationStatus", "lessonTranslationNote", "needsReview"}
    for path, val in H.leaves(HI):
        if path[0] in META or (len(path) > 2 and path[2] in META):
            continue  # draft labels are intentionally rewritten
        if H.get(new, path) != val:
            print("ABORT: existing value changed at", path, file=sys.stderr)
            return 3
    before = leaves_count(HI)
    after = leaves_count(new)
    print(f"leaves before: {before}  after: {after}  added: {after - before}")

    text = json.dumps(new, ensure_ascii=False, indent=2) + "\n"
    print(f"would write {len(text.encode('utf-8'))} bytes")
    if not apply:
        print("dry run: nothing written (use --apply)")
        return 0

    os.makedirs(BACKUP_DIR, exist_ok=True)
    shutil.copy2(H.HI_PATH, BACKUP_PATH)
    if sha256(BACKUP_PATH) != sha256(H.HI_PATH):
        print("ABORT: backup checksum mismatch", file=sys.stderr)
        return 4
    with open(H.HI_PATH, "w", encoding="utf-8") as f:
        f.write(text)
    print(f"backup: {os.path.relpath(BACKUP_PATH, H.ROOT)}")
    print(f"wrote {os.path.relpath(H.HI_PATH, H.ROOT)} md5={md5(H.HI_PATH)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
