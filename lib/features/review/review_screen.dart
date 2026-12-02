// lib/features/review/review_screen.dart
// Màn duyệt bản dịch theo locale (web share link).
//
// Route: /review?locale=si&key=PC_03&suggestionId=123
// Hiển thị: Pāli (neo), bản Việt gốc, English fallback, bản hiện tại, đề xuất của người học.
// Ghi phiếu: người duyệt nhập tên, chọn Duyệt / Cần sửa thêm / Bác. Phiếu lưu trên thiết bị
// và xuất JSON (nút "Xuất phiếu") để PM tổng hợp vào doc/l10n_evidence/<locale>/votes/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/localization/content_languages.dart';
import 'review_vote.dart';
import 'review_vote_store.dart';

class ReviewScreen extends StatefulWidget {
  const ReviewScreen({
    super.key,
    required this.locale,
    required this.paliKey,
    this.suggestionId,
    this.suggestionText,
    this.currentText,
    this.englishFallback,
  });

  final String locale; // hi | zh | zh_TW | si | my | ja | th
  final String paliKey; // e.g. PC_11, CS_PHASSA, KM_P_01
  final String? suggestionId;
  final String? suggestionText;
  final String? currentText;
  final String? englishFallback;

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  static const ReviewVoteStore _store = ReviewVoteStore();

  final TextEditingController _reviewerController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  ReviewVote? _saved;

  @override
  void initState() {
    super.initState();
    _reviewerController.addListener(_onReviewerChanged);
  }

  @override
  void dispose() {
    _reviewerController.removeListener(_onReviewerChanged);
    _reviewerController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  String get _reviewer => _reviewerController.text.trim();

  void _onReviewerChanged() {
    setState(() {});
    _refreshSaved();
  }

  /// Tìm phiếu đã ghi của người duyệt hiện tại cho mục này (nếu có).
  Future<void> _refreshSaved() async {
    final name = _reviewer;
    if (name.isEmpty) {
      if (mounted) setState(() => _saved = null);
      return;
    }
    final all = await _store.loadAll();
    ReviewVote? found;
    for (final vote in all) {
      if (vote.locale == widget.locale &&
          vote.paliKey == widget.paliKey &&
          vote.suggestionId == widget.suggestionId &&
          vote.reviewer == name) {
        found = vote;
      }
    }
    if (!mounted) return;
    setState(() {
      _saved = found;
      if (found != null && _noteController.text.isEmpty) {
        _noteController.text = found.note;
      }
    });
  }

  Future<void> _record(ReviewDecision decision) async {
    final name = _reviewer;
    if (name.isEmpty) {
      _showSnack('Nhập tên người duyệt trước khi ghi phiếu.');
      return;
    }
    final vote = ReviewVote(
      locale: widget.locale,
      paliKey: widget.paliKey,
      suggestionId: widget.suggestionId,
      reviewer: name,
      decision: decision,
      note: _noteController.text.trim(),
      recordedAt: DateTime.now().toUtc(),
    );
    await _store.upsert(vote);
    if (!mounted) return;
    setState(() => _saved = vote);
    _showSnack('Đã ghi phiếu: ${decision.label}');
  }

  Future<void> _exportVotes() async {
    final json = await _store.exportLocaleJson(widget.locale);
    await Clipboard.setData(ClipboardData(text: json));
    if (!mounted) return;
    _showSnack(
      'Đã sao chép phiếu (${widget.locale}). Gửi cho PM để lưu vào '
      'doc/l10n_evidence/${widget.locale}/votes/.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = contentLanguageFor(widget.locale);
    final canRecord = _reviewer.isNotEmpty;
    return Scaffold(
      appBar: AppBar(
        title: Text('Duyệt — ${lang?.nativeName ?? widget.locale} · ${widget.paliKey}'),
        centerTitle: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _NoticeCard(
            text:
                'Chỉ duyệt cho locale "${widget.locale}". Phiếu được lưu trên thiết bị này; '
                'bấm "Xuất phiếu" và gửi JSON cho PM để tổng hợp.',
          ),
          const SizedBox(height: 16),
          _FieldCard(label: 'Pāli key (không đổi)', value: widget.paliKey),
          _FieldCard(
            label: 'Bản hiện tại (${widget.locale})',
            value: widget.currentText ?? '(chưa có — đang fallback English)',
            fallback: true,
          ),
          if (widget.englishFallback != null)
            _FieldCard(label: 'English fallback', value: widget.englishFallback!),
          if (widget.suggestionText != null)
            _FieldCard(
              label: 'Đề xuất của người học',
              value: widget.suggestionText!,
              highlight: true,
            ),
          const SizedBox(height: 8),
          TextField(
            controller: _reviewerController,
            decoration: const InputDecoration(
              labelText: 'Tên người duyệt (bắt buộc)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _noteController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Ghi chú (không bắt buộc)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          if (_saved != null) _SavedCard(vote: _saved!),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              ElevatedButton.icon(
                onPressed: canRecord ? () => _record(ReviewDecision.approve) : null,
                icon: const Icon(Icons.check_circle_outline),
                label: Text(ReviewDecision.approve.label),
              ),
              OutlinedButton.icon(
                onPressed:
                    canRecord ? () => _record(ReviewDecision.requestChanges) : null,
                icon: const Icon(Icons.edit_outlined),
                label: Text(ReviewDecision.requestChanges.label),
              ),
              TextButton.icon(
                onPressed: canRecord ? () => _record(ReviewDecision.reject) : null,
                icon: const Icon(Icons.block_outlined),
                label: Text(ReviewDecision.reject.label),
              ),
            ],
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _exportVotes,
            icon: const Icon(Icons.copy_outlined),
            label: const Text('Xuất phiếu (JSON)'),
          ),
          const SizedBox(height: 16),
          Text(
            'Link này: /review?locale=${widget.locale}&key=${widget.paliKey}'
            '${widget.suggestionId != null ? '&suggestionId=${widget.suggestionId}' : ''}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}

class _SavedCard extends StatelessWidget {
  const _SavedCard({required this.vote});
  final ReviewVote vote;

  @override
  Widget build(BuildContext context) {
    final local = vote.recordedAt.toLocal();
    final stamp = '${local.year}-${_two(local.month)}-${_two(local.day)} '
        '${_two(local.hour)}:${_two(local.minute)}';
    return _NoticeCard(
      text: 'Phiếu đã ghi của ${vote.reviewer}: ${vote.decision.label} (lúc $stamp). '
          'Ghi lại nút khác để thay đổi.',
    );
  }

  static String _two(int n) => n.toString().padLeft(2, '0');
}

class _FieldCard extends StatelessWidget {
  const _FieldCard({
    required this.label,
    required this.value,
    this.highlight = false,
    this.fallback = false,
  });
  final String label;
  final String value;
  final bool highlight;
  final bool fallback;
  @override
  Widget build(BuildContext context) {
    return Card(
      color: highlight ? Colors.amber.shade50 : null,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                fontStyle: fallback ? FontStyle.italic : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoticeCard extends StatelessWidget {
  const _NoticeCard({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, size: 18, color: Colors.blue.shade700),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 12, color: Colors.blue.shade900),
            ),
          ),
        ],
      ),
    );
  }
}
