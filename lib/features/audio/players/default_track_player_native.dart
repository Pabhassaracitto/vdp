import '../piper/piper_tts_track_player.dart';
import 'sherpa_tts_track_player.dart';
import 'track_player.dart';

/// Native builds: Piper boundary bao ngoài chuỗi Sherpa → system TTS.
/// Engine Piper native hiện BLOCKED (chưa có binding/model đã xác minh)
/// nên player luôn ủy quyền xuống SherpaTtsTrackPlayer như trước; khi
/// binding sẵn sàng chỉ cần thay adapter trong piper_native_engine.dart.
TrackPlayer createDefaultTrackPlayer() =>
    PiperTtsTrackPlayer(fallback: SherpaTtsTrackPlayer());
