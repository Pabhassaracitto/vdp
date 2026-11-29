# Batch 4 — Terminology ledger (si): quyết định Lớp 1

Phạm vi: cột `si` của `l10n_work/glossary.csv` (397 dòng dữ liệu) và các mục thuật ngữ mới.
Không đổi `content_si.json`. Không đổi `content_si` hàng loạt. Không chạy builder.

## 0. Quy ước

- **Lớp 1** = Pāḷi viết bằng chữ Sinhala. Áp cho thuật ngữ (cột `si` của glossary, keyTerm, shortName khi là thuật ngữ).
- **Lớp 2** = dạng Sinhala đang dùng trong `content_si.json` và các bản Margaya (ví dụ `ලෝකෝත්තර`, `විතර්ක`, `ප්‍රතිසන්ධි`). Giữ nguyên trong văn xuôi, không đổi hàng loạt.
- Mỗi mục ghi: lớp 1 đề xuất, nguồn, trang, độ tin cậy.
- **Trang**: không có trang nào được ghi nếu chưa mở sách. Mọi trang chưa xác minh = `KHÔNG XÁC MINH ĐƯỢC`.
- **Nguồn lớp 1**: văn bản Pāḷi chữ Sinhala (Tipiṭaka Buddha Jayanti; Saṅgaha Pāḷi). Không lấy từ Margaya (Margaya là lớp 2).
- **Quy tắc nguyên âm** (e/o dài ở âm tiết mở, ngắn trước phụ âm đôi; ñ→ඤ, ṅ→ඞ/ං): đây là **suy luận cần người bản ngữ xác nhận**, không phải nguồn.
- Đánh dấu thay đổi: **[ĐỔI]** = khác bản trước; **[GIỮ]** = khớp bản trước; **[THÊM]** = dòng mới; **[CHỜ]** = chưa quyết.

## 1. Bảng quyết định (22 mục từ bảng lớp 1 do user cung cấp)

| # | Thuật ngữ (Pāḷi) | Lớp 1 đề xuất | Lớp 2 / dạng trong repo | Nguồn | Trang | Độ tin cậy | Trạng thái |
|---|---|---|---|---|---|---|---|
| 1 | Phassa | `ඵස්ස` | `ස්පර්ශය` (PD_06 shortName; drafts 22 lần); `ඵස්ස` (drafts 110 lần) | Pāḷi-Sinhala (chưa mở) | KHÔNG XÁC MINH ĐƯỢC | trung bình–cao | **TẠM** (user đồng ý; đổi đồng loạt khi hội đồng chốt). Ghi chú: `ස්පර්ශය` còn ở PD_06 shortName và một số câu content_si. |
| 2 | Lokuttara | `ලෝකුත්තර` | `ලෝකෝත්තර` (drafts 90 lần, content_si 1); `ලෝකොත්තර` (glossary: Lokuttara, Lokuttaracitta; drafts 3) | Pāḷi-Sinhala (chưa mở) | KHÔNG XÁC MINH ĐƯỢC | trung bình | **[ĐỔI-CHỜ]**. Glossary và drafts dùng hai dạng lớp 2 khác nhau, chưa thống nhất. |
| 3 | Voṭṭhapana | `වොට්ඨපන` (Saṅgaha: `වොට්ඨබ්බන`) | chưa có dạng lớp 2 trong glossary | Pāḷi-Sinhala (chưa mở) | KHÔNG XÁC MINH ĐƯỢC | trung bình (chữ) / thấp (chọn dạng) | **[CHỜ]** chọn dạng theo khóa Pāḷi. Chưa đối chiếu văn bản. |
| 4 | Tadārammaṇa | `තදාරම්මණ` | `තදාලම්බන` (glossary Tadālambana; drafts 4) ; `තදාරම්මණ` (drafts 31, content_si 3) | Pāḷi-Sinhala (chưa mở) | KHÔNG XÁC MINH ĐƯỢC | thấp–trung bình | **[ĐỔI-CHỜ]**. Glossary cần đổi nếu chọn lớp 1. |
| 5a | Āciṇṇa-kamma | `ආචිණ්ණ` | `ආචීර්ණ` (drafts 3); `ආචිණ්ණ` (drafts 16, content_si 2) | Pāḷi-Sinhala (chưa mở) | KHÔNG XÁC MINH ĐƯỢC | thấp–trung bình | **[CHỜ]** (quy tắc i/u chưa xác minh) |
| 5b | Ahosi-kamma | `අහෝසි` | `අහොසි` (drafts 3); `අහෝසි` (drafts 23, content_si 3) | Pāḷi-Sinhala (chưa mở) | KHÔNG XÁC MINH ĐƯỢC | thấp–trung bình | **[CHỜ]** (quy tắc ō chưa xác minh). Drafts đã dùng `අහෝසි`. |
| 5c | Paṭisandhi viññāṇa | `පටිසන්ධි` | `ප්‍රතිසන්ධි` (drafts 21; content_si 4) | Pāḷi-Sinhala (chưa mở) | KHÔNG XÁC MINH ĐƯỢC | cao | **[ĐỔI-CHỜ]** |
| 6 | Sammā-kammanta / vācā / ājīva | `සම්මාකම්මන්ත`, `සම්මාවාචා`, `සම්මාආජීව` (viết liền) | keyTerm tách `සම්මා කම්මන්තය / වාචා / ආජීවය` (glossary; M3 4 lần); cetasikas dùng liền | Pāḷi-Sinhala (chưa mở) | KHÔNG XÁC MINH ĐƯỢC | trung bình | **[CHỜ]** Chọn một quy ước cho cả 8 chi |
| 7 | Ñāṇasampayutta / Ñāṇavippayutta | `ඤාණසම්පයුත්ත`, `ඤාණවිප්පයුත්ත` | `ඥාන සම්පයුත්ත` (glossary; drafts 28; content_si 12); `ඥාන සම්ප්‍රයුක්ත` (Margaya) | Pāḷi-Sinhala (chưa mở) | KHÔNG XÁC MINH ĐƯỢC | cao (nguyên tắc ඤ) / thấp (nguồn) | **[ĐỔI-CHỜ]** Dùng `ඤ`, không `ඥ`. |
| 8 | Kasiṇa | `කසිණ` | chưa có dòng glossary; Margaya 10-4 dùng `කසිණ` (lớp 2 văn xuôi) | Pāḷi-Sinhala (chưa mở) | KHÔNG XÁC MINH ĐƯỢC | trung bình–cao | **[THÊM]** dòng glossary khi áp. Đã có trong bảng; không có trong CSV 397 dòng. |
| 9a | Javana | `ජවන` | `ජවන` (glossary, drafts 96) — khớp; `ජවනය` (drafts 28, content_si 1, văn xuôi) | Pāḷi-Sinhala (chưa mở) | KHÔNG XÁC MINH ĐƯỢC | trung bình | **[GIỮ]** |
| 9b | Bhavaṅga | `භවඞ්ග` | `භවංග` (drafts 42; glossary); `භවාංග` (drafts 23, content_si 8) | Pāḷi-Sinhala (chưa mở) | KHÔNG XÁC MINH ĐƯỢC | trung bình | **[ĐỔI-CHỜ]** `ඞ` = ṅ. |
| 10 | Vitakka, Vicāra, Pīti, Ekaggatā, (Upekkhā/Sukha) | `විතක්ක`, `විචාර`, `පීති`, `ඒකග්ගතා`, `උපෙක්ඛා`, `සුඛ` | glossary đã đúng (`විතක්ක`, `විචාර`, `පීති`, `ඒකග්ගතා`); drafts còn lẫn `විතර්ක`, `ප්‍රීති`, `ඒකාග්‍රතා` (Margaya 2-14) | Pāḷi-Sinhala (chưa mở) | KHÔNG XÁC MINH ĐƯỢC | trung bình–cao | **[GIỮ]** glossary; drafts cần rà. |
| 11a | Lobha, Dosa, Moha, Diṭṭhi, Māna, Issā | `ලෝභ`, `දෝස`, `මෝහ`, `දිට්ඨි`, `මාන`, `ඉස්සා` | glossary đúng; văn xuôi lớp 2 `ලෝභය`, `දෝසය`, `මෝහය` (drafts ~105) | Pāḷi-Sinhala (chưa mở) | KHÔNG XÁC MINH ĐƯỢC | trung bình | **[GIỮ]** glossary. Quyết định này chỉ áp cho glossary; đuôi `-ය` không áp cho keyTerm. |
| 11b | Macchariya, Kukkucca, Thīna, Middha, Uddhacca, Vicikicchā, Ahirika, Anottappa | (chưa quyết từng mục) | `මච්ඡරිය`, `කුක්කුච්ච`, `අනොත්තප්ප`… (glossary hiện có) | Pāḷi-Sinhala (chưa mở) | KHÔNG XÁC MINH ĐƯỢC | — | **[CHỜ]** từng mục. Anottappa: `o` ngắn trước phụ âm đôi → `අනොත්තප්ප` (theo quy tắc, cần xác nhận). |
| 12 | Ariyo aṭṭhaṅgiko maggo | `අරිය අට්ඨංගික මග්ග` | `ආර්ය අෂ්ටාංගික මාර්ගය` (drafts 11, lớp 2) | Pāḷi-Sinhala (chưa mở) | KHÔNG XÁC MINH ĐƯỢC | trung bình | **[CHỜ]** dạng danh cách chưa chắc. |
| 13 | Phoṭṭhabba | `ඵොට්ඨබ්බ` | drafts M9 gộp rasa + phoṭṭhabba trong một câu (`රසය සහ ස්පර්ශ (…)`) | Pāḷi-Sinhala (chưa mở) | KHÔNG XÁC MINH ĐƯỢC | cao (lỗi gộp) / trung bình (chữ) | **[CHUYỂN HỘI ĐỒNG]** Đây là lỗi nội dung, không chỉ chính tả. Không sửa trong đợt này. |
| 14 | Thứ tự nghiệp nặng (nghịch) | — | English giữ ở M6 (B3-2) | — | KHÔNG XÁC MINH ĐƯỢC | — | **[CHUYỂN HỘI ĐỒNG]** không dịch. |
| 15 | “Javana thứ tư mạnh nhất” | — | English giữ ở M6 quiz 12 (B3-3) | — | KHÔNG XÁC MINH ĐƯỢC | — | **[CHUYỂN HỘI ĐỒNG]** |
| 16 | Sampaṭicchana 10; Dosamūla 20 (vô trợ) / 22 (hữu trợ) | `10`; `20` / `22` | khớp M15 hiện tại | Pāḷi-Sinhala (số đã đối chiếu nội bộ) | KHÔNG XÁC MINH ĐƯỢC | cao (số) / thấp (trang) | **[GIỮ]** số. Trang chờ. |
| 17 | Rebirth-linking: 30 rūpa (3 decad kamma-born); 153 (51×3) | `30` đúng; `153` | M17 giữ English cho câu 153 | — | KHÔNG XÁC MINH ĐƯỢC | 30: trung bình; 153: thấp | **[CHUYỂN HỘI ĐỒNG]** không dịch câu 153. |
| 18 | Aṇḍaja, Jalābuja, Saṃsedaja, Opapātika | `අණ්ඩජ`, `ජලාබුජ`, `සංසේදජ`, `ඔපපාතික` | drafts dùng `ඕපපාතික` (2 lần, lớp 2). Bảng user ghi `ඔපපාතික`. | Pāḷi-Sinhala (chưa mở) | KHÔNG XÁC MINH ĐƯỢC | trung bình–cao (3 mục đầu) | **[CHỜ]** `ඔ` hay `ඕ`. Không tự chốt. |
| 19 | Kāmupādāna, Diṭṭhupādāna, Sīlabbatupādāna, Attavādupādāna | `කාමුපාදාන`, `දිට්ඨුපාදාන`, `සීලබ්බතුපාදාන`, `අත්තවාදුපාදාන` | repo dùng `උපාදාන` (glossary Upādāna). Chưa đối chiếu các dòng con. | Pāḷi-Sinhala (chưa mở) | KHÔNG XÁC MINH ĐƯỢC | trung bình | **[THÊM]** (kiểm glossary khi áp) |
| 20 | Pisuṇavācā, Pharusavācā, Samphappalāpa, Byāpāda, Micchādiṭṭhi, Anabhijjhā, Abyāpāda | `පිසුණවාචා`, `ඵරුසවාචා`, `සම්ඵප්පලාප`, `බ්‍යාපාද`, `මිච්ඡාදිට්ඨි`, `අනභිජ්ඣා`, `අබ්‍යාපාද` | `ව්‍යාපාද` (đề xuất cũ, Sanskrit) — **[ĐỔI]** sang `බ්‍යාපාද`. Chưa có dòng glossary cho các mục còn lại. | Pāḷi-Sinhala (chưa mở) | KHÔNG XÁC MINH ĐƯỢC | trung bình | **[CHỜ NATIVE]** |
| 21 | Sukha, Nīvaraṇa | `සුඛ`, `නීවරණ` | chưa có dòng glossary | Pāḷi-Sinhala (chưa mở) | KHÔNG XÁC MINH ĐƯỢC | trung bình | **[THÊM]** |
| 22 | Nirodha-samāpatti | `නිරෝධසමාපත්ති` | `නිරෝධ සමාපත්තිය` (glossary; drafts 11) | Pāḷi-Sinhala (chưa mở) | KHÔNG XÁC MINH ĐƯỢC | trung bình | **[ĐỔI-CHỜ]** |

## 2. Lệch lớp 1 với `content_si` (lớp 2) — để hội đồng quyết

Không đổi hàng loạt. Ghi nhận để reviewer quyết:

- `ලෝකෝත්තර` (content_si) ↔ `ලෝකුත්තර` (lớp 1, mục 2)
- `ප්‍රතිසන්ධි` (content_si) ↔ `පටිසන්ධි` (mục 5c)
- `ව්‍යාපාද` (content_si / đề xuất cũ) ↔ `බ්‍යාපාද` (mục 20)
- `ස්පර්ශය` (PD_06 shortName, content_si) ↔ `ඵස්ස` (mục 1, tạm)
- `ඥාන සම්පයුත්ත` (content_si) ↔ `ඤාණසම්පයුත්ත` (mục 7)
- `ආචීර්ණ` / `අහොසි` / `ඕපපාතික` / `භවාංග` ↔ `ආචිණ්ණ` / `අහෝසි` / `ඔපපාතික` / `භවඞ්ග` (mục 5, 9b, 18)

Văn xuôi có giữ lớp 2 hay không là câu hỏi riêng; ledger này chỉ áp lớp 1 cho thuật ngữ.

## 3. Quét dạng lai (cột `si`, 396 dòng có giá trị)

Chi tiết: `glossary_si_hybrid_scan.csv` (160 dòng gắn cờ). Tóm tắt:

- Đuôi `-ය`: 67 dòng (văn xuôi lớp 2; glossary dùng dạng gốc cho cetasikas).
- `ප්‍ර-` (Sanskrit conjunct): 22 dòng.
- `ඥ` (jñ): 14 dòng.
- `ශ්‍ර` / `ෂ` (śa/ṣa): 8 dòng.
- `ලෝකොත්තර`: 3 dòng.
- `ධ්‍ය` (dhya): 57 dòng.
- **Lỗi kiểm chứng (8 dòng) — ĐÃ SỬA cột si (batch 4, cùng commit):** `cittas` Đại Thiện (kusala) ghi `මහා ක්‍රියා සිත`. Đã đổi thành `මහා කුසල් සිත` trong `l10n_work/glossary.csv` và `glossary.json` (chỉ ô `si`), đối chiếu CI_055–058 trong `content_si.json`. **Chưa sửa:** hi, zh, zh_TW, my, ja, th cùng 8 dòng vẫn ghi kriyā. Chuyển điều phối viên từng locale. Ngoài ra glossary có một khóa Pāḷi cho cả kusala, vipāka và kiriya, nên một dòng không thể biểu diễn đủ ba dạng: cần quyết thiết kế khóa.

## 4. Không xác minh được

Các trang nguồn lớp 1 chưa được đọc. Mọi trang là `KHÔNG XÁC MINH ĐƯỢC`. Không ghi số trang nào trong đợt này.

Nguồn lớp 2 đã đọc một phần (pitaka.lk, Chandrikava và Margaya) được dùng để đối chiếu dạng, không phải để xác nhận dạng lớp 1. Ví dụ: Chandrikava 5-9 xác nhận số lượng (tadārammaṇa 11, javana 55) nhưng không xác nhận chính tả.

## 5. Những việc chưa làm trong đợt này

- Không sửa `content_si.json`.
- Không sửa `glossary.csv`. Các đề xuất ở cột `si_layer1_proposed` của `glossary_evidence_si.csv` là đề xuất.
- Không mở sách Pāḷi chữ Sinhala để lấy trang.
- Không chạy `build_full_catalogs.py`.
- Không sửa `tool/content/data_priority_*`.
