// Pure, data-driven lookup for the hybrid association explorer.
//
// The matrix and this explorer deliberately share [buildAssociationTable].
// There is no second doctrinal mapping here: every result is derived from the
// same CittaModel.cetasikaAssociations data used by the 121 × 52 matrix.

import 'dart:typed_data';

import '../../data/models/cetasika_model.dart';
import '../../data/models/citta_model.dart';
import 'matrix_assoc_table.dart';

/// Indexed views over the existing citta × cetasika association table.
///
/// Indices refer to the exact lists passed to the constructor. The explorer
/// sorts those lists once (citta by orderIndex, cetasika by traditionalOrder)
/// before creating this object.
class AssociationExplorerIndex {
  AssociationExplorerIndex(
    List<CittaModel> Cittas,
    List<CetasikaModel> Cetasikas,
  )   : Cittas = List<CittaModel>.unmodifiable(Cittas),
        Cetasikas = List<CetasikaModel>.unmodifiable(Cetasikas),
        _table = buildAssociationTable(Cittas, Cetasikas);

  final List<CittaModel> Cittas;
  final List<CetasikaModel> Cetasikas;
  final Uint8List _table;

  int get cittaCount => Cittas.length;
  int get cetasikaCount => Cetasikas.length;

  AssociationType typeAt(int cittaIndex, int cetasikaIndex) {
    if (cittaIndex < 0 ||
        cittaIndex >= Cittas.length ||
        cetasikaIndex < 0 ||
        cetasikaIndex >= Cetasikas.length) {
      return AssociationType.never;
    }
    return AssociationType.values[_table[cittaIndex * cetasikaCount + cetasikaIndex]];
  }

  /// Cittas in which the selected cetasika is present.
  ///
  /// By default `never` rows are omitted. Passing [type] restricts the result
  /// to one of always/sometimes/never; callers normally use always or sometimes.
  List<int> cittaIndicesForCetasika(
    int cetasikaIndex, {
    AssociationType? type,
  }) {
    if (cetasikaIndex < 0 || cetasikaIndex >= cetasikaCount) {
      return const <int>[];
    }
    return <int>[
      for (var cittaIndex = 0; cittaIndex < cittaCount; cittaIndex++)
        if (_matches(typeAt(cittaIndex, cetasikaIndex), type, false))
          cittaIndex,
    ];
  }

  /// Cetasikas belonging to the selected citta.
  ///
  /// [includeNever] is false by default, which keeps the normal view compact.
  /// The full 52-item view explicitly opts in with `includeNever: true`.
  List<int> cetasikaIndicesForCitta(
    int cittaIndex, {
    AssociationType? type,
    bool includeNever = false,
  }) {
    if (cittaIndex < 0 || cittaIndex >= cittaCount) {
      return const <int>[];
    }
    return <int>[
      for (var cetasikaIndex = 0;
          cetasikaIndex < cetasikaCount;
          cetasikaIndex++)
        if (_matches(
          typeAt(cittaIndex, cetasikaIndex),
          type,
          includeNever,
        ))
          cetasikaIndex,
    ];
  }

  bool _matches(
    AssociationType actual,
    AssociationType? requested,
    bool includeNever,
  ) {
    if (requested != null) return actual == requested;
    return includeNever || actual != AssociationType.never;
  }
}
