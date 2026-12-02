# Batch 6 — Ledger: quyết giữ/dịch cho mục doctrinal, sửa cột si lớp 1 (si, draft)

Trạng thái: DRAFT. Chưa reviewed. Không đưa vào builder. Không sửa `content_si.json`.
Không chạy `build_full_catalogs.py`. Không sửa locale khác, builder, registry, tests.

## 1. Quyết định doctrinalNote (theo yêu cầu: giữ Sinhala nếu độ tin cậy cao)

| Entity | Trường | Quyết định | Căn cứ | Độ tin cậy |
|---|---|---|---|---|
| PC_11 | doctrinalNote | GIỮ Sinhala | Paṭṭhāna ch.15 pacchājāta (Kundala PDF): một chiều, paccayuppanna trước; khớp | cao |
| PC_15 | doctrinalNote | GIỮ Sinhala | SN 12.63 Puttamaṃsūpama: bốn āhāra | cao |
| VT_Y_MON | doctrinalNote | GIỮ Sinhala | Chandrikava 5-6 (VT_Y_MON), Nārada: 11 cetasika trong manodvārāvajjana (CI_029); Aggañāṇī khớp | cao |
| RP_002 | doctrinalNote | GIỮ Sinhala | Đã kiểm batch 1 §8 (Nārada ch.6) | cao |
| RP_022 | doctrinalNote | GIỮ Sinhala | Đã kiểm batch 1 §8 (Saṅgaha ch.6 §4, §31) | cao (English đã được admin ghi #8: cần nêu 3 nguyên nhân, không ảnh hưởng nội dung Sinhala) |
| PD_11 | doctrinalNote, examples | CHUYỂN sang `SI_HELD_NOT_APPLIED` (không áp) | Khớp "ජාති ↔ විඥානය" chưa kiểm được với nguồn | thấp |
| PC_11 | paccayaDhamma, paccayuppanna, examples | GIỮ ENGLISH | Xem mục 2 | — |
| KM_R_01 | doctrinalNote | GIỮ ENGLISH | English bị đánh dấu (admin #3, câu chưa đầy đủ) | — |
| KM_R_04 | doctrinalNote | GIỮ ENGLISH | English sai kết quả (admin #1: phala, không phải Nibbāna) | — |

Ghi chú: header `data_priority_si_detail_notes.py` đã được viết lại cho khớp. Trước đây header nói
PC_15/PD_11/VT_Y_MON để English nhưng dict vẫn có bản Sinhala; nay header đúng với dữ liệu.

## 2. Lý do giữ English cho field entity

- PC_11 paccayaDhamma: English ghi "85 cittas … except the rebirth-linking cittas". Số 85 = 89 − 4 arūpa-vipāka
  (khớp Paṭṭhāna). Nhưng "trừ rebirth-linking" không khớp con số đó (sẽ loại 19 rebirth-linking kāma/rūpa/arūpa).
  Dịch sẽ chép lỗi. Cần admin/native sửa English trước.
- PC_11 paccayuppanna: English giới hạn "kamma-born body". Chưa kiểm được giới hạn này trong Paṭṭhāna.
- PC_11 examples: "Hunger drives one to eat…" không có nguồn.
- KM_R_01, KM_R_04: đã có mục trong `docs/english_issues_for_admin.md` (#1, #3).

## 3. Glossary cột si: Pāḷi ñ/ñ-đôi viết theo lớp 1 (`ඤ`, không `ඥ`)

Quy tắc: ký tự `ñ` trong Pāḷi viết là `ඤ` (ඤ්ඤ, ඤ්ච...). Ghi "cao" theo ledger batch 4 mục 7. Đổi 12 ô,
`glossary.csv` và `glossary.json` (csv và json khớp, 397 mục):

| Pāḷi | Trước | Sau |
|---|---|---|
| Abhiññā | අභිඥා | අභිඤ්ඤා |
| Ñāṇasampayutta | ඥාන සම්පයුත්ත | ඤාණ සම්පයුත්ත |
| Ñāṇavippayutta | ඥාන විප්පයුත්ත | ඤාණ විප්පයුත්ත |
| 8 cittas (Somanassa/Upekkhā…ñāṇa…) | ඥාන | ඤාණ |

Viññāṇa `විඥාන` GIỮ NGUYÊN: đổi sang `විඤ්ඤාණ` làm S5 báo lệch với `PD_03.name` (lớp 2, `විඥාන`).
Đã thử, sau đó hoàn nguyên để không làm `--strict` đỏ. Đây là lệch lớp để reviewer quyết (mục 5).

Đồng bộ keyTerm.term trong draft (chỉ đổi giá trị đúng với 3 chuỗi này): m5 (2), m13 (1).
Trước đó m8 `TERM_VINNANA` không đổi (vẫn `විඥාන`).

## 4. Kết quả kiểm

- `check_content_locale.py si --glossary --strict`: rc=0 (717/4312 slot; không đổi số slot).
- `check_content_locale.py si --glossary`: không có cảnh báo S5 nào.
- `check_content_locale.py --all --strict`: rc=1 do `ja` (S4 đoạn văn; không liên quan, không chạm `ja`).
  Các locale khác đều ✓, gồm `si`.
- `data_priority_si_detail_notes.py`: AST parse OK; các dict khác không đổi; `SI_HELD_NOT_APPLIED['PD_11']`
  khớp từng ký tự với bản gốc.

## 5. Lệch chờ quyết (lớp 1 glossary ↔ tên lớp 2 trong draft; báo cáo, chưa sửa)

Glossary cột si (lớp 1, Pāḷi chữ Sinhala) và keyTerm.term trong draft không cùng dạng cho 50 mục riêng
(52 dòng). Các nhóm chính:
- Hậu tố: -ය/-ව (Kammaññatā `කම්මඤ්ඤතාව` / `කම්මඤ්ඤතා`; Moha `මෝහ` / `මෝහය`; Avijjā...).
- Khoảng trắng/ngoặc số (`නාමස්කන්ධ 4`, `විරති 3`, `මුළු චෛතසික 52`).
- Lớp 1 ↔ lớp 2: `ලෝකොත්තර`/`ලෝකෝත්තර`/`ලෝකුත්තර`; `සම්මා වාචා`/`සම්මාවාචා`; `සම්මා කම්මන්තය`/`සම්මාකම්මන්ත`;
  `සම්මා ආජීවය`/`සම්මාආජීව`; `කරුණාව`/`කරුණා`; `පස්සද්ධිය`/`පස්සද්ධි`.
- Thêm/bớt từ loại: `Citta` `සිත`/`චිත්තය`; `Kamma` `කර්ම`/`කර්මය`; `Cetanā` `චේතනා`/`චේතනාව`;
  các `…kamma` `කර්මය`/`කර්ම`; `…kusala` `කුසල්`/`කුසල් කර්ම`; các `Hasituppāda`, `Mahaggata`, `Rūpāvacara` (thêm/bớt `සිත`).
- `Paññindriya` `ප්‍රඥේන්ද්‍රිය` (glossary) / `පඤ්ඤින්ද්‍රිය` (draft): hai dạng lớp 1 khác nhau cho cùng từ.
- `Suttamayā…`: glossary `ශ්‍රැතමය … ප්‍රඥා` / draft `සුතමයා…`.

Chưa quyết dạng nào. Danh sách đầy đủ có thể tạo lại bằng script so `glossary.csv` với `keyTerms`.

## 6. Việc còn lại (đếm, không ước lượng)

Chuỗi English chưa dịch, có chủ ý:
- Module: M6 quizSeeds/7 (M6_Q08), quizSeeds/12 (M6_Q13), reviewCards/9 (M6_R10): chờ xác nhận thứ tự nghiệp (Chandrikava 6-7 chưa xác nhận); M17 lessonSections/0/body/4 (153 nhóm, ba decad): chưa kiểm; M16 keyTerms/1 term `—` là placeholder.
- Entity: KM_R_01, KM_R_04 doctrinalNote; PC_11 paccayaDhamma, paccayuppanna, examples (xem mục 2).
- PD_11 doctrinalNote, examples: giữ English vì chưa xác minh (held).
- `sourceRefs/*/note`: không dịch (ràng buộc batch 3).

## 7. Không xử lý trong batch này

- 50 lệch glossary (mục 5): chờ native/hội đồng.
- Phassa `ඵස්ස`: tạm dùng (user đồng ý), chưa đổi đồng loạt.
