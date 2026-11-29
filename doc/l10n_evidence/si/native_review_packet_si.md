# Gói duyệt bản xứ — Sinhala (si) — Thuật ngữ Pāḷi viết bằng chữ Sinhala (Lớp 1)

Branch: `arena/986d8948-vdp` · Phiên bản: batch 4 · Liên quan: PSRC-38 (IN4-38), IN4-45 (si)

---

## PHẦN A — Ghi chú cho hội đồng / PM (tiếng Việt, không gửi cho reviewer)

**Mục đích.** Chọn một cách viết thống nhất cho thuật ngữ Pāḷi trong cột `si` của glossary, dùng chữ Sinhala và đúng chính tả Pāḷi (Lớp 1). Đây *không phải* bản dịch văn xuôi.

**Quyết định đã có (từ bạn):**
- Lớp 1 = Pāḷi viết bằng chữ Sinhala, áp cho thuật ngữ (cột `si` glossary, keyTerm).
- Lớp 2 = dạng Sinhala đang dùng trong `content_si.json` và Margaya (ví dụ `ලෝකෝත්තර`, `විතර්ක`, `ප්‍රතිසන්ධි`). Giữ nguyên, không đổi hàng loạt.
- Nguồn lớp 1: văn bản Pāḷi chữ Sinhala (Tipiṭaka Buddha Jayanti, Saṅgaha Pāḷi), **không** dùng Margaya.
- Không đoán trang. Chưa mở sách thì ghi KHÔNG XÁC MINH ĐƯỢC.

**Việc đã làm trong gói này:**
1. Sửa glossary (chỉ cột `si`, 8 dòng `cittas` Đại Thiện): dòng trước ghi `මහා ක්‍රියා සිත` (kriyā) trong khi nhãn tiếng Việt và `content_si` là kusala. Đã sửa thành `මහා කුසල් සිත`, đối chiếu với CI_055–058 trong `content_si.json`. Sửa cả `glossary.csv` và `glossary.json` (chỉ các ô `si`).
2. Ledger 22 mục + bảng evidence 397 dòng + 7 file đề xuất (xem `batch4_ledger.md`, `glossary_evidence_si.csv`, `suggestions/`).

**Chưa làm (cần người / quyết định khác):**
- Các dòng hi, zh, zh_TW, my, ja, th của cùng 8 dòng cittas vẫn ghi kriyā. Đây là việc của điều phối viên từng locale, không sửa trong đợt si này.
- Chưa có reviewer bản xứ xác nhận bất kỳ mục nào.
- Chưa mở sách lấy trang.
- Mục 13, 14, 15, 17 chuyển hội đồng giáo lý (Phần B mục 9, chỉ để tham khảo).
- Không đổi `content_si.json`, builder, `data_priority_*`.

**Cách dùng:** gửi Phần B cho reviewer. Reviewer điền cột "Trả lời" và trích nguồn/trang nếu có. Kết quả dán lại vào Linear PSRC-38 hoặc ghi vào `suggestions/`.

---

## PHẦN B — For the reviewer (send this part)

### Cover note (Sinhala)

> ගෞරවණීය ආචාර්ය / භික්ෂු මහතුනි,
> අභිධර්ම පාලි පාරිභාෂික වචන සිංහල අක්ෂරයෙන් නිවැරදිව ලිවීම පිළිබඳ ඔබගේ අදහස් ඉල්ලා සිටිමු. පහත වගුවේ එක් එක් වචනයේ දැනට භාවිතා වන ආකාරය සහ යෝජිත ආකාරය දක්වා ඇත. නිවැරදි නම් "හරි" ලෙසත්, වෙනස් නම් නිවැරදි ආකාරය ලෙසත් සඳහන් කරන්න. ප්‍රභවය (සංස්කරණය සහ පිටුව) දන්නේ නම් එයද ලියන්න.
> — VDP Abhidhamma සිංහල සම්පාදන කණ්ඩායම
>
> *(Machine-drafted cover note; please have a Sinhala speaker check the wording before sending.)*

### 1. What we need

For each **Pāḷi term**, please tell us:
- **OK** — the proposed Sinhala-script spelling is correct Pāḷi, or
- **Change to:** the correct Sinhala-script spelling, and
- **Source** (edition and page, e.g. Tipiṭaka Buddha Jayanti volume/page or Saṅgaha Pāḷi page), if you know it. "Unknown" is fine. Please do not guess pages.

Scope: **only the Pāḷi word written in Sinhala script.** We are *not* asking for a translation of the meaning, and we are *not* asking you to change the Sinhala prose (Layer 2).

Orthographic conventions we are using (please confirm or correct):
- ñ → ඤ (not ඥ, which is a Sanskrit-style letter); e.g. `ඤාණසම්පයුත්ත`.
- ṅ → ඞ or ං; ṭ, ḍ, ṇ → retroflex letters; ā/ī/ū long.
- Long/short e and o: we *suspect* e/o is long in open syllables and short before a double consonant (e.g. `අනොත්තප්ප`). This is our inference, **not confirmed**. Please tell us whether this rule holds.
- Compounds written as one word or separated: we currently have both (see item 6).

### 2. Terms for decision (22 items)

Confidence: H = high, M = medium, L = low. Items marked **★** are priority: low or medium confidence.

| # | Pāḷi | English | Current glossary (si) | Proposed | Question for reviewer | Conf. | Your answer | Source / page |
|---|---|---|---|---|---|---|---|---|
| 1 | Phassa | contact | `ස්පර්ශය` (in PD_06 shortName, some prose) and `ඵස්ස` (in glossary drafts) | `ඵස්ස` | Is `ඵස්ස` the correct Pāḷi spelling for phassa? (Accepted provisionally; final rendering to be decided by council.) | M–H | | |
| 2 ★ | Lokuttara | supramundane | `ලෝකොත්තර` (glossary), `ලෝකෝත්තර` (drafts) | `ලෝකුත්තර` | Correct Pāḷi spelling: `ලෝකුත්තර`? Or another? | M | | |
| 3 ★ | Voṭṭhapana | determining (mind-door) | (none) | `වොට්ඨපන` | Is `වොට්ඨපන` correct, or `වොට්ඨබ්බන` (as in Saṅgaha Pāḷi)? Which should the glossary use? | M (chars) / L (choice) | | |
| 4 ★ | Tadārammaṇa | registering / following-object consciousness | `තදාලම්බන` (glossary), `තදාරම්මණ` (drafts) | `තදාරම්මණ` | Which is correct: `තදාරම්මණ` or `තදාලම්බන`? | L–M | | |
| 5a ★ | Āciṇṇa-kamma | habitual kamma | `ආචීර්ණ` (drafts), `ආචිණ්ණ` (drafts) | `ආචිණ්ණ` | Correct spelling? Is ṇṇ double retroflex here? | L–M | | |
| 5b ★ | Ahosi-kamma | ineffective kamma | `අහොසි` (drafts), `අහෝසි` (glossary, drafts) | `අහෝසි` | Correct spelling: `අහෝසි` (long ō) or `අහොසි` (short o)? | L–M | | |
| 5c | Paṭisandhi-viññāṇa | rebirth-linking consciousness | `ප්‍රතිසන්ධි` (lớp 2) | `පටිසන්ධි` | Correct Pāḷi spelling: `පටිසන්ධි`? | H | | |
| 6 ★ | Sammā-kammanta / sammā-vācā / sammā-ājīva | right action / speech / livelihood | Glossary keyTerm: `සම්මා කම්මන්තය`, `සම්මා වාචා`, `සම්මා ආජීවය` (separated, `-ය`). Cetasikas: `සම්මාකම්මන්ත`, `සම්මාවාචා`, `සම්මාආජීව` (joined) | Joined: `සම්මාකම්මන්ත`, `සම්මාවාචා`, `සම්මාආජීව` | Joined or separated? Which spelling should be used for the eight-factor path names? | M | | |
| 7 | Ñāṇa-sampayutta / Ñāṇa-vippayutta | associated with / dissociated from knowledge | `ඥාන සම්පයුත්ත`, `ඥාන විප්පයුත්ත` | `ඤාණසම්පයුත්ත`, `ඤාණවිප්පයුත්ත` | Is `ඤ` the correct letter (not `ඥ`)? | H (ñ) / L (source) | | |
| 8 | Kasiṇa | kasiṇa device | (none) | `කසිණ` | Correct spelling? | M–H | | |
| 9a | Javana | impulsion | `ජවන` | `ජවන` | Correct? | M | | |
| 9b | Bhavaṅga | life-continuum | `භවංග` (glossary), `භවාංග` (drafts) | `භවඞ්ග` | Which is correct: `භවඞ්ග`, `භවංග`, or `භවාංග`? | M | | |
| 10 | Vitakka, Vicāra, Pīti, Ekaggatā, Upekkhā, Sukha | applied thought, sustained thought, rapture, one-pointedness, equanimity, happiness | `විතක්ක`, `විචාර`, `පීති`, `ඒකග්ගතා`, `උපෙක්ඛා` (glossary); `විතර්ක`, `ප්‍රීති`, `ඒකාග්‍රතා` (Margaya prose, lớp 2) | Keep glossary forms | Confirm the glossary forms are correct Pāḷi in Sinhala script. | M–H | | |
| 11a | Lobha, Dosa, Moha, Diṭṭhi, Māna, Issā | greed, hatred, delusion, wrong view, conceit, envy | `ලෝභ`, `දෝස`, `මෝහ`, `දිට්ඨි`, `මාන`, `ඉස්සා` | Keep | Confirm. | M | | |
| 11b | Macchariya, Kukkucca, Thīna, Middha, Uddhacca, Vicikicchā, Ahirika, Anottappa | stinginess, worry, sloth, torpor, restlessness, doubt, shamelessness, fearlessness | `මච්ඡරිය`, `කුක්කුච්ච`, `අනොත්තප්ප`, and others | Keep (check each) | Check each. Is `අනොත්තප්ප` correct (double pp)? | M | | |
| 12 ★ | Ariyo aṭṭhaṅgiko maggo | noble eightfold path | `ආර්ය අෂ්ටාංගික මාර්ගය` (lớp 2) | `අරිය අට්ඨංගික මග්ග` | Which form is correct Pāḷi in Sinhala script? | M | | |
| 13 | Phoṭṭhabba | tangible object | (drafts combine it with rasa; **content error**) | `ඵොට්ඨබ්බ` | **Do not answer here.** This is a content error for the doctrinal council (see §9). | — | | |
| 14 | Garuka-kamma (reversed order) | weighty kamma | (English in M6) | not decided | **Do not answer here.** Council. | — | | |
| 15 | "Javana 4th is strongest" | — | (English in M6) | not decided | **Do not answer here.** Council. | — | | |
| 16 | Sampaṭicchana 10; Dosamūla 20 / 22 | — | numbers only | Keep | Confirm numbers if you know the source. | H (numbers) | | |
| 17 | Rebirth-linking: 30 rūpa; 153 | — | numbers | **Council** | **Do not answer here.** Council (see §9). | — | | |
| 18 ★ | Aṇḍaja, Jalābuja, Saṃsedaja, Opapātika | egg-born, womb-born, moisture-born, spontaneously born | (drafts: `ඕපපාතික`) | `අණ්ඩජ`, `ජලාබුජ`, `සංසේදජ`, `ඔපපාතික` | `ඔපපාතික` or `ඕපපාතික`? Are the first three correct? | M–H | | |
| 19 | Kāmupādāna, Diṭṭhupādāna, Sīlabbatupādāna, Attavādupādāna | four clingings | glossary `උපාදාන` (general) | `කාමුපාදාන`, `දිට්ඨුපාදාන`, `සීලබ්බතුපාදාන`, `අත්තවාදුපාදාන` | Confirm the four forms. | M | | |
| 20 ★ | Pisuṇavācā, Pharusavācā, Samphappalāpa, Byāpāda, Micchādiṭṭhi, Anabhijjhā, Abyāpāda | divisive speech, harsh speech, idle chatter, ill will, wrong view, covetousness, non-ill-will | `ව්‍යාපාද` (old proposal, Sanskrit-style) | `පිසුණවාචා`, `ඵරුසවාචා`, `සම්ඵප්පලාප`, `බ්‍යාපාද`, `මිච්ඡාදිට්ඨි`, `අනභිජ්ඣා`, `අබ්‍යාපාද` | Is `බ්‍යාපාද` correct (not `ව්‍යාපාද`)? Confirm the other six. | M | | |
| 21 | Sukha, Nīvaraṇa | happiness; hindrances | (none) | `සුඛ`, `නීවරණ` | Confirm. | M | | |
| 22 | Nirodha-samāpatti | attainment of cessation | `නිරෝධ සමාපත්තිය` (glossary) | `නිරෝධසමාපත්ති` | Which form? | M | | |

### 3. Extra questions

**3.1 Sanskrit-style letters in the current glossary.** The glossary has Sanskrit-style letters in some Pāḷi renderings (examples below). We think these should be Pāḷi forms. The "Pāḷi ...?" forms in the table are **the agent's guesses, not verified** — please correct them freely:

| Current | Pāḷi word (English) | Question |
|---|---|---|
| `ප්‍රත්‍යය` | paccaya (condition) | Pāḷi `පච්චය`? |
| `ප්‍රාණඝාතය` | pāṇātipāta (killing) | Pāḷi `පාණාතිපාත`? |
| `ප්‍රඥේන්ද්‍රිය` | paññindriya (faculty of wisdom) | Pāḷi `පඤ්ඤින්ද්‍රිය`? |
| `චක්ඛුප්‍රසාද` | cakkhu-pasāda (eye sense-base) | Pāḷi `චක්ඛුපසාද`? |
| `ධ්‍යාන` | jhāna | Pāḷi `ඣාන`? |
| `ශ්‍රැතමය` | sutamaya (learned) | Pāḷi `සුතමය`? |

Full list (160 flagged rows): `doc/l10n_evidence/si/glossary_si_hybrid_scan.csv`.

**3.2 Pāḷi vs Sanskrit in the Dve mūlāni / Kammacatukka row:** Pāḷi `කම්ම චතුක්ක` or `කම්මචතුක්ක`? Which?

**3.3 Compounds in citta names.** Does the glossary need `ඤාණසම්පයුත්ත` as one word in compounds, or separated? (e.g. `උපෙක්ඛා සහගත ඤාණසම්පයුත්ත අසංඛාරික`.)

### 4. Citta names (kusala / vipāka / kiriya)

The glossary has one row per Pāḷi key. Several cittas share a key across kusala, vipāka and kiriya. We fixed the kusala rows to `මහා කුසල් සිත`. Please confirm this is correct, and tell us how the vipāka (`මහා විපාක සිත`) and kiriya (`මහා ක්‍රියා සිත`) forms should be written.

### 5. Layer 2 (prose) — not for this review

We are **not** asking you to change prose. The current Layer 2 forms (`ලෝකෝත්තර`, `ප්‍රතිසන්ධි`, `ඥාන සම්ප්‍රයුක්ත`, etc.) remain in `content_si.json`. If you want us to change prose too, tell us separately.

### 6. Things we are not asking you to decide

- Items 13, 14, 15, 17 (content questions), sent to the doctrinal council.
- Examples, doctrinal notes, and English fallback sentences.

### 7. Sources

Please tell us the source edition and page if you have it. We have not yet verified any page for these terms. Known Sinhala sources we have read (for context only, not confirmation of spelling):
- Abhidharma Chandrikava (Mātara Sri Dhammavamsa Thera), pitaka.lk — Pāḷi terms used in Sinhala prose (Layer 2).
- Abhidharma Margaya (Abhayasīla), pitaka.lk — Layer 2 prose.

### 8. How to respond

Return the table (copy it, fill the "Your answer" and "Source / page" columns), or send a short list: item number → correct form → source.

### 9. Council items (not for this review)

- **13 Phoṭṭhabba:** the draft merges "taste and tangible" into one sentence. This is a content error.
- **14 Garuka-kamma reversed order:** no Sinhala source yet.
- **15 "Javana 4th strongest":** not confirmed.
- **17 153 (51×3):** no Sinhala source yet.

These are kept in English until the council decides.

---

*Prepared from the batch-4 ledger. Confidence and source fields are the agent's assessment, not verified facts. Pages are KHÔNG XÁC MINH ĐƯỢC unless the reviewer supplies them.*
