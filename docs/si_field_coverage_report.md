# Báo cáo độ phủ bản Sinhala (si) — Batch 1, 2, 3 (draft)

Ngày: 2026-10-08. Trạng thái: **toàn bộ là draft, chưa reviewed, chưa đưa vào builder.** `content_si.json` không bị sửa.

## 1. Phương pháp

Bản ghép scratch (ngoài repo, không commit) = `assets/content/content_si.json` hiện tại + overlay từ các file draft đã commit:
- Batch 1/2: `data_priority_si_detail*.py`, `data_priority_conditions.py` (overlay cittas, cetasikas, rupas, paccayas, paticcas, kammas, vithis).
- Batch 3: 17 module `data_priority_si_study_m*.py` thay cho khối `studyModules` cũ.

Đo bằng hai cách:
1. `check_content_locale.py si --file <bản ghép> --glossary`: exit 0, không cảnh báo.
2. Phân loại từng chuỗi lá (bỏ khóa cấu trúc `id`, `pali`, `type`, `sourceRefs`…):
   - **Sinhala**: có chữ Sinhala.
   - **English**: không có chữ Sinhala, có chữ Latin (≥3 ký tự).
   - **Số**: đáp án số trong quiz (trung tính, không tính).

## 2. Kết quả

| Phạm vi | Sinhala | English | Số (trung tính) |
|---|---:|---:|---:|
| cittas | 260 | 0 | 0 |
| cetasikas | 364 | 0 | 0 |
| rupas | 219 | 0 | 0 |
| paccayas | 207 | 0 | 0 |
| paticcas | 107 | 0 | 0 |
| kammas | 87 | 0 | 0 |
| vithis | 97 | 0 | 0 |
| studyModules (17) | 2893 | 28 | 118 |
| **Tổng** | **4234** | **28** | **118** |

- Trên các chuỗi có chữ (4264): **4236 = 99,3 % Sinhala**, gồm 2 chuỗi Sinhala kèm chú thích English trong ngoặc (M8 quiz 1, M12 quiz 8); **28 = 0,66 % English thuần**.

## 3. Cảnh báo về con số của checker

Checker in `✓ si (4382/4312 slots, 101.6%)`. Con số này **không đo độ phủ bản dịch**:
- `count_slots` chỉ kiểm chuỗi không rỗng và khác `TODO`. Câu English fallback được tính là "đã dịch".
- Vượt 100 % vì các field overlay ngoài phạm vi `load_vi_entities` (vithi steps, aspects, paccaya subdivisions) được đếm thêm.
- Checker không có cảnh báo cho English trong bản Sinhala. Đề xuất: cân nhắc thêm một cảnh báo "chuỗi không có chữ Sinhala trong locale không-Latin" (không đổi trong batch này).

## 4. Field chưa có bản Sinhala (để English, builder sẽ fallback)

Các field này không có trong bản ghép, nên builder sẽ không hiển thị giá trị Sinhala:

| Mục | Field | Lý do để English |
|---|---|---|
| KM_R_01 | doctrinalNote | "ripens within the woeful planes" hẹp hơn giáo lý (akusala vipāka cũng cho tái sinh ahetuka làm người). Không chắc chắn. |
| KM_R_04 | doctrinalNote | English sai: path result là phala (vipāka), không phải kiriya hay kamma (Nārada ch.5, Bodhi §28). Cần sửa English trước. |
| PC_11 | paccayaDhamma, paccayuppanna, examples | English có ví dụ không chắc ("Hunger drives one to eat…"). Chưa có nguồn Sinhala xác nhận. |

## 5. Chuỗi English còn lại trong module (28)

| Module | Vị trí | Lý do |
|---|---|---|
| M6_NGHIEP | reviewCards 6, 9 (4 chuỗi) | Cõi obstructive kamma; thứ tự nghiệp nghịch. Không xác nhận từ Chandrikava 6-6/6-7. (B3-2, B3-4) |
| M6_NGHIEP | quizSeeds 5, 7, 12 (18 chuỗi) | Cùng lý do; quiz giữ English nguyên vẹn để không lệch đáp án/distractor. (B3-2, B3-3, B3-4) |
| M15_TAM_SO_PHOI_HOP | lessonSections 3 body 3, 4; 4 body 2; reviewCards 7 back (4 chuỗi) | Số đếm cetasika chưa đối chiếu nguồn Sinhala. |
| M16_NGUOI_VA_COI | lessonSections 6 keyTerms 1 meaning (1) | Không phải thuật ngữ: mô tả giá trị tuổi thọ. Để English. (B3-5) |
| M17_DUYEN_CHI_TIET | lessonSections 0 body 4 (1) | Số liệu rebirth-linking chưa đối chiếu nguồn Sinhala. |

Đã xóa khỏi bản Sinhala các marker nội bộ `[ENGLISH FALLBACK — …]` (M15 ×3, M17 ×1). Đây là lỗi thật: người học sẽ thấy dấu này nếu module được ship. Phần English vẫn giữ nguyên.

## 6. Ghi chú

- Đây là độ phủ **theo số chuỗi**, không phải chất lượng. Mọi bản đều là draft và cần native review (xem `docs/si_translation_batch3_draft.md` §5).
- Số liệu Sinhala của entity dựa trên overlay Batch 1/2 đã commit. Một số field (ví dụ `cittas.name`, `cetasikas.name`) lấy từ `content_si.json` hiện tại, chưa qua draft mới.
- Vithi steps và paccaya subdivisions không nằm trong `load_vi_entities`, nên không được checker đếm. Đã đưa vào bản ghép để đo.
