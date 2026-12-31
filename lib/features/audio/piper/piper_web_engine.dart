// lib/features/audio/piper/piper_web_engine.dart
//
// Adapter Piper cho Flutter Web — chỉ được biên dịch ở nhánh web
// (conditional import trong create_piper_engine.dart).
//
// Engine thật nằm ở `web/piper/vdp_piper.js` (nạp qua thẻ script module
// trong web/index.html): ONNX Runtime Web + piper-phonemize WASM chạy
// hoàn toàn trong trình duyệt, model tải lần đầu vào Cache API. File này
// chỉ là cầu nối typed `window.VdpPiper`, không chứa logic suy luận.
//
// Nếu shim không nạp được (mạng/CDN chặn, trình duyệt cũ), engine báo
// không khả dụng để `PiperTtsTrackPlayer` rơi xuống giọng trình duyệt.

import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'piper_engine.dart';
import 'piper_voice.dart';

/// Cầu nối tới object JS `window.VdpPiper` do vdp_piper.js đăng ký.
extension type _VdpPiper(JSObject _) implements JSObject {
  external JSPromise<JSBoolean> isAvailable();
  external JSPromise<JSBoolean> speak(
    JSObject request,
    JSFunction onProgress,
  );
  external JSPromise<JSAny?> pause();
  external JSPromise<JSAny?> resume();
  external JSPromise<JSAny?> stop();
  external JSPromise<JSAny?> setVolume(double volume);
}

@JS('VdpPiper')
external _VdpPiper get _vdpPiper;

PiperProgress _progressFromJs(String phase, double loaded, double total, String source) {
  return PiperProgress(
    phase: switch (phase) {
      'loading-model' => PiperProgressPhase.loadingModel,
      'playing' => PiperProgressPhase.playing,
      _ => PiperProgressPhase.synthesizing,
    },
    loaded: loaded.round(),
    total: total.round(),
    source: source,
  );
}

/// Engine Piper web qua JS shim.
class WebPiperEngine implements PiperEngine {
  WebPiperEngine();

  final StreamController<PiperProgress> _progress =
      StreamController<PiperProgress>.broadcast();

  bool _shimReachable() {
    try {
      // Shim vắng mặt (script không nạp được) → coi như không khả dụng
      // thay vì crash (precedent: mọi lỗi engine trong app đều fallback
      // im lặng, xem SherpaTtsTrackPlayer).
      return globalContext
          .getProperty('VdpPiper'.toJS)
          .isDefinedAndNotNull;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> isAvailable() async {
    if (!_shimReachable()) return false;
    try {
      return (await _vdpPiper.isAvailable().toDart).toDart;
    } catch (_) {
      return false;
    }
  }

  @override
  Stream<PiperProgress> get progress => _progress.stream;

  @override
  Future<void> speak(
    String text,
    PiperVoice voice, {
    required double speed,
    int speakerId = 0,
    void Function(PiperProgress progress)? onProgress,
  }) async {
    final modelUrl = voice.modelUrl;
    final configUrl = voice.configUrl;
    if (modelUrl == null || configUrl == null) {
      throw StateError(
          'Giọng ${voice.voiceId} chưa có URL model đã xác minh — không phát Piper.');
    }
    if (!_shimReachable()) {
      throw StateError('VDP Piper web shim không nạp được (web/piper/vdp_piper.js).');
    }

    final request = <String, Object?>{
      'text': text,
      'voiceId': voice.voiceId,
      'modelUrl': modelUrl,
      'configUrl': configUrl,
      'speed': speed,
      'speakerId': speakerId,
    }.jsify()! as JSObject;

    final JSFunction progressCallback = (
      String phase,
      double loaded,
      double total,
      String source,
    ) {
      final progress = _progressFromJs(phase, loaded, total, source);
      if (!_progress.isClosed) _progress.add(progress);
      onProgress?.call(progress);
    }.toJS;

    final JSPromise<JSBoolean> promise;
    try {
      promise = _vdpPiper.speak(request, progressCallback);
    } catch (e) {
      throw StateError('Không gọi được VDP Piper shim: $e');
    }
    final finished = await promise.toDart;
    if (!finished.toDart) {
      // Bị stop()/pause-token từ player cắt ngang — không phải lỗi engine.
      throw const PiperInterruptedException();
    }
  }

  @override
  Future<void> pause() async {
    try {
      await _vdpPiper.pause().toDart;
    } catch (_) {}
  }

  @override
  Future<void> resume() async {
    try {
      await _vdpPiper.resume().toDart;
    } catch (_) {}
  }

  @override
  Future<void> stop() async {
    try {
      await _vdpPiper.stop().toDart;
    } catch (_) {}
  }

  @override
  Future<void> setVolume(double volume) async {
    try {
      await _vdpPiper.setVolume(volume).toDart;
    } catch (_) {}
  }

  @override
  Future<void> dispose() async {
    await stop();
    if (!_progress.isClosed) await _progress.close();
  }
}

/// Tạo engine Piper cho web.
PiperEngine createPlatformPiperEngine() => WebPiperEngine();

/// `navigator.languages` (phương án dự phòng `navigator.language`) cho bộ
/// chọn giọng — chỉ chạy trên web.
List<String> piperDeviceLocales() {
  try {
    final navigator =
        globalContext.getProperty('navigator'.toJS) as JSObject?;
    if (navigator == null) return const [];
    final languages = navigator.getProperty<JSAny?>('languages'.toJS);
    if (languages is JSArray<JSString>) {
      final locales = <String>[
        for (var i = 0; i < languages.length; i++) languages[i].toDart,
      ];
      if (locales.isNotEmpty) return locales;
    }
    final language = navigator.getProperty<JSAny?>('language'.toJS);
    if (language is JSString) {
      final value = language.toDart;
      return value.isEmpty ? const [] : [value];
    }
  } catch (_) {}
  return const [];
}
