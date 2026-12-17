// test/association_cell_semantics_test.dart
//
// P0-C (accessibility — giai đoạn C theo khuyến nghị C→B→A): mỗi ô ma
// trận phải xuất hiện đúng MỘT node ngữ nghĩa có nhãn có nghĩa cho
// VoiceOver/TalkBack: "Tâm X — Tâm Sở Y: trạng thái liên hệ".
//
// Nhãn do _MatrixGridBody dựng (private) rồi truyền qua
// `AssociationCell.semanticsLabel` — test tại ranh giới công khai:
//   • có label → tìm thấy đúng 1 node đúng nhãn, Text ký hiệu bị trùm
//     (excludeSemantics — "✦" tự nó không giải thích được gì);
//   • không label → giữ nguyên hành vi cũ, không ép node mới.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vdp_app/core/theme/vdp_theme.dart';
import 'package:vdp_app/data/models/citta_model.dart';
import 'package:vdp_app/shared/widgets/association_cell.dart';

Widget _wrap(Widget child) =>
    MaterialApp(home: Scaffold(body: Center(child: child)));

void main() {
  testWidgets('semanticsLabel → đúng một node đúng nhãn, ký hiệu bị trùm',
      (tester) async {
    const label = 'Tâm Mohitta — Tâm Sở Kāya: Luôn luôn';
    await tester.pumpWidget(
      _wrap(const AssociationCell(
        type: AssociationType.always,
        semanticsLabel: label,
      )),
    );

    expect(find.bySemanticsLabel(label), findsOneWidget);
    // Ký hiệu ✦ không còn là node riêng (excludeSemantics).
    expect(find.bySemanticsLabel(VdpSymbols.always), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('không label → không thêm node bắt buộc (hành vi cũ)',
      (tester) async {
    await tester.pumpWidget(
      _wrap(const AssociationCell(type: AssociationType.never)),
    );

    expect(find.byType(AssociationCell), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
