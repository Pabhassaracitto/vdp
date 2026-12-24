// Unit tests cho utils/vithi_cetasika_diff.dart — chạy trên dữ liệu
// cittas.json THẬT (không bịa giáo lý trong test).

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vdp_app/data/models/citta_model.dart';
import 'package:vdp_app/data/models/vithi_model.dart';
import 'package:vdp_app/features/vithi/utils/vithi_cetasika_diff.dart';
import 'package:vdp_app/features/vithi/utils/vithi_moment.dart';

void main() {
  late Map<String, CittaModel> cittaById;

  Set<String> alwaysIdsOf(CittaModel citta) {
    return {
      for (final a in citta.cetasikaAssociations)
        if (a.type == AssociationType.always) a.cetasikaId,
    };
  }

  setUpAll(() {
    final raw = File('assets/data/cittas.json').readAsStringSync();
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final list = (decoded['cittas'] as List).cast<Map<String, dynamic>>();
    cittaById = {
      for (final item in list) item['id'] as String: CittaModel.fromJson(item),
    };
    expect(cittaById, hasLength(121));
  });

  group('cetasikaSetForStep', () {
    test('single allowed citta: fixed = its always-set, nothing optional', () {
      final set = cetasikaSetForStep(['CI_028'], cittaById);
      final expected = alwaysIdsOf(cittaById['CI_028']!);

      expect(set.fixedIds, expected);
      expect(set.optionalIds, isEmpty);
      expect(set.isEmpty, isFalse);
    });

    test(
        'multiple allowed citta: fixed = intersection, optional = union − intersection',
        () {
      const ids = ['CI_019', 'CI_026', 'CI_027'];
      final set = cetasikaSetForStep(ids, cittaById);

      var expectedFixed = alwaysIdsOf(cittaById[ids.first]!);
      for (final id in ids.skip(1)) {
        expectedFixed = expectedFixed.intersection(alwaysIdsOf(cittaById[id]!));
      }

      expect(set.fixedIds, expectedFixed);
      expect(set.fixedIds.intersection(set.optionalIds), isEmpty);
      expect(set.possibleIds.length, greaterThan(set.fixedIds.length));
    });

    test('empty or unknown ids resolve to the empty set', () {
      expect(cetasikaSetForStep([], cittaById).isEmpty, isTrue);
      expect(cetasikaSetForStep(['NOT_A_CITTA'], cittaById).isEmpty, isTrue);
    });

    test('the 7 universal cetasikas are fixed for every sampled step', () {
      const universal = {
        'CS_PHASSA',
        'CS_VEDANA',
        'CS_SANNA',
        'CS_CETANA',
        'CS_EKAGGATA',
        'CS_JIVITINDRIYA',
        'CS_MANASIKARA',
      };
      const samples = [
        ['CI_028'], // panca dvaravajjana
        ['CI_013', 'CI_014'], // dvipanca vinnana options
        ['CI_001', 'CI_012', 'CI_055'], // javana options
      ];
      for (final ids in samples) {
        final set = cetasikaSetForStep(ids, cittaById);
        expect(
          set.fixedIds.containsAll(universal),
          isTrue,
          reason: '7 Biến hành phải cố định ở $ids',
        );
      }
    });

    test('real five-door data: forward transitions change the set', () {
      final raw = File('assets/data/vithis.json').readAsStringSync();
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final source = (decoded['vithis'] as List)
          .cast<Map<String, dynamic>>()
          .firstWhere((item) => item['id'] == 'VT_NGU_MON_RATLON');
      final vithi = VithiModel.fromJson(source);

      CetasikaSet setAt(int stepIndex) => cetasikaSetForStep(
            vithi.steps[stepIndex].allowedCittaIds,
            cittaById,
          );

      // Bhavaṅga → Khán ngũ môn: dàn tâm sở thu hẹp (mất dần tịnh hảo /
      // biệt cảnh của các tâm hộ kiếp) — chiều "-".
      final shrink = diffCetasikaSets(current: setAt(3), previous: setAt(0));
      expect(shrink.hasChanges, isTrue);
      expect(
        shrink.removedFixed.union(shrink.removedOptional),
        isNotEmpty,
        reason: 'rời hộ kiếp phải có tâm sở tắt',
      );

      // Voṭṭhapana → Javana: dàn tâm sở mở rộng (thêm nhóm thiện/bất thiện
      // theo tâm quả thật) — chiều "+".
      final grow = diffCetasikaSets(current: setAt(8), previous: setAt(7));
      expect(grow.hasChanges, isTrue);
      expect(
        grow.addedFixed.union(grow.addedOptional),
        isNotEmpty,
        reason: 'vào Javana phải có tâm sở khởi',
      );
    });
  });

  group('diffCetasikaSets', () {
    test('first moment (previous == null): everything added, none removed', () {
      const current = CetasikaSet(fixedIds: {'A', 'B'}, optionalIds: {'C'});
      final diff = diffCetasikaSets(current: current, previous: null);

      expect(diff.previous, isNull);
      expect(diff.addedFixed, {'A', 'B'});
      expect(diff.addedOptional, {'C'});
      expect(diff.removedFixed, isEmpty);
      expect(diff.removedOptional, isEmpty);
      expect(diff.hasChanges, isTrue);
    });

    test('identical consecutive moments produce no changes', () {
      const set = CetasikaSet(fixedIds: {'A'}, optionalIds: {'B'});
      final diff = diffCetasikaSets(current: set, previous: set);

      expect(diff.hasChanges, isFalse);
      expect(diff.isAdded('A'), isFalse);
      expect(diff.isRemoved('B'), isFalse);
      expect(diff.isPresent('A'), isTrue);
    });

    test('splits added/removed by the side they came from', () {
      const previous = CetasikaSet(
        fixedIds: {'keep', 'goneFixed'},
        optionalIds: {'goneOpt'},
      );
      const current = CetasikaSet(
        fixedIds: {'keep', 'newFixed'},
        optionalIds: {'newOpt'},
      );
      final diff = diffCetasikaSets(current: current, previous: previous);

      expect(diff.addedFixed, {'newFixed'});
      expect(diff.addedOptional, {'newOpt'});
      expect(diff.removedFixed, {'goneFixed'});
      expect(diff.removedOptional, {'goneOpt'});
      expect(diff.isPresent('keep'), isTrue);
      expect(diff.isPresent('goneOpt'), isFalse);
      expect(diff.isAdded('newFixed'), isTrue);
      expect(diff.isRemoved('goneOpt'), isTrue);
    });

    test('optional → fixed upgrade keeps membership (no diff entry)', () {
      const previous = CetasikaSet(fixedIds: {}, optionalIds: {'A'});
      const current = CetasikaSet(fixedIds: {'A'}, optionalIds: {});
      final diff = diffCetasikaSets(current: current, previous: previous);

      expect(diff.hasChanges, isFalse);
      expect(diff.isPresent('A'), isTrue);
    });
  });

  group('safeStepIndex', () {
    test('clamps into the valid moment range', () {
      expect(safeStepIndex(0, 17), 0);
      expect(safeStepIndex(-3, 17), 0);
      expect(safeStepIndex(5, 17), 5);
      expect(safeStepIndex(17, 17), 16);
      expect(safeStepIndex(99, 17), 16);
      expect(safeStepIndex(5, 0), 0);
    });
  });
}
