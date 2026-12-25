import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'association_explorer_panel.dart';

/// A request to open the hybrid association explorer with an exact shared
/// citta/cetasika selection. It is transient: MatrixScreen consumes and clears
/// it, so ordinary matrix navigation keeps its previous state.
class AssociationExplorerRequest {
  const AssociationExplorerRequest({
    this.cittaId,
    this.cetasikaId,
    this.direction = AssociationExplorerDirection.cittaToCetasika,
  });

  final String? cittaId;
  final String? cetasikaId;
  final AssociationExplorerDirection direction;
}

final associationExplorerRequestProvider =
    StateProvider<AssociationExplorerRequest?>((ref) => null);
