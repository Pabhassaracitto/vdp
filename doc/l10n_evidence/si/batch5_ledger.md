# Batch 5 — Ledger: dịch các chuỗi English còn lại (si, draft)

Phạm vi: `tool/content/data_priority_si_study_m6.py`, `m15.py`, `m16.py` (draft, không đưa vào builder).
Không sửa `content_si.json`, builder, locale khác, `data_priority_*` ngoài các file trên, hay registry.
Không đổi `id`, `pali`, `type`, `sourceRefs` (đã kiểm: cùng khóa cấu trúc, chỉ đổi chuỗi).

## 1. Đã dịch (13 chuỗi)

| File | Vị trí | Ghi chú |
|---|---|---|
| m6 | `reviewCards/6/front`, `/back` | Obstructive kamma (උපපීළක කර්මය); Form/Formless → රූපාවචර/අරූපාවචර |
| m6 | `quizSeeds/5` (M6_Q06): question, correctAnswer, 3 distractors, explanation | Dịch nguyên vẹn cả item; không có đáp án trùng distractor |
| m15 | `lessonSections/3/body/3`, `/3/body/4`, `/4/body/2` | Số lượng cetasika giữ nguyên (20/22; 15; 10) |
| m15 | `reviewCards/7/back` | 22 = … giữ nguyên cấu trúc số |
| m16 | `lessonSections/6/keyTerms/1/meaning` | Xem §3, mục term `—` |

**Độ tin cậy:** nội dung dịch theo English đang có; số đếm khớp English. Chưa đối chiếu Sinhala text nguồn cho các câu này (không có trang). Các thuật ngữ Latin trong ngoặc (ethically variable) giữ nguyên, chờ reviewer.

## 2. Còn English có chủ ý (12 chuỗi)

| File | Vị trí | Lý do |
|---|---|---|
| m17 | `lessonSections/0/body/4` | Câu 153 (51×3). Batch 4 mục 17: chuyển hội đồng, không dịch. |
| m6 | `reviewCards/9/front`, `/back` | Thứ tự nghiệp nặng (Niyata micchādiṭṭhi). Batch 4 mục 14: chuyển hội đồng. |
| m6 | `quizSeeds/7` (M6_Q08): question, 3 distractors (Matricide, Patricide, shedding Buddha's blood), explanation | Cùng claim "nghiệp nặng nhất" (mục 14). Quiz giữ English toàn bộ, không trộn ngôn ngữ (H5). |
| m6 | `quizSeeds/12` (M6_Q13): question, correctAnswer, 3 distractors, explanation | Claim "javana thứ tư mạnh nhất" (batch 4 mục 15): chuyển hội đồng. |

Lưu ý: M8 `quizSeeds/1/question` và M12 `quizSeeds/8/question` vẫn là câu trộn Sinhala + Latin trong ngoặc, đã được chấp nhận từ trước.

## 3. Chỗ cần xem lại (không tự sửa)

- **m16 `TERM_TUOI_THO_TROI_M16`:** `term: '—'`, `pali: '—'`. Meaning là câu English kiểu placeholder ("marking a figure rather than a named technical term"). Bản dịch chỉ là meaning. Cần quyết nội dung: đây có phải một term thật không.
- **m6 `reviewCards/6` và `quizSeeds/5` (Obstructive kamma không xảy ra ở cõi sắc/vô sắc):** chưa đối chiếu nguồn, dịch đúng English hiện có. Không nằm trong danh sách hội đồng nhưng nên có một người kiểm.

## 4. Mâu thuẫn trong file entity (chưa xử lý, cần bạn quyết)

Comment trong `data_priority_si_detail_notes.py` ghi một số field "để English". Ba mục đầu và VT_Y_MON có bản Sinhala trong dict doctrinal; KM_R_01/04 thì không (đúng với comment). Chưa có consumer trong repo nào đọc các dict này (script merge cũ nằm trong `/home/user/scratch_m2`, không còn), nên không thể biết cái nào đã được áp.

| Entity | Field | Comment nói | Dữ liệu thực tế |
|---|---|---|---|
| PC_11 | doctrinalNote | English (ghi trong header "except PC_11") | có bản Sinhala tại `SI_PACCAYA_DOCTRINAL["PC_11"]` (notes.py ~dòng 249) |
| PC_15 | doctrinalNote | English (SN 12.63 chưa xác minh) | có bản Sinhala tại `SI_PACCAYA_DOCTRINAL["PC_15"]` (notes.py ~dòng 254) |
| PD_11 | doctrinalNote | English ("PD_11 stays English") | có bản Sinhala tại `SI_PATICCA_DOCTRINAL["PD_11"]` (notes.py ~dòng 321); và `SI_PATICCA_EXAMPLES["PD_11"]` (~dòng 302) |
| KM_R_01 | doctrinalNote | English | **Nhất quán**: không có trong `SI_KAMMA_DOCTRINAL`. Chỉ có *examples* tiếng Sinhala (`SI_KAMMA_EXAMPLES`, b2.py ~dòng 602), đúng phạm vi đã dịch |
| KM_R_04 | doctrinalNote | English (English sai về kiriya, cần sửa ở English trước) | **Nhất quán**: không có trong `SI_KAMMA_DOCTRINAL`. Chỉ có *examples* tiếng Sinhala (b2.py ~dòng 614) |
| VT_Y_MON | doctrinalNote | English (CI_029) | **Mâu thuẫn**: có bản Sinhala tại `SI_VITHI_DOCTRINAL` (notes.py ~dòng 380) |

**Quyết định cần bạn:** giữ bản Sinhala đã có (và bỏ comment "English"), hay xóa bản Sinhala để trả về English? Tôi không tự chọn vì đây là quyết định của reviewer/hội đồng (đặc biệt KM_R_04, nơi English được ghi là sai). Cho đến khi quyết, không ai nên dựa vào các comment "stays English" để merge.

Ngoài ra: `sourceRefs/*/note` trong 16 chỗ vẫn là tiếng Việt. Đây là metadata nguồn (đi kèm `sourceRefs`, không được đổi). Không dịch.

## 5. Chưa làm

- Không sửa `content_si.json`. Không chạy builder.
- Không kiểm lại bằng `check_content_locale.py` (checker đọc `content_si.json` trên main, không đọc draft).
- Không xác nhận Sinhala với nguồn trang nào: mọi trang vẫn KHÔNG XÁC MINH ĐƯỢC.
