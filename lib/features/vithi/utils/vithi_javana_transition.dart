import '../../../data/models/citta_model.dart';
import '../../../data/models/vithi_model.dart';
import 'vithi_cetasika_diff.dart';
import 'vithi_moment.dart';

/// Resolves one moment through the same shared citta associations used by the
/// matrix. A Javana moment represents the user's chosen citta; other moments
/// retain the full allowed-citta set and therefore their optional semantics.
CetasikaSet cetasikaSetForMoment(
  VithiMoment moment,
  Map<String, CittaModel> cittaById, {
  String? selectedJavanaCittaId,
}) {
  final allowed = moment.step.allowedCittaIds;
  if (moment.step.role != VithiStepRole.javana || allowed.isEmpty) {
    return cetasikaSetForStep(allowed, cittaById);
  }
  final selected = resolveJavanaCittaId(allowed, selectedJavanaCittaId);
  return cetasikaSetForStep([selected], cittaById);
}

/// Keeps a requested citta only when the current real Vithi step allows it.
/// CI_055 is the familiar pleasant-object example; otherwise use the first
/// allowed id rather than inventing a citta outside the source data.
String resolveJavanaCittaId(List<String> allowed, String? requested) {
  if (allowed.isEmpty) return '';
  if (requested != null && allowed.contains(requested)) return requested;
  if (allowed.contains('CI_055')) return 'CI_055';
  return allowed.first;
}

/// The Beta-style comparison between the last non-Javana moment and Javana #1.
/// All sets and diffs come from `assets/data/*.json`; no doctrinal list is
/// duplicated here.
class VithiJavanaTransition {
  const VithiJavanaTransition({
    required this.previousMoment,
    required this.javanaMoment,
    required this.javanaCittaId,
    required this.previousSet,
    required this.currentSet,
    required this.diff,
  });

  final VithiMoment previousMoment;
  final VithiMoment javanaMoment;
  final String javanaCittaId;
  final CetasikaSet previousSet;
  final CetasikaSet currentSet;
  final CetasikaMomentDiff diff;

  int get previousIndex => previousMoment.position - 1;
  int get javanaIndex => javanaMoment.position - 1;
}

VithiJavanaTransition? javanaTransitionForMoments(
  List<VithiMoment> moments,
  Map<String, CittaModel> cittaById, {
  String? selectedJavanaCittaId,
}) {
  final javanaIndex = moments.indexWhere(
    (moment) =>
        moment.step.role == VithiStepRole.javana && moment.occurrence == 1,
  );
  // The first moment has no previous moment to compare. A process without a
  // Javana stage likewise has no meaningful transition card.
  if (javanaIndex <= 0) return null;

  final previous = moments[javanaIndex - 1];
  final javana = moments[javanaIndex];
  final cittaId = resolveJavanaCittaId(
    javana.step.allowedCittaIds,
    selectedJavanaCittaId,
  );
  final previousSet = cetasikaSetForMoment(previous, cittaById);
  final currentSet = cetasikaSetForMoment(
    javana,
    cittaById,
    selectedJavanaCittaId: cittaId,
  );
  return VithiJavanaTransition(
    previousMoment: previous,
    javanaMoment: javana,
    javanaCittaId: cittaId,
    previousSet: previousSet,
    currentSet: currentSet,
    diff: diffCetasikaSets(current: currentSet, previous: previousSet),
  );
}
