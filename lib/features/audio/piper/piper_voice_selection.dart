// lib/features/audio/piper/piper_voice_selection.dart
//
// Logic chọn giọng Piper theo chuỗi thư VDP-PIPER-001:
//   textLang → phát hiện ký tự → navigator.languages/language (web)
//   hoặc locale native → fallback tương thích ngôn ngữ.
//
// Thứ tự được giữ đúng nghĩa đen ở bước chọn ứng viên đầu tiên: ứng viên
// theo textLang được xét trước. Phát hiện ký tự là hàng rào ngay sau đó:
// nếu hệ chữ rõ ràng xung đột với textLang (ví dụ textLang=en nhưng văn
// bản toàn chữ Hán/dấu tiếng Việt đặc trưng) thì không đọc bằng giọng
// textLang — chỉ giọng Piper cùng hệ chữ đó mới được chọn, hoặc null để
// TTS hệ thống đọc đúng ngôn ngữ. Nhờ vậy vừa đúng thứ tự thư vừa không
// đọc nhầm ngôn ngữ khi textLang lệch với văn bản thật.
//
// * Nếu phát hiện được hệ chữ rõ ràng (Hán, Kana, Hangul, Ả Rập,
//   Devanagari, Myanmar, Thái, hoặc dấu tiếng Việt đặc trưng) thì CHỈ
//   giọng Piper cùng ngôn ngữ đó mới được chọn. Không có giọng Piper cho
//   ngôn ngữ đó → trả null để lớp phát rơi xuống TTS hệ thống/trình duyệt
//   (vẫn đọc đúng ngôn ngữ) thay vì ép một giọng Piper khác ngôn ngữ.
// * Chữ Latinh không dấu là mơ hồ giữa nhiều ngôn ngữ (vi/en/fr...) nên
//   phát hiện ký tự trả null và thứ tự textLang → locale thiết bị quyết định.

import 'piper_voice.dart';

/// Ký tự Latinh đặc trưng tiếng Việt (gốc chữ, chưa kể dấu thanh đặt trên
/// chúng): `ă â đ ê ô ơ ư` ở mọi dạng thường/hoa và tổ hợp dấu thanh phổ
/// biến. Chỉ cần một ký tự như vậy là tín hiệu mạnh vì các ngôn ngữ Latinh
/// khác trong VDP không dùng chúng làm chữ thường.
const String _vietnameseChars =
    'ăâđêôơưĂÂĐÊÔƠƯ'
    'ạảấầẩẫậắằẳẵặẹẻẽếềểễệỉịọỏốồổỗộớờởỡợụủứừửữựỳỵỷỹ';

/// Nhận diện ngôn ngữ từ hệ chữ/chữ đặc trưng trong [text].
///
/// Trả mã ngôn ngữ rút gọn (`vi`, `zh`, `ja`, `ko`, `ar`, `hi`, `my`,
/// `th`) hoặc null khi văn bản không có tín hiệu phân biệt được (Latinh
/// không dấu, rỗng, chỉ số/ký hiệu).
String? detectPiperTextLanguage(String text) {
  if (text.trim().isEmpty) return null;

  var hasHan = false;
  var hasVietnamese = false;

  for (final rune in text.runes) {
    // Kana → tiếng Nhật (chỉ ja dùng kana làm hệ chữ chính).
    if ((rune >= 0x3040 && rune <= 0x30FF) ||
        (rune >= 0x31F0 && rune <= 0x31FF)) {
      return 'ja';
    }
    // Hangul → tiếng Hàn.
    if ((rune >= 0xAC00 && rune <= 0xD7AF) ||
        (rune >= 0x1100 && rune <= 0x11FF) ||
        (rune >= 0x3130 && rune <= 0x318F)) {
      return 'ko';
    }
    // Ả Rập → ar (gộp fa/ur/ki trong phạm vi VDP hiện tại chỉ cần "không
    // phải giọng Latinh/Hán"; trả 'ar' để không bao giờ chọn nhầm giọng).
    if (rune >= 0x0600 && rune <= 0x06FF) return 'ar';
    // Devanagari → hi (cùng lưu ý như trên).
    if (rune >= 0x0900 && rune <= 0x097F) return 'hi';
    // Myanmar → my.
    if (rune >= 0x1000 && rune <= 0x109F) return 'my';
    // Thái → th.
    if (rune >= 0x0E00 && rune <= 0x0E7F) return 'th';

    if ((rune >= 0x4E00 && rune <= 0x9FFF) ||
        (rune >= 0x3400 && rune <= 0x4DBF) ||
        (rune >= 0xF900 && rune <= 0xFAFF)) {
      hasHan = true;
    }
    // Dấu horn của ơ/ư dạng tách (combining horn U+031B) cũng là tín hiệu vi.
    if (rune == 0x031B) hasVietnamese = true;
  }

  final lower = text.toLowerCase();
  if (!hasVietnamese) {
    for (final ch in _vietnameseChars.toLowerCase().runes) {
      if (lower.runes.contains(ch)) {
        hasVietnamese = true;
        break;
      }
    }
  }

  // Hán đứng một mình: zh là cách đọc mặc định của heuristic này (textLang
  // vẫn được xét trước ở tầng trên khi không mâu thuẫn hệ chữ). Nếu văn
  // bản vừa Hán vừa dấu tiếng Việt (hiếm), ưu tiên Hán vì đó là hệ chữ chi
  // phối cách đọc.
  if (hasHan) return 'zh';
  if (hasVietnamese) return 'vi';
  return null;
}

/// Chọn giọng Piper cho một đoạn văn bản.
///
/// * [contentLocaleTag] là textLang của nội dung (vi, en, zh_TW...).
/// * [deviceLocales] là `navigator.languages` (web) hoặc locale native —
///   tầng nền tảng truyền vào để hàm này thuần và test được.
/// * [preferredVoiceIdByLanguage] là lựa chọn đã lưu của người dùng theo
///   mã ngôn ngữ rút gọn; lựa chọn này chỉ được tôn trọng khi giọng đó
///   đang bật được (có URL model) và đúng ngôn ngữ cần đọc.
PiperVoice? resolvePiperVoice({
  required String contentLocaleTag,
  String? text,
  required List<String> deviceLocales,
  Map<String, String> preferredVoiceIdByLanguage = const {},
  List<PiperVoice> catalog = PiperVoiceCatalog.voices,
}) {
  PiperVoice? pickForLanguage(String languageCode) {
    final enabled =
        PiperVoiceCatalog.enabledVoicesForLanguage(languageCode, catalog: catalog);
    if (enabled.isEmpty) return null;
    final preferredId = preferredVoiceIdByLanguage[languageCode];
    if (preferredId != null) {
      for (final voice in enabled) {
        if (voice.voiceId == preferredId) return voice;
      }
    }
    return enabled.first;
  }

  // 1) textLang của nội dung — xét trước theo đúng chuỗi thư.
  final textLangCode = normalizePiperLanguage(contentLocaleTag);
  final fromTextLang = pickForLanguage(textLangCode);

  // 2) Phát hiện ký tự. Nếu hệ chữ rõ ràng KHÁC textLang thì đó là xung
  // đột thật giữa nhãn nội dung và văn bản: không đọc bằng giọng
  // textLang (sẽ đọc nhầm ngôn ngữ). Chỉ giọng cùng ngôn ngữ phát hiện
  // được mới được dùng; không có thì trả null ngay — không rơi xuống
  // locale thiết bị, vì locale thiết bị cũng sẽ đọc sai ngôn ngữ.
  final detected = text == null ? null : detectPiperTextLanguage(text);
  if (detected != null && detected != textLangCode) {
    return pickForLanguage(detected);
  }
  if (detected != null && fromTextLang == null) {
    // Cùng ngôn ngữ với textLang nhưng textLang chưa có giọng bật được:
    // pickForLanguage(detected) chính là cùng tập đó; giữ rõ ý đồ.
    return pickForLanguage(detected);
  }
  if (fromTextLang != null) return fromTextLang;

  // 3) Locale thiết bị theo thứ tự ưu tiên.
  for (final locale in deviceLocales) {
    final picked = pickForLanguage(normalizePiperLanguage(locale));
    if (picked != null) return picked;
  }

  // 4) Không fallback sang ngôn ngữ khác — null để dùng TTS hệ thống.
  return null;
}
