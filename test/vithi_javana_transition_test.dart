import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vdp_app/data/models/citta_model.dart';
import 'package:vdp_app/data/models/vithi_model.dart';
import 'package:vdp_app/features/vithi/utils/vithi_javana_transition.dart';
import 'package:vdp_app/features/vithi/utils/vithi_moment.dart';

void main() {
  late Map<String, CittaModel> cittaById;
  late VithiModel vithi;
  late List<VithiMoment> moments;

  Set<String> alwaysIdsOf(CittaModel citta) => {
        for (final association in citta.cetasikaAssociations)
          if (association.type == AssociationType.always)
            association.cetasikaId,
      };

  Set<String> sometimesIdsOf(CittaModel citta) => {
        for (final association in citta.cetasikaAssociations)
          if (association.type == AssociationType.sometimes)
            association.cetasikaId,
      };

  setUpAll(() {
    final cittaJson = jsonDecode(
      File('assets/data/cittas.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    cittaById = {
      for (final item in (cittaJson['cittas'] as List).cast<Map<String, dynamic>>())
        item['id'] as String: CittaModel.fromJson(item),
    };
    final vithiJson = jsonDecode(
      File('assets/data/vithis.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final source = (vithiJson['vithis'] as List)
        .cast<Map<String, dynamic>>()
        .firstWhere((item) => item['id'] == 'VT_NGU_MON_RATLON');
    vithi = VithiModel.fromJson(source);
    moments = VithiMomentSequence.fromVithi(vithi);
  });

  test('uses the existing Flutter moment sequence and the Voṭṭhapana → Javana #1 boundary', () {
    final transition = javanaTransitionForMoments(
      moments,
      cittaById,
      selectedJavanaCittaId: 'CI_055',
    );

    // Keep the Flutter player's established 17 selectable moments. Beta's
    // additional lifespan tiles are a separate representation, not a reason
    // to change this shared sequence or its existing counts.
    expect(moments, hasLength(17));
    expect(transition, isNotNull);
    expect(transition!.previousIndex, 7);
    expect(transition.javanaIndex, 8);
    expect(transition.previousMoment.step.role, VithiStepRole.vottHapana);
    expect(transition.javanaMoment.step.role, VithiStepRole.javana);
    expect(transition.javanaMoment.occurrence, 1);
    expect(transition.javanaCittaId, 'CI_055');
  });

  test('retains fixed/optional semantics from the shared citta associations', () {
    final transition = javanaTransitionForMoments(
      moments,
      cittaById,
      selectedJavanaCittaId: 'CI_055',
    )!;
    final previousCitta = cittaById['CI_029']!;
    final selectedCitta = cittaById['CI_055']!;

    expect(transition.previousSet.fixedIds, alwaysIdsOf(previousCitta));
    expect(transition.previousSet.optionalIds, isEmpty);
    expect(transition.currentSet.fixedIds, alwaysIdsOf(selectedCitta));
    expect(transition.currentSet.optionalIds, sometimesIdsOf(selectedCitta));
    expect(
      transition.currentSet.possibleIds,
      alwaysIdsOf(selectedCitta).union(sometimesIdsOf(selectedCitta)),
    );
    // Keep Beta's fixed/optional distinction visible without changing the
    // shared possible-set diff used by the existing Flutter tests.
    expect(
      transition.diff.addedFixed,
      alwaysIdsOf(selectedCitta).difference(alwaysIdsOf(previousCitta)),
    );
    expect(transition.diff.addedOptional, sometimesIdsOf(selectedCitta));
    expect(transition.diff.removedFixed, isEmpty);
    expect(transition.diff.removedOptional, isEmpty);
    expect(
      transition.diff.addedFixed.union(transition.diff.addedOptional),
      transition.currentSet.possibleIds.difference(
        transition.previousSet.possibleIds,
      ),
    );
    expect(
      transition.diff.removedFixed.union(transition.diff.removedOptional),
      transition.previousSet.possibleIds.difference(
        transition.currentSet.possibleIds,
      ),
    );
  });

  test('validates a requested citta against the current step and can change it', () {
    expect(resolveJavanaCittaId(['CI_001', 'CI_055'], 'not-allowed'), 'CI_055');
    expect(resolveJavanaCittaId(['CI_001'], 'CI_055'), 'CI_001');
    expect(resolveJavanaCittaId(const [], null), '');

    final first = javanaTransitionForMoments(
      moments,
      cittaById,
      selectedJavanaCittaId: 'CI_001',
    )!;
    final second = javanaTransitionForMoments(
      moments,
      cittaById,
      selectedJavanaCittaId: 'CI_055',
    )!;
    expect(first.javanaCittaId, 'CI_001');
    expect(first.currentSet.fixedIds, alwaysIdsOf(cittaById['CI_001']!));
    expect(second.currentSet.fixedIds, alwaysIdsOf(cittaById['CI_055']!));
  });
}
