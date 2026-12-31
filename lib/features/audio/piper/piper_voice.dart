// lib/features/audio/piper/piper_voice.dart
//
// Catalog giọng Piper (VDP-PIPER-001) — thuần dữ liệu, không phụ thuộc nền
// tảng, không codegen. Một mục = một voiceId Piper có thể tải model
// `.onnx` + `.onnx.json` lúc chạy (model KHÔNG nằm trong repo).
//
// Quy tắc trung thực (thư VDP-PIPER-001):
// * Chỉ các giọng ở danh mục upstream chính thức (file voices/voices.json
//   của kho piper-voices mà @mintplex-labs/piper-tts-web dùng) mới có URL
//   model + được bật trên web. Kích thước/md5 dưới đây trích từ chính
//   metadata đó (bản npm 1.0.5 đã kiểm tra ngày triển khai).
// * Các giọng cộng đồng laonama/viet-pipertts được liệt kê ĐỦ theo thư
//   nhưng `webEnabled = false`: chưa đối chiếu URL model/license/model
//   card và chưa nghe thử nên không cho phát và không tự suy ra tên hiển
//   thị. Khi HUB xác minh xong, chỉ cần bổ sung URL + bật cờ.
// * `vi_VN-ngocngan3701` là ứng viên cho nhãn "Ngược Ngạn" theo thư —
//   nhãn này CHƯA xác minh; catalog cố ý không gán tên riêng cho giọng này.

/// Trạng thái xác minh của một giọng Piper trong catalog.
enum PiperVoiceVerification {
  /// Có trong danh mục voices upstream chính thức, kèm md5/kích thước.
  officialListed,

  /// Ứng viên cộng đồng — chưa đối chiếu model card/license/nghe thử.
  communityUnverified,
}

/// Một giọng Piper trong catalog VDP.
class PiperVoice {
  /// voiceId ổn định của Piper, ví dụ `vi_VN-vais1000-medium`.
  final String voiceId;

  /// Token speaker trích từ voiceId (sau locale, trước quality) — ví dụ
  /// `vais1000`, `ngocngan3701`. Đây là mã kỹ thuật, không phải tên người.
  final String speaker;

  /// Mã ngôn ngữ rút gọn (`vi`, `en`) để chọn giọng theo ngôn ngữ nội dung.
  final String languageCode;

  /// Chất lượng model theo hậu tố voiceId: `medium`, `low`, `x_low`;
  /// `unknown` khi danh mục nguồn không ghi (vd. laonama/viet-pipertts).
  final String quality;

  /// Nhãn nguồn model để HUB đối chiếu (không phải tên hiển thị người dùng).
  final String sourceLabel;

  /// URL tải `.onnx` khi bấm nghe lần đầu; null khi chưa xác minh nguồn.
  final String? modelUrl;

  /// URL tải `.onnx.json` (cấu hình phoneme/speaker/sample-rate).
  final String? configUrl;

  /// Kích thước `.onnx` (byte) theo metadata upstream; null nếu chưa rõ.
  final int? modelSizeBytes;

  /// MD5 của file `.onnx` theo metadata upstream (để đối chiếu toàn vẹn).
  final String? modelMd5;

  /// Số speaker của model nếu nguồn ghi rõ; null nếu chưa xác minh.
  final int? numSpeakers;

  final PiperVoiceVerification verification;

  /// Ghi chú xác minh bắt buộc (vd. trường hợp ngocngan3701).
  final String? verificationNote;

  const PiperVoice({
    required this.voiceId,
    required this.speaker,
    required this.languageCode,
    required this.quality,
    required this.sourceLabel,
    this.modelUrl,
    this.configUrl,
    this.modelSizeBytes,
    this.modelMd5,
    this.numSpeakers,
    required this.verification,
    this.verificationNote,
  });

  /// Chỉ bản web chạy Piper ngay khi: có URL model hoàn chỉnh và đã xác
  /// minh ở mức danh mục upstream. Native sherpa-onnx chưa có binding nên
  /// không có cờ bật riêng — xem `doc/audio_p2_model.md`.
  bool get webEnabled =>
      verification == PiperVoiceVerification.officialListed &&
      modelUrl != null &&
      configUrl != null;

  /// Nhãn hiển thị trong picker: voiceId + speaker + quality. Không suy
  /// diễn giới tính/tên người từ token speaker.
  String get displayLabel => '$voiceId · $speaker · $quality';

  @override
  bool operator ==(Object other) =>
      other is PiperVoice && other.voiceId == voiceId;

  @override
  int get hashCode => voiceId.hashCode;
}

/// Catalog giọng Piper dùng cho picker + bộ chọn giọng.
///
/// Thứ tự trong danh sách là thứ tự ưu tiên khi tự động chọn trong cùng
/// một ngôn ngữ (medium trước low/x_low cho tiếng Việt).
abstract final class PiperVoiceCatalog {

  static const List<PiperVoice> voices = [
    // ─── Tiếng Việt — danh mục chính thức upstream ───────────────────────
    PiperVoice(
      voiceId: 'vi_VN-vais1000-medium',
      speaker: 'vais1000',
      languageCode: 'vi',
      quality: 'medium',
      sourceLabel: 'piper-voices (upstream chính thức)',
      modelUrl:
        'https://huggingface.co/diffusionstudio/piper-voices/resolve/main/vi/vi_VN/vais1000/medium/vi_VN-vais1000-medium.onnx',
      configUrl:
        'https://huggingface.co/diffusionstudio/piper-voices/resolve/main/vi/vi_VN/vais1000/medium/vi_VN-vais1000-medium.onnx.json',
      modelSizeBytes: 63201294,
      modelMd5: '5e42428c4f6131f75557cf156c9c1526',
      numSpeakers: 1,
      verification: PiperVoiceVerification.officialListed,
    ),
    PiperVoice(
      voiceId: 'vi_VN-25hours_single-low',
      speaker: '25hours_single',
      languageCode: 'vi',
      quality: 'low',
      sourceLabel: 'piper-voices (upstream chính thức)',
      modelUrl:
        'https://huggingface.co/diffusionstudio/piper-voices/resolve/main/vi/vi_VN/25hours_single/low/vi_VN-25hours_single-low.onnx',
      configUrl:
        'https://huggingface.co/diffusionstudio/piper-voices/resolve/main/vi/vi_VN/25hours_single/low/vi_VN-25hours_single-low.onnx.json',
      modelSizeBytes: 63104526,
      modelMd5: '54ff8fb35b0084336377ddd10717e1fa',
      numSpeakers: 1,
      verification: PiperVoiceVerification.officialListed,
    ),
    PiperVoice(
      // Model đa speaker (65 speaker theo metadata upstream); engine dùng
      // sid mặc định 0 khi phát. Token `vivos` là tên model, không kết luận
      // giới tính người đọc thật.
      voiceId: 'vi_VN-vivos-x_low',
      speaker: 'vivos',
      languageCode: 'vi',
      quality: 'x_low',
      sourceLabel: 'piper-voices (upstream chính thức)',
      modelUrl:
        'https://huggingface.co/diffusionstudio/piper-voices/resolve/main/vi/vi_VN/vivos/x_low/vi_VN-vivos-x_low.onnx',
      configUrl:
        'https://huggingface.co/diffusionstudio/piper-voices/resolve/main/vi/vi_VN/vivos/x_low/vi_VN-vivos-x_low.onnx.json',
      modelSizeBytes: 27789413,
      modelMd5: 'd5880d32e340f57489dcb9d4f1f7aa04',
      numSpeakers: 65,
      verification: PiperVoiceVerification.officialListed,
    ),

    // ─── Tiếng Anh — danh mục chính thức (picker đa ngôn ngữ cơ bản) ────
    PiperVoice(
      voiceId: 'en_US-amy-medium',
      speaker: 'amy',
      languageCode: 'en',
      quality: 'medium',
      sourceLabel: 'piper-voices (upstream chính thức)',
      modelUrl:
        'https://huggingface.co/diffusionstudio/piper-voices/resolve/main/en/en_US/amy/medium/en_US-amy-medium.onnx',
      configUrl:
        'https://huggingface.co/diffusionstudio/piper-voices/resolve/main/en/en_US/amy/medium/en_US-amy-medium.onnx.json',
      modelSizeBytes: 63201294,
      modelMd5: '778d28aeb95fcdf8a882344d9df142fc',
      numSpeakers: 1,
      verification: PiperVoiceVerification.officialListed,
    ),
    PiperVoice(
      voiceId: 'en_US-lessac-medium',
      speaker: 'lessac',
      languageCode: 'en',
      quality: 'medium',
      sourceLabel: 'piper-voices (upstream chính thức)',
      modelUrl:
        'https://huggingface.co/diffusionstudio/piper-voices/resolve/main/en/en_US/lessac/medium/en_US-lessac-medium.onnx',
      configUrl:
        'https://huggingface.co/diffusionstudio/piper-voices/resolve/main/en/en_US/lessac/medium/en_US-lessac-medium.onnx.json',
      modelSizeBytes: 63201294,
      modelMd5: '2fc642b535197b6305c7c8f92dc8b24f',
      numSpeakers: 1,
      verification: PiperVoiceVerification.officialListed,
    ),

    // ─── Tiếng Việt — laonama/viet-pipertts: CHƯA XÁC MINH ─────────────
    // Đủ danh sách thư VDP-PIPER-001 yêu cầu, nhưng chưa có URL/license/
    // model card đã đối chiếu và chưa nghe thử: webEnabled=false qua
    // verification. Không tự suy ra tên hiển thị riêng cho từng giọng.
    PiperVoice(
      voiceId: 'vi_VN-adam1',
      speaker: 'adam1',
      languageCode: 'vi',
      quality: 'unknown',
      sourceLabel: 'laonama/viet-pipertts (chưa xác minh)',
      verification: PiperVoiceVerification.communityUnverified,
      verificationNote:
          'Chưa đối chiếu model card/URL/license và chưa nghe thử.',
    ),
    PiperVoice(
      voiceId: 'vi_VN-calmwoman3688',
      speaker: 'calmwoman3688',
      languageCode: 'vi',
      quality: 'unknown',
      sourceLabel: 'laonama/viet-pipertts (chưa xác minh)',
      verification: PiperVoiceVerification.communityUnverified,
      verificationNote:
          'Token speaker chứa chữ "woman" nhưng đây là mã kỹ thuật — '
          'không suy ra giới tính/tên hiển thị khi chưa nghe thử xác minh.',
    ),
    PiperVoice(
      voiceId: 'vi_VN-kinhphat',
      speaker: 'kinhphat',
      languageCode: 'vi',
      quality: 'unknown',
      sourceLabel: 'laonama/viet-pipertts (chưa xác minh)',
      verification: PiperVoiceVerification.communityUnverified,
      verificationNote:
          'Chưa đối chiếu model card/URL/license và chưa nghe thử.',
    ),
    PiperVoice(
      voiceId: 'vi_VN-maiphuong',
      speaker: 'maiphuong',
      languageCode: 'vi',
      quality: 'unknown',
      sourceLabel: 'laonama/viet-pipertts (chưa xác minh)',
      verification: PiperVoiceVerification.communityUnverified,
      verificationNote:
          'Không gán nhãn tên người từ token speaker khi chưa xác minh.',
    ),
    PiperVoice(
      voiceId: 'vi_VN-manhdung',
      speaker: 'manhdung',
      languageCode: 'vi',
      quality: 'unknown',
      sourceLabel: 'laonama/viet-pipertts (chưa xác minh)',
      verification: PiperVoiceVerification.communityUnverified,
      verificationNote:
          'Không gán nhãn tên người từ token speaker khi chưa xác minh.',
    ),
    PiperVoice(
      voiceId: 'vi_VN-minhthu',
      speaker: 'minhthu',
      languageCode: 'vi',
      quality: 'unknown',
      sourceLabel: 'laonama/viet-pipertts (chưa xác minh)',
      verification: PiperVoiceVerification.communityUnverified,
      verificationNote:
          'Không gán nhãn tên người từ token speaker khi chưa xác minh.',
    ),
    PiperVoice(
      voiceId: 'vi_VN-mytam2',
      speaker: 'mytam2',
      languageCode: 'vi',
      quality: 'unknown',
      sourceLabel: 'laonama/viet-pipertts (chưa xác minh)',
      verification: PiperVoiceVerification.communityUnverified,
      verificationNote:
          'Chưa đối chiếu model card/URL/license và chưa nghe thử.',
    ),
    PiperVoice(
      voiceId: 'vi_VN-ngochuyen',
      speaker: 'ngochuyen',
      languageCode: 'vi',
      quality: 'unknown',
      sourceLabel: 'laonama/viet-pipertts (chưa xác minh)',
      verification: PiperVoiceVerification.communityUnverified,
      verificationNote:
          'Không gán nhãn tên người từ token speaker khi chưa xác minh.',
    ),
    PiperVoice(
      voiceId: 'vi_VN-ngochuyennew',
      speaker: 'ngochuyennew',
      languageCode: 'vi',
      quality: 'unknown',
      sourceLabel: 'laonama/viet-pipertts (chưa xác minh)',
      verification: PiperVoiceVerification.communityUnverified,
      verificationNote:
          'Chưa đối chiếu model card/URL/license và chưa nghe thử.',
    ),
    PiperVoice(
      voiceId: 'vi_VN-ngocngan3701',
      speaker: 'ngocngan3701',
      languageCode: 'vi',
      quality: 'unknown',
      sourceLabel: 'laonama/viet-pipertts (chưa xác minh)',
      verification: PiperVoiceVerification.communityUnverified,
      verificationNote:
          'Ứng viên cho nhãn "Ngược Ngạn" theo thư VDP-PIPER-001 — nhãn '
          'này CHƯA được xác minh. Phải đối chiếu model card/nguồn và '
          'nghe thử trực tiếp trước khi gán bất kỳ tên hiển thị nào.',
    ),
    PiperVoice(
      voiceId: 'vi_VN-vunga',
      speaker: 'vunga',
      languageCode: 'vi',
      quality: 'unknown',
      sourceLabel: 'laonama/viet-pipertts (chưa xác minh)',
      verification: PiperVoiceVerification.communityUnverified,
      verificationNote:
          'Chưa đối chiếu model card/URL/license và chưa nghe thử.',
    ),
    PiperVoice(
      voiceId: 'vi_VN-yannew',
      speaker: 'yannew',
      languageCode: 'vi',
      quality: 'unknown',
      sourceLabel: 'laonama/viet-pipertts (chưa xác minh)',
      verification: PiperVoiceVerification.communityUnverified,
      verificationNote:
          'Chưa đối chiếu model card/URL/license và chưa nghe thử.',
    ),
  ];


  /// Mọi giọng của một ngôn ngữ theo thứ tự ưu tiên catalog.
  static List<PiperVoice> voicesForLanguage(
    String languageCode, {
    List<PiperVoice> catalog = voices,
  }) {
    final normalized = normalizePiperLanguage(languageCode);
    return catalog
        .where((voice) => voice.languageCode == normalized)
        .toList(growable: false);
  }

  /// Giọng có thể phát trên web của một ngôn ngữ (đã bật + có URL).
  static List<PiperVoice> enabledVoicesForLanguage(
    String languageCode, {
    List<PiperVoice> catalog = voices,
  }) =>
      voicesForLanguage(languageCode, catalog: catalog)
          .where((voice) => voice.webEnabled)
          .toList(growable: false);

  static PiperVoice? voiceById(String voiceId,
      {List<PiperVoice> catalog = voices}) {
    for (final voice in catalog) {
      if (voice.voiceId == voiceId) return voice;
    }
    return null;
  }
}

/// Chuẩn hóa mã ngôn ngữ từ mọi dạng tag hay gặp (`vi`, `vi_VN`, `vi-VN`)
/// về dạng rút gọn dùng khớp catalog (`vi`).
String normalizePiperLanguage(String localeTag) {
  final normalized = localeTag.trim().replaceAll('_', '-').toLowerCase();
  return normalized.split('-').first;
}
