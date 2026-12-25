// lib/features/vithi/widgets/vithi_cetasika_strip.dart
//
// Thanh "Tâm sở theo sát-na" — lớp phân tích tâm sở (progressive disclosure):
// lần đầu mặc định mở (tóm tắt + chip 4 nhóm + nút so sánh/thu gọn lưới); khi mở
// hiện lưới 52 tâm sở theo 4 nhóm màu với tên theo ngôn ngữ nội dung đã chọn,
// tâm sở vắng mặt bị làm mờ, và khi bật chế độ so sánh từng ô mang badge +/−
// so với sát-na liền trước.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/localized_content.dart';
import '../../../core/theme/vdp_theme.dart';
import '../../../data/models/cetasika_model.dart';
import '../../../data/repositories/vdp_repository.dart';
import '../../../shared/widgets/association_symbol_guide.dart';
import '../providers/vithi_providers.dart';
import '../utils/vithi_cetasika_diff.dart';
import '../utils/vithi_ui_text.dart';
import 'vithi_cetasika_detail_sheet.dart';

/// Thanh tâm sở theo sát-na hiện hành (xem mô tả ở file).
class VithiCetasikaStrip extends ConsumerWidget {
  const VithiCetasikaStrip({super.key});

  /// Thứ tự 4 nhóm hiển thị trên lưới/chip.
  static const List<CetasikaGroup> groupOrder = [
    CetasikaGroup.sabbacittasadharana,
    CetasikaGroup.pakinnaka,
    CetasikaGroup.akusala,
    CetasikaGroup.sobhana,
  ];

  /// Tên hiển thị (đã dịch) của nhóm tâm sở.
  static String groupLabel(BuildContext context, CetasikaGroup group) {
    switch (group) {
      case CetasikaGroup.sabbacittasadharana:
        return VithiUiText.cetasikaGroupSabbacitta(context);
      case CetasikaGroup.pakinnaka:
        return VithiUiText.cetasikaGroupPakinnaka(context);
      case CetasikaGroup.akusala:
        return VithiUiText.cetasikaGroupAkusala(context);
      case CetasikaGroup.sobhana:
        return VithiUiText.cetasikaGroupSobhana(context);
    }
  }

  /// Màu đặc trưng của nhóm (lấy từ tâm sở đầu tiên thuộc nhóm).
  static Color groupColor(List<CetasikaModel> all, CetasikaGroup group) {
    for (final cetasika in all) {
      if (cetasika.group == group) {
        return Color(cetasika.colorCode | 0xFF000000);
      }
    }
    return const Color(0xFF2A588F);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final compare = ref.watch(cetasikaCompareModeProvider);
    final expanded = ref.watch(cetasikaStripExpandedProvider);
    final diff = ref.watch(cetasikaDiffProvider);
    final set = ref.watch(activeMomentCetasikaSetProvider);
    final cetasikas = ref.watch(cetasikasProvider);

    // Repository chưa nạp xong (không xảy ra trên app thật — HomeScreen chặn
    // bằng dataState) hoặc dữ liệu trống: ẩn thanh, không vẽ khung rỗng.
    if (cetasikas.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final accent =
        context.isHighContrast ? HCColors.primary : VdpColors.primary;
    final surface =
        context.isHighContrast ? HCColors.surfaceVariant : VdpColors.surface;
    final present = set.possibleIds;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: accent.withOpacity(context.isHighContrast ? 0.6 : 0.16),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Hàng tiêu đề + 2 nút toggle ────────────────────────────────
          Row(
            children: [
              Icon(Icons.grain_rounded, color: accent, semanticLabel: ''),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  VithiUiText.cetasikaTitle(context),
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              AssociationSymbolGuideButton(
                includeMomentComparison: true,
                color: accent,
              ),
              // This is a comparison toggle, not a direction switch: +/−
              // always describe the current moment versus the previous one.
              IconButton(
                tooltip: VithiUiText.cetasikaCompareTooltip(context),
                isSelected: compare,
                icon: Icon(Icons.compare_arrows_rounded, color: accent),
                selectedIcon: Icon(
                  Icons.compare_arrows_rounded,
                  color: accent,
                ),
                onPressed: () => ref
                    .read(cetasikaCompareModeProvider.notifier)
                    .state = !compare,
              ),
              IconButton(
                tooltip: expanded
                    ? VithiUiText.cetasikaCollapseTooltip(context)
                    : VithiUiText.cetasikaExpandTooltip(context),
                icon: Icon(
                  expanded ? Icons.unfold_less_rounded : Icons.grid_view_rounded,
                  color: accent,
                ),
                onPressed: () => ref
                    .read(cetasikaStripExpandedProvider.notifier)
                    .setExpanded(!expanded),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            VithiUiText.cetasikaSummary(
              context,
              set.fixedIds.length,
              set.optionalIds.length,
            ),
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 8),

          // ── Chip 4 nhóm: tên + present/total ────────────────────────────
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final group in groupOrder)
                _groupChip(
                  context,
                  all: cetasikas,
                  group: group,
                  present: present,
                ),
            ],
          ),

          // ── Lưới 52 (khi mở) ───────────────────────────────────────────
          if (expanded) ...[
            for (final group in groupOrder) ...[
              const SizedBox(height: 12),
              _groupHeader(context, all: cetasikas, group: group, present: present),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final cetasika in cetasikas
                      .where((c) => c.group == group)
                      .toList())
                    _cell(
                      context,
                      cetasika: cetasika,
                      isPresent: present.contains(cetasika.id),
                      diff: diff,
                    ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _groupChip(
    BuildContext context, {
    required List<CetasikaModel> all,
    required CetasikaGroup group,
    required Set<String> present,
  }) {
    final theme = Theme.of(context);
    final color = groupColor(all, group);
    final total = all.where((c) => c.group == group).length;
    final count = all
        .where((c) => c.group == group && present.contains(c.id))
        .length;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withOpacity(0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            '${groupLabel(context, group)} $count/$total',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _groupHeader(
    BuildContext context, {
    required List<CetasikaModel> all,
    required CetasikaGroup group,
    required Set<String> present,
  }) {
    final theme = Theme.of(context);
    final color = groupColor(all, group);
    final total = all.where((c) => c.group == group).length;
    final count = all
        .where((c) => c.group == group && present.contains(c.id))
        .length;

    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          '${groupLabel(context, group)} — $count/$total',
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _cell(
    BuildContext context, {
    required CetasikaModel cetasika,
    required bool isPresent,
    required CetasikaMomentDiff diff,
  }) {
    final color = Color(cetasika.colorCode | 0xFF000000);
    final status = _statusOf(diff, cetasika.id);

    Widget content = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          cetasika.symbol,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w700,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          cetasika.localizedShortName(context),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );

    if (!isPresent) {
      content = Opacity(opacity: 0.28, child: content);
    }

    Widget cell = Container(
      width: 74,
      height: 54,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.black.withOpacity(0.12)),
      ),
      child: content,
    );

    // Badge +/- khi bật so sánh.
    if (status == _CellStatus.added || status == _CellStatus.removed) {
      final isAdded = status == _CellStatus.added;
      cell = Stack(
        clipBehavior: Clip.none,
        children: [
          cell,
          Positioned(
            top: 3,
            right: 3,
            child: Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: isAdded ? const Color(0xFF2E7D32) : const Color(0xFFC62828),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Center(
                child: Text(
                  isAdded ? '+' : '\u2212',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    height: 1,
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }

    return Semantics(
      button: true,
      label: '${cetasika.localizedName(context)} (${cetasika.namePali})',
      child: InkWell(
        onTap: () => showVithiCetasikaDetailSheet(
          context,
          cetasika: cetasika,
          groupLabel: groupLabel(context, cetasika.group),
          status: switch (status) {
            _CellStatus.added => VithiCetasikaSheetStatus.added,
            _CellStatus.removed => VithiCetasikaSheetStatus.removed,
            _CellStatus.present => VithiCetasikaSheetStatus.present,
            _CellStatus.absent => null,
          },
        ),
        borderRadius: BorderRadius.circular(10),
        child: cell,
      ),
    );
  }

  static _CellStatus _statusOf(CetasikaMomentDiff diff, String id) {
    if (diff.isAdded(id)) return _CellStatus.added;
    if (diff.isRemoved(id)) return _CellStatus.removed;
    if (diff.isPresent(id)) return _CellStatus.present;
    return _CellStatus.absent;
  }
}

enum _CellStatus { present, added, removed, absent }
