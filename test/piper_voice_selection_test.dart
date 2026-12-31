// test/piper_voice_selection_test.dart
//
// VDP-PIPER-001: chuỗi chọn giọng textLang → phát hiện ký tự → locale
// thiết bị → fallback, và hàng rào "không đọc nhầm ngôn ngữ".

import 'package:flutter_test/flutter_test.dart';
import 'package:vdp_app/features/audio/piper/piper_voice_selection.dart';

void main() {
  group('detectPiperTextLanguage', () {
    test('phát hiện hệ chữ rõ ràng', () {
      expect(detectPiperTextLanguage('Đây là tiếng Việt có dấu'), 'vi');
      expect(detectPiperTextLanguage('中文文本'), 'zh');
      expect(detectPiperTextLanguage('日本語のテキスト'), 'ja');
      expect(detectPiperTextLanguage('한국어 텍스트'), 'ko');
      expect(detectPiperTextLanguage('نص عربي'), 'ar');
      expect(detectPiperTextLanguage('हिन्दी पाठ'), 'hi');
      expect(detectPiperTextLanguage('မြန်မာစာ'), 'my');
      expect(detectPiperTextLanguage('ข้อความไทย'), 'th');
    });

    test('Latinh không dấu và rỗng là mơ hồ → null', () {
      expect(detectPiperTextLanguage('Hello world, this is text.'), isNull);
      expect(detectPiperTextLanguage('   '), isNull);
      expect(detectPiperTextLanguage(''), isNull);
    });

    test('một ký tự đặc trưng tiếng Việt cũng đủ tín hiệu', () {
      expect(detectPiperTextLanguage('Xin chao, đay la thu'), 'vi');
      expect(detectPiperTextLanguage('VDP học Ơn'), 'vi');
    });
  });

  group('resolvePiperVoice', () {
    test('textLang có giọng Piper thì dùng giọng đó (Latinh mơ hồ)', () {
      final voice = resolvePiperVoice(
        contentLocaleTag: 'vi',
        text: 'Day la van ban khong dau',
        deviceLocales: const ['en-US'],
      );
      expect(voice?.voiceId, 'vi_VN-vais1000-medium');
    });

    test('textLang xét trước; hệ chữ rõ xung đột là hàng rào không đọc nhầm',
        () {
      // textLang=en có giọng Piper, nhưng văn bản toàn dấu tiếng Việt:
      // hàng rào ký tự ngăn đọc tiếng Việt bằng giọng Anh.
      final voice = resolvePiperVoice(
        contentLocaleTag: 'en',
        text: 'Đây là tiếng Việt',
        deviceLocales: const ['en-US'],
      );
      expect(voice?.languageCode, 'vi');
    });

    test('textLang lệch với chữ Hán: không ép giọng textLang, trả null', () {
      final voice = resolvePiperVoice(
        contentLocaleTag: 'vi',
        text: '這是中文內容',
        deviceLocales: const ['vi-VN'],
      );
      expect(voice, isNull);
    });

    test('textLang chưa có giọng: phát hiện ký tự xét trước locale thiết bị',
        () {
      final voice = resolvePiperVoice(
        contentLocaleTag: 'my',
        text: 'Đây là tiếng Việt có dấu',
        deviceLocales: const ['en-US'],
      );
      expect(voice?.languageCode, 'vi');
    });

    test('không đọc nhầm: Hán mà không có giọng Piper Hán → null', () {
      final voice = resolvePiperVoice(
        contentLocaleTag: 'zh_TW',
        text: '這是中文內容',
        deviceLocales: const ['vi-VN'],
      );
      expect(voice, isNull,
          reason:
              'phải rơi xuống TTS hệ thống đọc đúng tiếng Trung, không ép giọng Việt');
    });

    test('locale thiết bị được dùng khi textLang chưa có giọng Piper', () {
      final voice = resolvePiperVoice(
        contentLocaleTag: 'my',
        text: 'Plain latin text without marks',
        deviceLocales: const ['en-US', 'vi-VN'],
      );
      expect(voice?.languageCode, 'en');
    });

    test('lựa chọn đã lưu được tôn trọng khi cùng ngôn ngữ và còn bật', () {
      final voice = resolvePiperVoice(
        contentLocaleTag: 'vi',
        deviceLocales: const [],
        preferredVoiceIdByLanguage: const {'vi': 'vi_VN-vivos-x_low'},
      );
      expect(voice?.voiceId, 'vi_VN-vivos-x_low');
    });

    test('lựa chọn đã lưu chưa xác minh bị bỏ qua', () {
      final voice = resolvePiperVoice(
        contentLocaleTag: 'vi',
        deviceLocales: const [],
        preferredVoiceIdByLanguage: const {'vi': 'vi_VN-ngocngan3701'},
      );
      expect(voice?.voiceId, 'vi_VN-vais1000-medium');
    });

    test('không fallback sang ngôn ngữ khác', () {
      final voice = resolvePiperVoice(
        contentLocaleTag: 'ja',
        deviceLocales: const ['de-DE'],
      );
      expect(voice, isNull);
    });
  });
}
