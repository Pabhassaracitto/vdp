# Hindi (hi) — prompt chia việc cho nhiều agent, gom qua HUB

Nhánh: `arena/afe84871-vdp`. Hub: `l10n_work/hub/hi_hub.py` (chỉ đọc + ghi `l10n_work/hub/out/`).

## Trạng thái đầu vào (đo bằng hub)
- Chuỗi cần dịch: 4.274
- Đã có trong `content_hi.json`: 715 (16,73%)
- Có đề xuất (chưa tích hợp): 4.266 (99,81%)
- Khoảng trống có chủ đích: 8 (6 paccayas: PC_02/03 paccayuppanna, PC_11/12/16 paccayaDhamma, PC_15 doctrinalNote; 2 keyTerm: TERM_TONG_SO_TS_M15, TERM_TUOI_THO_TROI_M16)
- Đã duyệt: 0

## Quy tắc chung (áp dụng cho MỌI agent)
1. Chỉ tiếng Hindi, Devanagari. Pāḷi giữ dạng Devanagari. Không dùng tiếng Việt/Anh làm placeholder.
2. KHÔNG sửa `assets/content/content_hi.json`. KHÔNG chạy `tool/content/build_full_catalogs.py`. KHÔNG sửa builder, fallback, registry/status, test, hay locale khác.
3. KHÔNG đánh dấu bất kỳ mục nào là đã review.
4. Giữ nguyên ID, sourceRefs, tên Pāḷi. Không bịa số trang; nguồn chưa kiểm chứng ghi "NOT VERIFIED".
5. Dịch quiz nguyên khối (câu hỏi, đáp án, mọi distractor, giải thích). Không sửa số lượng distractor.
6. Mỗi agent CHỈ ghi vào file/thư mục được giao (bảng dưới). Không đè file của agent khác.
7. Không commit/push trừ khi người dùng yêu cầu rõ.

## Phân việc

| Agent | Vai trò | Được ghi | Đầu vào | Đầu ra |
|---|---|---|---|---|
| A1 | Reviewer thuật ngữ (cetasika/citta/kamma/vīthi) | `l10n_work/hub/reviews/A1_*.md` | các `hi_batch*` liên quan | danh sách lỗi có ID + đề xuất sửa (KHÔNG tự sửa proposal) |
| A2 | Reviewer quiz (233 câu) | `l10n_work/hub/reviews/A2_quiz.md` | `hi_batch3_quiz_*.py` | lỗi đáp án/distractor/giải thích |
| A3 | Reviewer reviewCards + summaries | `l10n_work/hub/reviews/A3_cards.md` | `hi_batch4_reviewcards_*.py`, `hi_batch3_lesson_summaries.py` | như trên |
| A4 | Reviewer lesson body M1–M9 | `l10n_work/hub/reviews/A4_body_a.md` | `hi_batch5_lessonbody_m{1,2,3,4,5_m7,6,8,9}.py` | như trên |
| A5 | Reviewer lesson body M10–M17 | `l10n_work/hub/reviews/A5_body_b.md` | `hi_batch5_lessonbody_m{10,11,12_m13_m14,15,16,17}.py` | như trên |
| A6 | Đối chiếu nguồn (Rewata Dhamma 1967) | `l10n_work/hub/reviews/A6_source.md` | nguồn công khai, nếu truy cập được | ghi "VERIFIED" hoặc "NOT VERIFIED" kèm URL; không trích số trang bịa |
| A7 | Xử lý 8 khoảng trống có chủ đích | `l10n_work/hub/reviews/A7_gaps.md` | danh sách trên | ĐỀ XUẤT; quyết định thuộc người dùng |
| A8 | Tích hợp (chỉ sau khi được duyệt) | `l10n_work/hub/out/` | `hi_merge_patch.json` | báo cáo kiểm tra locale; KHÔNG ghi `content_hi.json` nếu chưa có chỉ thị |

## Prompt mẫu cho từng agent

### A1–A5 (reviewer)
> Bạn là người đọc tiếng Hindi (Devanagari) kiểm tra đề xuất dịch Abhidhamma. Đọc các file được giao trong `l10n_work/proposals/hi/`. Đối chiếu với `assets/content/content_en.json` cùng ID. Tìm: (a) sai nghĩa so với EN; (b) số liệu/phép đếm sai; (c) thuật ngữ Pāḷi không nhất quán với các file khác (xem `hi_batch3_keyterm_meanings.py`); (d) chữ Latin lạc chỗ; (e) thiếu hoặc thừa đoạn/distractor. Ghi kết quả vào file được giao theo dạng bảng: `ID | vấn đề | mức (nghiêm trọng/nhẹ) | đề xuất sửa`. KHÔNG sửa file proposal. KHÔNG đánh dấu review. Nếu không chắc, ghi "cần người duyệt", không đoán.

### A6 (nguồn)
> Tìm bản Hindi Abhidhammattha Sangaha (Rewata Dhamma, 1967) có OCR hoặc bản văn đọc được. Nếu không tìm thấy, ghi "NOT VERIFIED" và dừng. Không suy đoán số trang. Chỉ ghi URL đã mở và nội dung đã đối chiếu.

### A7 (khoảng trống)
> Với 6 trường paccayas và 2 keyTerm còn vắng, đọc EN và nguồn liên quan, rồi đề xuất: (1) dịch được không, và bản dịch đề xuất; (2) nếu không, giữ vắng. Không điền placeholder. Ghi rõ quyết định cần người dùng chốt.

### A8 (tích hợp, chỉ khi được duyệt)
> Đọc `l10n_work/hub/out/hi_merge_patch.json`. Chạy `python3 l10n_work/hub/hi_hub.py --strict --emit-patch` để xác nhận số liệu. Đừng chạy builder và đừng sửa `content_hi.json` nếu chưa có chỉ thị rõ. Báo cáo: số chuỗi sẽ thêm, số QA lỗi, và các bước cần người có quyền chạy builder thực hiện.

## Gom kết quả (hub)
1. Mỗi agent ghi xong file của mình.
2. Chạy: `python3 l10n_work/hub/hi_hub.py --strict --emit-patch`
3. Hub kiểm tra: đủ ID, số distractor khớp EN, đáp án không trùng distractor, số đoạn body khớp, không Latin lạc chỗ, module không lỗi.
4. Lỗi do reviewer ghi trong `reviews/` được người sửa proposal xử lý; sau đó chạy lại hub.
5. Chỉ khi các mục cần người duyệt đã được chốt, người có quyền mới tích hợp `hi_merge_patch.json` vào pipeline chính.

## Việc người dùng cần quyết định
- 8 khoảng trống có chủ đích (A7).
- Có được tích hợp vào builder cho riêng `hi` không (hiện chưa được phép chạy builder).
- Ai là người duyệt (List B) và khi nào đánh dấu review.
