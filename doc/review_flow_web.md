# Review flow — duyệt theo ngôn ngữ trên web VDP

> Quyết định PM 2026-10-21: duyệt **theo locale**, không duyệt tập trung một người. Web app là kênh chính để gửi cho các vị.

## Tại sao tích hợp vô app (web) là đúng

- **Ngữ cảnh:** vị duyệt thấy ngay Pāli (không đổi) + Việt gốc + English fallback + bản dịch hiện tại + đề xuất của người dùng — không phải đoán "dòng nào".
- **Tiện chia sẻ:** Flutter web có URL `https://vdp.app/review?locale=si&key=PC_03&suggestionId=123` — gửi Zalo/Viber là xem được trên điện thoại, không cài gì thêm.
- **Vết audit:** mỗi đề xuất → Linear comment trên IN4-42..48 → ledger `doc/l10n_evidence/<locale>/suggestions/` → sau duyệt mới PR vào `assets/content/content_<locale>.json`. Đúng Content Governance 2 lớp.

## Flow đề xuất (giai đoạn 1 — làm ngay được)

```
Người học (web) —✏️ Đề xuất hiệu đính→ ReviewScreen (prefill locale/paliKey/currentText)
        ↓
  Tạo file doc/l10n_evidence/<locale>/suggestions/<paliKey>_<ts>.md (tracked)
  + Linear comment trên IN4-42..48 (template ở REVIEW_TEMPLATES.md)
        ↓
PM gắn label doctrinal-review, tổng hợp lên IN4-38 nếu là Nhóm A/B/C
        ↓
Vị duyệt locale mở link web (không login) → Duyệt / Yêu cầu sửa / Bác
        ↓
Agent locale cập nhật data_priority_<locale>.py::apply() hoặc glossary.csv
        ↓
check_content_locale.py --all + check_glossary_hant.py pass → PR → reviewed
```

## Cập nhật 2026-10-08: phiếu ghi ngay trên ReviewScreen (thay cho Linear issue)

- Linear đã đạt giới hạn tạo issue, nên phương án "file suggestions + Linear comment" không dùng được. Chuyển sang ghi phiếu trong app.
- `lib/features/review/review_screen.dart`: người duyệt nhập tên, chọn Duyệt / Cần sửa thêm / Bác, ghi chú không bắt buộc. Phiếu hiển thị lại khi mở lại cùng mục.
- `review_vote.dart`: model phiếu (schema `vdp.review_vote.v1`, `decision` = `approve` | `request_changes` | `reject`, thời điểm UTC).
- `review_vote_store.dart`: lưu trên thiết bị bằng `SharedPreferences`. Mỗi người duyệt có một phiếu cho mỗi mục (và đề xuất).
- Nút "Xuất phiếu (JSON)" sao chép mọi phiếu của locale. PM lưu JSON vào `doc/l10n_evidence/<locale>/votes/` để tổng hợp.
- Giới hạn: phiếu chỉ nằm trên thiết bị đã ghi, chưa tổng hợp tự động giữa các người duyệt. Cần backend (giai đoạn 2) để gom phiếu.
- Route `/review` chưa được gắn vào router. Cần thêm khi triển khai.

## Giai đoạn 2 (khi có backend)

- Thay file md bằng POST tới Linear API trực tiếp từ app (cần token server-side).
- Thêm token duyệt có hạn trong URL để chống spam.
- Hiển thị badge "draft — đang chờ duyệt locale X" trong Settings → Content language picker (đã có `needsReviewWarning`).

## Không làm

- Không cho user ghi thẳng vào `content_*.json` (mất kiểm soát, sai giáo lý).
- Không bắt vị Sinhala duyệt tiếng Hoa/Nhật — mỗi link chỉ chứa một locale.

## Tài liệu liên quan

- `doc/council_verdicts/README.md#review-policy-—-per-language-not-one-elder-for-all-2026-10-21`
- `tool/content/priority_translation_agents/REVIEW_TEMPLATES.md` (templates IN4-42..48)
- `lib/features/review/review_screen.dart` (stub — UI duyệt read-only)

### Sinhala: lựa chọn và review trên thiết bị

Trong phần chọn ngôn ngữ nội dung, Sinhala có thể được chọn để học và được gắn nhãn draft. Tại các mục có nút đề xuất hiệu đính, nút này mở danh sách đề xuất Sinhala trên thiết bị: người dùng có thể thêm, chọn một đề xuất để xem và ghi phiếu, hoặc ghi phiếu cho bản hiện tại. Lựa chọn ở đây **chỉ chọn đối tượng review**, không thay bản dịch trong bài học và không tự phê duyệt nội dung.

Đề xuất được lưu trong SharedPreferences, có thể xuất JSON theo locale và nhập JSON đã xuất từ thiết bị khác. Phiếu được xuất riêng từ màn hình review. Không có đồng bộ tự động, xác thực danh tính, tổng hợp phiếu, hay đường dẫn review chia sẻ. JSON có thể chứa nội dung và tên người duyệt; chỉ chia sẻ khi phù hợp. Nhập đề xuất từ nguồn không tin cậy cần thận trọng. Xóa dữ liệu ứng dụng có thể làm mất dữ liệu cục bộ.

Việc chuyển từng mục sang nội dung chính thức là quyết định biên tập thủ công sau khi native/doctrinal reviewer xác nhận; số phiếu hay lựa chọn cục bộ không tự động thúc đẩy hoặc sửa catalog. Chưa có cơ chế theo dõi trạng thái duyệt từng trường hoặc bản chính thức song song trong app.
