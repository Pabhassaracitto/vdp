// lib/features/review/review_vote.dart
// Một phiếu duyệt của người bản xứ cho một mục (locale + paliKey, có thể kèm suggestionId).
// Thuần Dart: không phụ thuộc Flutter, để kiểm thử và để xuất JSON.

enum ReviewDecision {
  approve('approve', 'Duyệt'),
  requestChanges('request_changes', 'Cần sửa thêm'),
  reject('reject', 'Bác');

  const ReviewDecision(this.wire, this.label);

  /// Giá trị lưu trong JSON (ổn định, không đổi theo ngôn ngữ giao diện).
  final String wire;

  /// Nhãn hiển thị cho người duyệt (tiếng Việt).
  final String label;

  static ReviewDecision? fromWire(String? value) {
    for (final decision in ReviewDecision.values) {
      if (decision.wire == value) return decision;
    }
    return null;
  }
}

class ReviewVote {
  const ReviewVote({
    required this.locale,
    required this.paliKey,
    required this.suggestionId,
    required this.reviewer,
    required this.decision,
    required this.note,
    required this.recordedAt,
  });

  /// Phiên bản schema của phiếu xuất ra.
  static const String schema = 'vdp.review_vote.v1';

  final String locale;
  final String paliKey;
  final String? suggestionId;
  final String reviewer;
  final ReviewDecision decision;
  final String note;

  /// Thời điểm ghi phiếu, luôn ở UTC.
  final DateTime recordedAt;

  /// Khóa duy nhất: mỗi người duyệt chỉ giữ một phiếu cho mỗi mục/đề xuất.
  /// Ghi phiếu mới cùng khóa sẽ thay phiếu cũ.
  String get key => '$locale|$paliKey|${suggestionId ?? ''}|$reviewer';

  Map<String, dynamic> toJson() => <String, dynamic>{
        'schema': schema,
        'locale': locale,
        'paliKey': paliKey,
        'suggestionId': suggestionId,
        'reviewer': reviewer,
        'decision': decision.wire,
        'note': note,
        'recordedAt': recordedAt.toUtc().toIso8601String(),
      };

  /// Trả về null nếu thiếu trường bắt buộc hoặc giá trị không hợp lệ.
  static ReviewVote? fromJson(Map<String, dynamic> json) {
    final decision = ReviewDecision.fromWire(json['decision'] as String?);
    final recorded = DateTime.tryParse((json['recordedAt'] as String?) ?? '');
    final locale = json['locale'] as String?;
    final paliKey = json['paliKey'] as String?;
    final reviewer = json['reviewer'] as String?;
    if (decision == null ||
        recorded == null ||
        locale == null ||
        paliKey == null ||
        reviewer == null) {
      return null;
    }
    return ReviewVote(
      locale: locale,
      paliKey: paliKey,
      suggestionId: json['suggestionId'] as String?,
      reviewer: reviewer,
      decision: decision,
      note: (json['note'] as String?) ?? '',
      recordedAt: recorded.toUtc(),
    );
  }
}
