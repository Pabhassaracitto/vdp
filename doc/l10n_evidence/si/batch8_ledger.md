# Batch 8 — Ghi bản dịch Sinhala draft vào `assets/content/content_si.json` (app)

Ngày: 2026-10-08. Trạng thái: DRAFT (`translationStatus: draft` cho mọi module). Chưa native review.
Quyết định: người dùng chọn "ghi cả module và entity draft" (ask_user `integrate_content_si`).

## 1. Lý do

App đọc `assets/content/content_si.json`, không đọc `tool/content/data_priority_si_*`.
Trước batch này, file chỉ có 684/4312 slot Sinhala (15.9%). Module chỉ có `title` và `description`.
Lesson, review card và quiz (khoảng 2900 slot) chưa vào app.

## 2. Phạm vi thay đổi (chỉ `content_si.json`)

Không đụng builder, locale khác, registry, tests, `content_vi/en`.
Không chạy `build_full_catalogs.py`. Không chạy merge tool của module.
Ghi bằng `/home/user/scratch_si/build_content_si.py` (không nằm trong repo). Định dạng: round-trip JSON giống hệt file cũ, nên diff chỉ gồm nội dung thay đổi.

| Thay đổi | Số lượng |
|---|---|
| Module: thay bằng draft (lessonSections, reviewCards, quizSeeds); giữ `title`, `description`, `needsReview` | 17 module |
| Entity: thêm trường mới | 605 |
| Entity: ghi đè trường đã có | 121 (chỉ `cittas.doctrinalNote`) |

Trường entity thêm vào (đối chiếu với `lib/core/localization/localized_content.dart`, app đọc đúng tên):
- `cetasikas`, `rupas`, `paticcas`, `vithis`: `characteristic`, `function`, `manifestation`, `proximateCause`
- `rupas`, `paticcas`, `cittas`, `kammas`, `paccayas`, `vithis`: `doctrinalNote`
- `cittas`, `kammas`, `paticcas`, `paccayas`: `examples`
- `paccayas`: `paccayaDhamma`, `paccayuppanna`, `subdivisions` (theo namePali, có `name` và `note`)
- `vithis`: `arisingCondition`, `significance`, `steps` (gộp theo từng bước: `name`, `description`, `doctrinalNote`)

## 3. Ghi đè cittas.doctrinalNote (121 mục) — cần biết

Bản cũ trong `content_si.json` chỉ là một dòng tiêu đề kèm tên Pāḷi, ví dụ:
`අභිධර්මයේ සිත පිළිබඳ විග්‍රහය: Somanassa-sahagataṃ Diṭṭhigatasampayuttaṃ Asaṅkhārikaṃ.`
Bản draft là giải thích Sinhala đầy đủ (ví dụ CI_001). Bản cũ vẫn còn trong git (`4971206^`, `d6826f3`).

## 4. Không đưa vào (giữ English, app sẽ fallback theo chính sách draft)

- PD_11 doctrinalNote, examples (`SI_HELD_NOT_APPLIED`; chưa kiểm được khớp jāti ↔ viññāṇa)
- KM_R_01, KM_R_04 doctrinalNote (English có lỗi, xem `docs/english_issues_for_admin.md` #1, #3)
- PC_11 paccayaDhamma, paccayuppanna, examples (English có lỗi, batch 6)
- M6 reviewCards/9, quizSeeds/7, quizSeeds/12; M17 lessonSections/0/body/4 (chưa xác minh)
- `lessonTranslationStatus` giữ `partial`; khóa này không được app đọc trong `lib/`.

## 5. Kết quả đo (đo theo slot nguồn Việt, `doc/l10n_evidence/si/measure_candidate.py`)

| | Sinhala | Tỉ lệ |
|---|---|---|
| Trước (`d6826f3`/`4971206`) | 684/4312 | 15.9% |
| Sau (batch 8) | 4171/4312 | 96.7% |

Còn lại 141 slot = 23 giữ chủ ý + 118 trung tính (đáp án số, placeholder `—`).
Con số `check_content_locale.py` (4414/4312, 102%) bị phồng vì đếm cả khóa lồng mới. Không dùng.

## 6. Kiểm tra

- `check_content_locale.py si --glossary --strict`: rc=0, không có cảnh báo H/S nào.
- `check_entity_pali_alignment.py`: rc=1, lỗi có sẵn trên `main` (KM_R_04). Không liên quan.
- `studyModules`: 17/17 có `translationStatus: draft`.
- Không biên dịch/chạy app được (không có Flutter SDK). Các test `lesson_content_test`, `localized_content_test`, `content_languages_test` chưa chạy. Cần chạy trước khi merge.

## 7. Câu hỏi mở cho coordinator

1. `docs/review_flow_web.md` ghi: PR vào `content_<locale>.json` **sau khi** duyệt. Còn `content_languages.dart` cho phép ship draft (badge DRAFT). Batch này làm theo cách thứ hai, theo lựa chọn của người dùng. Cần xác nhận chính sách.
2. Hội đồng (`doc/council_verdicts/round2_consensus.md`): chỉ chuyển thuật ngữ; examples và doctrinalNote không thuộc phạm vi chuyển. Batch này đưa doctrinalNote/examples vào app. Cần xác nhận lại với hội đồng nếu áp dụng.
3. Native reviewer cần xem trước khi chuyển `draft` → `reviewed`: `doc/l10n_evidence/si/native_review_packet_si.md`.
