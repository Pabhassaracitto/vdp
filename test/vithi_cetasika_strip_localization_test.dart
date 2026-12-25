import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vdp_app/core/localization/content_catalog.dart';
import 'package:vdp_app/data/models/cetasika_model.dart';
import 'package:vdp_app/data/repositories/vdp_repository.dart';
import 'package:vdp_app/features/vithi/providers/vithi_providers.dart';
import 'package:vdp_app/features/vithi/utils/vithi_cetasika_diff.dart';
import 'package:vdp_app/features/vithi/widgets/vithi_cetasika_strip.dart';
import 'package:vdp_app/l10n/l10n.dart';

late CetasikaModel _cetasika;

Future<void> _pumpStrip(WidgetTester tester, ContentCatalog catalog) async {
  final set = CetasikaSet(
    fixedIds: {_cetasika.id},
    optionalIds: {},
  );
  final container = ProviderContainer(
    overrides: [
      cetasikasProvider.overrideWithValue([_cetasika]),
      activeMomentCetasikaSetProvider.overrideWithValue(set),
      cetasikaDiffProvider.overrideWithValue(
        diffCetasikaSets(current: set, previous: set),
      ),
    ],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: ContentCatalogScope(
          catalog: catalog,
          child: const Scaffold(body: VithiCetasikaStrip()),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    final raw = File('assets/data/cetasikas.json').readAsStringSync();
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final source = (decoded['cetasikas'] as List)
        .cast<Map<String, dynamic>>()
        .firstWhere((item) => item['id'] == 'CS_PHASSA');
    _cetasika = CetasikaModel.fromJson(source);
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('strip uses the selected priority content language', (tester) async {
    const sinhalaName = 'ඵස්ස';
    final catalog = ContentCatalog(
      locale: 'si',
      data: {
        'cetasikas': {
          _cetasika.id: {
            'name': sinhalaName,
            'shortName': sinhalaName,
            'description': 'විස්තරය',
          },
        },
      },
    );

    await _pumpStrip(tester, catalog);

    expect(find.text(sinhalaName), findsOneWidget);
    expect(find.text(_cetasika.nameShort), findsNothing);
  });

  testWidgets('strip uses English for a missing translated field', (tester) async {
    final english = ContentCatalog(
      locale: 'en',
      data: {
        'cetasikas': {
          _cetasika.id: {
            'name': 'Contact',
            'shortName': 'Contact',
            'description': 'English description',
          },
        },
      },
    );
    final partialSinhala = ContentCatalog(
      locale: 'si',
      data: {
        'cetasikas': {
          _cetasika.id: {'name': 'ඵස්ස'},
        },
      },
      fallbacks: [english],
    );

    await _pumpStrip(tester, partialSinhala);

    expect(find.text('Contact'), findsOneWidget);
    expect(find.text(_cetasika.nameShort), findsNothing);
  });
}
