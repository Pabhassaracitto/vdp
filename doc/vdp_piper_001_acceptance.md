# BIÊN BẢN NGHIỆM THU VDP-PIPER-001 — gửi HUB VDP

> Trạng thái: **CHỜ HUB NGHIỆM THU — agent không tự đánh dấu PASS, không tự
> merge/release** (đúng thư VDP-PIPER-001). Mục nào chưa có bằng chứng trong
> môi trường làm việc này đều ghi **BLOCKED / NOT RUN** kèm lệnh và exit code.

## 1. Phản hồi bắt buộc khi nhận việc (trước khi sửa)

- **Agent/phiên:** Arena Agent (Agent Mode), phiên làm việc hiện tại trên
  branch Arena được gán (môi trường không công bố số phiên bản model).
- **Branch Arena gán:** `arena/a9c11aeb-vdp`
  (branched from commit `65073b15c6930107940d754f4f06cab7329f4dc9` của
  `arena/770cab8b-vdp`).
- **Base đã xác nhận:** `HEAD = 65073b15c6930107940d754f4f06cab7329f4dc9`
  — `fix(ci): use valid release target for tag builds` — khớp đúng base
  commit của branch note. Kiểm bằng `git rev-parse HEAD`, `git log -1`.
- **Dirty work lúc nhận:** sạch. `git status --porcelain -b` chỉ cho
  `## arena/a9c11aeb-vdp`, không file modified/untracked. Không có dirty
  work để bảo toàn; trong lúc làm agent giữ thay đổi ở dạng local
  (không checkout/clean/reset/stash — đúng ràng buộc thư).
- **Phạm vi đã đọc:** trang Notion “VDP — THƯ VDP-PIPER-001”
  (`44791a0b-e48e-8173-ae8d-c97c6a56b0c9`) đọc trọn 23 block; repo hiện tại
  (`README.md`, `pubspec.yaml`, hệ thống audio sẵn có: `TrackPlayer`,
  `TtsTrackPlayer`, `SherpaTtsTrackPlayer` boundary, web voice picker,
  `docs/audio-web-tts.md`, `doc/audio_p2_model.md`, workflows CI/release).
- **Rủi ro/câu hỏi đã thấy ngay khi nhận:** (1) mặc định của
  `@mintplex-labs/piper-tts-web` lưu model bằng OPFS — xung đột yêu cầu
  Cache API của thư; (2) 12 giọng laonama chưa có URL/license đã xác minh;
  (3) `vi_VN-ngocngan3701` là ứng viên nhãn “Ngọc Ngạn” nhưng thư cấm chốt
  nhãn khi chưa đối chiếu model card + nghe thử; (4) native sherpa-onnx
  chưa có binding/model đã xác minh (đã ghi BLOCKED từ trước ở
  `doc/audio_p2_model.md`); (5) sandbox không có Flutter/Dart SDK và
  trình duyệt để build/nghe thử thật.
- **Xác nhận phạm vi nhận việc:** chỉ nhận **VDP-PIPER-001**; không nhận
  thêm việc khác, không sửa Notion/repository/nhánh MicroGems hay In4Up,
  không đổi nội dung dịch hay trạng thái reviewed/draft.

## 2. Đã triển khai trong phiên này (đã commit/push theo phương án A)

HUB đã chọn **phương án A** (2026-12-31, mục 8) và giao quyền
commit/push. Phần này đã được commit và push lên branch phiên
`arena/a9c11aeb-vdp` (`34855ca` tính năng; `dce4d1e` + `67340fa` sửa lỗi
analyzer theo CI; `9bf9958` cập nhật biên bản; `a0f05aa` sửa chính tả
Ngọc Ngạn; `a57f90d` sửa các blocker HUB nêu ở mục 9) và mở PR #72 về
`arena/770cab8b-vdp` để HUB merge/rebase sang `origin/main`. Agent
không tự merge/release:

**Mới:**

- `lib/features/audio/piper/piper_voice.dart` — catalog 17 giọng
  (voiceId, speaker, ngôn ngữ, chất lượng, nguồn model, md5/kích thước,
  trạng thái xác minh). 15 voiceId tiếng Việt trong thư có mặt đủ.
- `lib/features/audio/piper/piper_voice_selection.dart` — chọn giọng:
  textLang → phát hiện ký tự → locale thiết bị → fallback tương thích;
  hàng rào chống đọc nhầm ngôn ngữ.
- `lib/features/audio/piper/piper_engine.dart` — hợp đồng engine + tiến
  độ loading/synthesizing/playing + engine không khả dụng.
- `lib/features/audio/piper/piper_web_engine.dart` — cầu nối Dart ↔
  `window.VdpPiper`, gồm `navigator.languages`.
- `lib/features/audio/piper/piper_native_engine.dart` — adapter native
  hiện BLOCKED (báo không khả dụng, player ủy quyền hệ thống).
- `lib/features/audio/piper/create_piper_engine.dart` — factory theo nền tảng.
- `lib/features/audio/piper/piper_tts_track_player.dart` — player Piper
  opt-in bọc player hệ thống: một stream theo cue, Phát/Tạm dừng/Dừng,
  câu mới dừng câu cũ, lỗi engine fallback từ đúng cue.
- `lib/features/audio/services/piper_voice_preferences.dart` — bật/tắt +
  giọng đã chọn theo ngôn ngữ (mặc định tắt).
- `lib/features/audio/widgets/piper_voice_settings_section.dart` — mục
  Cài đặt: bật/tắt, picker, danh sách giọng chưa xác minh (chỉ hiện mã),
  Nghe thử kèm tiến độ tải model.
- `web/piper/vdp_piper.js` — engine web: ONNX Runtime Web + phonemize,
  model lần đầu vào Cache API `vdp-piper-models-v1`, một `<audio>`,
  `revokeObjectURL` khi xong/dừng/lỗi.
- `test/piper_voice_catalog_test.dart`, `test/piper_voice_selection_test.dart`,
  `test/piper_tts_track_player_test.dart` — test thuần Dart/fake engine.
- `docs/piper-tts.md` — tài liệu kiến trúc, catalog, ma trận nền tảng.

**Sửa:**

- `lib/features/audio/players/default_track_player_web.dart` /
  `default_track_player_native.dart` — bọc player mặc định bằng
  `PiperTtsTrackPlayer` (mặc định tắt → hành vi cũ nguyên vẹn).
- `lib/features/settings/settings_screen.dart` — gắn mục Piper trong Cài đặt.
- `web/index.html` — nạp module `piper/vdp_piper.js`.
- `README.md`, `docs/audio-web-tts.md` — trỏ tới tài liệu Piper.

Không commit model lớn, không `node_modules`, không file nhị phân; model chỉ
tải lúc chạy theo lựa chọn người dùng.

## 3. voiceId và trạng thái từng giọng

**Bật trên web (upstream chính thức từ metadata piper-voices đã kiểm tra
qua npm `@mintplex-labs/piper-tts-web@1.0.5` ngày triển khai):**

`vi_VN-vais1000-medium` (medium, 63,201,294 B, md5
`5e42428c4f6131f75557cf156c9c1526`),
`vi_VN-25hours_single-low` (low, 63,104,526 B),
`vi_VN-vivos-x_low` (x_low, 65 speaker, 27,789,413 B),
`en_US-amy-medium`, `en_US-lessac-medium` (medium).

**Liệt kê nhưng CHƯA bật (chưa xác minh):** 12 giọng laonama/viet-pipertts
trong thư: `vi_VN-adam1`, `vi_VN-calmwoman3688`, `vi_VN-kinhphat`,
`vi_VN-maiphuong`, `vi_VN-manhdung`, `vi_VN-minhthu`, `vi_VN-mytam2`,
`vi_VN-ngochuyen`, `vi_VN-ngochuyennew`, `vi_VN-ngocngan3701`,
`vi_VN-vunga`, `vi_VN-yannew`.

Riêng `vi_VN-ngocngan3701`: catalog **không** gán nhãn “Ngọc Ngạn” — nhãn
này chờ đối chiếu model card/nguồn + nghe thử trực tiếp như thư yêu cầu.

## 4. Ma trận nền tảng

| Nền tảng | Trạng thái | Ghi chú |
|---|---|---|
| Web tĩnh (GitHub Pages / Cloudflare Pages / localhost) | Code hoàn tất theo thư; **NOT RUN** build/trình duyệt trong sandbox | Cache API lần đầu; single-thread WASM nên không cần COOP/COEP; cần HTTPS/localhost |
| Android | **BLOCKED** | Engine native báo không khả dụng; dùng Sherpa boundary → `flutter_tts` như cũ. Chưa có binding sherpa-onnx/model/license/SHA đã xác minh |
| iOS | **BLOCKED** | như Android |
| Windows | **BLOCKED** | như Android |
| Linux | **BLOCKED** | như Android |
| macOS | **BLOCKED** (target/CI có trong repo) | cùng adapter native; không có toolchain macOS trong sandbox |

## 5. Bằng chứng đã chạy trong phiên này

| Lệnh | Kết quả |
|---|---|
| `cp web/piper/vdp_piper.js /tmp/vdp_piper_check.mjs && node --check /tmp/vdp_piper_check.mjs` | exit `0` — cú pháp JS shim hợp lệ |
| Kiểm tra catalog bằng python (15 voiceId tiếng Việt của thư có trong `piper_voice.dart`) | `letter_vi_ids=15 missing=[]`; 17 mục catalog |
| `git diff --check` | exit `0` — không lỗi whitespace |
| `npm view @mintplex-labs/piper-tts-web` + đọc tarball 1.0.5 | xác minh 3 giọng Việt chính thức + đường dẫn model + md5/kích thước ở mục 3 (web chỉ dùng để đối chiếu metadata phát triển; runtime không gọi npm) |
| `flutter analyze/test` tại sandbox phát triển | **NOT RUN** — exit `127`, `flutter: command not found` (sandbox không có Flutter SDK) |
| CI `pr_analysis.yml` trên commit code `67340fa` — run `53016777967` | ✅ **PASS** — analyze exit `0` (error=0, warning=0, info=287 như baseline repo), test exit `0` trên toàn suite gồm 3 file test Piper mới, Verdict pass |
| CI `analyze_test.yml` trên commit `67340fa` — run `53016777978` | ✅ **PASS** |
| CI các lượt trước trên `34855ca` (runs `53015973553`, `53015973539`) và `dce4d1e` (runs `53016514015`, `53016514065`) | ❌ failure do lỗi analyzer trong code mới — đã sửa ở `dce4d1e`/`67340fa` và được chứng minh bằng lượt PASS ở trên |
| CI `pr_analysis.yml` + `analyze_test.yml` trên commit sửa blocker `a57f90d` — runs `53034766323`, `53034766332` | ✅ **PASS** cả hai (analyze + full test suite gồm test chọn giọng theo textLang/hàng rào ký tự và test chọn giọng theo từng cue) |
| `flutter build web --release` trên CI — run `53035016458` (`final_build.yml` dispatch chỉ build web, head `a57f90d`) | ✅ **PASS** — bước build + zip + upload artifact đều thành công. Ghi chú trung thực: run `53034797546` (`full_build.yml`) trước đó có bước Build Web ✅ nhưng bước zip lỗi vì tên nhánh chứa `/` chưa được sanitize trong workflow đó; `final_build.yml` đã xử lý và là run dùng làm bằng chứng |
| `flutter build web --release --base-href /vdp/` đúng mẫu GitHub Pages | **NOT RUN** ở sandbox (không Flutter SDK); run CI ở trên dùng mặc định của workflow. HUB chạy lại với `--base-href` khi nghiệm thu hosting |
| Nghe thử từng nền tảng + DevTools Cache API/Network (lần 1 tải, lần 2/offline không tải lại model) | **NOT RUN / BLOCKED** — không có trình duyệt/thiết bị nghe trong sandbox; chưa chốt nhãn bất kỳ giọng nào |

## 6. Commit / PR / CI

- Commit trên `arena/a9c11aeb-vdp` (đã push `origin`): `34855ca47a5f9d703fe35813653e31bfe87f1b6a` (feat), `dce4d1ed31cb2facfffe833d6020939cae9401fa` + `67340fa162ea164918157868c87950d5dbea6cf3` (fix analyzer), `9bf99582b5dff28f08d114f0cdb4749b533f2b16` (cập nhật biên bản), `a0f05aae02bd0af7624eb536b864cda5243a7b7b` (sửa chính tả Ngọc Ngạn), `a57f90d3f9e112c5ed123be039ce2ffb13169ba2` (sửa blocker HUB); commit docs ghi số run của lượt sửa này là commit tiếp theo trên cùng branch.
- PR: **#72** — https://github.com/Pabhassaracitto/vdp/pull/72 (head `arena/a9c11aeb-vdp` → base `arena/770cab8b-vdp`), trạng thái OPEN do agent mở theo phương án A; HUB tự quyết merge/rebase sang `origin/main`.
- CI run ID: trên commit code `67340fa` — `53016777967` + `53016777978` PASS. Trên commit sửa blocker `a57f90d` — `53034766323` (Flutter Analysis) + `53034766332` (Analyze & Test) PASS; build web `53035016458` (`final_build.yml`, chỉ web) PASS. Run `53034797546` (`full_build.yml`) failure ở bước zip sau build thành công vì tên nhánh chứa `/` — ghi ở mục 5, không dùng run đó làm bằng chứng.

Lệnh HUB chạy để nghiệm thu khi đã giao quyền:

```bash
flutter analyze --no-fatal-infos --no-fatal-warnings
flutter test test/piper_voice_catalog_test.dart test/piper_voice_selection_test.dart test/piper_tts_track_player_test.dart
flutter build web --release --base-href /vdp/
```

rồi mở bản web, bật Piper, nghe thử giọng Việt đầu tiên và đối chiếu
DevTools → Application → Cache Storage (`vdp-piper-models-v1`) + tab
Network ở lần phát thứ hai/offline.

## 7. Rủi ro còn lại / câu hỏi cho HUB

1. Cho phép commit/push/mở PR và chạy CI để lấy run ID chính thức?
2. Xác minh `MODEL_CARD`/license từng model upstream trước khi phân phối
   rộng (catalog đã ghi md5 để đối chiếu) và nghe thử 3 giọng Việt được bật.
3. Nguồn chính thức (URL file + license + model card) cho 12 giọng laonama;
   riêng hồ sơ `vi_VN-ngocngan3701` cần đối chiếu + nghe thử trước khi gán
   nhãn “Ngọc Ngạn”.
4. Chấp nhận single-thread WASM (không COOP/COEP) cho bản đầu, hay HUB muốn
   cấu hình hosting đặt COOP/COEP để bật multithread kèm benchmark?
5. Đầu tư binding sherpa-onnx native (Android/iOS/Windows/Linux/macOS) —
   cần quyết định model + license/SHA/ABI trước khi mở khóa adapter native.
6. Span Pāli trong cue đang được đọc bằng giọng nội dung khi bật Piper —
   nếu HUB muốn Pāli dùng giọng Pāli riêng thì cần thêm hồ sơ giọng Pāli
   hoặc giữ Piper chỉ cho nội dung không Pāli.

## 8. Phụ lục đối chiếu base sau phản hồi Notion (2026-12-31)

HUB đã ghi phản hồi nhận thư trên Notion — comment
`44791a0b-e48e-81a0-a901-001dd5b66da8` (đã kiểm chứng tồn tại): mới nhận lá
thư, base chưa xác nhận, cần HUB chỉ định base trước khi commit, dirty
worktree không stash/reset. Agent đã trả lời xác nhận trong cùng thread
(comment `44791a0b-e48e-8184-8d3b-001dc7eedeb6`) với số liệu đối chiếu:

- Branch phiên Arena này: `arena/a9c11aeb-vdp` tại
  `65073b15c6930107940d754f4f06cab7329f4dc9`, trùng tip remote
  `arena/770cab8b-vdp` (kiểm bằng `git ls-remote`); branch phiên chưa có
  trên remote. Dirty work hiện tại trong worktree này là 21 file Piper
  (6 modified + file mới, gồm biên bản này), chưa commit, không
  stash/reset/clean.
- Base khuyến nghị `origin/main`
  `03dedd6e2b409b554d1ee8d4779ce47a605b138c`: cây khác `65073b1` ở **88
  file** (+12.613 dòng: `beta/`, Vercel deploy, matrix association
  explorer, vithi Javana…). Clone hiện tại nông (shallow); sau
  `git fetch --deepen=25` vẫn chưa thấy merge-base chung trong phạm vi
  đã đào nên chưa khẳng định quan hệ tổ tiên giữa hai commit.
- **Chồng lấp = 0 file**: 21 file dirty của Piper không giao với 88 file
  khác biệt giữa hai base (`git diff --name-only` hai chiều đối chiếu
  bằng script) — phần Piper chuyển được sang base `origin/main` ở mức
  file.

**Quyết định của HUB (2026-12-31): chọn phương án (A)** — giữ dirty work
Piper trên base `65073b1`, commit + push đúng branch phiên
`arena/a9c11aeb-vdp`, mở PR về `arena/770cab8b-vdp` để HUB merge/rebase
sang `origin/main`. Các mục commit/PR/CI ở mục 6 được cập nhật ngay sau
khi push bằng số liệu thật.

Câu hỏi mở cho HUB trước quyết định (lưu lại để đối chiếu):

- **(A)** Giữ dirty work trên base `65073b1`, commit/push đúng branch
  phiên `arena/a9c11aeb-vdp` khi được giao quyền, để HUB merge/rebase
  sang `origin/main` — agent đề xuất phương án này vì chồng lấp bằng 0.
- **(B)** Bỏ dirty work này, làm lại trên worktree sạch từ
  `origin/main 03dedd6…` trong phiên/branch riêng do Arena/HUB gán —
  phiên hiện tại bị cố định ở `arena/a9c11aeb-vdp` (branched from
  `65073b1` của `arena/770cab8b-vdp`) nên không tự chuyển worktree/branch
  được và không tự xóa dirty work.

## 9. Đối chiếu phản hồi nghiệm thu của HUB — BỊ CHẶN ở head `9bf9958`

HUB đã đối chiếu PR #72 ở head `9bf99582…` và kết luận **BỊ CHẶN — chưa đủ
điều kiện nghiệm thu PASS** (biên bản đối chiếu local của HUB:
`docs/project/VDP_PIPER_001_NGHIEM_THU.md`, không nằm trong PR này). Agent
đã kiểm chứng lại từng điểm trên code ở head hiện tại:

| Điểm HUB nêu | Kiểm chứng của agent | Xử lý lượt này |
|---|---|---|
| Runtime trỏ `@diffusion-studio/piper-wasm` (sai scope) | Đúng: `npm view @diffusion-studio/piper-wasm` → 404; package thật là `@diffusionstudio/piper-wasm@1.0.0` (tarball có `build/piper_phonemize.wasm` + `.data`) | Đã sửa URL trong `web/piper/vdp_piper.js` sang `@diffusionstudio/...` |
| Chọn giọng: phát hiện ký tự chạy trước textLang | Đúng ở code cũ: `resolvePiperVoice` kiểm `detected` trước `fromTextLang` dù comment/docs ghi ngược thứ tự | Đã sửa: ứng viên textLang xét trước; phát hiện ký tự là hàng rào khi hệ chữ rõ ràng xung đột (không đọc nhầm ngôn ngữ). Thêm test xung đột |
| Player chọn giọng một lần cho cả track (3 cue đầu) | Đúng ở code cũ: `_voice` chốt ở `load()` từ mẫu 3 cue đầu rồi dùng cho mọi cue | Đã sửa: chọn giọng theo từng cue trong `_runLoop`; cue không có giọng Piper an toàn thì fallback hệ thống từ đúng cue đó. Thêm test cue đổi hệ chữ |
| Chỉ cache `.onnx`/`.onnx.json`; ORT/phonemize tải CDN chưa chứng minh offline | Đúng: module ORT/phonemize import trực tiếp từ jsDelivr, file wasm/data tải CDN | Đã sửa về thiết kế: runtime (module ORT + `ort-wasm.wasm` non-SIMD/single-thread, glue phonemize + wasm + data) lấy qua Cache API `vdp-piper-runtime-v1`, import từ Blob URL. **Chưa chạy trình duyệt thật — vẫn cần HUB kiểm chứng DevTools/offline** |
| 12 giọng Việt laonama chưa bật; `vi_VN-ngocngan3701` chưa có bằng chứng model card/nghe thử | Đúng và giữ nguyên chủ ý: chưa có URL/license/model card đã đối chiếu + nghe thử nên không bật, không gán nhãn “Ngọc Ngạn” | Chưa sửa — vẫn **BLOCKED** như mục 3/7 |
| Native `BLOCKED` (`UnavailablePiperEngine`) | Đúng: repo chưa có binding sherpa-onnx/model/license/SHA/ABI native đã xác minh | Chưa sửa — vẫn **BLOCKED** như mục 4/7 |
| Chưa có bằng chứng build web/nghe thử/offline/hosting; CI mới analyze/test | Đúng ở thời điểm HUB xem: chỉ có analyze/test PASS (`53017068345`, `53017068394`), biên bản cũng đã ghi NOT RUN | Lượt sửa này: analyze/test trên `a57f90d` PASS (`53034766323`, `53034766332`); build web PASS (`53035016458`). Nghe thử/offline/hosting trên trình duyệt thật vẫn **NOT RUN** trong sandbox |

Kết luận của agent sau đối chiếu: đồng ý với quyết định **BỊ CHẶN** của
HUB tại head `9bf9958`. PR #72 giữ OPEN, không merge/release; phần sửa ở
mục trên là để HUB nghiệm thu lại, không phải agent tự đánh dấu PASS.

## 10. Kết luận gửi HUB

Phần code theo thư đã được commit/push lên `arena/a9c11aeb-vdp` (base
`65073b15…`) và mở PR #72 theo phương án A. Sau phản hồi **BỊ CHẶN** của
HUB tại head `9bf9958`, các lỗi code đã được sửa ở `a57f90d` và có bằng
chứng CI mới: analyze+test PASS (`53034766323`, `53034766332`), build
web PASS (`53035016458`). Tuy vậy **agent không tự đánh dấu PASS cho
toàn nhiệm vụ**: nghe thử trên trình duyệt/thiết bị (gồm hồ sơ
`vi_VN-ngocngan3701`, Cache API/Network offline, hosting) vẫn **NOT
RUN**, 12 giọng laonama chưa bật và nghiệm thu native vẫn **BLOCKED**
như mục 4–5. Kính gửi HUB nghiệm thu lại và quyết định merge/rebase PR
#72 sang `origin/main`.
