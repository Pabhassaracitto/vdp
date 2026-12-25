import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/localized_content.dart';
import '../../../core/theme/vdp_theme.dart';
import '../../../data/models/cetasika_model.dart';
import '../../../data/models/vithi_model.dart';
import '../../../data/repositories/vdp_repository.dart';
import '../../../l10n/l10n.dart';
import '../providers/vithi_providers.dart';
import '../utils/vithi_ui_text.dart';

/// Compact Beta-style explanation of the transition into Javana #1.
///
/// The card is collapsed by default to preserve the readable Flutter layout.
/// Expanding it reveals the shared fixed/optional counts and the actual added
/// and removed cetasika names, with no separate doctrinal dataset.
class VithiJavanaTransitionCard extends ConsumerWidget {
  const VithiJavanaTransitionCard({
    super.key,
    required this.vithi,
    required this.totalMoments,
    required this.onOpenJavana,
    required this.onCompareCitta,
  });

  final VithiModel vithi;
  final int totalMoments;
  final VoidCallback onOpenJavana;
  final ValueChanged<String> onCompareCitta;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transition = ref.watch(javanaTransitionProvider);
    if (transition == null) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final accent = context.isHighContrast ? HCColors.primary : VdpColors.primary;
    final surface = context.isHighContrast
        ? HCColors.surfaceVariant
        : VdpColors.surface;
    final cetasikaById = {
      for (final cetasika in ref.watch(cetasikasProvider)) cetasika.id: cetasika,
    };
    final previousName = vithi.localizedStepName(
      context,
      transition.previousMoment.step,
    );
    final javanaName = vithi.localizedStepName(
      context,
      transition.javanaMoment.step,
    );
    final occurrence = transition.javanaMoment.occurrence;
    final occurrenceTotal = transition.javanaMoment.occurrenceTotal;

    return Container(
      key: const ValueKey('vithi-javana-transition'),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withOpacity(0.3)),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
          leading: Icon(Icons.compare_arrows_rounded, color: accent),
          title: Text(
            '$previousName → $javanaName $occurrence/$occurrenceTotal',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          subtitle: Text(
            '${VithiUiText.cetasikaSummary(
              context,
              transition.previousSet.fixedIds.length,
              transition.previousSet.optionalIds.length,
            )}  ·  ${VithiUiText.cetasikaSummary(
              context,
              transition.currentSet.fixedIds.length,
              transition.currentSet.optionalIds.length,
            )}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall,
          ),
          children: [
            if (transition.diff.addedFixed.isNotEmpty) ...[
              _DifferenceList(
                title: VithiUiText.cetasikaStatusAdded(context),
                symbol: '+',
                ids: transition.diff.addedFixed,
                cetasikaById: cetasikaById,
                color: Colors.green.shade700,
              ),
              const SizedBox(height: 8),
            ],
            if (transition.diff.addedOptional.isNotEmpty) ...[
              _DifferenceList(
                title: VithiUiText.optional(context),
                symbol: '◇',
                ids: transition.diff.addedOptional,
                cetasikaById: cetasikaById,
                color: Colors.orange.shade800,
              ),
              const SizedBox(height: 8),
            ],
            if (transition.diff.removedFixed.isNotEmpty) ...[
              _DifferenceList(
                title: VithiUiText.cetasikaStatusRemoved(context),
                symbol: '−',
                ids: transition.diff.removedFixed,
                cetasikaById: cetasikaById,
                color: Colors.red.shade700,
              ),
              const SizedBox(height: 8),
            ],
            if (transition.diff.removedOptional.isNotEmpty) ...[
              _DifferenceList(
                title: VithiUiText.optional(context),
                symbol: '◇',
                ids: transition.diff.removedOptional,
                cetasikaById: cetasikaById,
                color: Colors.red.shade700,
              ),
              const SizedBox(height: 8),
            ],
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonalIcon(
                  onPressed: onOpenJavana,
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: Text('Javana $occurrence/$occurrenceTotal'),
                ),
                OutlinedButton.icon(
                  onPressed: () => onCompareCitta(transition.javanaCittaId),
                  icon: const Icon(Icons.grid_view_rounded),
                  label: Text(context.l10n.navMatrix),
                ),
              ],
            ),
            Text(
              '${transition.javanaMoment.position}/$totalMoments · ${transition.javanaCittaId}',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _DifferenceList extends StatelessWidget {
  const _DifferenceList({
    required this.title,
    required this.symbol,
    required this.ids,
    required this.cetasikaById,
    required this.color,
  });

  final String title;
  final String symbol;
  final Set<String> ids;
  final Map<String, CetasikaModel> cetasikaById;
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (ids.isEmpty) return const SizedBox.shrink();
    final names = ids
        .map((id) => cetasikaById[id]?.localizedShortName(context) ?? id)
        .toList()
      ..sort();
    final preview = names.take(8).join(', ');
    final remainder = names.length > 8 ? ' … +${names.length - 8}' : '';
    return Semantics(
      label: '$title ${ids.length}: ${names.join(', ')}',
      child: Text(
        '$title $symbol ${ids.length}: $preview$remainder',
        maxLines: 4,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: color, fontSize: 12, height: 1.35),
      ),
    );
  }
}
