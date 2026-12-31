# VDP | Piper TTS — giọng neural chạy trên máy (VDP-PIPER-001)

## Thư nhiệm vụ đã nhận

Trang Notion **“VDP — THƯ VDP-PIPER-001”** (HUB VDP → Agent Piper, 2026-12-17):
VDP cần Piper TTS client-side trên web tĩnh và các native target, không backend
sinh giọng, voice picker có nhiều giọng — đặc biệt nhiều giọng Việt.

Phản hồi bắt buộc *trước* khi sửa (theo thư) đã được agent gửi ở đầu phiên làm
việc: branch Arena, base đã xác nhận, dirty work, phạm vi đã đọc, rủi ro/câu hỏi
và xác nhận chỉ nhận việc này. Biên bản nghiệm thu khi hoàn tất nằm ở
[`doc/vdp_piper_001_acceptance.md`](../doc/vdp_piper_001_acceptance.md) — tài
liệu đó ghi rõ mục nào có bằng chứng, mục nào **BLOCKED/NOT RUN**; agent không
tự đánh dấu PASS và không tự merge/release.

## Kiến trúc (tách đúng 4 lớp như thư yêu cầu)

| Lớp | File | Vai trò |
|---|---|---|
| Catalog/config | `lib/features/audio/piper/piper_voice.dart` | Danh sách giọng: voiceId, speaker, ngôn ngữ, chất lượng, nguồn model, md5/kích thước, trạng thái xác minh, cờ bật trên web |
| Chọn giọng | `lib/features/audio/piper/piper_voice_selection.dart` | Chuỗi textLang → phát hiện ký tự → locale thiết bị → fallback; hàng rào chống đọc nhầm ngôn ngữ |
| Service + lifecycle | `lib/features/audio/piper/piper_engine.dart`, `piper_tts_track_player.dart` | Hợp đồng engine (một audio stream, progress loading/synthesizing/playing) và `TrackPlayer` bọc ngoài player hệ thống |
| Adapter từng nền tảng | `piper_web_engine.dart` (web), `piper_native_engine.dart` (native), `create_piper_engine.dart` (factory) | Web dùng JS shim; native hiện BLOCKED nên luôn ủy quyền hệ thống |

UI: mục **Cài đặt → Giọng Piper** (`piper_voice_settings_section.dart`) — bật/tắt
opt-in (mặc định **tắt**), chọn giọng theo ngôn ngữ, nút Nghe thử kèm tiến độ
tải model. Lưu lựa chọn ở `piper_voice_preferences.dart` (SharedPreferences,
giống mẫu `WebTtsVoicePreferences`).

## Web tĩnh (GitHub Pages / Cloudflare Pages / localhost)

Engine thật nằm ở `web/piper/vdp_piper.js`, nạp qua thẻ module trong
`web/index.html` và chỉ **đăng ký** `window.VdpPiper` — thư viện/model không tự
tải khi mở app.

1. **Chỉ tải khi bấm nghe lần đầu**: `fetchThroughCache()` kiểm tra Cache API
   trước; miss mới fetch rồi ghi `cache.put()` trước khi suy luận. Model
   (`.onnx`/`.onnx.json`) nằm ở `vdp-piper-models-v1`; runtime Piper đã ghim
   phiên bản (module ORT, file wasm ORT, glue + wasm + data của phonemize)
   nằm ở `vdp-piper-runtime-v1` và được import/phát từ Blob URL dựng từ
   cache. Lần sau/offline lấy từ cache — tab Network không còn request
   model/runtime. Kiểm chứng bằng DevTools → Application → Cache Storage
   (xem checklist trong biên bản nghiệm thu; sandbox phát triển chưa có
   trình duyệt nên mục DevTools này là **NOT RUN** ở đây).
2. **Suy luận tại máy**: ONNX Runtime Web `1.18.0` (`dist/esm/ort.wasm.min.js`,
   ghim single-thread + non-SIMD nên chỉ dùng một file `ort-wasm.wasm` xác
   định) + piper-phonemize WASM của `@mintplex-labs/piper-tts-web@1.0.5`
   (chunk glue ghim đúng phiên bản) với file `piper_phonemize.wasm`/`.data`
   của `@diffusionstudio/piper-wasm@1.0.0` (scope npm đúng là
   `@diffusionstudio`, không có dấu `-`). Thuật toán phonemize → `input_ids` →
   `scales` (+`sid` khi model đa speaker) → PCM → WAV theo định dạng Piper.
   CDN chỉ phân phối file thư viện tĩnh đã ghim ở lần tải đầu (sau đó nằm
   trong Cache API runtime) — **âm thanh sinh tại trình duyệt**, không có
   backend/API bên thứ ba sinh giọng.
   - Lưu ý khác biệt có chủ đích: `@mintplex-labs/piper-tts-web` mặc định lưu
     model vào OPFS; thư VDP-PIPER-001 yêu cầu **Cache API** nên VDP tự giữ
     tầng lưu này và chỉ dùng lại phần phonemize/WASM của hệ sinh thái đó.
   - Tên file chunk của phonemize (`piper-o91UDS6e.js`) là tên theo bản đóng
     gói 1.0.5 đã kiểm tra bằng npm. Khi nâng thư viện phải đối chiếu lại.
3. **Một audio stream**: shim giữ đúng một phần tử `<Audio>`; `speak()` mới
   dừng lượt cũ (`stopAudioInternal`), `URL.revokeObjectURL()` chạy khi phát
   xong/dừng/lỗi. Dart `PiperTtsTrackPlayer` giữ token thế hệ — câu mới làm
   câu cũ vô hiệu; Phát/Tạm dừng/Dừng nối xuống engine; tạm dừng không phát
   lại câu.
4. **COOP/COEP**: shim đặt `env.wasm.numThreads = 1` (single-thread) và
   `env.wasm.simd = false` chủ động vì GitHub Pages không đặt được header
   COOP/COEP và để chỉ dùng một file wasm xác định lấy từ Cache API. Đánh
   đổi: chậm hơn multithread/SIMD nhưng chạy được đồng đều trên GitHub
   Pages, Cloudflare Pages và `localhost`. Nếu sau này hosting đặt được
   COOP/COEP thì mới cân nhắc tăng số luồng kèm benchmark (và phải cache
   thêm biến thể wasm tương ứng).
5. **Secure context**: Cache API + WASM cần HTTPS hoặc `localhost` — đúng các
   môi trường thư nêu tên.
6. Load model báo tiến độ qua `PiperProgress` (loading-model/synthesizing/
   playing, gồm nguồn `network`/`cache`) để Cài đặt hiển thị phần trăm tải và
   trạng thái phát/lỗi mạng.

## Chọn giọng — không đọc nhầm ngôn ngữ

`resolvePiperVoice()` theo đúng chuỗi thư: **textLang → phát hiện ký tự →
navigator.languages/language (web) hoặc locale native → fallback tương thích**.
Ứng viên theo textLang được xét trước; phát hiện ký tự là hàng rào ngay sau
đó khi hệ chữ rõ ràng xung đột với textLang.

Điểm bảo vệ cốt lõi: khi phát hiện hệ chữ rõ ràng (Hán/Kana/Hangul/Ả Rập/
Devanagari/Myanmar/Thái/dấu tiếng Việt đặc trưng) thì *chỉ* giọng Piper cùng
ngôn ngữ mới được chọn; không có giọng Piper cho ngôn ngữ đó thì trả `null` để
TTS hệ thống đọc đúng ngôn ngữ (vd. nội dung `zh` không bao giờ bị đọc bằng
giọng Việt). Chữ Latinh không dấu là mơ hồ nên phát hiện ký tự trả null và
textLang/locale quyết định. Lựa chọn đã lưu của người dùng chỉ được tôn trọng
khi giọng đó còn trong catalog và đang bật được.

Giọng được chọn **theo từng cue** trong `PiperTtsTrackPlayer`: cue đầu chỉ
quyết định track bắt đầu bằng Piper hay hệ thống; mỗi cue sau được xét lại
với văn bản của chính cue đó. Cue đổi sang hệ chữ không có giọng Piper an
toàn sẽ rơi xuống TTS hệ thống từ đúng cue đó, không bị đọc tiếp bằng giọng
của cue trước.

Lưu ý phạm vi: giọng Piper đọc cả cue theo giọng nội dung, gồm span Pāli viết
Latinh trong cùng cue. Muốn Pāli bằng giọng Pāli riêng (như TTS hệ thống
hi-IN → en-US) thì tắt Piper cho phiên nghe đó.

## Catalog giọng — trạng thái xác minh

Chỉ 5 giọng upstream chính thức (metadata `voices.json` của kho piper-voices,
đã trích md5/kích thước khi triển khai) được bật trên web:

| voiceId | speaker | Chất lượng | Nguồn model | Kích thước .onnx | Trạng thái |
|---|---|---|---|---|---|
| `vi_VN-vais1000-medium` | vais1000 | medium | piper-voices (HF `diffusionstudio/piper-voices`) | 63,201,294 B | Bật trên web; **chưa nghe thử nghiệm thu** |
| `vi_VN-25hours_single-low` | 25hours_single | low | piper-voices | 63,104,526 B | Bật trên web; chưa nghe thử |
| `vi_VN-vivos-x_low` | vivos (65 speaker, sid mặc định 0) | x_low | piper-voices | 27,789,413 B | Bật trên web; chưa nghe thử |
| `en_US-amy-medium` | amy | medium | piper-voices | 63,201,294 B | Bật trên web; chưa nghe thử |
| `en_US-lessac-medium` | lessac | medium | piper-voices | 63,201,294 B | Bật trên web; chưa nghe thử |

12 giọng cộng đồng `laonama/viet-pipertts` theo thư (`vi_VN-adam1`,
`vi_VN-calmwoman3688`, `vi_VN-kinhphat`, `vi_VN-maiphuong`, `vi_VN-manhdung`,
`vi_VN-minhthu`, `vi_VN-mytam2`, `vi_VN-ngochuyen`, `vi_VN-ngochuyennew`,
`vi_VN-ngocngan3701`, `vi_VN-vunga`, `vi_VN-yannew`) được liệt kê **đủ** trong
catalog và trên picker nhưng `webEnabled = false`: chưa đối chiếu URL model/
license/model card và chưa nghe thử, nên không phát và không tự suy ra tên
hiển thị/giới tính từ token speaker.

Riêng `vi_VN-ngocngan3701` (speaker `ngocngan3701`) là ứng viên cho nhãn
“Ngọc Ngạn” theo thư: nhãn này **chưa xác minh**. Phải đối chiếu model
card/nguồn và nghe thử trực tiếp trước khi gán tên hiển thị; catalog hiện chỉ
hiện mã kỹ thuật.

License: model upstream phải đối chiếu theo từng `MODEL_CARD`/trang nguồn
trước khi phân phối lại; VDP không đóng gói model trong repo, chỉ tải lúc chạy
theo lựa chọn người dùng và ghi md5 để đối chiếu toàn vẹn.

## Native (Android/iOS/Windows/Linux; macOS) — BLOCKED

Thư cho phép triển khai các native target hiện có. Repo có thư mục dự án
Android/iOS/Windows/Linux/macOS và workflow build macOS, nhưng adapter native
trong `piper_native_engine.dart` hiện **không khả dụng** vì:

- chưa có binding sherpa-onnx (Flutter) đã chọn và kiểm chứng API/ABI trong
  repo (sandbox không truy cập được pub.dev để lấy package);
- chưa xác minh license + SHA-256 + ABI (Android arm64, iOS, Windows DLL,
  Linux .so) của model Piper native — cùng hàng rào đã ghi ở
  `doc/audio_p2_model.md` cho Sherpa.

Hệ quả hành vi: native không đổi — `PiperTtsTrackPlayer` ủy quyền xuống
`SherpaTtsTrackPlayer` → `flutter_tts` hệ thống; mục Cài đặt Piper trên native
hiện thông báo BLOCKED thay vì hứa tính năng.

Đường mở khóa (không cần đổi player/UI): xác minh model Piper (upstream/laonama
sau kiểm chứng) + binding sherpa-onnx theo ABI từng nền tảng, ghi vào
`doc/audio_p2_model.md` (URL, license, SHA-256, kết quả nghe thử vi/Pāli), rồi
implement `SherpaTtsBackend`-tương đương trong `piper_native_engine.dart`.

## Kiểm thử

```bash
flutter test test/piper_voice_catalog_test.dart test/piper_voice_selection_test.dart test/piper_tts_track_player_test.dart
flutter analyze --no-fatal-infos --no-fatal-warnings
flutter build web --release --base-href /vdp/
node --check web/piper/vdp_piper.js   # cú pháp JS (bản sao .mjs nếu cần)
```

Kiểm thủ công bắt buộc trước khi HUB nghiệm thu PASS: bật Piper ở lần đầu
(kiểm tra Network có request `.onnx` + Cache Storage có cả
`vdp-piper-models-v1` và `vdp-piper-runtime-v1`), phát lần hai/offline
(Network không có request model/runtime), nghe thử từng voiceId và xử lý riêng
hồ sơ `vi_VN-ngocngan3701`. Kết quả các bước này trong phiên triển khai được ghi
trung thực ở biên bản — mục nào chưa chạy ghi BLOCKED/NOT RUN kèm lệnh và exit
code, không suy diễn thành đạt.
