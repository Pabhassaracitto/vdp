import '../piper/piper_tts_track_player.dart';
import 'track_player.dart';
import 'tts_track_player.dart';

/// Flutter Web: Piper opt-in (Cài đặt, mặc định tắt) bao ngoài giọng
/// trình duyệt SpeechSynthesis qua flutter_tts. Khi tắt/không chọn được
/// giọng/lỗi engine, player ủy quyền toàn bộ xuống TtsTrackPlayer như trước.
TrackPlayer createDefaultTrackPlayer() =>
    PiperTtsTrackPlayer(fallback: TtsTrackPlayer());
