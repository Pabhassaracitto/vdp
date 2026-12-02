// lib/features/review/review_vote_store.dart
// Lưu phiếu duyệt trên thiết bị (SharedPreferences) và xuất JSON theo locale.
//
// Giới hạn giai đoạn 1: phiếu nằm trên thiết bị của người duyệt. Chưa tổng hợp
// giữa các thiết bị; PM gom các JSON đã xuất vào doc/l10n_evidence/<locale>/votes/.
// Giai đoạn 2 (có backend) mới đồng bộ phiếu lên server.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'review_vote.dart';

class ReviewVoteStore {
  const ReviewVoteStore();

  static const String _prefsKey = 'review_votes_v1';

  Future<List<ReviewVote>> loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    if (raw == null || raw.isEmpty) return const <ReviewVote>[];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return const <ReviewVote>[];
    final votes = <ReviewVote>[];
    for (final item in decoded) {
      if (item is Map<String, dynamic>) {
        final vote = ReviewVote.fromJson(item);
        if (vote != null) votes.add(vote);
      }
    }
    return votes;
  }

  /// Thêm phiếu, hoặc thay phiếu cũ có cùng khóa (cùng người duyệt, mục, đề xuất).
  Future<void> upsert(ReviewVote vote) async {
    final existing = await loadAll();
    final next = <ReviewVote>[
      for (final v in existing)
        if (v.key != vote.key) v,
      vote,
    ];
    await _save(next);
  }

  /// JSON của mọi phiếu thuộc một locale, dùng để gửi cho PM.
  Future<String> exportLocaleJson(String locale) async {
    final all = await loadAll();
    final mine = <Map<String, dynamic>>[
      for (final v in all)
        if (v.locale == locale) v.toJson(),
    ];
    return const JsonEncoder.withIndent('  ').convert(<String, dynamic>{
      'schema': ReviewVote.schema,
      'locale': locale,
      'votes': mine,
    });
  }

  Future<void> _save(List<ReviewVote> votes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _prefsKey,
      jsonEncode(<Map<String, dynamic>>[for (final v in votes) v.toJson()]),
    );
  }
}
