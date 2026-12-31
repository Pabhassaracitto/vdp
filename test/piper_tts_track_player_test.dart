// test/piper_tts_track_player_test.dart
//
// VDP-PIPER-001: audio lifecycle của PiperTtsTrackPlayer — tắt thì ủy
// quyền hệ thống, bật thì một stream theo cue, lỗi engine thì fallback
// từ đúng cue, stop cắt lượt đang phát.

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vdp_app/features/audio/models/audio_track.dart';
import 'package:vdp_app/features/audio/piper/piper_engine.dart';
import 'package:vdp_app/features/audio/piper/piper_tts_track_player.dart';
import 'package:vdp_app/features/audio/piper/piper_voice.dart';
import 'package:vdp_app/features/audio/players/track_player.dart';
import 'package:vdp_app/features/audio/services/piper_voice_preferences.dart';

class _FakePiperEngine implements PiperEngine {
  final spoken = <String>[];
  bool available = true;
  Object? speakError;
  Completer<void>? gate;
  int stopCount = 0;
  int pauseCount = 0;
  int resumeCount = 0;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Stream<PiperProgress> get progress => const Stream<PiperProgress>.empty();

  @override
  Future<void> speak(
    String text,
    PiperVoice voice, {
    required double speed,
    int speakerId = 0,
    void Function(PiperProgress progress)? onProgress,
  }) async {
    final error = speakError;
    if (error != null) throw error;
    spoken.add('${voice.voiceId}:$text');
    final blocker = gate;
    if (blocker != null) await blocker.future;
  }

  @override
  Future<void> pause() async => pauseCount++;

  @override
  Future<void> resume() async => resumeCount++;

  @override
  Future<void> stop() async => stopCount++;

  @override
  Future<void> setVolume(double volume) async {}

  @override
  Future<void> dispose() async {}
}

class _FakeTrackPlayer implements TrackPlayer {
  final List<String> log = [];
  final StreamController<TrackPlayerEvent> _controller =
      StreamController<TrackPlayerEvent>.broadcast();

  void emit(TrackPlayerEvent event) => _controller.add(event);

  @override
  Stream<TrackPlayerEvent> get events => _controller.stream;

  @override
  Future<void> load({
    required List<AudioCue> cues,
    required String contentLocaleTag,
  }) async =>
      log.add('load:${cues.length}:$contentLocaleTag');

  @override
  Future<void> play() async => log.add('play');

  @override
  Future<void> pause() async => log.add('pause');

  @override
  Future<void> stop() async => log.add('stop');

  @override
  Future<void> setSpeed(double speed) async => log.add('speed:$speed');

  @override
  Future<void> seekCue(int cueIndex) async => log.add('seek:$cueIndex');

  @override
  Future<void> dispose() async {}
}

List<AudioCue> _cues() => [
      const AudioCue(spans: [CueSpan('Câu một bằng tiếng Việt có dấu.')]),
      const AudioCue(spans: [CueSpan('Câu hai cũng tiếng Việt.')]),
    ];

Future<PiperTtsTrackPlayer> _player(
  _FakePiperEngine engine,
  _FakeTrackPlayer fallback, {
  required bool enabled,
}) async {
  SharedPreferences.setMockInitialValues({
    PiperVoicePreferences.enabledKey: enabled,
  });
  final player = PiperTtsTrackPlayer(
    engine: engine,
    fallback: fallback,
    preferences: PiperVoicePreferences(),
    deviceLocales: () => const ['vi-VN'],
  );
  await player.load(cues: _cues(), contentLocaleTag: 'vi');
  return player;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('mặc định tắt: ủy quyền toàn bộ cho player hệ thống', () async {
    final engine = _FakePiperEngine();
    final fallback = _FakeTrackPlayer();
    final player = await _player(engine, fallback, enabled: false);

    expect(player.usingPiper, isFalse);
    expect(fallback.log, contains('load:2:vi'));

    await player.play();
    expect(engine.spoken, isEmpty);
    expect(fallback.log, contains('play'));
    await player.dispose();
  });

  test('bật: phát từng cue bằng Piper và bắn cueStarted/completed', () async {
    final engine = _FakePiperEngine();
    final fallback = _FakeTrackPlayer();
    final player = await _player(engine, fallback, enabled: true);

    expect(player.usingPiper, isTrue);
    expect(player.activeVoice?.voiceId, 'vi_VN-vais1000-medium');
    expect(fallback.log, isEmpty);

    final events = <TrackPlayerEvent>[];
    final subscription = player.events.listen(events.add);
    await player.play();
    await pumpEventQueue();

    expect(
      engine.spoken.map((entry) => entry.split(':').skip(1).join(':')),
      _cues().map((cue) => cue.plainText).toList(),
    );
    expect(events.map((e) => e.type), [
      TrackPlayerEventType.cueStarted,
      TrackPlayerEventType.cueStarted,
      TrackPlayerEventType.completed,
    ]);
    await subscription.cancel();
    await player.dispose();
  });

  test('lỗi engine giữa chừng: fallback đọc tiếp từ cue đang lỗi', () async {
    final engine = _FakePiperEngine()..speakError = StateError('mạng lỗi');
    final fallback = _FakeTrackPlayer();
    final player = await _player(engine, fallback, enabled: true);

    await player.play();
    await pumpEventQueue();

    expect(player.usingPiper, isFalse);
    expect(fallback.log, ['load:2:vi', 'seek:0', 'play']);
    await player.dispose();
  });

  test('ngôn ngữ không có giọng Piper: không phát Piper, dùng hệ thống',
      () async {
    final engine = _FakePiperEngine();
    final fallback = _FakeTrackPlayer();
    SharedPreferences.setMockInitialValues({
      PiperVoicePreferences.enabledKey: true,
    });
    final player = PiperTtsTrackPlayer(
      engine: engine,
      fallback: fallback,
      preferences: PiperVoicePreferences(),
      deviceLocales: () => const ['vi-VN'],
    );
    await player.load(
      cues: const [AudioCue(spans: [CueSpan('這是中文內容')])],
      contentLocaleTag: 'zh',
    );

    expect(player.usingPiper, isFalse);
    expect(fallback.log, contains('load:1:zh'));
    await player.dispose();
  });

  test('cue sau đổi hệ chữ không có giọng Piper: fallback từ đúng cue đó',
      () async {
    final engine = _FakePiperEngine();
    final fallback = _FakeTrackPlayer();
    SharedPreferences.setMockInitialValues({
      PiperVoicePreferences.enabledKey: true,
    });
    final player = PiperTtsTrackPlayer(
      engine: engine,
      fallback: fallback,
      preferences: PiperVoicePreferences(),
      deviceLocales: () => const ['vi-VN'],
    );
    await player.load(
      cues: const [
        AudioCue(spans: [CueSpan('Câu đầu bằng tiếng Việt có dấu.')]),
        AudioCue(spans: [CueSpan('這是中文內容')]),
        AudioCue(spans: [CueSpan('Câu này không được Piper đọc tiếp.')]),
      ],
      contentLocaleTag: 'vi',
    );

    await player.play();
    await pumpEventQueue();

    // Cue 1 đọc bằng Piper; cue 2 (chữ Hán, không có giọng Piper) phải
    // rơi xuống hệ thống từ cue 2 — không bị đọc bằng giọng cue 1.
    expect(engine.spoken, hasLength(1));
    expect(engine.spoken.single, contains('vi_VN-vais1000-medium'));
    expect(player.usingPiper, isFalse);
    expect(fallback.log, ['load:3:vi', 'seek:1', 'play']);
    await player.dispose();
  });

  test('stop cắt lượt đang phát; pause/resume giữ lượt speak', () async {
    final engine = _FakePiperEngine()..gate = Completer<void>();
    final fallback = _FakeTrackPlayer();
    final player = await _player(engine, fallback, enabled: true);

    await player.play();
    await pumpEventQueue();
    expect(engine.spoken, hasLength(1));

    await player.pause();
    expect(engine.pauseCount, 1);
    // TrackPlayer không có resume() riêng: phát tiếp sau pause đi qua play().
    await player.play();
    expect(engine.resumeCount, 1);
    // Vẫn cùng một lượt speak — pause không phát lại câu.
    expect(engine.spoken, hasLength(1));

    await player.stop();
    expect(engine.stopCount, greaterThanOrEqualTo(1));
    engine.gate!.complete();
    await pumpEventQueue();
    // Sau stop, vòng cũ không đọc tiếp cue hai.
    expect(engine.spoken, hasLength(1));
    await player.dispose();
  });
}
