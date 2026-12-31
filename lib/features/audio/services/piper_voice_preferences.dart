// lib/features/audio/services/piper_voice_preferences.dart
//
// Lưu lựa chọn Piper cục bộ (chưa có backend): bật/tắt engine opt-in và
// voiceId đã chọn theo từng ngôn ngữ nội dung. Theo khuôn
// WebTtsVoicePreferences: bộ nhớ trước, SharedPreferences best-effort,
// một mục hỏng không làm hỏng các mục còn lại.
//
// Mặc định TẮT: người dùng phải bật trong Cài đặt và (lần đầu) tải model
// ~28–63MB/giọng. Giọng hệ thống/trình duyệt vẫn là mặc định toàn cục.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../piper/piper_voice.dart';

class PiperVoicePreferences {
  PiperVoicePreferences({
    Future<SharedPreferences> Function()? getPreferences,
  }) : _getPreferences = getPreferences ?? SharedPreferences.getInstance;

  static final PiperVoicePreferences instance = PiperVoicePreferences();

  static const String enabledKey = 'vdp_audio_piper_enabled_v1';
  static const String voicesKey = 'vdp_audio_piper_voices_v1';

  final Future<SharedPreferences> Function() _getPreferences;

  bool? _enabledCache;
  Map<String, String>? _voicesCache;

  /// Engine Piper có được bật không (mặc định false).
  Future<bool> loadEnabled() async {
    final cached = _enabledCache;
    if (cached != null) return cached;
    try {
      final preferences = await _getPreferences();
      _enabledCache = preferences.getBool(enabledKey) ?? false;
    } catch (_) {
      _enabledCache = false;
    }
    return _enabledCache!;
  }

  Future<void> saveEnabled(bool enabled) async {
    _enabledCache = enabled;
    try {
      final preferences = await _getPreferences();
      await preferences.setBool(enabledKey, enabled);
    } catch (_) {
      // Best-effort: lựa chọn trong bộ nhớ vẫn áp dụng cho phiên này.
    }
  }

  /// voiceId đã chọn theo khóa ngôn ngữ rút gọn (`vi`, `en`).
  Future<Map<String, String>> loadVoiceIds() async {
    final cached = _voicesCache;
    if (cached != null) return Map.unmodifiable(cached);
    var selections = <String, String>{};
    try {
      final preferences = await _getPreferences();
      final stored = preferences.getString(voicesKey);
      if (stored != null && stored.isNotEmpty) {
        final decoded = jsonDecode(stored);
        if (decoded is Map) {
          for (final entry in decoded.entries) {
            final key = normalizePiperLanguage(entry.key.toString());
            final value = entry.value?.toString() ?? '';
            // Chỉ giữ voiceId còn tồn tại trong catalog — lựa chọn của
            // phiên bản cũ không được ép cho giọng đã bị loại bỏ.
            if (value.isNotEmpty &&
                PiperVoiceCatalog.voiceById(value) != null) {
              selections[key] = value;
            }
          }
        }
      }
    } catch (_) {
      selections = <String, String>{};
    }
    _voicesCache = selections;
    return Map.unmodifiable(selections);
  }

  Future<String?> voiceIdForLanguage(String languageCode) async {
    final selections = await loadVoiceIds();
    return selections[normalizePiperLanguage(languageCode)];
  }

  /// Lưu (hoặc xóa khi [voiceId] null) giọng cho một ngôn ngữ.
  Future<void> saveVoiceId(String languageCode, String? voiceId) async {
    final key = normalizePiperLanguage(languageCode);
    final selections = Map<String, String>.of(await loadVoiceIds());
    if (voiceId == null) {
      selections.remove(key);
    } else {
      selections[key] = voiceId;
    }
    _voicesCache = selections;
    try {
      final preferences = await _getPreferences();
      await preferences.setString(voicesKey, jsonEncode(selections));
    } catch (_) {
      // Best-effort như trên.
    }
  }

  /// Test/support hook: quên bộ nhớ đệm (không xóa dữ liệu đã lưu).
  void clearMemoryCache() {
    _enabledCache = null;
    _voicesCache = null;
  }
}
