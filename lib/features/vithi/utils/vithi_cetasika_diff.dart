// lib/features/vithi/utils/vithi_cetasika_diff.dart
//
// Pure logic for deriving the cetasika presence of a timeline moment and the
// +/− difference against the previous moment. No Flutter imports so the rules
// can be unit-tested headlessly against the real cittas.json dataset.

import '../../../data/models/citta_model.dart';

/// Presence sets for one moment of the timeline, resolved from the set of
/// citta ids a step allows (`VithiStep.allowedCittaIds`).
///
/// - [fixedIds]: cetasikas that are `always` present in EVERY allowed citta —
///   guaranteed at this moment whatever citta actually arises.
/// - [optionalIds]: cetasikas that are `always` or `sometimes` present in at
///   least one allowed citta, but not in all of them — they depend on which
///   citta actually takes the doorway.
class CetasikaSet {
  const CetasikaSet({
    required this.fixedIds,
    required this.optionalIds,
  });

  static const CetasikaSet empty =
      CetasikaSet(fixedIds: {}, optionalIds: {});

  final Set<String> fixedIds;
  final Set<String> optionalIds;

  /// Every cetasika that can appear at this moment (fixed ∪ optional).
  Set<String> get possibleIds => {...fixedIds, ...optionalIds};

  bool get isEmpty => fixedIds.isEmpty && optionalIds.isEmpty;
}

/// Resolves the [CetasikaSet] for a step from its allowed citta ids.
///
/// Unknown ids are skipped; if no id resolves the result is empty. The
/// computation is intentionally data-driven — no doctrinal content is
/// hard-coded here, it all flows from `cittas.json`.
CetasikaSet cetasikaSetForStep(
  List<String> allowedCittaIds,
  Map<String, CittaModel> cittaById,
) {
  if (allowedCittaIds.isEmpty) return CetasikaSet.empty;

  Set<String>? fixedIntersection;
  final possible = <String>{};
  var resolvedAny = false;

  for (final cittaId in allowedCittaIds) {
    final citta = cittaById[cittaId];
    if (citta == null) continue;
    resolvedAny = true;

    final always = <String>{};
    final possibly = <String>{};
    for (final association in citta.cetasikaAssociations) {
      switch (association.type) {
        case AssociationType.always:
          always.add(association.cetasikaId);
          possibly.add(association.cetasikaId);
        case AssociationType.sometimes:
          possibly.add(association.cetasikaId);
        case AssociationType.never:
          break;
      }
    }
    possible.addAll(possibly);
    fixedIntersection = fixedIntersection == null
        ? always
        : fixedIntersection.intersection(always);
  }

  if (!resolvedAny) return CetasikaSet.empty;
  final fixed = fixedIntersection ?? <String>{};
  return CetasikaSet(
    fixedIds: fixed,
    optionalIds: possible.difference(fixed),
  );
}

/// The +/− difference of one moment against the previous one.
///
/// Membership is computed on the full "possible" set (fixed ∪ optional); the
/// result re-splits each change by whether the id was fixed or optional on
/// the side it came FROM, so the UI can badge "bất biến" vs "tùy duyên"
/// changes with the right weight.
class CetasikaMomentDiff {
  const CetasikaMomentDiff({
    required this.current,
    required this.previous,
    required this.addedFixed,
    required this.addedOptional,
    required this.removedFixed,
    required this.removedOptional,
  });

  final CetasikaSet current;
  final CetasikaSet? previous;

  /// Ids present now but not at the previous moment (split by CURRENT side).
  final Set<String> addedFixed;
  final Set<String> addedOptional;

  /// Ids present at the previous moment but not now (split by PREVIOUS side).
  final Set<String> removedFixed;
  final Set<String> removedOptional;

  bool get hasChanges =>
      addedFixed.isNotEmpty ||
      addedOptional.isNotEmpty ||
      removedFixed.isNotEmpty ||
      removedOptional.isNotEmpty;

  bool isAdded(String id) => addedFixed.contains(id) || addedOptional.contains(id);

  bool isRemoved(String id) =>
      removedFixed.contains(id) || removedOptional.contains(id);

  /// Whether [id] is present at the current moment at all.
  bool isPresent(String id) => current.possibleIds.contains(id);
}

/// Diffs [current] against [previous]; `previous == null` marks the first
/// moment of the sequence, where everything currently present counts as
/// newly arisen and nothing is removed.
CetasikaMomentDiff diffCetasikaSets({
  required CetasikaSet current,
  CetasikaSet? previous,
}) {
  if (previous == null) {
    return CetasikaMomentDiff(
      current: current,
      previous: null,
      addedFixed: Set.unmodifiable(current.fixedIds),
      addedOptional: Set.unmodifiable(current.optionalIds),
      removedFixed: const {},
      removedOptional: const {},
    );
  }

  final currentPossible = current.possibleIds;
  final previousPossible = previous.possibleIds;

  final added = currentPossible.difference(previousPossible);
  final removed = previousPossible.difference(currentPossible);

  return CetasikaMomentDiff(
    current: current,
    previous: previous,
    addedFixed: added.intersection(current.fixedIds),
    addedOptional: added.difference(current.fixedIds),
    removedFixed: removed.intersection(previous.fixedIds),
    removedOptional: removed.difference(previous.fixedIds),
  );
}
