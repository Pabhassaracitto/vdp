import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vdp_app/core/theme/vdp_theme.dart';
import 'package:vdp_app/l10n/l10n.dart';
import 'package:vdp_app/shared/widgets/association_symbol_guide.dart';

Future<void> _openGuide(WidgetTester tester, Locale locale) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: AssociationSymbolGuideButton(includeMomentComparison: true),
      ),
    ),
  );
  await tester.tap(find.byIcon(Icons.info_outline_rounded));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('guide explains comparison and matrix symbols on demand', (
    tester,
  ) async {
    await _openGuide(tester, const Locale('en'));

    expect(find.text('Appears compared with the previous moment.'), findsOneWidget);
    expect(find.text('Disappears compared with the previous moment.'), findsOneWidget);
    expect(find.text(VdpSymbols.always), findsOneWidget);
    expect(find.text(VdpSymbols.sometimes), findsOneWidget);
    expect(find.text(VdpSymbols.never), findsOneWidget);
    expect(find.text('Invariable'), findsOneWidget);
    expect(find.text('Variable'), findsOneWidget);
    expect(find.text('Absent'), findsOneWidget);
  });

  testWidgets('unauthored UI locale falls back to English guide copy', (
    tester,
  ) async {
    await _openGuide(tester, const Locale('fr'));

    expect(find.text('Appears compared with the previous moment.'), findsOneWidget);
    expect(find.text('Present in every allowed citta at this moment.'), findsOneWidget);
  });

  testWidgets('Sinhala guide copy is used when available', (tester) async {
    await _openGuide(tester, const Locale('si'));

    expect(
      find.text('පෙර ක්ෂණයට වඩා මෙම ක්ෂණයේ ඇති වේ.'),
      findsOneWidget,
    );
    expect(
      find.text('මෙම අවස්ථාවෙහි අනුමත සෑම සිතකම පවතී.'),
      findsOneWidget,
    );
  });
}
