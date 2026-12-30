import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vdp_app/core/navigation/app_deep_link.dart';
import 'package:vdp_app/data/models/cetasika_model.dart';
import 'package:vdp_app/data/models/citta_model.dart';
import 'package:vdp_app/data/models/vithi_model.dart';
import 'package:vdp_app/data/repositories/vdp_repository.dart';
import 'package:vdp_app/features/vithi/providers/vithi_providers.dart';
import 'package:vdp_app/features/vithi/utils/vithi_javana_transition.dart';
import 'package:vdp_app/features/vithi/utils/vithi_moment.dart';
import 'package:vdp_app/features/vithi/utils/vithi_ui_text.dart';
import 'package:vdp_app/features/vithi/widgets/vithi_javana_picker.dart';
import 'package:vdp_app/features/vithi/widgets/vithi_javana_transition_card.dart';
import 'package:vdp_app/l10n/l10n.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late VithiModel vithi;
  late List<VithiMoment> moments;
  late Map<String, CittaModel> cittaById;
  late List<CetasikaModel> cetasikas;

  setUpAll(() {
    final cittaJson = jsonDecode(
      File('assets/data/cittas.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    cittaById = {
      for (final item in (cittaJson['cittas'] as List)
          .cast<Map<String, dynamic>>())
        item['id'] as String: CittaModel.fromJson(item),
    };
    final cetasikaJson = jsonDecode(
      File('assets/data/cetasikas.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    cetasikas = (cetasikaJson['cetasikas'] as List)
        .map((item) => CetasikaModel.fromJson(
              Map<String, dynamic>.from(item as Map),
            ))
        .toList();
    final vithiJson = jsonDecode(
      File('assets/data/vithis.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final source = (vithiJson['vithis'] as List)
        .cast<Map<String, dynamic>>()
        .firstWhere((item) => item['id'] == 'VT_NGU_MON_RATLON');
    vithi = VithiModel.fromJson(source);
    moments = VithiMomentSequence.fromVithi(vithi);
  });

  test('Beta javana deep link initializes the shared citta selection', () {
    final link = AppDeepLink.parse('#/vithi?javana=009');
    final container = ProviderContainer(
      overrides: [
        requestedVithiDeepLinkProvider.overrideWith((ref) => link),
      ],
    );
    addTearDown(container.dispose);

    expect(container.read(selectedJavanaCittaIdProvider), 'CI_009');
  });

  MaterialApp app(Widget child) => MaterialApp(
        locale: const Locale('vi'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(body: SingleChildScrollView(child: child)),
      );

  testWidgets('transition card shows separate fixed/optional counts and links',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final transition = javanaTransitionForMoments(
      moments,
      cittaById,
      selectedJavanaCittaId: 'CI_055',
    )!;
    var openedJavana = false;
    String? comparedCitta;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          javanaTransitionProvider.overrideWithValue(transition),
          cetasikasProvider.overrideWithValue(cetasikas),
        ],
        child: app(
          VithiJavanaTransitionCard(
            vithi: vithi,
            totalMoments: moments.length,
            onOpenJavana: () => openedJavana = true,
            onCompareCitta: (id) => comparedCitta = id,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('vithi-javana-transition')), findsOneWidget);

    await tester.tap(find.byType(ExpansionTile));
    await tester.pumpAndSettle();
    expect(find.textContaining('22:'), findsOneWidget);
    expect(find.textContaining('5:'), findsOneWidget);

    await tester.tap(find.byType(OutlinedButton));
    expect(comparedCitta, 'CI_055');
    await tester.tap(find.byType(FilledButton));
    expect(openedJavana, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Javana picker uses every allowed citta from the real step',
      (tester) async {
    final moment = moments.firstWhere(
      (item) =>
          item.step.role == VithiStepRole.javana && item.occurrence == 1,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activeVithiMomentProvider.overrideWithValue(moment),
          vithiCittaByIdProvider.overrideWithValue(cittaById),
        ],
        child: app(const VithiJavanaPicker()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('vithi-javana-picker')), findsOneWidget);
    final dropdown = tester.widget<DropdownButton<String>>(
      find.byType(DropdownButton<String>),
    );
    expect(dropdown.value, 'CI_055');
    expect(dropdown.items, hasLength(moment.step.allowedCittaIds.length));
    expect(find.textContaining('Tâm có thể sanh'), findsOneWidget);
    expect(find.textContaining('Tâm sở theo sát-na'), findsOneWidget);
    expect(find.textContaining('cố định'), findsOneWidget);
    expect(
      find.textContaining('So sánh với sát-na trước'),
      findsOneWidget,
    );

    final alternative = moment.step.allowedCittaIds.firstWhere(
      (id) => id != 'CI_055',
    );
    dropdown.onChanged!(alternative);
    await tester.pump();
    expect(
      tester.widget<DropdownButton<String>>(
        find.byType(DropdownButton<String>),
      ).value,
      alternative,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Javana picker text resources cover every supported UI locale',
      (tester) async {
    final rendered = <String, List<String>>{};

    for (final locale in AppLocalizations.supportedLocales) {
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Builder(
            key: ValueKey(locale.toString()),
            builder: (context) {
              rendered[locale.toString()] = [
                VithiUiText.possibleCittas(context, 39),
                VithiUiText.cetasikaTitle(context),
                VithiUiText.cetasikaSummary(context, 1, 2),
                VithiUiText.cetasikaCompareTooltip(context),
              ];
              return const SizedBox.shrink();
            },
          ),
        ),
      );
    }

    expect(rendered, hasLength(AppLocalizations.supportedLocales.length));
    final english = rendered['en']!;
    for (final locale in AppLocalizations.supportedLocales) {
      final values = rendered[locale.toString()]!;
      for (var i = 0; i < values.length; i++) {
        expect(
          values[i].trim().isNotEmpty,
          isTrue,
          reason: 'Empty picker text for ${locale.toString()} ($i)',
        );
        if (locale.languageCode == 'en') continue;
        expect(
          values[i],
          isNot(equals(english[i])),
          reason: 'English fallback for ${locale.toString()} ($i)',
        );
      }
    }
    expect(tester.takeException(), isNull);
  });
}
