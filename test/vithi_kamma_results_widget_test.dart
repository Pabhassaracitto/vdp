import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vdp_app/data/models/vithi_model.dart';
import 'package:vdp_app/features/vithi/utils/vithi_moment.dart';
import 'package:vdp_app/features/vithi/widgets/vithi_detail_panel.dart';
import 'package:vdp_app/l10n/l10n.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Javana detail keeps all three kamma results separate', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final raw = File('assets/data/vithis.json').readAsStringSync();
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final source = (decoded['vithis'] as List)
        .cast<Map<String, dynamic>>()
        .firstWhere((item) => item['id'] == 'VT_NGU_MON_RATLON');
    final vithi = VithiModel.fromJson(source);
    final moment = VithiMomentSequence.fromVithi(vithi).firstWhere(
          (item) =>
              item.step.role == VithiStepRole.javana && item.occurrence == 1,
        );

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(
            body: SingleChildScrollView(
              child: VithiDetailPanel(
                vithi: vithi,
                moment: moment,
                totalMoments: 17,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Javana 1'), findsOneWidget);
    expect(find.text('Javana 2, 3, 4, 5, 6'), findsOneWidget);
    expect(find.text('Javana 7'), findsOneWidget);
    expect(find.text('Hiện Báo'), findsOneWidget);
    expect(find.text('Sanh Báo'), findsOneWidget);
    expect(find.text('Hậu Báo'), findsOneWidget);
    expect(find.text('Hậu Hậu Báo'), findsNothing);
  });
}
