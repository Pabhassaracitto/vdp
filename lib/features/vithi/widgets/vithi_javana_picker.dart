import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/localized_content.dart';
import '../../../core/theme/vdp_theme.dart';
import '../../../data/models/vithi_model.dart';
import '../../../data/repositories/vdp_repository.dart';
import '../providers/vithi_providers.dart';
import '../utils/vithi_javana_transition.dart';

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

    return Container(
      key: const ValueKey('vithi-javana-picker'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.psychology_alt_outlined, color: accent, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                value: selected,
                semanticsLabel: 'Javana citta',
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
        ],
      ),
    );
  }
}
