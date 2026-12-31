// lib/features/audio/piper/piper_tts_track_player.dart
//
// TrackPlayer chạy bằng Piper khi người dùng bật opt-in trong Cài đặt và
// chọn được giọng cho ngôn ngữ nội dung; ngược lại ủy quyền toàn bộ cho
// player hệ thống hiện có (`TtsTrackPlayer` trên web/trên native qua
// `SherpaTtsTrackPlayer`). Đây là cùng khuôn fallback của
// `SherpaTtsTrackPlayer` (P2) để UI/provider/playlist không đổi.
//
// Audio lifecycle theo thư VDP-PIPER-001:
// * Một stream duy nhất: token thế hệ vô hiệu vòng cũ; câu mới/cue mới
//   luôn dừng lượt phát trước trong engine (adapter web tự `stop()`).
// * Phát/Tạm dừng/Dừng qua engine; tạm dừng giữ nguyên lượt speak đang
//   chờ trong JS, phát tiếp nối lại đúng chỗ đó.
// * Lỗi engine (mất mạng khi tải model lần đầu, WASM hỏng...) → rơi
//   xuống player hệ thống từ đúng cue đang lỗi, không crash app.

import 'dart:async';

import '../models/audio_track.dart';
import '../players/track_player.dart';
import '../players/tts_track_player.dart';
import '../services/piper_voice_preferences.dart';
import 'create_piper_engine.dart';
import 'piper_engine.dart';
import 'piper_voice.dart';
import 'piper_voice_selection.dart';

/// Hàm lấy locale thiết bị (web: navigator.languages, native: locale hệ
/// điều hành) — do factory nền tảng cung cấp để file này thuần Dart.
typedef PiperDeviceLocalesProvider = List<String> Function();

class PiperTtsTrackPlayer implements TrackPlayer, VolumeControllable {
  PiperTtsTrackPlayer({
    PiperEngine? engine,
    TrackPlayer? fallback,
    PiperVoicePreferences? preferences,
    PiperDeviceLocalesProvider? deviceLocales,
  })  : _engine = engine ?? createPiperEngine(),
        _fallback = fallback,
        _preferences = preferences ?? PiperVoicePreferences.instance,
        _deviceLocales = deviceLocales ?? piperDeviceLocales {
    // Như SherpaTtsTrackPlayer (bug V1.9.2): fallback được tiêm sẵn phải
    // nối sự kiện ngay, nếu không provider không bao giờ nhận
    // cueStarted/completed và không tự chuyển mục.
    final injected = _fallback;
    if (injected != null) _listenToFallback(injected);
  }

  final PiperEngine _engine;
  final PiperVoicePreferences _preferences;
  final PiperDeviceLocalesProvider _deviceLocales;

  TrackPlayer? _fallback;
  StreamSubscription<TrackPlayerEvent>? _fallbackEventSub;

  final StreamController<TrackPlayerEvent> _events =
      StreamController<TrackPlayerEvent>.broadcast();

  List<AudioCue> _cues = const [];
  String _locale = 'vi';
  Map<String, String> _preferredVoiceIds = const {};
  PiperVoice? _voice;
  bool _usePiper = false;
  bool _paused = false;
  double _speed = 1.0;
  double? _volume;
  int _run = 0;
  int _cue = 0;

  /// Lượt `speak` đang chạy của engine (để pause/resume không phát lại câu).
  Future<void>? _speaking;

  @override
  Stream<TrackPlayerEvent> get events => _events.stream;

  /// Đang thực sự phát bằng Piper (khác với đã bật trong Cài đặt).
  bool get usingPiper => _usePiper;

  /// Giọng Piper đã chọn cho track hiện tại (null khi dùng hệ thống).
  PiperVoice? get activeVoice => _voice;

  /// Tiến độ tổng hợp/phát của engine (loading model/synthesizing/playing).
  Stream<PiperProgress> get synthesisProgress => _engine.progress;

  TrackPlayer get _fallbackPlayer {
    final existing = _fallback;
    if (existing != null) return existing;
    final created = TtsTrackPlayer();
    _fallback = created;
    _listenToFallback(created);
    return created;
  }

  void _listenToFallback(TrackPlayer fallback) {
    unawaited(_fallbackEventSub?.cancel());
    _fallbackEventSub = fallback.events.listen(_events.add);
  }

  @override
  Future<void> load({
    required List<AudioCue> cues,
    required String contentLocaleTag,
  }) async {
    await _stopEngineOnly();
    _cues = List.unmodifiable(cues);
    _locale = contentLocaleTag;
    _cue = 0;
    _paused = false;
    _voice = null;
    _preferredVoiceIds = const {};
    _usePiper = false;

    var usePiper = false;
    if (await _preferences.loadEnabled()) {
      _preferredVoiceIds = await _preferences.loadVoiceIds();
      try {
        usePiper = await _engine.isAvailable();
      } catch (_) {
        usePiper = false;
      }
    }
    if (usePiper) {
      // Chỉ dùng cue không rỗng đầu tiên để quyết định track có bắt đầu
      // bằng Piper hay ủy quyền hệ thống ngay từ load. Giọng cho từng
      // cue được chọn lại trong _runLoop — không giữ một giọng duy nhất
      // cho cả track khi cue đổi ngôn ngữ/hệ chữ.
      String? firstText;
      for (final cue in cues) {
        final plain = cue.plainText.trim();
        if (plain.isNotEmpty) {
          firstText = plain;
          break;
        }
      }
      final resolved = resolvePiperVoice(
        contentLocaleTag: contentLocaleTag,
        text: firstText,
        deviceLocales: _deviceLocales(),
        preferredVoiceIdByLanguage: _preferredVoiceIds,
      );
      if (resolved != null) {
        _voice = resolved;
        usePiper = true;
      } else {
        usePiper = false;
      }
    }
    _usePiper = usePiper;
    if (!_usePiper) {
      await _fallbackPlayer.load(
        cues: cues,
        contentLocaleTag: contentLocaleTag,
      );
    }
  }

  @override
  Future<void> play() async {
    if (_cues.isEmpty) return;
    if (!_usePiper) {
      await _fallbackPlayer.play();
      return;
    }
    if (_paused && _speaking != null) {
      _paused = false;
      await _engine.resume();
      return; // vòng _runLoop vẫn đang chờ lượt speak đó
    }
    if (_cue >= _cues.length) _cue = 0;
    final token = ++_run;
    unawaited(_runLoop(token));
  }

  Future<void> _runLoop(int token) async {
    for (var i = _cue; i < _cues.length; i++) {
      if (token != _run) return;
      _cue = i;
      _events.add(
        TrackPlayerEvent(TrackPlayerEventType.cueStarted, cueIndex: i),
      );
      final text = _cues[i].plainText.trim();
      if (text.isEmpty) continue;

      // Chọn giọng theo TỪNG cue: cue sau đổi hệ chữ/ngôn ngữ thì dùng
      // giọng phù hợp với cue đó, không giữ giọng của cue đầu cả track.
      // Không có giọng Piper an toàn cho cue này → hệ thống đọc tiếp từ
      // đúng cue này thay vì ép giọng cũ.
      final voice = resolvePiperVoice(
        contentLocaleTag: _locale,
        text: text,
        deviceLocales: _deviceLocales(),
        preferredVoiceIdByLanguage: _preferredVoiceIds,
      );
      if (voice == null) {
        await _fallbackFromCue(i);
        return;
      }
      _voice = voice;

      Future<void>? speaking;
      try {
        speaking = _engine.speak(text, voice, speed: _speed);
        _speaking = speaking;
        await speaking;
      } on PiperInterruptedException {
        return; // stop/seek có chủ đích — vòng mới (nếu có) tự chạy
      } catch (_) {
        if (token != _run) return;
        // Engine Piper lỗi giữa chừng: hệ thống đọc tiếp từ cue này.
        await _fallbackFromCue(i);
        return;
      } finally {
        if (identical(_speaking, speaking)) _speaking = null;
      }
      if (token != _run) return;
    }
    if (token == _run && _cues.isNotEmpty) {
      _events.add(
        TrackPlayerEvent(
          TrackPlayerEventType.completed,
          cueIndex: _cues.length - 1,
        ),
      );
    }
  }

  /// Rơi xuống player hệ thống và đọc tiếp từ đúng cue [cueIndex].
  Future<void> _fallbackFromCue(int cueIndex) async {
    _usePiper = false;
    _speaking = null;
    await _fallbackPlayer.load(
      cues: _cues,
      contentLocaleTag: _locale,
    );
    await _fallbackPlayer.seekCue(cueIndex);
    await _fallbackPlayer.play();
  }

  @override
  Future<void> pause() async {
    if (!_usePiper) {
      final fallback = _fallback;
      if (fallback != null) await fallback.pause();
      return;
    }
    _paused = true;
    await _engine.pause();
  }

  @override
  Future<void> stop() async {
    _cue = 0;
    _paused = false;
    if (!_usePiper) {
      final fallback = _fallback;
      if (fallback != null) await fallback.stop();
      return;
    }
    await _stopEngineOnly();
  }

  Future<void> _stopEngineOnly() async {
    _run++;
    _speaking = null;
    await _engine.stop();
  }

  @override
  Future<void> setSpeed(double speed) async {
    _speed = speed;
    if (!_usePiper) {
      final fallback = _fallback;
      if (fallback != null) await fallback.setSpeed(speed);
    }
  }

  @override
  Future<void> setVolume(double volume) async {
    _volume = volume;
    if (!_usePiper) {
      final fallback = _fallback;
      if (fallback != null && fallback is VolumeControllable) {
        // Cast tường minh như SherpaTtsTrackPlayer: promotion qua `is`
        // không đủ để analyzer thấy setVolume trên TrackPlayer.
        await (fallback as VolumeControllable).setVolume(volume);
      }
      return;
    }
    await _engine.setVolume(volume);
  }

  /// Âm lượng đã đặt gần nhất (engine web áp dụng khi phát câu kế).
  double? get volume => _volume;

  @override
  Future<void> seekCue(int cueIndex) async {
    if (_cues.isEmpty) return;
    _cue = cueIndex.clamp(0, _cues.length - 1).toInt();
    _paused = false;
    if (!_usePiper) {
      await _fallbackPlayer.seekCue(_cue);
      return;
    }
    await _stopEngineOnly();
  }

  @override
  Future<void> dispose() async {
    await _stopEngineOnly();
    await _fallbackEventSub?.cancel();
    await _engine.dispose();
    final fallback = _fallback;
    if (fallback != null) await fallback.dispose();
    if (!_events.isClosed) await _events.close();
  }
}
