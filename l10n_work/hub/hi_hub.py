#!/usr/bin/env python3
"""Hindi (hi) translation HUB — read-only aggregator and QA gate.

What it does (and does NOT do):
  * READS  assets/content/content_en.json, content_hi.json, and every
    l10n_work/proposals/hi/*.py module (HI_* dicts).
  * WRITES only l10n_work/hub/out/ (consolidated JSON + report).
  * NEVER writes content_hi.json, never runs build_full_catalogs.py,
    never edits builders, fallback, registry, tests, or other locales.
  * Marks nothing as reviewed.

Usage:  python3 l10n_work/hub/hi_hub.py [--strict] [--emit-patch]
  --strict      exit 1 if any QA check fails or a non-intentional gap remains.
  --emit-patch  write out/hi_merge_patch.json (leaves missing from content_hi.json
                that proposals supply). Integration owner applies it; hub never does.
"""
import glob, importlib.util, json, os, re, sys, collections

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
EN_PATH = os.path.join(ROOT, "assets/content/content_en.json")
HI_PATH = os.path.join(ROOT, "assets/content/content_hi.json")
PROP_GLOB = os.path.join(ROOT, "l10n_work/proposals/hi/*.py")
OUT_DIR = os.path.join(ROOT, "l10n_work/hub/out")

# Fields whose values are identifiers / Pāḷi / metadata: not translatable text.
EXCL = {"id", "type", "sourceRefs", "file", "page", "pali", "term", "locale",
        "schemaVersion", "fallbackLocale", "lessonTranslationStatus",
        "lessonTranslationNote", "translationStatus"}
# Known, intentional gaps (documented in HI_BATCH*_REPORT.md). Not failures.
INTENTIONAL_GAPS = {
    ("paccayas", "PC_02", "paccayuppanna"), ("paccayas", "PC_03", "paccayuppanna"),
    ("paccayas", "PC_11", "paccayaDhamma"), ("paccayas", "PC_12", "paccayaDhamma"),
    ("paccayas", "PC_16", "paccayaDhamma"), ("paccayas", "PC_15", "doctrinalNote"),
    ("keyTerm", "TERM_TONG_SO_TS_M15", "meaning"), ("keyTerm", "TERM_TUOI_THO_TROI_M16", "meaning"),
}
# Latin tokens allowed in Hindi text: Pāḷi-free technical tokens only.
LATIN_OK = re.compile(r"^(VDP|VT|CI|CS|RP|KM|PC|PD|TERM|M\d+|sourceRef|pdf|MS|PPT)[_\-A-Za-z0-9]*$|^[IVXLC]+$")


def load_module(path):
    spec = importlib.util.spec_from_file_location("p_" + os.path.basename(path)[:-3], path)
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    return m


def load_proposals():
    props, sources = {}, collections.defaultdict(list)
    for f in sorted(glob.glob(PROP_GLOB)):
        try:
            m = load_module(f)
        except Exception as e:  # a broken module is a QA failure, reported below
            props.setdefault("__errors__", {})[os.path.basename(f)] = repr(e)
            continue
        for k, v in vars(m).items():
            if k.startswith("HI_") and isinstance(v, dict):
                for key in v:
                    sources[(k, key)].append(os.path.basename(f))
                props.setdefault(k, {}).update(v)
    return props, sources


def leaves(o, p=()):
    if isinstance(o, dict):
        for k, v in o.items():
            yield from leaves(v, p + (k,))
    elif isinstance(o, list):
        for i, v in enumerate(o):
            yield from leaves(v, p + (i,))
    elif isinstance(o, str) and o.strip():
        yield p, o


def get(o, path):
    for k in path:
        if isinstance(o, dict) and k in o:
            o = o[k]
        elif isinstance(o, list) and isinstance(k, int) and k < len(o):
            o = o[k]
        else:
            return None
    return o


def filled(v):
    return (isinstance(v, str) and v.strip() != "") or (isinstance(v, list) and len(v) > 0)


def proposal_value(EN, P, path):
    """Return the Hindi proposal value for an EN leaf path, or None."""
    top = path[0]
    if top == "studyModules":
        mid, sub = path[1], path[2]
        mod = EN["studyModules"][mid]
        if sub == "lessonSections":
            sec = mod["lessonSections"][path[3]]
            sid, f = sec["id"], path[4]
            if f == "title":
                return P.get("HI_SECTION_TITLE", {}).get(sid)
            if f == "summary":
                return P.get("HI_LESSON_SUMMARY", {}).get(sid)
            if f == "body":
                arr = P.get("HI_LESSON_BODY", {}).get(sid)
                return arr[path[5]] if arr and path[5] < len(arr) else None
            if f == "keyTerms":
                kt = sec["keyTerms"][path[5]]
                return P.get("HI_KEYTERM_MEANING", {}).get(kt["id"]) if path[6] == "meaning" else None
            return None
        if sub == "reviewCards":
            rc = mod["reviewCards"][path[3]]
            d = P.get("HI_REVIEW", {}).get(rc["id"])
            return d.get(path[4]) if d else None
        if sub == "quizSeeds":
            q = mod["quizSeeds"][path[3]]
            d = P.get("HI_QUIZ", {}).get(q["id"])
            if not d:
                return None
            if path[4] == "distractors":
                return d["distractors"][path[5]] if path[5] < len(d["distractors"]) else None
            return d.get(path[4])
        return None
    if top == "cittas":
        cid, f = path[1], path[2]
        if f == "shortName":
            return P.get("HI_CITTA_SHORTNAME", {}).get(cid)
        if f == "examples":
            ex = P.get("HI_CITTA_EXAMPLES", {}).get(cid)
            return ex[path[3]] if ex and path[3] < len(ex) else None
        return None
    if top == "kammas":
        kid, f = path[1], path[2]
        if kid in P.get("HI_KAMMA_DETAIL", {}):
            d = P["HI_KAMMA_DETAIL"][kid]
            if f == "examples":
                ex = d.get("examples", [])
                return ex[path[3]] if path[3] < len(ex) else None
            return d.get(f)
        if kid == "KM_R_04":
            return P.get("HI_KAMMA_KM_R_04", {}).get(f)
        return None
    table = {"cetasikas": "HI_CETASIKA_ASPECTS", "rupas": "HI_RUPA_ASPECTS",
             "paticcas": "HI_PATICCAS", "vithis": "HI_VITHIS", "paccayas": "HI_PACCAYAS"}
    if top in table:
        d = P.get(table[top], {}).get(path[1])
        return get(d, path[2:]) if d else None
    return None


def category(path):
    if path[0] == "studyModules":
        return "studyModules." + str(path[2])
    return str(path[0])


def build_patch(EN, HI, P):
    """Nested dict containing ONLY leaves that content_hi.json lacks and a proposal supplies."""
    patch = {}
    for path, _ in leaves(EN):
        if any(k in EXCL for k in path if isinstance(k, str)):
            continue
        if filled(get(HI, path)):
            continue
        v = proposal_value(EN, P, path)
        if not filled(v):
            continue
        node = patch
        for k in path[:-1]:
            node = node.setdefault(str(k), {})
        node[str(path[-1])] = v
    return patch


def run(emit_patch=False):
    EN = json.load(open(EN_PATH, encoding="utf-8"))
    HI = json.load(open(HI_PATH, encoding="utf-8"))
    P, sources = load_proposals()
    errors = P.pop("__errors__", {})

    total = covered_hi = covered_any = 0
    per_cat = collections.defaultdict(lambda: [0, 0])  # [covered, total]
    missing, qa = [], collections.defaultdict(list)

    for path, val in leaves(EN):
        if any(k in EXCL for k in path if isinstance(k, str)):
            continue
        total += 1
        cat = category(path)
        per_cat[cat][1] += 1
        if filled(get(HI, path)):
            covered_hi += 1
            covered_any += 1
            per_cat[cat][0] += 1
            continue
        pv = proposal_value(EN, P, path)
        if filled(pv):
            covered_any += 1
            per_cat[cat][0] += 1
            continue
        missing.append(path)

    # --- QA checks on proposals -------------------------------------------
    for mod_name, m_dict in P.items():
        if mod_name == "HI_QUIZ":
            for qid, d in m_dict.items():
                if qid not in {q["id"] for mm in EN["studyModules"].values() for q in mm.get("quizSeeds", [])}:
                    qa["quiz id not in EN"].append(qid); continue
                en_q = next(q for mm in EN["studyModules"].values() for q in mm.get("quizSeeds", []) if q["id"] == qid)
                if len(d.get("distractors", [])) != len(en_q["distractors"]):
                    qa["quiz distractor count mismatch"].append(qid)
                if d.get("correctAnswer") in d.get("distractors", []):
                    qa["quiz correct answer duplicates a distractor"].append(qid)
                if len(set(d.get("distractors", []))) != len(d.get("distractors", [])):
                    qa["quiz duplicate distractors"].append(qid)
        if mod_name == "HI_LESSON_BODY":
            for sid, arr in m_dict.items():
                en_sec = next((s for mm in EN["studyModules"].values() for s in mm["lessonSections"] if s["id"] == sid), None)
                if en_sec is None:
                    qa["lesson body id not in EN"].append(sid)
                elif len(arr) != len(en_sec["body"]):
                    qa["lesson body paragraph count mismatch"].append(f"{sid} {len(arr)}/{len(en_sec['body'])}")
    for mod_name, m_dict in P.items():
        if not mod_name.startswith("HI_"):
            continue
        for key, val in m_dict.items():
            for p, s in leaves(val if isinstance(val, (dict, list)) else {"v": val}):
                if isinstance(s, str) and re.search(r"[A-Za-z]", s):
                    tokens = [t for t in re.findall(r"[A-Za-z][A-Za-z_\-]*", s)]
                    bad = [t for t in tokens if not LATIN_OK.match(t)]
                    if bad:
                        qa["latin token in Hindi text"].append(f"{mod_name}:{key}:{'/'.join(map(str,p))} -> {bad[:4]}")

    # Remove intentional gaps from "missing"
    real_missing = []
    for p in missing:
        if path_is_intentional(EN, p):
            continue
        real_missing.append(p)

    # --- Output ------------------------------------------------------------
    os.makedirs(OUT_DIR, exist_ok=True)
    report = {
        "translatable_leaves": total,
        "in_content_hi": covered_hi,
        "in_content_hi_pct": round(100 * covered_hi / total, 2),
        "covered_with_proposals": covered_any,
        "covered_with_proposals_pct": round(100 * covered_any / total, 2),
        "uncovered_not_intentional": len(real_missing),
        "per_category": {k: {"covered": v[0], "total": v[1]} for k, v in sorted(per_cat.items())},
        "uncovered_sample": ["/".join(map(str, p)) for p in real_missing[:50]],
        "qa_failures": {k: v for k, v in qa.items()},
        "module_errors": errors,
        "reviewed_count": 0,
    }
    with open(os.path.join(OUT_DIR, "hi_report.json"), "w", encoding="utf-8") as f:
        json.dump(report, f, ensure_ascii=False, indent=2)
    if emit_patch:
        patch = build_patch(EN, HI, P)
        with open(os.path.join(OUT_DIR, "hi_merge_patch.json"), "w", encoding="utf-8") as f:
            json.dump(patch, f, ensure_ascii=False, indent=2)
        report["patch_leaves"] = len([1 for _ in leaves(patch)])
        print(f"patch written: out/hi_merge_patch.json ({report['patch_leaves']} leaves; content_hi.json NOT modified)")
    print_summary(report)
    fails = bool(qa) or bool(errors) or bool(real_missing)
    return 1 if fails else 0


def path_is_intentional(EN, p):
    if p[0] == "paccayas":
        return ("paccayas", p[1], p[2]) in INTENTIONAL_GAPS
    if p[0] == "studyModules" and p[2] == "lessonSections" and len(p) > 6 and p[4] == "keyTerms":
        kid = EN["studyModules"][p[1]]["lessonSections"][p[3]]["keyTerms"][p[5]]["id"]
        return ("keyTerm", kid, p[6]) in INTENTIONAL_GAPS
    return False


def print_summary(r):
    print(f"translatable leaves : {r['translatable_leaves']}")
    print(f"in content_hi.json  : {r['in_content_hi']} ({r['in_content_hi_pct']}%)")
    print(f"with proposals      : {r['covered_with_proposals']} ({r['covered_with_proposals_pct']}%)")
    print(f"uncovered (not intentional): {r['uncovered_not_intentional']}")
    print(f"reviewed            : {r['reviewed_count']}")
    if r["module_errors"]:
        print("MODULE ERRORS:", r["module_errors"])
    if r["qa_failures"]:
        print("QA FAILURES:")
        for k, v in r["qa_failures"].items():
            print(f"  - {k}: {len(v)} e.g. {v[:3]}")
    else:
        print("QA: no failures")


if __name__ == "__main__":
    code = run(emit_patch="--emit-patch" in sys.argv)
    if "--strict" in sys.argv:
        sys.exit(code)
    sys.exit(0)
