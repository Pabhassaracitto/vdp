// lib/features/audio/piper/piper_native_engine.dart
//
// Adapter Piper cho native (Android/iOS/Windows/Linux/macOS).
//
// Trạng thái VDP-PIPER-001: **BLOCKED**. Repo chưa đóng gói binding
// sherpa-onnx (Flutter) cho PiPER model và chưa xác minh license/SHA-256/
// ABI của model native, nên adapter này chủ động báo không khả dụng;
// `PiperTtsTrackPlayer` tự rơi xuống Sherpa boundary hiện có rồi tới
// `flutter_tts` hệ thống — hành vi native không đổi so với trước nhiệm vụ.
//
// Khi HUB xác minh model + binding, adapter thật sẽ nằm tại đây và được
// đăng ký trong `create_piper_engine.dart` cho nhánh native, không cần
// đổi player/UI. Các bước & tiêu chí xác minh: `docs/piper-tts.md`.

import 'dart:io';

import 'piper_engine.dart';

/// Tạo engine Piper native. Hiện luôn là engine không khả dụng (BLOCKED).
PiperEngine createPlatformPiperEngine() => const UnavailablePiperEngine(
      'Piper native chưa khả dụng: chưa có binding sherpa-onnx/model '
      'đã xác minh (VDP-PIPER-001 BLOCKED, xem docs/piper-tts.md)',
    );

/// Locale hệ điều hành của thiết bị native (vd. `vi_VN`) cho bộ chọn giọng.
List<String> piperDeviceLocales() {
  final locale = Platform.localeName.trim();
  return locale.isEmpty ? const [] : [locale];
}
