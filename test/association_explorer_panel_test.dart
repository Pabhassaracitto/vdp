import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vdp_app/core/localization/content_catalog.dart';
import 'package:vdp_app/core/theme/vdp_theme.dart';
import 'package:vdp_app/data/models/cetasika_model.dart';
import 'package:vdp_app/data/models/citta_model.dart';
import 'package:vdp_app/features/matrix/association_explorer_panel.dart';
import 'package:vdp_app/l10n/l10n.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<CittaModel> Cittas;
  late List<CetasikaModel> Cetasikas;

  setUpAll(() {
    final cittaRaw = jsonDecode(
      File('assets/data/cittas.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final cetasikaRaw = jsonDecode(
      File('assets/data/cetasikas.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    Cittas = (cittaRaw['cittas'] as List)
        .map((e) => CittaModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    Cetasikas = (cetasikaRaw['cetasikas'] as List)
        .map((e) => CetasikaModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  });

  Future<void> pumpPanel(
    WidgetTester tester, {
    ThemeData? theme,
    double textScale = 1,
    bool reducedMotion = false,
    ValueNotifier<String>? cittaSelection,
  }) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: const Locale('vi'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: theme ?? VdpTheme.lightTheme,
          builder: (context, child) => ContentCatalogScope(
            catalog: ContentCatalog.vietnamese,
            child: MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(textScale),
                disableAnimations: reducedMotion,
              ),
              child: child!,
            ),
          ),
          home: Scaffold(
            body: cittaSelection == null
                ? AssociationExplorerPanel(
                    Cittas: Cittas,
                    Cetasikas: Cetasikas,
                    initialCittaId: 'CI_055',
                    initialCetasikaId: 'CS_SAMMAVACA',
                  )
                : ValueListenableBuilder<String>(
                    valueListenable: cittaSelection,
                    builder: (context, value, _) => AssociationExplorerPanel(
                      Cittas: Cittas,
                      Cetasikas: Cetasikas,
                      initialCittaId: value,
                      initialCetasikaId: 'CS_SAMMAVACA',
                    ),
                  ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  String resultCount(WidgetTester tester) => tester
      .widget<Text>(find.byKey(const Key('association-result-count')))
      .data!;

  AssociationExplorerDirection directionValue(WidgetTester tester) {
    final text = tester.widget<Text>(
      find.byWidgetPredicate(
        (widget) =>
            widget is Text &&
            widget.key is ValueKey<String> &&
            (widget.key as ValueKey<String>).value.startsWith(
              'association-direction-value-',
            ),
      ),
    );
    return (text.key! as ValueKey<String>).value.endsWith(
          'cittaToCetasika',
        )
        ? AssociationExplorerDirection.cittaToCetasika
        : AssociationExplorerDirection.cetasikaToCitta;
  }

  Future<void> chooseDirection(
    WidgetTester tester,
    AssociationExplorerDirection direction,
  ) async {
    await tester.tap(
      find.byKey(const Key('association-direction-selector')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(Key('association-direction-${direction.name}')),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('compact default becomes 52/52 only after explicit request',
      (tester) async {
    await pumpPanel(tester);
    expect(resultCount(tester), '38 / 38');

    await tester.tap(find.byKey(const Key('association-show-all')));
    await tester.pumpAndSettle();
    expect(resultCount(tester), '52 / 52');
    expect(tester.takeException(), isNull);
  });

  testWidgets('a result opens the reverse direction and can return',
      (tester) async {
    await pumpPanel(tester);
    await tester.tap(
      find.byKey(const Key('association-result-CS_PHASSA')),
    );
    await tester.pumpAndSettle();

    expect(
      directionValue(tester),
      AssociationExplorerDirection.cetasikaToCitta,
    );
    expect(
      find.byKey(const Key('association-result-CI_001')),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(const Key('association-result-CI_001')),
    );
    await tester.pumpAndSettle();
    expect(
      directionValue(tester),
      AssociationExplorerDirection.cittaToCetasika,
    );
    expect(resultCount(tester), '19 / 19');
    expect(tester.takeException(), isNull);
  });

  testWidgets('picker search selects SAMMAVACA and reverse shows 48 Citta',
      (tester) async {
    await pumpPanel(tester);
    await chooseDirection(
      tester,
      AssociationExplorerDirection.cetasikaToCitta,
    );
    await tester.tap(find.byKey(const Key('association-selector')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('association-picker-search')),
      'Chánh ngữ',
    );
    await tester.pump();
    await tester.tap(
      find.byKey(const Key('association-picker-CS_SAMMAVACA')),
    );
    await tester.pumpAndSettle();

    expect(resultCount(tester), '48 / 48');
    expect(tester.takeException(), isNull);
  });

  testWidgets('a new shared citta selection updates an open explorer',
      (tester) async {
    final selection = ValueNotifier<String>('CI_055');
    addTearDown(selection.dispose);
    await pumpPanel(tester, cittaSelection: selection);
    expect(resultCount(tester), '38 / 38');

    selection.value = 'CI_001';
    await tester.pumpAndSettle();

    expect(resultCount(tester), '19 / 19');
    expect(tester.takeException(), isNull);
  });

  testWidgets('large font, high contrast and reduced motion do not overflow',
      (tester) async {
    await pumpPanel(
      tester,
      theme: VdpTheme.highContrastTheme,
      textScale: 2,
      reducedMotion: true,
    );
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const Key('association-selector')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
