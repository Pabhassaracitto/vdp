import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'review_screen.dart';

/// Local, manually transferable suggestions. They never modify the catalog.
class LocalSuggestionsScreen extends StatefulWidget {
  const LocalSuggestionsScreen({super.key, required this.locale, required this.paliKey, required this.currentText, this.englishFallback});
  final String locale;
  final String paliKey;
  final String currentText;
  final String? englishFallback;

  @override
  State<LocalSuggestionsScreen> createState() => _LocalSuggestionsScreenState();
}

class _LocalSuggestionsScreenState extends State<LocalSuggestionsScreen> {
  static const _key = 'local_suggestions_v1';
  static const _schema = 'vdp.local_suggestions.v1';
  List<Map<String, String>> _all = [];
  String? _selected;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  List<Map<String, String>> _parse(Object? raw) {
    if (raw is! List) throw const FormatException('Invalid suggestions list');
    return raw.map((e) {
      if (e is! Map || e['id'] is! String || e['locale'] is! String ||
          e['paliKey'] is! String || e['text'] is! String || e['reason'] is! String ||
          (e['id'] as String).isEmpty || (e['locale'] as String).isEmpty ||
          (e['paliKey'] as String).isEmpty || (e['text'] as String).trim().isEmpty) {
        throw const FormatException('Invalid suggestion');
      }
      return <String, String>{for (final k in ['id', 'locale', 'paliKey', 'text', 'reason']) k: e[k] as String};
    }).toList();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      final items = raw == null ? <Map<String, String>>[] : _parse(jsonDecode(raw));
      if (mounted) setState(() { _all = items; _loading = false; });
    } catch (_) {
      if (mounted) setState(() { _error = 'Không đọc được dữ liệu trên thiết bị. Không ghi đè dữ liệu này.'; _loading = false; });
    }
  }

  Future<void> _save(List<Map<String, String>> items) async {
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setString(_key, jsonEncode(items))) throw StateError('Save failed');
    if (mounted) setState(() => _all = items);
  }

  Future<void> _add() async {
    final text = TextEditingController();
    final reason = TextEditingController();
    final result = await showDialog<List<String>>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Đề xuất bản dịch'),
        content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: text, minLines: 2, maxLines: 5, decoration: const InputDecoration(labelText: 'Bản đề xuất')),
          TextField(controller: reason, maxLines: 3, decoration: const InputDecoration(labelText: 'Lý do / nguồn (tùy chọn)')),
        ])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Hủy')),
          FilledButton(onPressed: () { if (text.text.trim().isNotEmpty) Navigator.pop(dialogContext, [text.text.trim(), reason.text.trim()]); }, child: const Text('Lưu')),
        ],
      ),
    );
    text.dispose();
    reason.dispose();
    if (result == null) return;
    final random = Random.secure();
    final id = List.generate(16, (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
    try {
      await _save([..._all, {'id': id, 'locale': widget.locale, 'paliKey': widget.paliKey, 'text': result[0], 'reason': result[1]}]);
      if (mounted) setState(() => _selected = id);
    } catch (_) { _message('Không lưu được đề xuất.'); }
  }

  void _message(String message) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _export() async {
    final data = {'schema': _schema, 'suggestions': _all.where((s) => s['locale'] == widget.locale).toList()};
    try {
      await Clipboard.setData(ClipboardData(text: const JsonEncoder.withIndent('  ').convert(data)));
      _message('Đã sao chép đề xuất của ngôn ngữ này. Gửi JSON cho người duyệt.');
    } catch (_) { _message('Không sao chép được.'); }
  }

  Future<void> _import() async {
    final controller = TextEditingController();
    final raw = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Nhập đề xuất JSON'),
      content: TextField(controller: controller, minLines: 4, maxLines: 10, decoration: const InputDecoration(hintText: 'Dán JSON đã xuất')),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
        FilledButton(onPressed: () => Navigator.pop(ctx, controller.text), child: const Text('Nhập'))],
    ));
    controller.dispose();
    if (raw == null) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map || decoded['schema'] != _schema) throw const FormatException();
      final incoming = _parse(decoded['suggestions']);
      if (incoming.any((s) => s['locale'] != widget.locale)) throw const FormatException();
      final merged = [..._all];
      for (final item in incoming) {
        final matches = merged.where((s) => s['id'] == item['id']);
        if (matches.isNotEmpty) {
          if (jsonEncode(matches.first) != jsonEncode(item)) throw const FormatException('Conflicting ID');
        } else {
          merged.add(item);
        }
      }
      await _save(merged);
      _message('Đã nhập đề xuất; không thay đổi nội dung học.');
    } catch (_) { _message('JSON không hợp lệ, khác ngôn ngữ, hoặc trùng ID với nội dung khác. Không nhập.'); }
  }

  @override
  Widget build(BuildContext context) {
    final items = _all.where((s) => s['locale'] == widget.locale && s['paliKey'] == widget.paliKey).toList();
    final selected = items.where((s) => s['id'] == _selected).toList();
    return Scaffold(
      appBar: AppBar(title: Text('Đề xuất · ${widget.paliKey}')),
      body: _loading ? const Center(child: CircularProgressIndicator()) : ListView(padding: const EdgeInsets.all(16), children: [
        const Text('Bản nháp chưa được duyệt. Đề xuất và phiếu chỉ lưu trên thiết bị; xuất JSON để chia sẻ. Chọn đề xuất để xem và ghi phiếu, không tự thay nội dung học.'),
        const SizedBox(height: 12),
        Text('Bản hiện tại (${widget.locale}):', style: Theme.of(context).textTheme.titleSmall),
        SelectableText(widget.currentText),
        if (_error != null) Text(_error!),
        if (_error == null) ...[
          Wrap(spacing: 8, children: [
            OutlinedButton(onPressed: _add, child: const Text('Thêm đề xuất')),
            OutlinedButton(onPressed: _export, child: const Text('Xuất JSON')),
            OutlinedButton(onPressed: _import, child: const Text('Nhập JSON')),
          ]),
          if (items.isEmpty) const Text('Chưa có đề xuất cho mục này.'),
          for (final item in items)
            RadioListTile<String>(value: item['id']!, groupValue: _selected,
              onChanged: (value) => setState(() => _selected = value),
              title: Text(item['text']!),
              subtitle: item['reason']!.isEmpty ? null : Text(item['reason']!)),
          if (selected.isNotEmpty)
            FilledButton(onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ReviewScreen(
              locale: widget.locale, paliKey: widget.paliKey, currentText: widget.currentText,
              englishFallback: widget.englishFallback, suggestionId: selected.first['id'], suggestionText: selected.first['text'],
            ))), child: const Text('Xem và ghi phiếu cho đề xuất')),
          TextButton(onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ReviewScreen(
            locale: widget.locale, paliKey: widget.paliKey, currentText: widget.currentText, englishFallback: widget.englishFallback,
          ))), child: const Text('Ghi phiếu cho bản hiện tại')),
        ],
      ]),
    );
  }
}
