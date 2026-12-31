// lib/features/audio/piper/create_piper_engine.dart
//
// Factory engine Piper theo nền tảng (cùng mẫu conditional import với
// `default_track_player.dart`): web dùng JS shim, native dùng adapter
// native (hiện BLOCKED — xem piper_native_engine.dart).

import 'piper_engine.dart';
import 'piper_web_engine.dart'
    if (dart.library.io) 'piper_native_engine.dart' as platform;

/// Engine Piper mặc định của nền tảng hiện tại.
PiperEngine createPiperEngine() => platform.createPlatformPiperEngine();

/// Locale thiết bị của nền tảng hiện tại cho bộ chọn giọng Piper.
List<String> piperDeviceLocales() => platform.piperDeviceLocales();
