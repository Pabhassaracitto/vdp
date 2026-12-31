// test/piper_voice_catalog_test.dart
//
// VDP-PIPER-001: catalog Piper phải chứa đủ các ứng viên thư yêu cầu,
// chỉ bật web cho giọng upstream chính thức có URL, và không gán nhãn
// "Ngược Ngạn"/tên người cho vi_VN-ngocngan3701 khi chưa xác minh.

import 'package:flutter_test/flutter_test.dart';
import 'package:vdp_app/features/audio/piper/piper_voice.dart';

void main() {
  group('PiperVoiceCatalog theo thư VDP-PIPER-001', () {
    const officialVietnamese = [
      'vi_VN-vais1000-medium',
      'vi_VN-25hours_single-low',
      'vi_VN-vivos-x_low',
    ];
    const laonamaVietnamese = [
      'vi_VN-adam1',
      'vi_VN-calmwoman3688',
      'vi_VN-kinhphat',
      'vi_VN-maiphuong',
      'vi_VN-manhdung',
      'vi_VN-minhthu',
      'vi_VN-mytam2',
      'vi_VN-ngochuyen',
      'vi_VN-ngochuyennew',
      'vi_VN-ngocngan3701',
      'vi_VN-vunga',
      'vi_VN-yannew',
    ];

    test('đủ 15 voiceId tiếng Việt được thư liệt kê', () {
      final ids = PiperVoiceCatalog.voices
          .where((voice) => voice.languageCode == 'vi')
          .map((voice) => voice.voiceId)
          .toSet();
      for (final id in [...officialVietnamese, ...laonamaVietnamese]) {
        expect(ids, contains(id), reason: 'thiếu $id trong catalog');
      }
      expect(ids, hasLength(15));
    });

    test('chỉ 3 giọng chính thức tiếng Việt được bật trên web', () {
      final enabled = PiperVoiceCatalog.enabledVoicesForLanguage('vi')
          .map((voice) => voice.voiceId)
          .toList();
      expect(enabled, officialVietnamese);
      for (final voice in PiperVoiceCatalog.voicesForLanguage('vi')) {
        if (officialVietnamese.contains(voice.voiceId)) {
          expect(voice.modelUrl, isNotNull);
          expect(voice.configUrl, endsWith('.onnx.json'));
          expect(voice.modelMd5, isNotNull);
          expect(voice.modelSizeBytes, greaterThan(0));
        } else {
          expect(voice.webEnabled, isFalse,
              reason: '${voice.voiceId} chưa xác minh không được bật');
          expect(voice.modelUrl, isNull);
        }
      }
    });

    test('ngocngan3701 không bị gán nhãn tên riêng khi chưa xác minh', () {
      final voice = PiperVoiceCatalog.voiceById('vi_VN-ngocngan3701');
      expect(voice, isNotNull);
      expect(voice!.speaker, 'ngocngan3701');
      expect(voice.webEnabled, isFalse);
      expect(voice.verificationNote, contains('CHƯA'));
      // displayLabel chỉ là mã kỹ thuật, không chứa nhãn tên ứng viên.
      expect(voice.displayLabel, isNot(contains('Ngược Ngạn')));
    });

    test('voiceId không trùng và speaker khớp token trong voiceId', () {
      final ids = PiperVoiceCatalog.voices.map((v) => v.voiceId).toList();
      expect(ids.toSet(), hasLength(ids.length));
      for (final voice in PiperVoiceCatalog.voices) {
        expect(voice.voiceId, startsWith('${voice.languageCode}_'));
        expect(voice.voiceId, contains(voice.speaker));
      }
    });

    test('normalizePiperLanguage chuẩn hóa mọi dạng tag', () {
      expect(normalizePiperLanguage('vi_VN'), 'vi');
      expect(normalizePiperLanguage('vi-VN'), 'vi');
      expect(normalizePiperLanguage('ZH_tw'), 'zh');
      expect(normalizePiperLanguage(' en '), 'en');
    });
  });
}
