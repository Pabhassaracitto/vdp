# Rà soát độ chính xác dữ liệu giáo lý

Tài liệu này ghi lại kết quả đối chiếu toàn bộ dữ liệu giáo lý của ứng dụng với giáo
trình gốc trong `reference/`. Nguyên tắc của repo là **Accuracy-First**
(`doc/blueprint.md`): mọi con số và mọi khẳng định giáo lý phải truy được về một
trang cụ thể của giáo trình.

Nguồn đối chiếu chính:

| Ký hiệu | Tệp trong `reference/` | Nội dung dùng để đối chiếu |
| --- | --- | --- |
| TamSo | `VDP-TamSoPhoiHop.pdf` | Bảng tâm sở phối hợp với từng tâm |
| TamSo (tâm sở) | `VDP-6PhapRieng.pdf` | Định nghĩa và phạm vi từng tâm sở |
| LoTrinh | `VDP-LoTrinhTam.pdf` | Lộ trình tâm |
| Nghiep / SoDo | `VDP-Nghiep.pdf`, `VDP-SoDoNghiep.pdf` | Phân loại nghiệp |

---

## 1. Hai hệ đếm trong giáo trình — chìa khoá để hiểu mọi con số

Giáo trình đếm số tâm chứa một tâm sở theo **hai hệ** và luôn ghi cả hai
(TamSo tr.4):

> ♣ TẦM : có 55 không có 66
> ♣ TỨ : có 66 không có 55
> ♣ THẮNG GIẢI : có 110 hoặc 78 không có 11
> ♣ CẦN : có 105 hoặc 73 không có 16
> ♣ HỶ : có 51 không có 70
> ♣ DỤC : có 69 không có 20

* **Hệ 121 tâm** — đủ 121 tâm, trong đó 8 tâm Siêu thế được triển khai thành 40
  (4 Đạo + 4 Quả × 5 chi thiền). Đây là hệ mà ứng dụng dùng trong toàn bộ dữ liệu.
* **Hệ 89 tâm** — 54 Dục giới + 15 Sắc giới + 12 Vô sắc giới + **8** Siêu thế
  (không triển khai theo chi thiền) = 89.

Vì vậy `110 hoặc 78`, `105 hoặc 73`, `101 hoặc 69` **không phải là mâu thuẫn** mà là
cùng một sự thật đếm theo hai cách: `121 − 11 = 110` và `89 − 11 = 78`;
`121 − 20 = 101` và `89 − 20 = 69`. Cách viết đúng trong ứng dụng là nêu con số theo
hệ 121, kèm chú thích con số của hệ 89.

---

## 2. Lỗi đã sửa trong đợt rà soát này

### 2.1. `CI_028` Khán Ngũ Môn bị gán nhầm là có tâm sở Cần — **lỗi dữ liệu**

* **Trước:** `CS_VIRIYA = always`, tổng 11 tâm sở.
* **Sau:** `CS_VIRIYA = never`, tổng 10 tâm sở.

Giáo trình nói rõ hai lần:

* TamSo tr.4: “CẦN : có 105 tâm hoặc 73 tâm : 121 Tâm (hoặc 89 Tâm) – 16 Tâm
  (cặp Ngũ song thức + **Khán ngũ môn** + 2 Tiếp thâu + 3 Quan sát = 16)”.
* TamSo tr.14: “**Khán ngũ môn**: tâm sanh lên làm phận sự mở cửa cho cảnh vô nên
  **không cần phải có Cần**, Hỷ, Dục… có 10 TÂM SỞ GỒM: 7 Tâm Sở Biến hành +
  Tầm, Tứ, Thắng Giải (trừ Cần, Hỷ, Dục)”.
* TamSo tr.13 (Pāli–Việt): “Manodhātuttikāhetukapaṭisandhiyugale chanda–pīti–viriya-
  vajjitā. Trong **bộ ba TÂM Ý GIỚI** và cặp TÂM QUAN SÁT XẢ VÔ NHÂN, **trừ DỤC, HỶ
  và TINH TẤN = 10**”. Bộ ba Ý giới = Khán ngũ môn + 2 Tiếp thâu.

Hệ quả: tâm sở **Cần** từ 106 về **105** tâm, đúng bằng con số giáo trình in ở bảng
tổng kết. Tâm sở **Cần** cũng vắng mặt ở 16 tâm chứ không phải 15.

Đối chiếu Abhidhamma nguyên thuỷ cũng cho kết quả này: *vīriya* vắng trong 16 tâm =
10 ngũ song thức + 3 ý giới (*manodhātu*: ngũ môn hướng tâm và 2 tiếp thâu) +
3 quan sát (*santīraṇa*).

Các chỗ đã kéo theo phải sửa:

* `assets/data/cittas.json` — liên kết `CS_VIRIYA` của `CI_028` và `doctrinalNote`
  (“11 Tâm sở (có Cần)” → “10 Tâm sở … không có Cần, Hỷ, Dục”).
* `assets/content/content_{vi,en,si,zh}.json` — bài `M15_TAM_SO_PHOI_HOP` §4 vốn viết
  “Khán ngũ môn và Khán ý môn: 11 tâm sở”. Tách thành: **Khán ngũ môn 10 tâm sở**
  (không Cần) và **Khán ý môn 11 tâm sở** (có Cần). Sửa cả câu tóm tắt của mục.
* `test/matrix_assoc_table_test.dart` — tổng số ô `always` 3341 → **3340**,
  `never` 2873 → **2874**.
* `beta/src/data/doctrine.test.ts` — `VIRIYA: 106` → `105`, `CI_028` cố định 11 → 10.

Ghi chú: chính mô tả của tâm sở Cần trong `cetasikas.json` và bài học `M15` §1 **đã
viết đúng từ trước** (“Cần có 105 tâm — trừ 16 tâm: 10 tâm Ngũ song thức, Khán ngũ
môn, 2 Tiếp thâu và 3 Quan sát”). Chỉ bảng phối hợp và mục §4 là sai, nên đây là lỗi
nội tại của dữ liệu chứ không phải bất đồng với giáo trình.

### 2.2. Tám mô tả tâm sở ghi sai số tâm — **lỗi mô tả**

Bảng phối hợp trong dữ liệu vốn đã đúng; chỉ phần văn xuôi của `cetasikas.json` ghi
sai. Đã sửa cho khớp dữ liệu và khớp giáo trình:

| Tâm sở | Trước (sai) | Sau (đúng) | Căn cứ |
| --- | --- | --- | --- |
| Dục | “có trong 69 tâm — trừ 18 Tâm vô nhân và 2 Tâm Si” | 101 tâm (69 là cách đếm theo hệ 89) | TamSo tr.4: “DỤC có 101 TÂM: 121 Tâm – 20 Tâm (18 Tâm vô nhân + 2 Tâm Si = 20)” |
| Tuệ quyền | “47 tâm: 12 + 27 + 8” | 79 tâm: 12 + 27 + 40 | 12 + 27 + 40 = 79, đúng bằng dữ liệu |
| Tín | “các tâm Tịnh hảo (59 tâm)” | 91 tâm | 24 Dục giới tịnh hảo + 27 Đáo đại + 40 Siêu thế = 91 |
| Tịnh Tâm | “các tâm Tịnh hảo (59 tâm)” | 91 tâm | như trên |
| Tịnh Thân | “các tâm Tịnh hảo (59 tâm)” | 91 tâm | như trên |
| Bi | “28 tâm: … + 12 Tâm thiền Sắc giới Hỷ” | 24 tâm: 8 + 8 + 8 | xem mục 3 |
| Tùy Hỷ | “cùng phạm vi như Bi — 28 tâm” | 24 tâm | xem mục 3 |
| Tứ | “Tứ trừ Hoài nghi.” | Tứ **có** trong tâm Si Hoài nghi | TamSo tr.9: tâm Si hoài nghi có “10 TSTT (13TSTT – Thắng giải, Hỷ, Dục)” — tức có Tầm và Tứ |
| Thọ | “Hỷ có trong 62 tâm…” | “**Thọ hỷ** có trong 62 tâm…” | tránh lẫn với tâm sở Hỷ (51 tâm) |

Riêng mô tả của **Cần**, **Thắng Giải**, **Tầm**, **Hỷ** đã đúng từ trước, giữ nguyên.

### 2.3. `CI_005` — ghi chú tự mâu thuẫn với chính dữ liệu

Ghi chú của `CS_PITI` trong `CI_005` (Tâm Tham Thọ Xả Hợp Tà Vô Trợ) bị đổi thành
“Không có Hỷ vì Thọ Xả **(và không có Dục)**”. Sai, vì ngay trong chính bản ghi đó
`CS_CHANDA = always`. Giáo trình (TamSo, mục “TÂM SỞ DỤC”) cũng nói: “Không có mặt
trong 18 Tâm vô nhân và 2 Tâm Si. Có mặt trong tất cả tâm còn lại (101 Tâm…)”, và
“Dục có mặt trong Tâm sân”. Đã trả về “Không có Hỷ vì Thọ Xả”.

### 2.4. `vithis.json` — thuật ngữ về bảy sát-na Đổng Tốc

Mô tả chặng Đổng Tốc từng bị sửa thành “sát-na 2–6 … (hậu báo nghiệp); sát-na 7 …
(hậu báo nghiệp)” — **gán cùng một tên cho hai loại nghiệp khác nhau**. Đã trả về
đúng quy ước mà chính ứng dụng đang dùng trong `kammas.json` và `kamma_model.dart`
(`ditthadhammavedaniya` = Hiện báo, `upapajjavedaniya` = Hậu báo,
`aparapariyavedaniya` = Hậu hậu báo), đồng thời nói rõ thời điểm trổ quả:

> Sát-na 1 cho quả trong chính kiếp này (Hiện Báo); sát-na 7 cho quả trong kiếp kế
> (Hậu Báo); sát-na 2–6 cho quả từ kiếp thứ hai trở đi (Hậu Hậu Báo).

### 2.5. Số tâm sở của hai tâm Sân

Giáo trình và dữ liệu đếm khác nhau nhưng **cả hai đều có lý**, nên ghi rõ cả hai
thay vì chọn một (đây là chỗ trước đó bị sửa mất con số của giáo trình):

* `CI_009` (Sân vô trợ): 17 tâm sở cố định; Tật/Lận/Hối là bất định và **không đồng
  sanh**, nên mỗi sát-na nhiều nhất 18. Giáo trình kể gộp cả 4 tâm sở Sân phần nên
  ghi **20**.
* `CI_010` (Sân hữu trợ): 19 cố định, nhiều nhất 20; giáo trình ghi **22**
  (thêm 2 Hôn phần).

Giáo trình tự nói rõ điều này (TamSo tr.9): “Trong bốn Tâm sở nầy: TẬT, LẬN và HỐI
phải được phối hợp một cách riêng rẽ”.

---

## 3. Chỗ giáo trình tự mâu thuẫn — giữ dữ liệu, ghi chú rõ

**Bi và Tuỳ Hỷ: 24 tâm hay 28 tâm?**

* Dữ liệu (và Abhidhamma nguyên thuỷ): **24 tâm** = 8 Đại thiện + 8 Đại duy tác +
  8 tâm thiền Sắc giới (Sơ–Tứ thiền, thiện và duy tác).
* Giáo trình, phần văn xuôi về tâm sở Bi (TamSo tr.85): “Có mặt trong 8 Tâm Đại
  thiện dục giới + 8 Tâm Duy tác dục giới + 12 Tâm Sắc giới Hỷ (Sơ Nhị Tam Tứ
  thiền) = **28 Tâm**”, kèm dòng “Thuộc giống Thiện, **Quả** và Duy tác”.

Sở dĩ lệch 4 tâm là vì giáo trình cho rằng **tâm Quả thiền Sắc giới cũng có Bi và
Tuỳ Hỷ** (4 thiền × 3 = 12). Nhưng chính giáo trình ở chỗ khác lại nói ngược lại:

* TamSo tr.19, về tâm Quả Dục giới tịnh hảo: “2 Vô lượng phần: **không có** vì tâm
  quả không làm phận sự đổng tốc”.
* TamSo tr.25, về tâm Siêu thế: “TRỪ 2 VÔ LƯỢNG PHẦN: vì đối tượng của Tâm Siêu thế
  không phải là chúng sanh, đối tượng là niết bàn”.

Abhidhamma nguyên thuỷ cũng khẳng định *karuṇā*/*muditā* không sanh trong tâm quả
(vipāka). Vì vậy **dữ liệu giữ 24** (8 + 8 + 8) và phần mô tả đã ghi chú rõ con số
28 của giáo trình cùng lý do khác biệt. Đây là điểm cần giảng sư quyết định nếu
muốn theo sát giáo trình; ứng dụng không tự ý đổi theo.

---

## 4. Những gì đã kiểm và thấy **đúng**

### 4.1. Bảng phối hợp tâm sở — đối chiếu toàn bộ 121 tâm

Đã tính lại từ `assets/data/cittas.json` số tâm chứa mỗi tâm sở và so với giáo trình.
Tất cả khớp:

| Tâm sở | Dữ liệu | Giáo trình |
| --- | --- | --- |
| 7 Biến hành (Xúc, Thọ, Tưởng, Tư, Nhất hành, Mạng quyền, Tác ý) | 121 | 121 |
| Tầm | 55 | 55 |
| Tứ | 66 | 66 |
| Thắng Giải | 110 (78 theo hệ 89) | 110 hoặc 78 |
| Cần | **105** (73 theo hệ 89) | 105 hoặc 73 |
| Hỷ (tâm sở) | 51 | 51 |
| Dục | 101 (69 theo hệ 89) | 101 hoặc 69 |
| Si, Vô Tàm, Vô Quý, Phóng Dật | 12 | 12 |
| Tham | 8 · Tà Kiến 4 · Ngã Mạn 4 | 8 / 4 / 4 |
| Sân 2 · Tật, Lận, Hối 0 cố định + 2 bất định | 2 | 2 |
| Hôn Trầm, Thụy Miên | 5 | 5 |
| Hoài Nghi | 1 | 1 |
| 19 Tịnh hảo biến hành | 91 | 91 |
| Chánh Ngữ, Chánh Nghiệp, Chánh Mạng | 40 cố định + 8 bất định = 48 | 48 |
| Bi, Tuỳ Hỷ | 24 | 24 (xem mục 3) |
| Tuệ quyền | 79 | 79 |

### 4.2. Số tâm sở của từng nhóm tâm — khớp cả 21 bảng của giáo trình

* **12 tâm Bất thiện:** 19 / 21 / 19 / 21 / 18 / 20 / 18 / 20 (8 tâm Tham),
  17 (+3 bất định) và 19 (+3 bất định) (2 tâm Sân), 15 / 15 (2 tâm Si).
  Giáo trình: “Mười chín, mười tám, hai mươi, hai mươi mốt, hai mươi, hai mươi hai,
  mười lăm… bảy cách phối hợp” — khớp.
* **18 tâm Vô nhân:** 12 (Ưng cúng vi tiếu) · 11 (Khán ý môn, Quan sát thọ hỷ) ·
  10 (Khán ngũ môn, 2 Tiếp thâu, 2 Quan sát thọ xả) · 7 (Ngũ song thức).
  Giáo trình: “Mười hai, Mười một, Mười, Bảy — bốn cách” — khớp.
* **24 tâm Dục giới tịnh hảo:** thiện 38/37/37/36 · quả 33/32/32/31 ·
  duy tác 35/34/34/33 — khớp TamSo tr.16–17.
* **15 tâm Sắc giới:** 35/34/33/32/30 — khớp bài kệ “Pañcatiṁsa catuttiṁsa –
  tettiṁsa ca yathākkamaṁ – dvattiṁsa ceva tiṁseti”.
* **12 tâm Vô sắc giới:** 30 — khớp.
* **40 tâm Siêu thế:** 36/35/34/33/33 — khớp bài kệ “Chattiṁsa pañcatiṁsā ca –
  catuttiṁsa yathākkamaṁ – tettiṁsadvayam”.

### 4.3. “Hỷ 62” không phải là lỗi

`cetasikas.json` ghi tâm sở Thọ: “Hỷ có trong 62 tâm, Ưu có trong 2 tâm sân, Lạc
trong 1, Khổ trong 1, Xả trong 55” — 62 + 2 + 1 + 1 + 55 = 121 ✔. Con số 62 là
**thọ hỷ** (*somanassa*), còn 51 là **tâm sở Hỷ** (*pīti*) — hai pháp khác nhau, và
giáo trình cũng phân biệt như vậy. Đã sửa cách viết thành “Thọ hỷ…” cho khỏi lẫn.

### 4.4. Phân loại nghiệp

`kammas.json` dùng quy ước **Hiện Báo / Hậu Báo / Hậu Hậu Báo** cho
*diṭṭhadhammavedanīya / upapajjavedanīya / aparāpariyavedanīya*, nhất quán với
`kamma_model.dart`. Giáo trình (`VDP-SoDoNghiep.pdf`) gọi ba loại này là **Hiện
Báo / Sanh Báo / Hậu Báo**. Hai cách gọi đều lưu hành trong tiếng Việt; ứng dụng
giữ nguyên một quy ước và dùng thống nhất ở mọi nơi. Đây là **quy ước cần giảng sư
xác nhận**, không phải lỗi sai.

---

## 5. Việc cần làm tiếp

1. Xin ý kiến giảng sư về **Bi/Tuỳ Hỷ 24 hay 28** (mục 3) và về quy ước gọi tên
   ba loại nghiệp (mục 4.4).
2. Bản dịch ở các ngôn ngữ ngoài `vi` mới chỉ được sửa ở những câu có cùng lỗi
   (M15 §4); các bản `hi`, `my`, `th`, `zh_TW` chưa có nội dung bài học nên chưa
   phải sửa.
3. Khi thêm bất kỳ dữ liệu mới nào, cần bổ sung khẳng định tương ứng vào
   `beta/src/data/doctrine.test.ts` để sai lệch bị phát hiện ngay bằng `npm test`.
