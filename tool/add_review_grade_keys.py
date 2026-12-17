#!/usr/bin/env python3
"""VDP P0 l10n surgery — 2 khoá tự chấm ôn tập (tab Blur/Reveal).

Khi người học lật hết thẻ Ôn tập, banner hoàn thành hiện 2 nút tự chấm —
mỗi lần chấm = 1 lần ghi lịch SM-2 cho module (`recordReview`):

  • reviewGradeForgot      — "Chưa nhớ"      → điểm 40 (về lịch 1 ngày)
  • reviewGradeRemembered  — "Đã nhớ"        → điểm 90 (lên lịch kế tiếp)

Script làm hai việc, theo đúng quy ước của `tool/add_audio_ux_keys.py`
(sandbox không có Flutter SDK nên không chạy được `flutter gen-l10n`):

1. Thêm 2 khoá (kèm @-metadata) vào **cả 26** file `lib/l10n/app_*.arb`,
   ở CUỐI file — đúng vị trí template `app_en.arb`.

2. Cập nhật thẳng các file generated `lib/l10n/app_localizations*.dart`:
   thêm khai báo vào lớp cơ sở `AppLocalizations` (kèm doc-comment đúng
   khuôn gen-l10n) và `@override` vào từng lớp locale — kể cả 2 lớp
   `zh`/`zh_TW` nằm chung file.

Bản dịch: 24 locale có bản dịch thật; `bo` và `lo` dùng tiếng Anh — cùng
tiền lệ với `add_audio_ux_keys.py`.

Chạy:  python3 tool/add_review_grade_keys.py
Kiểm:  python3 tool/check_localizations.py
"""

from __future__ import annotations

import json
import re
from collections import OrderedDict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
L10N = ROOT / "lib" / "l10n"

KEY_ORDER = [
    "reviewGradeForgot",
    "reviewGradeRemembered",
]

_EN = {
    "reviewGradeForgot": "Forgot",
    "reviewGradeRemembered": "Remembered",
}

NEW: dict[str, dict[str, str]] = {
    "vi": {
        "reviewGradeForgot": "Chưa nhớ",
        "reviewGradeRemembered": "Đã nhớ",
    },
    "en": dict(_EN),
    "zh": {
        "reviewGradeForgot": "未记住",
        "reviewGradeRemembered": "已记住",
    },
    "zh_TW": {
        "reviewGradeForgot": "未記住",
        "reviewGradeRemembered": "已記住",
    },
    "hi": {
        "reviewGradeForgot": "अभी याद नहीं",
        "reviewGradeRemembered": "याद है",
    },
    "my": {
        "reviewGradeForgot": "မမှတ်မိသေးဘူး",
        "reviewGradeRemembered": "မှတ်မိပြီ",
    },
    "si": {
        "reviewGradeForgot": "මතක නැත",
        "reviewGradeRemembered": "මතකයි",
    },
    "ja": {
        "reviewGradeForgot": "覚えていない",
        "reviewGradeRemembered": "覚えている",
    },
    "th": {
        "reviewGradeForgot": "ยังจำไม่ได้",
        "reviewGradeRemembered": "จำได้แล้ว",
    },
    "ko": {
        "reviewGradeForgot": "아직 못 기억",
        "reviewGradeRemembered": "기억함",
    },
    "de": {
        "reviewGradeForgot": "Vergessen",
        "reviewGradeRemembered": "Erinnert",
    },
    "es": {
        "reviewGradeForgot": "Olvidado",
        "reviewGradeRemembered": "Recordado",
    },
    "fr": {
        "reviewGradeForgot": "Oublié",
        "reviewGradeRemembered": "Rappelé",
    },
    "it": {
        "reviewGradeForgot": "Dimenticato",
        "reviewGradeRemembered": "Ricordato",
    },
    "pt": {
        "reviewGradeForgot": "Esquecido",
        "reviewGradeRemembered": "Lembrado",
    },
    "ru": {
        "reviewGradeForgot": "Забыл",
        "reviewGradeRemembered": "Помню",
    },
    "id": {
        "reviewGradeForgot": "Lupa",
        "reviewGradeRemembered": "Ingat",
    },
    "bn": {
        "reviewGradeForgot": "মনে নেই",
        "reviewGradeRemembered": "মনে আছে",
    },
    "km": {
        "reviewGradeForgot": "មិនចាំ",
        "reviewGradeRemembered": "ចាំ",
    },
    "mn": {
        "reviewGradeForgot": "Санахгүй байна",
        "reviewGradeRemembered": "Санаж байна",
    },
    "mr": {
        "reviewGradeForgot": "आठवण नाही",
        "reviewGradeRemembered": "आठवण आहे",
    },
    "ta": {
        "reviewGradeForgot": "நினைவில் இல்லை",
        "reviewGradeRemembered": "நினைவில் உள்ளது",
    },
    "te": {
        "reviewGradeForgot": "గుర్తు లేదు",
        "reviewGradeRemembered": "గుర్తుంది",
    },
    "ar": {
        "reviewGradeForgot": "لم أتذكر",
        "reviewGradeRemembered": "تذكرت",
    },
    # Tiền lệ của add_audio_ux_keys.py: bo/lo để tiếng Anh cho khoá chưa dịch.
    "bo": dict(_EN),
    "lo": dict(_EN),
}

# file generated → [(tên lớp, locale)]
GENERATED_CLASSES: dict[str, list[tuple[str, str]]] = {
    "app_localizations_ar.dart": [("AppLocalizationsAr", "ar")],
    "app_localizations_bn.dart": [("AppLocalizationsBn", "bn")],
    "app_localizations_bo.dart": [("AppLocalizationsBo", "bo")],
    "app_localizations_de.dart": [("AppLocalizationsDe", "de")],
    "app_localizations_en.dart": [("AppLocalizationsEn", "en")],
    "app_localizations_es.dart": [("AppLocalizationsEs", "es")],
    "app_localizations_fr.dart": [("AppLocalizationsFr", "fr")],
    "app_localizations_hi.dart": [("AppLocalizationsHi", "hi")],
    "app_localizations_id.dart": [("AppLocalizationsId", "id")],
    "app_localizations_it.dart": [("AppLocalizationsIt", "it")],
    "app_localizations_ja.dart": [("AppLocalizationsJa", "ja")],
    "app_localizations_km.dart": [("AppLocalizationsKm", "km")],
    "app_localizations_ko.dart": [("AppLocalizationsKo", "ko")],
    "app_localizations_lo.dart": [("AppLocalizationsLo", "lo")],
    "app_localizations_mn.dart": [("AppLocalizationsMn", "mn")],
    "app_localizations_mr.dart": [("AppLocalizationsMr", "mr")],
    "app_localizations_my.dart": [("AppLocalizationsMy", "my")],
    "app_localizations_pt.dart": [("AppLocalizationsPt", "pt")],
    "app_localizations_ru.dart": [("AppLocalizationsRu", "ru")],
    "app_localizations_si.dart": [("AppLocalizationsSi", "si")],
    "app_localizations_ta.dart": [("AppLocalizationsTa", "ta")],
    "app_localizations_te.dart": [("AppLocalizationsTe", "te")],
    "app_localizations_th.dart": [("AppLocalizationsTh", "th")],
    "app_localizations_vi.dart": [("AppLocalizationsVi", "vi")],
    "app_localizations_zh.dart": [
        ("AppLocalizationsZh", "zh"),
        ("AppLocalizationsZhTw", "zh_TW"),
    ],
    "app_localizations.dart": [("AppLocalizations", "en")],  # lớp cơ sở
}


def dart_escape(text: str) -> str:
    return text.replace("\\", "\\\\").replace("$", r"\$").replace("'", r"\'")


def add_to_arbs() -> None:
    for locale, additions in NEW.items():
        path = L10N / f"app_{locale}.arb"
        data = json.loads(
            path.read_text(encoding="utf-8"), object_pairs_hook=OrderedDict
        )
        if KEY_ORDER[0] in data:
            print(f"[skip] {locale}: keys already present")
            continue
        rebuilt = OrderedDict()
        for key, value in data.items():
            rebuilt[key] = value
        for new_key in KEY_ORDER:
            rebuilt[new_key] = additions[new_key]
            rebuilt[f"@{new_key}"] = {"description": new_key}
        assert len(rebuilt) == len(data) + 2 * len(KEY_ORDER), locale
        path.write_text(
            json.dumps(rebuilt, indent=2, ensure_ascii=False) + "\n",
            encoding="utf-8",
        )
        print(f"[add] {locale}: +{2 * len(KEY_ORDER)} entries")


def class_body_span(source: str, class_name: str) -> tuple[int, int]:
    """Trả về (vị trí dòng khai báo, vị trí dấu } đóng lớp) trong source."""
    match = re.search(
        rf"^(?:abstract\s+)?class {class_name}\b[^{{]*\{{$",
        source,
        re.MULTILINE,
    )
    if match is None:
        raise SystemExit(f"class {class_name} not found")
    start = match.start()
    closing = source.find("\n}\n", match.end())
    if closing < 0:
        raise SystemExit(f"closing brace for {class_name} not found")
    return start, closing + 1  # vị trí trước '}'


def update_generated() -> None:
    base_path = L10N / "app_localizations.dart"
    base = base_path.read_text(encoding="utf-8")
    block_lines: list[str] = []
    for key in KEY_ORDER:
        block_lines.append(f"  /// {key}")
        block_lines.append("  ///")
        block_lines.append("  /// In en, this message translates to:")
        block_lines.append(f"  /// **'{dart_escape(_EN[key])}'**")
        block_lines.append(f"  String get {key};")
        block_lines.append("")
    block = "\n".join(block_lines)
    _start, closing = class_body_span(base, "AppLocalizations")
    base = base[:closing] + "\n" + block + base[closing:]
    base_path.write_text(base, encoding="utf-8")
    print(f"[gen] app_localizations.dart: +{len(KEY_ORDER)} declarations")

    for filename, classes in GENERATED_CLASSES.items():
        if filename == "app_localizations.dart":
            continue
        path = L10N / filename
        source = path.read_text(encoding="utf-8")
        for class_name, locale in classes:
            additions = NEW[locale]
            lines: list[str] = []
            for key in KEY_ORDER:
                lines.append("  @override")
                lines.append(
                    f"  String get {key} => '{dart_escape(additions[key])}';"
                )
                lines.append("")
            block = "\n".join(lines)
            _start, closing = class_body_span(source, class_name)
            source = source[:closing] + "\n" + block + source[closing:]
        path.write_text(source, encoding="utf-8")
        print(f"[gen] {filename}: +{len(KEY_ORDER) * len(classes)} overrides")


def safety_check() -> None:
    bad: list[tuple[str, str]] = []
    for path in sorted(L10N.glob("app_*.arb")):
        data = json.loads(path.read_text(encoding="utf-8"))
        for key, value in data.items():
            if key.startswith("@") or not isinstance(value, str):
                continue
            if "'" in value.replace("''", "\x00"):
                bad.append((path.name, key))
    print("remaining ICU quote issues:", bad or "none")


def main() -> None:
    add_to_arbs()
    update_generated()
    safety_check()


if __name__ == "__main__":
    main()
