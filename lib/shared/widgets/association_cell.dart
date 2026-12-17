// lib/shared/widgets/association_cell.dart
// Ô hiển thị mối quan hệ - Dual Encoding: Màu + Hình + Text
// WCAG 2.1 AA compliant
//
// P0-③ (Bảng Tương Ưng — chống giật lag cuộn): mỗi ô giờ chỉ còn
//   DecoratedBox + symbol Text.
// ĐÃ GỠ khỏi đây:
//   • Semantics  — trước đây 6.292 widget/6.292 node ngữ nghĩa + một
//     lần nội suy chuỗi l10n MỖI ô MỖI lần build (nay ngữ nghĩa của
//     bảng nằm ở header từng hàng/cột + mô tả tổng ở AppBar);
//   • AnimatedOpacity — trước đây 6.292 AnimationController/Ticker được
//     tạo lại mỗi lần rebuild và cùng chạy 200ms khi đổi trạng thái tô
//     mờ (nay dùng Opacity thường, chỉ khi opacity != 1.0).
// Ký hiệu ✦ / ◎ / ✕ và toàn bộ màu VdpColors / HCColors GIỮ NGUYÊN.

import 'package:flutter/material.dart';

import '../../data/models/citta_model.dart';
import '../../core/theme/vdp_theme.dart';

class AssociationCell extends StatelessWidget {
  final AssociationType type;
  final bool isCittaHighlighted;
  final bool isCetasikaHighlighted;
  final bool isDimmed;
  final double size;
  final bool useHighContrast;

  const AssociationCell({
    super.key,
    required this.type,
    this.isCittaHighlighted = false,
    this.isCetasikaHighlighted = false,
    this.isDimmed = false,
    this.size = 40.0,
    this.useHighContrast = false,
  });

  // ── Info tĩnh theo (type × HC) — trước đây _getCellInfo() cấp phát
  //    một _CellInfo MỚI cho từng ô mỗi lần build; giờ tra mảng hằng.
  //    Index theo AssociationType.index: 0=always, 1=sometimes, 2=never.
  static final List<_CellInfo> _lightInfo = [
    _CellInfo(
      symbol: VdpSymbols.always,
      symbolColor: VdpColors.always,
      hcSymbolColor: VdpColors.hcAlways,
      backgroundColor: VdpColors.always.withOpacity(0.12),
    ),
    _CellInfo(
      symbol: VdpSymbols.sometimes,
      symbolColor: VdpColors.sometimes,
      hcSymbolColor: VdpColors.hcSometimes,
      backgroundColor: VdpColors.sometimes.withOpacity(0.08),
    ),
    _CellInfo(
      symbol: VdpSymbols.never,
      symbolColor: VdpColors.never,
      hcSymbolColor: VdpColors.hcNever,
      backgroundColor: Colors.transparent,
    ),
  ];

  static final List<_CellInfo> _hcInfo = [
    const _CellInfo(
      symbol: VdpSymbols.always,
      symbolColor: VdpColors.always,
      hcSymbolColor: VdpColors.hcAlways,
      backgroundColor: HCColors.surface,
    ),
    const _CellInfo(
      symbol: VdpSymbols.sometimes,
      symbolColor: VdpColors.sometimes,
      hcSymbolColor: VdpColors.hcSometimes,
      backgroundColor: HCColors.surface,
    ),
    const _CellInfo(
      symbol: VdpSymbols.never,
      symbolColor: VdpColors.never,
      hcSymbolColor: VdpColors.hcNever,
      backgroundColor: HCColors.surface,
    ),
  ];

  /// Viền lưới chuẩn (0.5px) — tính một lần thay vì Colors.grey.shade200
  /// cho mỗi ô mỗi build.
  static final Color _gridBorderColor = Colors.grey.shade200;

  @override
  Widget build(BuildContext context) {
    final info = useHighContrast ? _hcInfo[type.index] : _lightInfo[type.index];

    double opacity = 1.0;
    if (isDimmed) opacity = 0.15;
    if (type == AssociationType.never) opacity = isDimmed ? 0.1 : 0.3;

    final isHighlighted = isCittaHighlighted || isCetasikaHighlighted;

    Widget child = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: isHighlighted
            ? info.backgroundColor.withOpacity(0.5)
            : info.backgroundColor,
        border: Border.all(
          color: isHighlighted
              ? info.symbolColor
              // M1-T4: HC fix — border rõ trên nền tối
              : (useHighContrast
                  ? HCColors.textMuted.withOpacity(0.2)
                  : _gridBorderColor),
          width: isHighlighted ? 2 : 0.5,
        ),
      ),
      child: Center(child: _buildSymbol(info)),
    );

    // Chỉ tạo RenderOpacity khi thực sự mờ — ô bình thường về thẳng child.
    if (opacity != 1.0) child = Opacity(opacity: opacity, child: child);
    return child;
  }

  Widget _buildSymbol(_CellInfo info) {
    if (type == AssociationType.never) {
      return Text(
        VdpSymbols.never,
        style: TextStyle(
          fontSize: 10,
          color: useHighContrast ? VdpColors.hcNever : VdpColors.never,
        ),
      );
    }

    return Text(
      info.symbol,
      style: TextStyle(
        fontSize: type == AssociationType.always ? 14 : 12,
        color: useHighContrast ? info.hcSymbolColor : info.symbolColor,
        fontWeight: type == AssociationType.always
            ? FontWeight.bold
            : FontWeight.normal,
      ),
    );
  }
}

class _CellInfo {
  final String symbol;
  final Color symbolColor;
  final Color hcSymbolColor;
  final Color backgroundColor;

  const _CellInfo({
    required this.symbol,
    required this.symbolColor,
    required this.hcSymbolColor,
    required this.backgroundColor,
  });
}
