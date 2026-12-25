import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:vdp_app/data/models/cetasika_model.dart';
import 'package:vdp_app/data/models/citta_model.dart';
import 'package:vdp_app/features/matrix/association_explorer_index.dart';

void main() {
  late List<CittaModel> Cittas;
  late List<CetasikaModel> Cetasikas;
  late AssociationExplorerIndex index;

  setUpAll(() {
    final cittaRaw = jsonDecode(
      File('assets/data/cittas.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final cetasikaRaw = jsonDecode(
      File('assets/data/cetasikas.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    Cittas = (cittaRaw['cittas'] as List)
        .map((e) => CittaModel.fromJson(Map<String, dynamic>.from(e)))
        .toList()
      ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
    Cetasikas = (cetasikaRaw['cetasikas'] as List)
        .map((e) => CetasikaModel.fromJson(Map<String, dynamic>.from(e)))
        .toList()
      ..sort((a, b) => a.traditionalOrder.compareTo(b.traditionalOrder));
    index = AssociationExplorerIndex(Cittas, Cetasikas);
  });

  int cittaIndex(String id) =>
      Cittas.indexWhere((citta) => citta.id == id);
  int cetasikaIndex(String id) =>
      Cetasikas.indexWhere((cetasika) => cetasika.id == id);

  test('SAMMAVACA reverse view has the same 48/40/8 counts as Beta', () {
    final matches = index.cittaIndicesForCetasika(
      cetasikaIndex('CS_SAMMAVACA'),
    );
    expect(matches, hasLength(48));
    expect(
      index.cittaIndicesForCetasika(
        cetasikaIndex('CS_SAMMAVACA'),
        type: AssociationType.always,
      ),
      hasLength(40),
    );
    expect(
      index.cittaIndicesForCetasika(
        cetasikaIndex('CS_SAMMAVACA'),
        type: AssociationType.sometimes,
      ),
      hasLength(8),
    );
  });

  test('CI_055 compact view contains 38 present factors; full view has 52', () {
    final row = cittaIndex('CI_055');
    expect(
      index.cetasikaIndicesForCitta(row, includeNever: false),
      hasLength(38),
    );
    expect(
      index.cetasikaIndicesForCitta(row, includeNever: true),
      hasLength(52),
    );
    expect(
      index.cetasikaIndicesForCitta(
        row,
        type: AssociationType.always,
      ),
      hasLength(33),
    );
    expect(
      index.cetasikaIndicesForCitta(
        row,
        type: AssociationType.sometimes,
      ),
      hasLength(5),
    );
  });

  test('every non-never relation is reachable in both directions', () {
    for (var row = 0; row < Cittas.length; row++) {
      for (var col = 0; col < Cetasikas.length; col++) {
        final type = index.typeAt(row, col);
        if (type == AssociationType.never) continue;
        expect(
          index.cittaIndicesForCetasika(col, type: type),
          contains(row),
          reason: 'Missing reverse link ${Cittas[row].id} × '
              '${Cetasikas[col].id}',
        );
        expect(
          index.cetasikaIndicesForCitta(row, type: type),
          contains(col),
          reason: 'Missing forward link ${Cittas[row].id} × '
              '${Cetasikas[col].id}',
        );
      }
    }
  });

  test('invalid indices are safe and never fabricate a relation', () {
    expect(index.typeAt(-1, 0), AssociationType.never);
    expect(index.typeAt(0, 999), AssociationType.never);
    expect(index.cittaIndicesForCetasika(-1), isEmpty);
    expect(index.cetasikaIndicesForCitta(999), isEmpty);
  });
}
