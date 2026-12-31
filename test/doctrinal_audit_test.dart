import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _readJson(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

List<Map<String, dynamic>> _items(Map<String, dynamic> json, String key) =>
    (json[key] as List).cast<Map<String, dynamic>>();

Map<String, Map<String, dynamic>> _byId(
  List<Map<String, dynamic>> items,
) =>
    {for (final item in items) item['id'] as String: item};

String _associationType(
  Map<String, dynamic> citta,
  String cetasikaId,
) {
  final association = (citta['cetasikaAssociations'] as List)
      .cast<Map<String, dynamic>>()
      .firstWhere((item) => item['cetasikaId'] == cetasikaId);
  return association['type'] as String;
}

int _alwaysCount(List<Map<String, dynamic>> items, String cetasikaId) =>
    items.where((citta) {
      return (citta['cetasikaAssociations'] as List)
          .cast<Map<String, dynamic>>()
          .any((item) {
        return item['cetasikaId'] == cetasikaId && item['type'] == 'always';
      });
    }).length;

void main() {
  final cittas = _byId(_items(_readJson('assets/data/cittas.json'), 'cittas'));
  final cetasikas = _byId(
    _items(_readJson('assets/data/cetasikas.json'), 'cetasikas'),
  );
  final vithis = _items(_readJson('assets/data/vithis.json'), 'vithis');

  group('association audit', () {
    test('CI_028 has ten fixed factors and no energy; CI_029 keeps eleven', () {
      final ci028 = cittas['CI_028']!;
      final ci029 = cittas['CI_029']!;
      final fixed028 = (ci028['cetasikaAssociations'] as List)
          .cast<Map<String, dynamic>>()
          .where((item) => item['type'] == 'always');
      final fixed029 = (ci029['cetasikaAssociations'] as List)
          .cast<Map<String, dynamic>>()
          .where((item) => item['type'] == 'always');

      expect(fixed028, hasLength(10));
      expect(fixed029, hasLength(11));
      expect(_associationType(ci028, 'CS_VIRIYA'), 'never');
      expect(_associationType(ci029, 'CS_VIRIYA'), 'always');
      expect(ci028['doctrinalNote'], contains('10 Tâm sở'));
      expect(ci029['doctrinalNote'], contains('11 Tâm sở'));
    });

    test('the six particular factors match the audited 121-citta table', () {
      final items = cittas.values.toList();
      const expected = <String, int>{
        'CS_VITAKKA': 55,
        'CS_VICARA': 66,
        'CS_ADHIMOKKHA': 110,
        'CS_VIRIYA': 105,
        'CS_PITI': 51,
        'CS_CHANDA': 101,
      };
      for (final entry in expected.entries) {
        expect(_alwaysCount(items, entry.key), entry.value, reason: entry.key);
      }
    });

    test('factor descriptions use the actual counts and retain open notes', () {
      expect(cetasikas['CS_CHANDA']!['descriptionVi'], contains('101 tâm'));
      expect(cetasikas['CS_PANNA']!['descriptionVi'], contains('79 tâm'));
      for (final id in ['CS_SADDHA', 'CS_KAYAPASSADDHI', 'CS_CITTAPASSADDHI']) {
        expect(cetasikas[id]!['descriptionVi'], contains('91 tâm'), reason: id);
      }
      expect(
        cetasikas['CS_VICARA']!['descriptionVi'],
        isNot(contains('Tứ trừ Hoài nghi')),
      );
      expect(
        cetasikas['CS_VICARA']!['descriptionVi'],
        contains('kể cả tâm Si Hoài nghi'),
      );
      for (final id in ['CS_KARUNA', 'CS_MUDITA']) {
        final description = cetasikas[id]!['descriptionVi'] as String;
        expect(description, contains('24 tâm'), reason: id);
        expect(description, contains('28'), reason: id);
        expect(description, contains('tr.19'), reason: id);
        expect(description, contains('tr.85'), reason: id);
        expect(description, contains('VDP-TamSo.pdf'), reason: id);
        expect(description, contains('VDP-TamSoPhoiHop.pdf'), reason: id);
      }
      expect(
        cetasikas['CS_DOSA']!['descriptionVi'],
        contains('VDP-TamSoPhoiHop.pdf'),
      );
      expect(cittas['CI_009']!['doctrinalNote'], contains('17+1'));
      expect(cittas['CI_009']!['doctrinalNote'], contains('20 Tâm sở'));
      expect(cittas['CI_010']!['doctrinalNote'], contains('19+1'));
      expect(cittas['CI_010']!['doctrinalNote'], contains('22 Tâm sở'));
      for (final id in ['CI_009', 'CI_010']) {
        expect(
          cittas[id]!['doctrinalNote'],
          contains('VDP-TamSoPhoiHop.pdf'),
          reason: id,
        );
        expect(cittas[id]!['doctrinalNote'], contains('tr.12'), reason: id);
      }
    });

    test('CI_005 does not retain the rejected desire exclusion', () {
      final note = cittas['CI_005']!['doctrinalNote'] as String;
      expect(note, isNot(contains('(và không có Dục)')));
      expect(_associationType(cittas['CI_005']!, 'CS_CHANDA'), 'always');
    });
  });

  group('localized vithi notes', () {
    for (final locale in ['en', 'ja', 'zh']) {
      test('$locale does not retain the old CI_028 count', () {
        final content = _readJson('assets/content/content_$locale.json');
        final vithis = content['vithis'] as Map<String, dynamic>;
        var found = 0;
        for (final vithi in vithis.values) {
          final steps = vithi['steps'] as Map<String, dynamic>;
          for (final step in steps.values) {
            final note = step['doctrinalNote'];
            if (note is String && note.contains('CI_028')) {
              found++;
              expect(note, contains('10'), reason: '$locale: $note');
              expect(note, isNot(contains('11')), reason: '$locale: $note');
            }
          }
        }
        expect(found, greaterThan(0), reason: '$locale overlay is missing');
      });
    }
  });

  group('M15 adverting factors', () {
    for (final locale in ['vi', 'en', 'si', 'zh']) {
      test('$locale separates five-door 10 from mind-door 11', () {
        final content = _readJson('assets/content/content_$locale.json');
        final modules = content['studyModules'] as Map<String, dynamic>;
        final module = modules['M15_TAM_SO_PHOI_HOP'] as Map<String, dynamic>;
        final sections = (module['lessonSections'] as List)
            .cast<Map<String, dynamic>>();
        final section = sections.firstWhere(
          (item) => item['id'] == 'M15_S05',
        );
        final body = (section['body'] as List).cast<String>();
        final text = body[4];

        expect(text, contains('10'));
        expect(text, contains('11'));
        if (locale == 'vi') {
          expect(text, contains('Khán ngũ môn: 10'));
          expect(text, contains('Khán ý môn: 11'));
        } else if (locale == 'en') {
          expect(text, contains('Five-door adverting has 10 factors'));
          expect(text, contains('Mind-door adverting has 11 factors'));
        } else if (locale == 'zh') {
          expect(text, contains('五门转向有 10'));
          expect(text, contains('意门转向有 11'));
        } else {
          expect(text, contains('පංචද්වාරාවජ්ජන'));
          expect(text, contains('මනෝද්වාරාවජ්ජන'));
        }
      });
    }

    test('English and Chinese source copies agree with runtime content', () {
      final englishSource = _readJson('l10n_work/gen_lessons/M15.json');
      final englishSection =
          englishSource['M15_TAM_SO_PHOI_HOP']['M15_S05'] as Map<String, dynamic>;
      final englishRuntime = _readJson('assets/content/content_en.json');
      final englishModule =
          englishRuntime['studyModules']['M15_TAM_SO_PHOI_HOP']
              as Map<String, dynamic>;
      final englishSections = (englishModule['lessonSections'] as List)
          .cast<Map<String, dynamic>>();
      final englishRuntimeSection = englishSections.firstWhere(
        (item) => item['id'] == 'M15_S05',
      );
      expect(englishSection['summary'], englishRuntimeSection['summary']);
      expect(englishSection['body'][4], englishRuntimeSection['body'][4]);

      final chineseSource = _readJson(
        'l10n_work/zh_batch3_modules/M15_TAM_SO_PHOI_HOP.json',
      );
      final chineseSections = (chineseSource['lessonSections'] as List)
          .cast<Map<String, dynamic>>();
      final chineseSection = chineseSections.firstWhere(
        (item) => item['id'] == 'M15_S05',
      );
      final chineseRuntime = _readJson('assets/content/content_zh.json');
      final chineseModule =
          chineseRuntime['studyModules']['M15_TAM_SO_PHOI_HOP']
              as Map<String, dynamic>;
      final chineseRuntimeSections =
          (chineseModule['lessonSections'] as List)
              .cast<Map<String, dynamic>>();
      final chineseRuntimeSection = chineseRuntimeSections.firstWhere(
        (item) => item['id'] == 'M15_S05',
      );
      expect(chineseSection['summary'], chineseRuntimeSection['summary']);
      expect(chineseSection['body'][4], chineseRuntimeSection['body'][4]);
    });
  });

  group('vithi kamma-result mapping', () {
    test('each javana step returns three distinct result types for moments 1–7', () {
      final expectedNames = {'Hiện Báo', 'Sanh Báo', 'Hậu Báo'};
      final expectedIds = <String, String>{
        'Hiện Báo': 'KM_T_01',
        'Sanh Báo': 'KM_T_02',
        'Hậu Báo': 'KM_T_03',
      };
      final expectedRanges = <String, List<int>>{
        'Hiện Báo': [1],
        'Hậu Báo': [2, 3, 4, 5, 6],
        'Sanh Báo': [7],
      };
      var javanaSteps = 0;

      for (final vithi in vithis) {
        for (final step in (vithi['steps'] as List).cast<Map<String, dynamic>>()) {
          if (step['role'] != 'javana') continue;
          javanaSteps++;
          final results = (step['kammaResults'] as List)
              .cast<Map<String, dynamic>>();
          expect(results, hasLength(3), reason: vithi['id']);
          expect(
            results.map((item) => item['nameShort'] as String).toSet(),
            expectedNames,
            reason: vithi['id'],
          );
          for (final result in results) {
            expect(
              result['kammaId'],
              expectedIds[result['nameShort']],
              reason: vithi['id'],
            );
            expect(
              result['javanaNumbers'],
              expectedRanges[result['nameShort']],
              reason: '${vithi['id']} ${result['nameShort']}',
            );
          }
          final moments = results
              .expand((item) => (item['javanaNumbers'] as List).cast<int>())
              .toList()
            ..sort();
          expect(moments, [1, 2, 3, 4, 5, 6, 7], reason: vithi['id']);
        }
      }
      expect(javanaSteps, 3);
    });
  });
}
