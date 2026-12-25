import 'package:flutter/material.dart';

import '../../core/localization/localized_content.dart';
import '../../core/theme/vdp_theme.dart';
import '../../data/models/cetasika_model.dart';
import '../../data/models/citta_model.dart';
import '../../l10n/l10n.dart';
import '../detail/cetasika_detail_sheet.dart';
import '../detail/citta_detail_sheet.dart';
import 'association_explorer_index.dart';

/// Direction of the hybrid explorer. The matrix itself remains the default
/// screen; this panel is an alternative, compact way to traverse the same data.
enum AssociationExplorerDirection { cittaToCetasika, cetasikaToCitta }

enum AssociationExplorerFilter { all, always, sometimes }

/// A compact, mobile-first bridge between the Beta interaction idea and the
/// existing Flutter matrix.
///
/// The parent owns the matrix selection providers through the two callbacks.
/// The panel only owns transient search/filter state and never creates a new
/// doctrinal data source.
class AssociationExplorerPanel extends StatefulWidget {
  const AssociationExplorerPanel({
    super.key,
    required this.Cittas,
    required this.Cetasikas,
    this.initialDirection = AssociationExplorerDirection.cittaToCetasika,
    this.initialCittaId,
    this.initialCetasikaId,
    this.onCittaSelected,
    this.onCetasikaSelected,
  });

  final List<CittaModel> Cittas;
  final List<CetasikaModel> Cetasikas;
  final AssociationExplorerDirection initialDirection;
  final String? initialCittaId;
  final String? initialCetasikaId;
  final ValueChanged<String>? onCittaSelected;
  final ValueChanged<String>? onCetasikaSelected;

  @override
  State<AssociationExplorerPanel> createState() =>
      _AssociationExplorerPanelState();
}

class _AssociationExplorerPanelState extends State<AssociationExplorerPanel> {
  late AssociationExplorerIndex _index;
  late AssociationExplorerDirection _direction;
  late String _cittaId;
  late String _cetasikaId;
  AssociationExplorerFilter _filter = AssociationExplorerFilter.all;
  bool _showAllCetasikas = false;

  @override
  void initState() {
    super.initState();
    final Cittas = List<CittaModel>.from(widget.Cittas)
      ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
    final Cetasikas = List<CetasikaModel>.from(widget.Cetasikas)
      ..sort((a, b) => a.traditionalOrder.compareTo(b.traditionalOrder));
    _index = AssociationExplorerIndex(Cittas, Cetasikas);
    _direction = widget.initialDirection;
    _cittaId = _validCittaId(widget.initialCittaId);
    _cetasikaId = _validCetasikaId(widget.initialCetasikaId);
  }

  @override
  void didUpdateWidget(covariant AssociationExplorerPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.Cittas, widget.Cittas) ||
        !identical(oldWidget.Cetasikas, widget.Cetasikas)) {
      final Cittas = List<CittaModel>.from(widget.Cittas)
        ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
      final Cetasikas = List<CetasikaModel>.from(widget.Cetasikas)
        ..sort((a, b) => a.traditionalOrder.compareTo(b.traditionalOrder));
      _index = AssociationExplorerIndex(Cittas, Cetasikas);
      _cittaId = _validCittaId(_cittaId);
      _cetasikaId = _validCetasikaId(_cetasikaId);
    }

    // A Vithi -> matrix link can arrive while the explorer is already open.
    // Apply the new shared selection instead of leaving the old citta visible.
    if (oldWidget.initialDirection != widget.initialDirection ||
        oldWidget.initialCittaId != widget.initialCittaId ||
        oldWidget.initialCetasikaId != widget.initialCetasikaId) {
      _direction = widget.initialDirection;
      _cittaId = _validCittaId(widget.initialCittaId);
      _cetasikaId = _validCetasikaId(widget.initialCetasikaId);
    }
  }

  String _validCittaId(String? id) {
    if (id != null &&
        widget.Cittas.any((citta) => citta.id == id)) {
      return id;
    }
    if (widget.Cittas.any((citta) => citta.id == 'CI_055')) {
      return 'CI_055';
    }
    return widget.Cittas.isEmpty ? '' : widget.Cittas.first.id;
  }

  String _validCetasikaId(String? id) {
    if (id != null &&
        widget.Cetasikas.any((cetasika) => cetasika.id == id)) {
      return id;
    }
    if (widget.Cetasikas.any((cetasika) => cetasika.id == 'CS_SAMMAVACA')) {
      return 'CS_SAMMAVACA';
    }
    return widget.Cetasikas.isEmpty
        ? ''
        : widget.Cetasikas.first.id;
  }

  CittaModel get _citta {
    final index = _index.Cittas.indexWhere((citta) => citta.id == _cittaId);
    return _index.Cittas[index < 0 ? 0 : index];
  }

  CetasikaModel get _cetasika {
    final index = _index.Cetasikas
        .indexWhere((cetasika) => cetasika.id == _cetasikaId);
    return _index.Cetasikas[index < 0 ? 0 : index];
  }

  int get _cittaIndex {
    final index =
        _index.Cittas.indexWhere((citta) => citta.id == _cittaId);
    return index < 0 ? 0 : index;
  }

  int get _cetasikaIndex {
    final index = _index.Cetasikas
        .indexWhere((cetasika) => cetasika.id == _cetasikaId);
    return index < 0 ? 0 : index;
  }

  AssociationType? get _requestedType => switch (_filter) {
        AssociationExplorerFilter.all => null,
        AssociationExplorerFilter.always => AssociationType.always,
        AssociationExplorerFilter.sometimes => AssociationType.sometimes,
      };

  List<int> get _baseIndices {
    if (_direction == AssociationExplorerDirection.cittaToCetasika) {
      return _index.cetasikaIndicesForCitta(
        _cittaIndex,
        type: _requestedType,
        includeNever: _showAllCetasikas,
      );
    }
    return _index.cittaIndicesForCetasika(
      _cetasikaIndex,
      type: _requestedType,
    );
  }

  List<int> get _visibleIndices => _baseIndices;

  void _setDirection(AssociationExplorerDirection direction) {
    if (_direction == direction) return;
    setState(() {
      _direction = direction;
      _filter = AssociationExplorerFilter.all;
      _showAllCetasikas = false;
    });
  }

  void _setFilter(AssociationExplorerFilter filter) {
    setState(() {
      _filter = filter;
    });
  }

  void _toggleShowAll(bool selected) {
    setState(() {
      _showAllCetasikas = selected;
      _filter = AssociationExplorerFilter.all;
    });
  }

  void _selectCitta(String id) {
    setState(() {
      _cittaId = id;
    });
    widget.onCittaSelected?.call(id);
  }

  void _selectCetasika(String id) {
    setState(() {
      _cetasikaId = id;
    });
    widget.onCetasikaSelected?.call(id);
  }

  void _openReverse(CittaModel citta, CetasikaModel cetasika) {
    if (_direction == AssociationExplorerDirection.cittaToCetasika) {
      setState(() {
        _cetasikaId = cetasika.id;
        _direction = AssociationExplorerDirection.cetasikaToCitta;
        _filter = AssociationExplorerFilter.all;
        _showAllCetasikas = false;
      });
      widget.onCetasikaSelected?.call(cetasika.id);
    } else {
      setState(() {
        _cittaId = citta.id;
        _direction = AssociationExplorerDirection.cittaToCetasika;
        _filter = AssociationExplorerFilter.all;
        _showAllCetasikas = false;
      });
      widget.onCittaSelected?.call(citta.id);
    }
  }

  void _reset() {
    setState(() {
      _direction = widget.initialDirection;
      _cittaId = _validCittaId(widget.initialCittaId);
      _cetasikaId = _validCetasikaId(widget.initialCetasikaId);
      _filter = AssociationExplorerFilter.all;
      _showAllCetasikas = false;
    });
    widget.onCittaSelected?.call(_cittaId);
    widget.onCetasikaSelected?.call(_cetasikaId);
  }

  Future<void> _openDirectionPicker() async {
    final l10n = context.l10n;
    final selected = await showModalBottomSheet<
        AssociationExplorerDirection>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              key: const Key('association-direction-cittaToCetasika'),
              title: Text('${l10n.citta} → ${l10n.cetasika}'),
              onTap: () => Navigator.of(sheetContext).pop(
                AssociationExplorerDirection.cittaToCetasika,
              ),
            ),
            ListTile(
              key: const Key('association-direction-cetasikaToCitta'),
              title: Text('${l10n.cetasika} → ${l10n.citta}'),
              onTap: () => Navigator.of(sheetContext).pop(
                AssociationExplorerDirection.cetasikaToCitta,
              ),
            ),
          ],
        ),
      ),
    );
    if (selected != null && mounted) _setDirection(selected);
  }

  Future<void> _openPicker() async {
    final pickingCitta =
        _direction == AssociationExplorerDirection.cittaToCetasika;
    final selectedId = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => _AssociationPicker(
        Cittas: _index.Cittas,
        Cetasikas: _index.Cetasikas,
        pickingCitta: pickingCitta,
        selectedId: pickingCitta ? _cittaId : _cetasikaId,
        onSelected: (id) => Navigator.of(sheetContext).pop(id),
      ),
    );
    if (selectedId == null || !mounted) return;
    if (pickingCitta) {
      _selectCitta(selectedId);
    } else {
      _selectCetasika(selectedId);
    }
  }

  void _showCittaDetail(CittaModel citta) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CittaDetailSheet(citta: citta),
    );
  }

  void _showCetasikaDetail(CetasikaModel cetasika) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CetasikaDetailSheet(cetasika: cetasika),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_index.cittaCount == 0 || _index.cetasikaCount == 0) {
      return const Center(child: Text('0'));
    }

    final l10n = context.l10n;
    final pickingCitta =
        _direction == AssociationExplorerDirection.cittaToCetasika;
    final selectedName = pickingCitta
        ? _citta.localizedName(context)
        : _cetasika.localizedName(context);
    final selectedPali = pickingCitta ? _citta.namePali : _cetasika.namePali;
    final selectedMeta = pickingCitta
        ? '${_citta.id} · ${_citta.bhumiGroup.localizedName(l10n)}'
        : '${_cetasika.id} · ${_cetasika.group.localizedName(l10n)}';
    final baseIndices = _baseIndices;
    final visibleIndices = _visibleIndices;
    final presentCount = pickingCitta
        ? _index
            .cetasikaIndicesForCitta(_cittaIndex, includeNever: false)
            .length
        : baseIndices.length;
    final fixedCount = pickingCitta
        ? _index.cetasikaIndicesForCitta(
            _cittaIndex,
            type: AssociationType.always,
          ).length
        : _index
            .cittaIndicesForCetasika(
              _cetasikaIndex,
              type: AssociationType.always,
            )
            .length;
    final optionalCount = pickingCitta
        ? _index.cetasikaIndicesForCitta(
            _cittaIndex,
            type: AssociationType.sometimes,
          ).length
        : _index
            .cittaIndicesForCetasika(
              _cetasikaIndex,
              type: AssociationType.sometimes,
            )
            .length;

    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontalPadding = constraints.maxWidth > 900
            ? (constraints.maxWidth - 900) / 2
            : 12.0;
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 2),
                child: Card(
                  margin: EdgeInsets.zero,
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    key: const Key('association-direction-selector'),
                    onTap: _openDirectionPicker,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              _direction ==
                                      AssociationExplorerDirection.cittaToCetasika
                                  ? '${l10n.citta} → ${l10n.cetasika}'
                                  : '${l10n.cetasika} → ${l10n.citta}',
                              key: Key(
                                'association-direction-value-${_direction.name}',
                              ),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.swap_horiz_rounded),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 2, 12, 6),
                child: Card(
                  margin: EdgeInsets.zero,
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    key: const Key('association-selector'),
                    onTap: _openPicker,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  pickingCitta ? l10n.cittaTab : l10n.cetasikaTab,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Theme.of(context).colorScheme.primary,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  selectedName,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '$selectedPali · $selectedMeta',
                                  style: const TextStyle(fontSize: 13),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.search_rounded,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${l10n.associationAlways} $fixedCount · '
                        '${l10n.associationSometimes} $optionalCount',
                        style: const TextStyle(fontSize: 13),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      key: const Key('association-reset'),
                      onPressed: _reset,
                      icon: const Icon(Icons.restart_alt_rounded),
                      tooltip: l10n.reset,
                      constraints: const BoxConstraints(
                        minWidth: 40,
                        minHeight: 40,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 2, 12, 4),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      if (pickingCitta) ...[
                        FilterChip(
                          key: const Key('association-show-all'),
                          label: Text(
                            '${l10n.cetasikaTab} '
                            '${_showAllCetasikas ? '52/52' : '$presentCount/52'}',
                          ),
                          selected: _showAllCetasikas,
                          showCheckmark: false,
                          onSelected: _toggleShowAll,
                        ),
                        const SizedBox(width: 8),
                      ],
                      _filterChip(
                        key: const Key('association-filter-all'),
                        label: l10n.all,
                        selected: _filter == AssociationExplorerFilter.all,
                        onSelected: () =>
                            _setFilter(AssociationExplorerFilter.all),
                      ),
                      const SizedBox(width: 8),
                      _filterChip(
                        key: const Key('association-filter-always'),
                        label: l10n.associationAlways,
                        selected:
                            _filter == AssociationExplorerFilter.always,
                        onSelected: () =>
                            _setFilter(AssociationExplorerFilter.always),
                      ),
                      const SizedBox(width: 8),
                      _filterChip(
                        key: const Key('association-filter-sometimes'),
                        label: l10n.associationSometimes,
                        selected:
                            _filter == AssociationExplorerFilter.sometimes,
                        onSelected: () =>
                            _setFilter(AssociationExplorerFilter.sometimes),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        pickingCitta ? l10n.cetasikaTab : l10n.cittaTab,
                        style: const TextStyle(fontSize: 13),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      key: const Key('association-result-count'),
                      '${visibleIndices.length} / ${baseIndices.length}',
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: visibleIndices.isEmpty
                    ? Center(
                        child: Text(
                          '0 / ${baseIndices.length}',
                          style: const TextStyle(fontSize: 16),
                        ),
                      )
                    : ListView.separated(
                        key: const Key('association-results'),
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                        itemCount: visibleIndices.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final itemIndex = visibleIndices[index];
                          if (pickingCitta) {
                            final citta = _citta;
                            final cetasika = _index.Cetasikas[itemIndex];
                            final type = _index.typeAt(
                              _cittaIndex,
                              itemIndex,
                            );
                            return _AssociationResultTile(
                              key: Key('association-result-${cetasika.id}'),
                              title: cetasika.localizedName(context),
                              subtitle: cetasika.namePali,
                              meta:
                                  '${cetasika.traditionalOrder}/52 · ${cetasika.group.localizedName(l10n)}',
                              type: type,
                              onTap: () =>
                                  _openReverse(citta, cetasika),
                              onInfo: () =>
                                  _showCetasikaDetail(cetasika),
                            );
                          }
                          final citta = _index.Cittas[itemIndex];
                          final cetasika = _cetasika;
                          final type = _index.typeAt(
                            itemIndex,
                            _cetasikaIndex,
                          );
                          return _AssociationResultTile(
                            key: Key('association-result-${citta.id}'),
                            title: citta.localizedName(context),
                            subtitle: citta.namePali,
                            meta:
                                '${citta.id} · ${citta.bhumiGroup.localizedName(l10n)}',
                            type: type,
                            onTap: () => _openReverse(citta, cetasika),
                            onInfo: () => _showCittaDetail(citta),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _filterChip({
    required Key key,
    required String label,
    required bool selected,
    required VoidCallback onSelected,
  }) {
    return FilterChip(
      key: key,
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => onSelected(),
    );
  }
}

class _AssociationResultTile extends StatelessWidget {
  const _AssociationResultTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.meta,
    required this.type,
    required this.onTap,
    required this.onInfo,
  });

  final String title;
  final String subtitle;
  final String meta;
  final AssociationType type;
  final VoidCallback onTap;
  final VoidCallback onInfo;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final highContrast = Theme.of(context).brightness == Brightness.dark;
    final color = _typeColor(highContrast, type);
    final textColor = highContrast ? HCColors.textPrimary : VdpColors.onBackground;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      color: highContrast ? HCColors.surface : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: highContrast ? HCColors.borderStrong : Colors.grey.shade200,
        ),
      ),
      child: Semantics(
        button: true,
        label: '$title. ${type.localizedName(l10n)}',
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        meta,
                        style: TextStyle(
                          fontSize: 13,
                          color: highContrast
                              ? HCColors.textSecondary
                              : VdpColors.primaryLight,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 14,
                          color: highContrast
                              ? HCColors.textSecondary
                              : VdpColors.onBackground,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _AssociationBadge(
                        type: type,
                        color: color,
                        textColor: textColor,
                        highContrast: highContrast,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onInfo,
                  icon: const Icon(Icons.info_outline_rounded),
                  tooltip: l10n.tapForDetails,
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AssociationBadge extends StatelessWidget {
  const _AssociationBadge({
    required this.type,
    required this.color,
    required this.textColor,
    required this.highContrast,
  });

  final AssociationType type;
  final Color color;
  final Color textColor;
  final bool highContrast;

  @override
  Widget build(BuildContext context) {
    final symbol = switch (type) {
      AssociationType.always => VdpSymbols.always,
      AssociationType.sometimes => VdpSymbols.sometimes,
      AssociationType.never => VdpSymbols.never,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: highContrast ? 0.12 : 0.10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.75)),
      ),
      child: Wrap(
        spacing: 5,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            symbol,
            style: TextStyle(fontSize: 16, color: color),
          ),
          Text(
            type.localizedName(context.l10n),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}

Color _typeColor(bool highContrast, AssociationType type) {
  if (highContrast) {
    return switch (type) {
      AssociationType.always => HCColors.always,
      AssociationType.sometimes => HCColors.sometimes,
      AssociationType.never => HCColors.textSecondary,
    };
  }
  return switch (type) {
    AssociationType.always => VdpColors.always,
    AssociationType.sometimes => VdpColors.sometimes,
    AssociationType.never => Colors.grey.shade600,
  };
}

/// Searchable bottom-sheet picker. It is lazy like the result list, so opening
/// the explorer never builds 121 or 52 full rows at once.
class _AssociationPicker extends StatefulWidget {
  const _AssociationPicker({
    required this.Cittas,
    required this.Cetasikas,
    required this.pickingCitta,
    required this.selectedId,
    required this.onSelected,
  });

  final List<CittaModel> Cittas;
  final List<CetasikaModel> Cetasikas;
  final bool pickingCitta;
  final String? selectedId;
  final ValueChanged<String> onSelected;

  @override
  State<_AssociationPicker> createState() => _AssociationPickerState();
}

class _AssociationPickerState extends State<_AssociationPicker> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<_PickerEntry> get _entries {
    final query = _query.trim().toLowerCase();
    if (widget.pickingCitta) {
      return <_PickerEntry>[
        for (final citta in widget.Cittas)
          if (query.isEmpty ||
              _matches(
                <String>[
                  citta.localizedName(context),
                  citta.nameVietnamese,
                  citta.namePali,
                  citta.id,
                  citta.bhumiGroup.name,
                ],
                query,
              ))
            _PickerEntry(
              id: citta.id,
              title: citta.localizedName(context),
              subtitle: '${citta.namePali} · ${citta.id}',
              selected: citta.id == widget.selectedId,
            ),
      ];
    }
    final sorted = List<CetasikaModel>.from(widget.Cetasikas)
      ..sort((a, b) => a.traditionalOrder.compareTo(b.traditionalOrder));
    return <_PickerEntry>[
      for (final cetasika in sorted)
        if (query.isEmpty ||
            _matches(
              <String>[
                cetasika.localizedName(context),
                cetasika.nameVietnamese,
                cetasika.namePali,
                cetasika.id,
                cetasika.group.name,
              ],
              query,
            ))
          _PickerEntry(
            id: cetasika.id,
            title: cetasika.localizedName(context),
            subtitle:
                '${cetasika.namePali} · ${cetasika.traditionalOrder}/52',
            selected: cetasika.id == widget.selectedId,
          ),
    ];
  }

  bool _matches(List<String> values, String query) {
    return values.any((value) => value.toLowerCase().contains(query));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final entries = _entries;
    return FractionallySizedBox(
      heightFactor: 0.86,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.pickingCitta ? l10n.cittaTab : l10n.cetasikaTab,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                    tooltip: l10n.close,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                key: const Key('association-picker-search'),
                controller: _controller,
                autofocus: true,
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  hintText: l10n.searchCittaCetasika,
                  prefixIcon: const Icon(Icons.search_rounded),
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${entries.length} / ${widget.pickingCitta ? widget.Cittas.length : widget.Cetasikas.length}',
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.builder(
                  key: const Key('association-picker-list'),
                  itemCount: entries.length,
                  itemBuilder: (context, index) {
                    final entry = entries[index];
                    return ListTile(
                      key: Key('association-picker-${entry.id}'),
                      selected: entry.selected,
                      onTap: () => widget.onSelected(entry.id),
                      title: Text(
                        entry.title,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        entry.subtitle,
                        style: const TextStyle(fontSize: 14),
                      ),
                      trailing: entry.selected
                          ? const Icon(Icons.check_circle_rounded)
                          : null,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PickerEntry {
  const _PickerEntry({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.selected,
  });

  final String id;
  final String title;
  final String subtitle;
  final bool selected;
}
