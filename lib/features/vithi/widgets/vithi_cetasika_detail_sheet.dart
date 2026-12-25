// lib/features/vithi/widgets/vithi_cetasika_detail_sheet.dart
//
// Bottom sheet chi tiết một tâm sở khi chạm vào ô trong lưới của
// VithiCetasikaStrip: tên Pāḷi và nội dung theo ngôn ngữ đã chọn, nhóm,
// trạng thái ở sát-na hiện hành (có mặt / vừa khởi + / vừa tắt −) và phần
// giải thích từ dữ liệu.

import 'package:flutter/material.dart';

import '../../../core/localization/localized_content.dart';
import '../../../core/theme/vdp_theme.dart';
import '../../../data/models/cetasika_model.dart';
import '../utils/vithi_ui_text.dart';

/// Trạng thái của tâm sở tại sát-na đang xem (dùng cho sheet chi tiết).
enum VithiCetasikaSheetStatus { present, added, removed }

/// Mở sheet chi tiết [cetasika].
Future<void> showVithiCetasikaDetailSheet(
  BuildContext context, {
  required CetasikaModel cetasika,
  required String groupLabel,
  required VithiCetasikaSheetStatus? status,
}) {
  final color = Color(cetasika.colorCode | 0xFF000000);

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (sheetContext) {
      final theme = Theme.of(sheetContext);
      final accent = sheetContext.isHighContrast
          ? HCColors.primary
          : VdpColors.primary;
      final localizedShortName = cetasika.localizedShortName(sheetContext);
      final localizedName = cetasika.localizedName(sheetContext);
      final localizedDescription = cetasika.localizedDescription(sheetContext);

      final (statusLabel, statusColor, statusLeading) = switch (status) {
        VithiCetasikaSheetStatus.present => (
            VithiUiText.cetasikaStatusPresent(sheetContext),
            accent,
            Icon(
              Icons.check_circle_outline_rounded,
              size: 15,
              color: accent,
            ),
          ),
        VithiCetasikaSheetStatus.added => (
            VithiUiText.cetasikaStatusAdded(sheetContext),
            const Color(0xFF2E7D32),
            Text(
              '+',
              style: TextStyle(
                color: Color(0xFF2E7D32),
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        VithiCetasikaSheetStatus.removed => (
            VithiUiText.cetasikaStatusRemoved(sheetContext),
            const Color(0xFFC62828),
            Text(
              '\u2212',
              style: TextStyle(
                color: Color(0xFFC62828),
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        null => (
            null,
            accent,
            Icon(
              Icons.check_circle_outline_rounded,
              size: 15,
              color: accent,
            ),
          ),
      };

      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Thanh kéo (handle).
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.onSurfaceVariant
                        .withOpacity(0.4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Tên + ký hiệu.
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        cetasika.symbol,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          localizedShortName,
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          cetasika.namePali,
                          style: theme.textTheme.bodySmall
                              ?.copyWith(fontStyle: FontStyle.italic),
                        ),
                        Text(
                          localizedName,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Nhóm + trạng thái.
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: color.withOpacity(0.45)),
                    ),
                    child: Text(
                      groupLabel,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                  if (statusLabel != null)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        statusLeading,
                        const SizedBox(width: 4),
                        Text(
                          statusLabel,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: statusColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 12),

              // Giải thích từ dữ liệu.
              Text(
                localizedDescription,
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
              ),
            ],
          ),
        ),
      );
    },
  );
}
