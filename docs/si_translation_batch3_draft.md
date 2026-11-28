# Batch 3 (si) — study modules, trạng thái DRAFT

Phạm vi: dịch study modules (lessonSections, reviewCards, quizSeeds) sang Sinhala (si).
Trạng thái: **draft, chưa reviewed**. Không đưa vào builder, không sửa `content_si.json`,
không đánh dấu reviewed. Pāḷi (`id`, `pali`, `sourceRefs`, cấu trúc) giữ nguyên từ English.

Nguồn nghĩa: entity sections của `content_en.json` (không dịch lại từ tiếng Việt).
Thuật ngữ: `l10n_work/glossary.csv` trước, sau đó `content_si.json` đang dùng.

## 1. Trạng thái module

| Module | Tên | Sections / Cards / Quiz | Trạng thái | File | Commit | Ghi chú |
|---|---|---|---|---|---|---|
| M1 | BASICS | 4 / 14 / 12 | draft, đã sinh | `data_priority_si_study_m1.py` | a5c13fe | Pilot, theo bảng English |
| M2 | SI_PHAN | 3 / 10 / 10 | draft, đã sinh | `data_priority_si_study_m2.py` | 1009001 | Phassa `ඵස්ස` tạm (§4.5) |
| M3 | TINH_HAO_BIEN_HANH | 7 / 20 / 20 | draft, đã sinh | `data_priority_si_study_m3.py` | 027de49 | `TERM_PANNINDRIYA` và `TERM_TU_QUYEN_M3` giữ hai id riêng, nghĩa và cách gọi giống nhau (`පඤ්ඤින්ද්‍රිය`). `TERM_BA_NHAN_THIEN_M3`: `pali` là tiếng Việt từ English (B3-6, không sửa Pāḷi). Xung đột Sammā-… (§4.4) |
| M4 | AKUSALA | 8 / 20 / 20 | draft, đã sinh | `data_priority_si_study_m4.py` | 4449d2a | Không fallback. Các câu về ranking/định nghĩa chưa đối chiếu Saṅgaha Sinhala (§2) |
| M5 | SOBHANA | 3 / 10 / 10 | draft, đã sinh | `data_priority_si_study_m5.py` | a0d78da | Đã đối chiếu Margaya 2-12 cho Ñāṇasampayutta, Mahākusala, Kāmāvacara; chưa đối chiếu Saṅgaha Sinhala (§4.7, §4.12) |
| M6 | NGHIEP | 8 / 20 / 18 | draft, đã sinh | `data_priority_si_study_m6.py` | 4153686 | 5 mục để English (§3). Đã bỏ phần English và câu chưa kiểm khỏi 3 body item (S03 B2, S04 B1, S05 B3); không dịch để tránh chuyển lỗi English sang si (B3-2/3/4). Đối chiếu Chandrikava 6-6, 6-7 |
| M7 | SIEU_THE | 3 / 12 / 12 | draft, đã sinh | `data_priority_si_study_m7.py` | c87c1dc | Lokuttara đã đổi thành `ලෝකෝත්තර` (§4.1) |
| M8 | NHAN_DUYEN | 7 / 18 / 16 | draft, đã sinh | `data_priority_si_study_m8.py` | 25b8ec9 | Không fallback. Paṭṭhāna, Paṭicca chưa đối chiếu Sinhala |
| M9 | SAC_PHAP | 7 / 20 / 16 | draft, đã sinh | `data_priority_si_study_m9.py` | 428f03a | Gocara: "tangible" = ba đại chủng (§3). `ඕජා` thống nhất |
| M10 | LO_TRINH | 8 / 20 / 17 | draft, đã sinh | `data_priority_si_study_m10.py` | f08c774 | Không fallback. Tên giai đoạn bhavaṅga, kammanimitta/gatinimitta chưa có glossary |
| M11 | BIET_CANH | 5 / 12 / 12 | draft, đã sinh | `data_priority_si_study_m11.py` | 8dab796 | |
| M12 | VO_NHAN | 4 / 10 / 10 | draft, đã sinh | `data_priority_si_study_m12.py` | 845937b | |
| M13 | SAC_GIOI | 3 / 10 / 10 | draft, đã sinh | `data_priority_si_study_m13.py` | ac9515b | Đã sửa `ඉද්ධි` (ac9515b). Bộ yếu tố jhāna, kasiṇa, abhiññā đã đối chiếu Margaya (§2). Nirodha-samāpatti chưa kiểm nguồn |
| M14 | VO_SAC_GIOI | 3 / 10 / 10 | draft, đã sinh | `data_priority_si_study_m14.py` | 8b63a1b | Tên arūpa jhāna dùng dạng glossary `-ය` (ca lỗi `-ය` đã sửa ở thẻ hỏi) |
| M15 | TAM_SO_PHOI_HOP | 6 / 12 / 12 | draft, đã sinh | `data_priority_si_study_m15.py` | 3f6abfd | 2 đoạn đếm + 1 card để English (xem §3) |
| M16 | NGUOI_VA_COI | 8 / 16 / 16 | draft, đã sinh | `data_priority_si_study_m16.py` | cc54c69 | Fallback: TERM_TUOI_THO_TROI_M16 |
| M17 | DUYEN_CHI_TIET | 6 / 12 / 12 | draft, đã sinh | `data_priority_si_study_m17.py` | c978dbf | 1 đoạn để English (xem §3) |

Kiểm tự động (17 module): số section/card/quiz, id, sourceRefs của từng card khớp English; `translationStatus = draft`;
generator (`gen_study.py`, ngoài repo) báo `errors []`. Riêng M4, M6, M9, M10 và M16 có các mục fallback/English nêu ở §3.

Kiểm `check_content_locale.py` (ngày 2026-10-08, không chạy builder): xuất 17 module draft ra file tạm ngoài repo
(`/home/user/scratch_m2/check/si_study_draft.json`) và chạy `check_content_locale.py si --file <tạm> --glossary --strict`.
Kết quả: 0 lỗi cứng (H1–H6), 0 cảnh báo mềm (S1–S5), 3041/4312 slot (phần còn lại là entity chưa có trong file tạm, không phải lỗi).
Kiểm này không phản ánh bản đã build vì builder chưa chạy.


Ngoài ra, đối với M15/M17 đã sinh, đoạn để English vẫn giữ nguyên ký hiệu `[ENGLISH FALLBACK — review]`
trong file để reviewer nhận diện.

## 2. Ledger thuật ngữ (ID Pāḷi → cách gọi si → nguồn → độ tin cậy)

Độ tin cậy: **A** = có trong glossary và/hoặc content_si đã dùng nhất quán; **B** = dạng Sinhala hợp lý
nhưng chưa đối chiếu nguồn Sinhala; **C** = tạm, cần hội đồng chốt hoặc chưa xác minh.

| Pāḷi / English | Cách gọi si | Nguồn | Mục / module | Độ tin cậy | Ghi chú |
|---|---|---|---|---|---|
| Phassa | ඵස්ස | glossary keyTerm; quyết định tạm | M1/M2/M17 | C | Đổi đồng loạt khi hội đồng chốt. content_si PD_06 shortName vẫn `ස්පර්ශය` |
| Lokuttara | ලෝකෝත්තර | content_si; Abhidharma Margaya 2-12 (pitaka.lk) dùng `ලෝකෝත්තර` | M1, M4, M5, M6, M7, M8, M10, M15 | A/B | Glossary ghi `ලෝකොත්තර` (khác biệt, §4.1) |
| Magga citta / Phala citta | මාර්ග සිත / ඵල සිත | glossary | M7 | A | |
| Sotāpatti / Sakadāgāmi / Anāgāmi / Arahatta | සෝතාපත්ති / සකදාගාමී / අනාගාමී / අරහත් බව | glossary | M7 | A | |
| Sotāpattimagga / Arahattamagga | සෝතාපත්ති මාර්ගය / අරහත් මාර්ගය | glossary | M7 | A | |
| Sakkāyadiṭṭhi | සක්කායදිට්ඨිය | glossary | M7 | A | |
| Sīlabbataparāmāsa | සීලබ්බතපරාමාසය | glossary | M7 | A | |
| Vicikicchā | විචිකිච්ඡා | glossary | M7, M11, M15 | A | |
| Nibbāna | නිවන | content_si | M7 | A | Dùng nhất quán với content_si, không dùng `නිබ්බාන` |
| Ariyo aṭṭhaṅgiko maggo (8 path factors) | ආර්ය අෂ්ටාංගික මාර්ගය | chưa có trong glossary | M7 | B | |
| Yoniso manasikāra | යෝනිසෝ මනසිකාරය | glossary (`අයෝනිසෝ` dạng phủ định) | M7 | B | |
| Dhammānudhammapaṭipatti / Saddhammassavana / Sappurisasaṃseva | ධම්මානුධම්ම පටිපත්තිය / සද්ධම්ම ශ්‍රවණය / සත්පුරුෂ සේවනය | chưa có trong glossary | M7 | B | Cần xác minh (Chandrikava/Saṅgaha) |
| Satipaṭṭhāna | සතිපට්ඨාන | chưa có trong glossary | M7 | B | |
| Mahaggata / Mahaggatacitta | මහග්ගත / මහග්ගත සිත | glossary | M13, M15 | A | |
| Ñāṇasampayutta / Ñāṇavippayutta | ඥාන සම්පයුත්ත / ඥාන විප්පයුත්ත | glossary; Abhidharma Margaya 2-12 dùng `ඥාන සම්ප්‍රයුක්ත` / `ඥාන විප්‍රයුක්ත` (biến thể chính tả) | M5 | A | §4.12 |
| Mahākusala / Mahākiriya | මහා කුසල් සිත / මහා ක්‍රියා සිත | Margaya 2-12 (`මහා කුශල`), Margaya 9-5 (`මහා ක්‍රියා`); glossary `Mahākusala` = `මහා කුසල්`, `Mahākiriya citta` = `මහා ක්‍රියා සිත` (đúng, đã kiểm bằng csv.reader) | M5 | A | Không có lỗi glossary (§4.7) |
| Kāmāvacara kusala / Puññakiriyavatthu (10) | කාමාවචර කුසල් / පුණ්‍ය ක්‍රියා වස්තු දහය | Margaya 2-12: `කාමාවචර කුශල`, `දශ පුණ්‍ය ක්‍රියා` (10 loại) | M5 | A/B | Danh sách 10 loại khớp Margaya 2-12 |
| Asaṅkhārika / Sasaṅkhārika | අසංඛාරික / සසංඛාරික | glossary; Margaya 2-12 có thêm `අසංස්කාරික`, `සසංස්කාරික`, `අසඞ්ඛාරික` | M4, M5 | A | §4.12 |
| Rūpāvacara / Arūpāvacara | රූපාවචර / අරූපාවචර | glossary | M13, M14 | A | |
| Arūpāvacara-kiriyā | අරූපාවචර ක්‍රියා | glossary (dạng `ක්‍රියා`) | M14 | A | |
| Jhāna | ධ්‍යාන | glossary | M13 | A | |
| Vitakka / Vicāra / Pīti / Ekaggatā | විතක්ක / විචාර / පීති / ඒකග්ගතා | glossary; Margaya 2-14 và 10-4 dùng `විතර්ක`, `ප්‍රීති`, `ඒකාග්‍රතා` (biến thể) | M11, M13, M14, M15 | A | Bộ 5 yếu tố jhāna khớp Margaya 2-14: විතර්ක, විචාර, ප්‍රීති, සුඛ, ඒකාග්‍රතා (§4.12) |
| Upekkhā | උපෙක්ඛා | content_si (32 lần) | M13, M14, M12, M17 | A | |
| Abhiññā | අභිඥා | glossary; Margaya 10-5 dùng `අභිඥා` | M13 | A | |
| Nirodha-samāpatti | නිරෝධ සමාපත්තිය | glossary; Margaya 2-14 và 10-14 dùng `නිරෝධ සමාපත්තිය`, định nghĩa khớp (dừng mọi cittas) | M13 | A | Đã đối chiếu Margaya |
| Kasiṇa | කසිණ | Margaya 10-4 dùng `කසිණ` (không có trong glossary/content_si) | M14 | A/B | Đã có nguồn Sinhala, chưa có glossary |
| Āyatana | ආයතන | glossary | M14 | A | |
| Ākāsānañcāyatana / Viññāṇañcāyatana / Ākiñcaññāyatana / Nevasaññānāsaññāyatana | ආකාසානඤ්චායතනය / විඤ්ඤාණඤ්චායතනය / ආකිඤ්චඤ්ඤායතනය / නෙවසඤ්ඤානාසඤ්ඤායතනය | glossary | M14 | A | |
| Ahetuka | අහේතුක | glossary | M12 | A | |
| Akusala-vipāka ahetuka / Kusala-vipāka ahetuka | අකුසල විපාක අහේතුක සිත / කුසල විපාක අහේතුක සිත | glossary | M12 | A | |
| Hasituppāda | හසිතොප්පාද සිත | glossary | M12, M15 | A | |
| Āvajjana / Pañcadvārāvajjana / Manodvārāvajjana | ආවජ්ජන / පංචද්වාරාවජ්ජන / මනෝද්වාරාවජ්ජන | glossary | M12 | A | |
| Santīraṇa / Sampaṭicchana | සන්තීරණ සිත / සම්පටිච්ඡන සිත | glossary | M12, M15 | A | |
| Voṭṭhapana | වොට්ඨපන | content_si (đã dùng) | M12 | C | Chandrikava dùng `වොත්‍ථපන` (xem §4) |
| Nānākālika hetu | නානාකාලික හේතුව | glossary (dạng `නානාකාලික හේතුව`) | M12 | A | |
| Aññasamāna / Pakiṇṇaka / Sabbacittasādhāraṇa | අඤ්ඤසමාන / පකිණ්ණක / සබ්බචිත්තසාධාරණ | glossary | M11, M15 | A | |
| Adhimokkha | අධිමොක්ඛ | glossary | M11 | A | |
| Vīriya | වීරිය | glossary | M11 | A | |
| Chanda | ඡන්ද | glossary | M11 | A | |
| Sammappadhāna | සතර සම්මප්පධාන | glossary | M11 | A | |
| Ahirika / Anottappa / Uddhacca / Moha | අහිරික / අනොත්තප්ප / උද්ධච්ච / මෝහ | glossary | M15 | A | Các mục M2/M3 chưa xác minh với Saṅgaha (xem §4) |
| Mocatuka / Dosatuka / Lobhatuka | මෝහ චතුක්ක / දෝස චතුක්ක / ලෝභ තික | glossary | M15 | A | |
| Diṭṭhi | දිට්ඨි | glossary | M15 | A | |
| Māna / Issā / Macchariya / Kukkucca | මාන / ඉස්සා / මච්ඡරිය / කුක්කුච්ච | glossary | M15 | A | |
| Thīna + Middha | ථීන මිද්ධ | glossary | M15 | A | |
| Sabbākusalasādhāraṇā | සබ්බාකුසල සාධාරණ | glossary | M15 | A | |
| Sobhana | සෝභන | glossary | M15 | A | |
| Cetasikasaṅgaha | චෛතසික සංග්‍රහය | glossary | M15 | A | |
| Paramatthasacca | පරමාර්ථ සත්‍යය | glossary | M15, M17 | A | |
| Nāma-khandha | නාමස්කන්ධ | glossary (`නාමස්කන්ධ 4`) | M15 | A | |
| Dvipañcaviññāṇa | ද්විපඤ්චවිඤ්ඤාණය | glossary | M11, M15 | A | |
| Kammaja-rūpa | කර්මජ රූප | glossary | M17 | A | |
| Viññāṇapaccayā nāmarūpaṁ | විඤ්ඤාණ පච්චයා නාමරූපං | glossary | M17 | A | Pāḷi giữ nguyên trong sutta-formula |
| Manāyatana | මනායතනය | glossary | M17 | A | |
| Saḷāyatana | සළායතන | glossary | M17 | A | |
| Manovedanā | මනෝ වේදනාව | glossary | M17 | A | |
| Vedanāpaccayā taṇhā | (giữ Pāḷi trong sutta-formula) | — | M17 | B | |
| Taṇhā / Upādāna / Bhava / Jāti | තණ්හා / උපාදාන / භව / ජාති | glossary / content_si | M17 | A | |
| Kammabhava / Upapattibhava | කර්ම භවය / උපපත්ති භවය | glossary | M17 | A | |
| Kāmupādāna / Diṭṭhupādāna / Sīlabbatupādāna / Attavādupādāna | කාමුපාදාන / දිට්ඨුපාදාන / සීලබ්බතුපාදාන / අත්තවාදුපාදාන | **chưa có** trong glossary; tự dựng theo mẫu `උපාදාන` | M17 | B | Cần xác nhận |
| Soka / Parideva / Dukkha / Domanassa / Upāyāsa | ශෝක / පරිදේව / දුක්ඛ / දෝමනස්සය / උපායාස | glossary (dòng 5 mục) | M17 | A/B | `පරිදේව` và `ශෝක` theo glossary |
| Addhā / Visākāra | තුන් කාලය / විසි ආකාරය | glossary | M17 | A | |
| Aṇḍaja / Jalābuja / Saṃsedaja / Opapātika (jāti) | අණ්ඩජ / ජලාබුජ / සංසේදජ / ඕපපාතික | **chưa có** trong glossary | M17 | B | Cần xác nhận |
| Cakkhāyatana / Sotāyatana / Ghānāyatana / Jivhāyatana / Kāyāyatana | (dạng theo mẫu `-ායතන`) | chưa có trong glossary | M17 | B | |
| Sammā-vācā / Sammā-kammanta / Sammā-ājīva | sửa theo CS: `සම්මාවාචා` / `සම්මාකම්මන්ත` / `සම්මාආජීව` | glossary (CS) — xung đột M3 | M15 | C | Xem §4 |
| Lobha / Dosa / Moha | ලෝභ / දෝස / මෝහ | glossary; Margaya 2-4 (14 akusala cetasika) dùng `ලෝභය`, `දෝසය`, `මෝහය` (dạng `-ය`) | M4, M15 | A | Dạng gốc vs `-ය`: native review chọn (§4.14) |
| Diṭṭhi / Sakkāyadiṭṭhi / Māna | දිට්ඨි / සක්කායදිට්ඨිය / මාන | glossary | M4 | A | |
| Issā / Macchariya / Kukkucca / Paṭigha / Domanassa | ඉස්සා / මච්ඡරිය / කුක්කුච්ච / පටිඝය / දෝමනස්සය | glossary; Margaya 2-4 dùng `ඉස්සාවය` (không `ඉස්සා`), `මච්ඡරිය`, `කුක්කුච්ච`. Chưa thấy `පටිඝය` trong nguồn đã đọc | M4 | A/B | §4.14 |
| Thīna / Middha / Vicikicchā / Uddhacca | ථීන / මිද්ධ / විචිකිච්ඡා / උද්ධච්ච | glossary | M4 | A | |
| Ayoniso manasikāra | අයෝනිසෝ මනසිකාරය | glossary | M4 | A | |
| Asaṅkhārika / Sasaṅkhārika / Diṭṭhigatasampayutta | අසංඛාරික / සසංඛාරික / දිට්ඨිගත සම්පයුත්ත | glossary | M4, M5 | A | |
| Kusala-kamma / Akusala-kamma (kāma) | කාමාවචර කුසල් කර්ම / කාමාවචර අකුසල් කර්ම | content_si KM_R_01/02 | M4, M6 | A | |
| Kamma / Cetanā | කර්මය / චේතනාව | glossary / content_si (`චේතනාව`) | M6, M4 | A | |
| Kāya / Vacī / Mano-kamma | කාය කර්මය / වචී කර්මය / මනෝ කර්මය | glossary | M6 | A | |
| Janaka / Upatthambhaka / Upapīḷaka / Upaghātaka | ජනක / උපත්ථම්භක / උපපීළක / උපඝාතක කර්ම | content_si KM_U_01–04; Chandrikava 6-6 xác nhận | M6 | A | Chandrikava dùng `උපත්ථම්භක` (khớp) |
| Garuka / Āsanna / Āciṇṇa / Kaṭattā | ගරුක / ආසන්න / ආචිණ්ණ / කටත්තා කර්ම | content_si KM_P_01–04; Chandrikava 6-7 xác nhận nghĩa | M6 | A/B | Chính tả `ආචිණ්ණ` vs Chandrikava `ආචීර්ණ` (§4.8) |
| Diṭṭhadhamma / Upapajja / Aparāpariya / Ahosi | දිට්ඨධම්මවේදනීය / උපපජ්ජවේදනීය / අපරාපරියවේදනීය / අහෝසි කර්ම | content_si KM_T_01–04 | M6 | A/B | Chính tả `අහෝසි` vs Chandrikava `අහොසි` (§4.9) |
| Ānantariya | ආනන්තර්ය කර්ම | glossary | M6 | A | |
| Javana | ජවන | glossary | M6, M10 | A | Chandrikava `ජවන්` (không ảnh hưởng nghĩa) |
| Pāṇātipāta / Musāvāda / Abhijjhā / Sammādiṭṭhi | ප්‍රාණඝාතය / මුසාවාදය / අභිධ්‍යාව / සම්මා දිට්ඨිය | glossary | M6 | A | |
| Adinnādāna / Kāmesumicchācāra / Pisuṇavācā / Pharusavācā / Samphappalāpa / Byāpāda / Micchādiṭṭhi / Anabhijjhā / Abyāpāda | (dạng Pāḷi phiên âm Sinhala) | **chưa có** trong glossary | M6 | B | Chưa đối chiếu Chandrikava |
| Tihetuka / Dvihetuka | ත්‍රිහේතුක පුද්ගලයා / ද්විහේතුක පුද්ගලයා | glossary | M6 | A | |
| Paṭisandhi viññāṇa | පටිසන්ධි විඤ්ඤාණය | glossary | M6 | A | Chandrikava `ප්‍රතිසන්ධි` (§4.10) |
| Kammaja-rūpa | කර්මජ රූප | glossary; Chandrikava 6-6 | M6, M17 | A | |
| Kāmāvacara / Rūpāvacara / Arūpāvacara kusala | කාමාවචර / රූපාවචර / අරූපාවචර කුසල් කර්ම | content_si | M6 | A | |
| Paṭicca-samuppāda / Paṭṭhāna / Paccaya | පටිච්චසමුප්පාදය / පට්ඨානය / ප්‍රත්‍යය | glossary | M8 | A | |
| Avijjā / Saṅkhārā / Viññāṇa / Nāmarūpa / Saḷāyatana / Jarāmaraṇa | අවිද්‍යාව / සංස්කාර / විඤ්ඤාණය / නාම-රූප / සළායතන / ජරා-මරණ | glossary | M8 | A | |
| Tayo addhā / Vīsatākārā / Tisandhi / Catusaṅkhepa / Vaṭṭa / Mūla | තුන් කාලය / විසි ආකාර / ත්‍රි සන්ධිය / චතු සංඛේප / වට්ටය / මුල් | glossary (một phần); còn lại theo mẫu | M8 | A/B | |
| Apuññābhisaṅkhāra / Puññābhisaṅkhāra / Āneñjābhisaṅkhāra | අපුණ්‍යාභිසංඛාර / පුණ්‍යාභිසංඛාර / ආනෙඤ්ජාභිසංඛාර | glossary | M8 | A | |
| Nipphanna / Anipphanna / Mahābhūta / Upādāya / Pasāda / Gocara / Bhāva / Hadaya / Viññatti / Vikāra / Lakkhaṇa | නිෂ්පන්න / අනිෂ්පන්න / සතර මහා ධාතු / උපාදාය රූප / ප්‍රසාද රූප / ගෝචර රූප / භාව රූප / හදයවත්ථු / විඤ්ඤත්ති රූප / විකාර රූප / ලක්ෂණ රූප | glossary (phần lớn) | M9 | A/B | Nipphanna chưa áp dụng vào module (kế hoạch) |
| Ojā / Utu | ඕජා / උතු | glossary | M9 | A | Thay `ආහාර රසය` ở M9 |
| Vīthi / Dvāra / Vatthu / Bhavaṅga / Vīthimutta / Tadālambana | චිත්ත වීථිය / ද්වාරය / වස්තුව / භවංග සිත / වීථිමුත්ත / තදාලම්බන | glossary | M10 | A | `තදාරම්මණ` đang dùng ở M10/M8, cần thống nhất (§4.11) |
| Ahetuka / Bhūmi / Suddhāvāsā / Puggala | අහේතුක / භූමිය / සුද්ධාවාස / පුද්ගලයා | glossary | M16 | A | Địa danh/cõi trời chưa có glossary: để English (§3) |
| Sammāsaddhā, Karuṇā, Muditā, Paññindriya | (không dùng trong Batch 3) | — | — | — | Đã xử lý ở M2/M3 |

Mục M5 (chưa review): Ñāṇasampayutta `ඥාන සම්පයුත්ත`, Ñāṇavippayutta `ඥාන විප්පයුත්ත` (glossary), Mahākiriya `මහා ක්‍රියා සිත`, Kāmāvacara `කාමාවචර` (glossary), Puññakiriyavatthu `පුණ්‍ය ක්‍රියා වස්තු දහය` (M5 dùng, chưa xác minh) — **độ tin cậy C**.

## 3. Field coverage và phần để English

Trong mọi module đã sinh: `lessonSections.title/summary/body`, `keyTerms.term/meaning`,
`reviewCards.front/back`, `quizSeeds.question/correctAnswer/distractors/explanation` đều được dịch,
trừ các mục dưới đây (giữ English, đánh dấu trong file):

| Module | Field | Lý do |
|---|---|---|
| M4 | Không có mục để English | Dịch theo English. Các thuật ngữ chính đối chiếu glossary; định nghĩa và số đếm chưa đối chiếu Saṅgaha Sinhala |
| M6 | S03 body[2] — câu "obstructive kamma does not occur in form and formless realms" | Chandrikava 6-6 không có; để English trong đoạn |
| M6 | S04 body[1] — thứ tự nặng của nghiệp nghịch (tà kiến cố định > phá Tăng > làm chảy máu Phật > giết cha mẹ) | Chandrikava 6-7 không xếp hạng; để English trong đoạn |
| M6 | S05 body[3] — "javana thứ tư mạnh nhất" | Chandrikava 6-7 không chỉ đích; để English trong đoạn |
| M6 | Card R07, R10; Quiz Q06, Q08, Q13 — để English | Cùng lý do với các mục M6 phía trên (cõi, thứ tự nghiệp nghịch, javana thứ tư) |
| M9 | S05 body[1]/TERM_GOCARA — "රසය සහ ස්පර්ශ (පඨවි, තේජෝ, වායෝ ධාතු)" | Quyết định: giữ `ස්පර්ශ` kèm chú thích ba đại chủng (phoṭṭhabba = đối tượng xúc của pathavī/tejo/vāyo, nên chú thích làm rõ nghĩa). English liệt kê tangibility, báo admin (B3-1). Native review xác nhận hoặc đổi thành `පහස` |
| M15 | S04 body[3] — hatred-rooted citta 20/22 factors | English nội bộ mâu thuẫn: ghi "one of envy, avarice or worry" nhưng đếm 4 dosa-catukka; không khớp tổng 20/22 |
| M15 | S05 body[2] — receiving citta 10 factors | Nghi English sai (quy tắc chung: sampaṭicchana có 7 sabbacitta); cần Saṅgaha xác nhận |
| M15 | R08 — prompted hatred 22 | Cùng lý do với S04 body[3] |
| M16 | S07 TERM_TUOI_THO_TROI_M16 — fallback | Tên cõi trời chưa có glossary |
| M17 | S01 body[4] — 51 × 3 = 153 groups | Số học và danh sách decad cần kiểm với nguồn trước |


Các mục khác:
- Quiz: không có mục nào để English do thiếu bản dịch. Q04 của M15 (hatred 20) đã dịch theo số English, bị flag cùng §3 dòng 1.
- Không dịch: Pāḷi trong `id`, `pali`, `sourceRefs`, cấu trúc; các câu Pāḷi công thức (Viññāṇapaccayā nāmarūpaṁ, Vedanāpaccayā taṇhā) giữ nguyên.

## 4. Xung đột chưa giải quyết (để hội đồng/coordinator quyết)

1. **Lokuttara**: glossary `ලෝකොත්තර` vs content_si `ලෝකෝත්තර`. **Đã chọn `ලෝකෝත්තර`** (xem mục 13).
2. **Nibbāna**: content_si `නිවන`; glossary không có Sinhala. Module dùng `නිවන`.
3. **Voṭṭhapana**: content_si/M12 `වොට්ඨපන` vs Chandrikava `වොත්‍ථපන` (ghi nhận từ pitaka.lk 5-series). Module dùng `වොට්ඨපන`.
4. **Sammā-…**: glossary CS `සම්මාකම්මන්ත`, `සම්මාවාචා`, `සම්මාආජීව`; M3 dùng `සම්මා කම්මන්තය`, `සම්මා වාචා`, `සම්මා ආජීවය`. Batch 3 (M15) dùng dạng glossary CS. Cần thống nhất giữa M3 và CS.
5. **Phassa**: `ඵස්ස` tạm (đã được người dùng đồng ý). `ස්පර්ශය` vẫn trong PD_06 shortName và một số câu content_si khác.
6. **Mocatuka/Uddhacca**: `මෝහ` / `උද්ධච්ච` — chưa đối chiếu Chandrikava hay Saṅgaha.
7. **Glossary (M5) — đã kiểm, không lỗi**: glossary `Mahākusala` = `මහා කුසල්`, `Mahākiriya citta` = `මහා ක්‍රියා සිත`, khớp M5. Nhận định trước đó về glossary sai là do đọc nhầm dòng; đã bỏ.
8. **Āciṇṇa**: glossary/content_si `ආචිණ්ණ` vs Chandrikava 6-7 `ආචීර්ණ`. Module dùng `ආචිණ්ණ`.
9. **Ahosi**: content_si `අහෝසි` vs Chandrikava 6-7 `අහොසි`. Module dùng `අහෝසි`.
10. **Paṭisandhi**: glossary `පටිසන්ධි` vs Chandrikava 6-6/6-7 `ප්‍රතිසන්ධි`. Module dùng `පටිසන්ධි` (theo glossary).
11. **Tadālambana**: glossary `තදාලම්බන` vs `තදාරම්මණ` (đang dùng ở M8/M10). Module M10 dùng `තදාරම්මණ`; cần thống nhất.
12. **Ñāṇasampayutta / asaṅkhārika / jhāna factors (biến thể chính tả)**: Margaya 2-14 dùng `විතර්ක`, `ප්‍රීති`, `ඒකාග්‍රතා`, `උපේක්ෂා`; module dùng `විතක්ක`, `පීති`, `ඒකග්ගතා` (glossary). Cùng nghĩa, khác chính tả. Native review chọn một dạng. Ngoài ra, Margaya 2-12 viết `ඥාන සම්ප්‍රයුක්ත`, `අසංස්කාරික`/`සසංස්කාරික` và `අසඞ්ඛාරික` trong các đoạn khác nhau. Module dùng dạng glossary (`ඥාන සම්පයුත්ත`, `අසංඛාරික`, `සසංඛාරික`). Native review quyết định.
13. **Lokuttara (đã xử lý)**: M7 và M15 đổi từ `ලෝකොත්තර` (glossary) sang `ලෝකෝත්තර`, dạng thống nhất với các module khác và content_si, cũng là dạng trong Margaya 2-12. Glossary cần sửa cho khớp.
14. **Akusala cetasika (M4) — dạng gốc vs `-ය`**: Margaya 2-4 liệt kê 14 cetasika dưới dạng `මෝහය`, `අහිරිකය`, `අනොත්තප්පය`, `උද්ධච්චය`, `ලෝභය`, `දිට්ඨිය`, `මානය`, `දෝසය`, `ඉස්සාවය`, `මච්ඡරිය`, … M4 dùng dạng gốc `මෝහ`, `අහිරික`, `අනොත්තප්ප`, `උද්ධච්ච`, `ලෝභ`, `දිට්ඨි`, `මාන`, `දෝස`, `ඉස්සා`, `මච්ඡරිය`, … theo glossary. Khác biệt chính tả và một mục: `ඉස්සාවය` vs `ඉස්සා`. Native review chọn một dạng cho toàn bộ. Không đổi trong batch này.

## 5. Câu hỏi cho người review bản ngữ

1. Phassa: chốt `ඵස්ස` hay `ස්පර්ශය` cho toàn bộ? (Hiện draft dùng `ඵස්ස`.)
2. Lokuttara: đã chọn `ලෝකෝත්තර` (content_si + Margaya 2-12). Xác nhận hoặc sửa glossary.
3. Sammā-vācā/kammanta/ājīva: dạng liền (`සම්මාවාචා`) hay tách (`සම්මා වාචා`)?
4. Kasiṇa: `කසිණ` có đúng với dạng Sri Lanka trong sách giáo khoa không?
5. Kāmupādāna / Diṭṭhupādāna / Sīlabbatupādāna / Attavādupādāna: dạng Sinhala đã dùng trong sách nào?
6. Jāti bốn loại (aṇḍaja, jalābuja, saṃsedaja, opapātika): dạng Sinhala chuẩn?
7. Ariyo aṭṭhaṅgiko maggo, sammāsati, sammāsamādhi: dạng `ආර්ය අෂ්ටාංගික මාර්ගය` có đúng không?
8. M15: đếm cetasika cho sân (dosamūla) và tiếp nhận (sampaṭicchana) — English có đúng theo Abhidhammattha Saṅgaha không?
9. M17: 51 × 3 = 153 groups — đúng theo nguồn không?
10. Voṭṭhapana (`වොට්ඨපන` hay `වොත්‍ථපන`)?
11. Āciṇṇa (`ආචිණ්ණ` hay `ආචීර්ණ`), Ahosi (`අහෝසි` hay `අහොසි`), Paṭisandhi (`පටිසන්ධි` hay `ප්‍රතිසන්ධි`)?
12. Javana (`ජවන`) và Tadālambana (`තදාලම්බන` hay `තදාරම්මණ`)?
13. M6: các cách gọi phiên âm Pāḷi cho akusala ngoài glossary (pisuṇavācā, pharusavācā, samphappalāpa, byāpāda, micchādiṭṭhi, anabhijjhā, abyāpāda)?
14. M6: thứ tự nặng của nghiệp nghịch và "javana thứ tư mạnh nhất" có trong nguồn Sinhala nào không? (Đã bỏ khỏi si, vẫn để admin B3-2/B3-3.)
15. M4/M15: 14 akusala cetasika dùng dạng gốc (`ලෝභ`, `දෝස`, `ඉස්සා`) hay dạng Margaya 2-4 (`ලෝභය`, `දෝසය`, `ඉස්සාවය`)? Dạng nào áp dụng cho toàn bộ bản si?

## 6. Việc còn mở

- Tất cả 17 module đã có bản draft (không reviewed). Không đánh dấu reviewed, không đưa vào builder.
- Xử lý các mục §3 (English) và xung đột §4 khi hội đồng chốt.
- M3: `TERM_BA_NHAN_THIEN_M3` có `pali` tiếng Việt từ English; đã đưa admin (B3-6), không sửa Pāḷi ở si.
- M5: đã đối chiếu Margaya 2-12 (cittas) cho Ñāṇasampayutta, Mahākusala, Mahākiriya, Kāmāvacara, Puññakiriyavatthu. Chưa đối chiếu Saṅgaha Sinhala. Biến thể chính tả ghi ở §4.12.
- M13/M14: nirodha-samāpatti chưa đối chiếu nguồn Sinhala. Jhāna factors, kasiṇa, abhiññā đã có Margaya.
- M6: các câu chưa đối chiếu được (§3 M6). Sau khi bỏ phần English, body S03 B2, S04 B1, S05 B3 chỉ còn câu đã đối chiếu được; Card R07, R10 và Quiz Q06, Q08, Q13 vẫn để English.
- Chạy lại `check_content_locale.py` sau khi builder (coordinator) đọc các file này.
- Đã xóa marker nội bộ `[ENGLISH FALLBACK — …]` khỏi M15 (3) và M17 (1); phần English giữ nguyên. Báo cáo độ phủ: `docs/si_field_coverage_report.md`.
