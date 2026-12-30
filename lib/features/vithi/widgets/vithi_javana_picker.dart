import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/localized_content.dart';
import '../../../core/theme/vdp_theme.dart';
import '../../../data/models/vithi_model.dart';
import '../providers/vithi_providers.dart';
import '../utils/vithi_javana_transition.dart';
import '../utils/vithi_ui_text.dart';

/// Compact citta selector for the expanded Javana stage. The choices are the
/// actual `allowedCittaIds` from the current Vithi step, not a copied list.
class VithiJavanaPicker extends ConsumerWidget {
  const VithiJavanaPicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final moment = ref.watch(activeVithiMomentProvider);
    if (moment == null || moment.step.role != VithiStepRole.javana) {
      return const SizedBox.shrink();
    }
    final allowed = moment.step.allowedCittaIds;
    if (allowed.isEmpty) return const SizedBox.shrink();

    final cittaById = ref.watch(vithiCittaByIdProvider);
    final selected = resolveJavanaCittaId(
      allowed,
      ref.watch(selectedJavanaCittaIdProvider),
    );
    final accent = context.isHighContrast ? HCColors.primary : VdpColors.primary;
    final surface = context.isHighContrast
        ? HCColors.surfaceVariant
        : VdpColors.surface;
    final theme = Theme.of(context);
    final selectedCitta = cittaById[selected];
    final selectedSet = cetasikaSetForMoment(
      moment,
      cittaById,
      selectedJavanaCittaId: selected,
    );
    // Keep picker labels on the feature-local maps: they cover all 26 UI
    // locales, including locales whose generated ARB values are still English.
    final possibleLabel = VithiUiText.possibleCittas(context, allowed.length);

    return Container(
      key: const ValueKey('vithi-javana-picker'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.psychology_alt_outlined, color: accent, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  possibleLabel,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          Semantics(
            label:
                '$possibleLabel: ${selectedCitta?.localizedName(context) ?? selected}',
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                value: selected,
                items: [
                  for (final id in allowed)
                    DropdownMenuItem<String>(
                      value: id,
                      child: Text(
                        cittaById[id]?.localizedName(context) ?? id,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  ref.read(selectedJavanaCittaIdProvider.notifier).state = value;
                },
              ),
            ),
          ),
          if (selectedCitta != null) ...[
            Text(
              '${selectedCitta.localizedName(context)} · '
              '${VithiUiText.cetasikaTitle(context)} '
              '${VithiUiText.cetasikaSummary(
                context,
                selectedSet.fixedIds.length,
                selectedSet.optionalIds.length,
              )}',
              style: theme.textTheme.bodySmall,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              VithiUiText.cetasikaCompareTooltip(context),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.textTheme.bodySmall?.color?.withOpacity(0.75),
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}
