# Batch 7 — Ledger: đo lại tiến độ si, ghi phiếu duyệt trong app (draft)

Ngày: 2026-10-08. Trạng thái: DRAFT. Chưa reviewed. Không đưa vào builder.
Không sửa `content_si.json`, builder, locale khác, registry hay tests.

## 1. Đo lại tiến độ (sửa con số cũ)

Con số cũ "3041/4312 (70.5%)" do `check_content_locale.py` tính: mọi chuỗi không rỗng đều
được tính là đã dịch, kể cả chuỗi vẫn là English. Con số đó không đo chữ Sinhala.

Đo mới: `doc/l10n_evidence/si/measure_si_draft.py` (không ghi file, chạy lại được).
Mỗi slot được phân loại; slot định nghĩa giống checker (tổng 4312).

| Loại | Module | Entity | Tổng |
|---|---|---|---|
| Có chữ Sinhala | 2942 | 1229 | **4171 (96.7%)** |
| Đáp án số (trung tính) | 116 | 0 | 116 |
| Placeholder `—` (trung tính) | 2 | 0 | 2 |
| Còn English, có chủ ý | 15 | 0 | 15 |
| Thiếu, có chủ ý | 0 | 8 | 8 |

- Module 2942 = 2908 trong draft + 34 title/description lấy từ `content_si.json` (đã là Sinhala).
- Không có chuỗi nào còn nguyên văn tiếng Việt (S1 = 0).
- 23 slot còn lại đều là mục đã giữ có lý do (mục 3).

## 2. Đã làm trong lượt này

- Không dịch thêm chuỗi nào. Mọi chuỗi có thể dịch đã dịch; phần còn lại cần nguồn hoặc sửa English trước (mục 3).
- Đối chiếu Chandrikava 6-8 (`pitaka.lk/books/abhidharma-chandrikava/6-8.html`): chỉ nói về loại nghiệp bất thiện theo cửa (thân, khẩu, ý). Không có thứ tự nghiệp nặng. Không gỡ được M6_R10 / M6_Q08. Chưa đọc 6-9.
- Ghi phiếu duyệt trong app (mục 4).

## 3. Còn English, giữ có chủ ý (23 slot)

| Mục | Lý do giữ | Gỡ bằng |
|---|---|---|
| M6 reviewCards/9 (front, back) | Thứ tự nghiệp nặng (Niyatamicchādiṭṭhi) chưa xác minh | Nguồn về thứ tự garuka (Chandrikava 6-9 hoặc Nārada ch.5) |
| M6 quizSeeds/7 (cả item) | Cùng lý do; dịch nguyên vẹn từng item | Như trên |
| M6 quizSeeds/12 (cả item) | Javana mạnh nhất (javana thứ 4) chưa xác minh | Nguồn về sức mạnh javana (Chandrikava 5-x, Atthasālinī) |
| M17 lessonSections/0/body/4 | Con số 153 nhóm (17 × 3 × 3) chưa kiểm được với nguồn | Native hoặc hội đồng xác nhận công thức |
| KM_R_01 doctrinalNote | English chưa đầy đủ (admin #3) | Admin sửa English |
| KM_R_04 doctrinalNote | English sai kết quả: phải là phala (admin #1) | Admin sửa English |
| PC_11 paccayaDhamma, paccayuppanna, examples | English "trừ rebirth-linking" không khớp 85 = 89 − 4 (batch 6) | Admin sửa English |
| PD_11 doctrinalNote, examples | Đã dịch nhưng chưa áp (SI_HELD_NOT_APPLIED); quyết định batch 6 | Native xác nhận khớp jāti ↔ viññāṇa |

M16 keyTerms/1 term `—` là placeholder, không có chuỗi để dịch.

Khi admin sửa English hoặc có nguồn, dịch ngay trong lượt đó. Không dịch trên English đang lỗi.

## 4. Phiếu duyệt trong app (thay cho Linear issue)

Lý do: Linear đã đạt giới hạn tạo issue. Người dùng chọn phương án 2 (nâng ReviewScreen thành nơi ghi phiếu).

Thay đổi (app code, chỉ thêm và sửa `lib/features/review/`):
- `review_vote.dart`: model `ReviewVote`, enum `ReviewDecision` (`approve` / `request_changes` / `reject`), `toJson` / `fromJson`, schema `vdp.review_vote.v1`.
- `review_vote_store.dart`: `SharedPreferences` (khóa `review_votes_v1`). `upsert` theo khóa (locale, paliKey, suggestionId, reviewer). `exportLocaleJson` xuất JSON theo locale.
- `review_screen.dart`: thay snackbar giả bằng ghi phiếu thật. Bắt buộc nhập tên người duyệt. Hiển thị phiếu đã ghi. Nút "Xuất phiếu (JSON)" sao chép vào clipboard.
- `doc/review_flow_web.md`: thêm mục cập nhật.

Kiểm tra: KHÔNG biên dịch được. Sandbox không có Flutter/Dart SDK, `pub.dev` không nằm trong danh sách host được phép. Chỉ kiểm cân bằng ngoặc và chuỗi bằng script. Cần `flutter analyze` và chạy app trên máy có SDK trước khi merge.

Giới hạn:
- Phiếu nằm trên thiết bị đã ghi. Chưa tổng hợp giữa các người duyệt (cần backend, giai đoạn 2).
- Route `/review` chưa gắn vào router (không sửa router trong lượt này).
- Chưa có thư mục `doc/l10n_evidence/<locale>/votes/` và chưa có script tổng hợp phiếu.

## 5. Lịch sử git (ghi để khỏi nhầm)

Đầu lượt, HEAD local bị đặt về `d6826f3` trong khi remote có `21c3a44`. Working tree vẫn giữ đủ thay đổi.
Đã sao lưu working tree, kiểm từng file so với `origin/arena/986d8948-vdp`: khớp hoàn toàn.
Sau đó `git reset --mixed` về `21c3a44`. Không mất nội dung.
