// lib/features/audio/piper/piper_engine.dart
//
// Hợp đồng engine Piper thuần Dart — tầng dịch vụ nằm trên catalog và
// dưới audio lifecycle (`PiperTtsTrackPlayer`). Mỗi nền tảng cài đặt một
// adapter riêng cho interface này:
//
// * Web: `piper_web_engine.dart` (JS shim `web/piper/vdp_piper.js`:
//   ONNX Runtime Web + phonemizer, model qua Cache API).
// * Native (Android/iOS/Windows/Linux/macOS): `piper_native_engine.dart`
//   hiện trả "không khả dụng" vì chưa có binding sherpa-onnx đã xác minh
//   trong repo — player tự rơi xuống TTS hệ thống. Xem
//   `doc/audio_p2_model.md` và `docs/piper-tts.md` phần BLOCKED.

import 'dart:async';

import 'piper_voice.dart';

/// Giai đoạn tổng hợp đang diễn ra — để UI hiện loading/phát/lỗi (thư
/// VDP-PIPER-001) thay vì im lặng chờ.
enum PiperProgressPhase {
  /// Đang tải model `.onnx`/`.onnx.json` (chỉ lần đầu; sau đó từ Cache API).
  loadingModel,

  /// Model đã sẵn sàng, đang suy luận giọng nói.
  synthesizing,

  /// Đang phát âm thanh.
  playing,
}

/// Tiến độ một lượt tổng hợp của [PiperEngine.speak].
class PiperProgress {
  final PiperProgressPhase phase;

  /// Byte đã tải/sẵn sàng của file đang xét (0 khi không áp dụng).
  final int loaded;

  /// Tổng byte của file đang xét (0 = không rõ).
  final int total;

  /// `network` khi vừa tải từ mạng, `cache` khi lấy từ Cache API/bộ nhớ.
  final String source;

  const PiperProgress({
    required this.phase,
    this.loaded = 0,
    this.total = 0,
    this.source = '',
  });
}

/// Engine tổng hợp + phát Piper cho MỘT stream âm thanh duy nhất.
///
/// `speak` chỉ hoàn tất khi câu đó phát xong (hoặc bị [stop] cắt ngang).
/// Gọi [speak] lần mới phải dừng lần cũ (một audio stream — thư
/// VDP-PIPER-001), [PiperTtsTrackPlayer] bảo đảm việc này bằng token
/// thế hệ, còn adapter web tự dừng phần tử `<audio>` trước khi phát mới.
abstract class PiperEngine {
  /// Engine có dùng được trên thiết bị/trình duyệt này không (WASM,
  /// Cache API...), tách riêng khỏi [PiperVoice.webEnabled].
  Future<bool> isAvailable();

  /// Tiến độ lượt tổng hợp/phát gần nhất.
  Stream<PiperProgress> get progress;

  /// Tổng hợp [text] bằng [voice] ở [speed] (1.0 = tốc độ model gốc) và
  /// phát ra loa; hoàn tất khi phát xong. Ném lỗi khi engine không khả
  /// dụng hoặc tải model/suy luận thất bại — player sẽ fallback.
  Future<void> speak(
    String text,
    PiperVoice voice, {
    required double speed,
    int speakerId = 0,
    void Function(PiperProgress progress)? onProgress,
  });

  /// Tạm dừng phần đang phát (giữ chỗ trong cùng lượt speak).
  Future<void> pause();

  /// Phát tiếp sau [pause].
  Future<void> resume();

  /// Dừng hẳn lượt đang phát và giải phóng tài nguyên âm thanh của nó
  /// (web: `URL.revokeObjectURL`).
  Future<void> stop();

  /// Đặt âm lượng 0.0–1.0 cho stream Piper.
  Future<void> setVolume(double volume);

  Future<void> dispose();
}

/// Đánh dấu lượt speak bị cắt ngang có chủ đích (stop/câu mới) để player
/// phân biệt với lỗi engine thật mà không fallback sai thời điểm.
class PiperInterruptedException implements Exception {
  const PiperInterruptedException();
  @override
  String toString() => 'Piper speak interrupted';
}

/// Engine không khả dụng — dùng trên native và làm mặc định an toàn khi
/// JS shim không nạp được trên web.
class UnavailablePiperEngine implements PiperEngine {
  final String reason;

  const UnavailablePiperEngine([
    this.reason = 'Piper engine không khả dụng trên nền tảng này',
  ]);

  @override
  Future<bool> isAvailable() async => false;

  @override
  Stream<PiperProgress> get progress => const Stream<PiperProgress>.empty();

  @override
  Future<void> speak(
    String text,
    PiperVoice voice, {
    required double speed,
    int speakerId = 0,
    void Function(PiperProgress progress)? onProgress,
  }) =>
      Future.error(StateError(reason));

  @override
  Future<void> pause() async {}

  @override
  Future<void> resume() async {}

  @override
  Future<void> stop() async {}

  @override
  Future<void> setVolume(double volume) async {}

  @override
  Future<void> dispose() async {}
}
