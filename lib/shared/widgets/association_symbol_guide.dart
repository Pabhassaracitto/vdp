// lib/shared/widgets/association_symbol_guide.dart
//
// A compact, on-demand explanation of the association symbols shared by the
// matrix and the mind-process cetasika strip. The guide is deliberately kept
// out of the permanent layout: an info button opens it only when needed.

import 'package:flutter/material.dart';

import '../../core/localization/ui_locale_text.dart';
import '../../core/theme/vdp_theme.dart';
import '../../l10n/l10n.dart';

/// Opens the symbol guide from either feature tab.
Future<void> showAssociationSymbolGuide(
  BuildContext context, {
  bool includeMomentComparison = false,
}) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(dialogContext.l10n.symbols),
      content: SingleChildScrollView(
        child: AssociationSymbolGuideContent(
          includeMomentComparison: includeMomentComparison,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(dialogContext.l10n.close),
        ),
      ],
    ),
  );
}

/// The same info affordance on the matrix and mind-process tabs.
class AssociationSymbolGuideButton extends StatelessWidget {
  const AssociationSymbolGuideButton({
    super.key,
    this.includeMomentComparison = false,
    this.color,
  });

  /// Include the +/− comparison rows used only by the mind-process strip.
  final bool includeMomentComparison;

  /// Optional accent used by the strip header.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: context.l10n.symbols,
      icon: Icon(Icons.info_outline_rounded, color: color),
      onPressed: () => showAssociationSymbolGuide(
        context,
        includeMomentComparison: includeMomentComparison,
      ),
    );
  }
}

/// Symbol rows shared by the matrix help dialog and the strip guide.
///
/// [includeMomentComparison] selects the mind-process meaning of fixed and
/// variable. In the matrix, those symbols instead describe association with
/// the selected citta; keeping the two meanings explicit avoids teaching a
/// different rule on each tab.
class AssociationSymbolGuideContent extends StatelessWidget {
  const AssociationSymbolGuideContent({
    super.key,
    this.includeMomentComparison = false,
  });

  final bool includeMomentComparison;

  @override
  Widget build(BuildContext context) {
    final moment = includeMomentComparison;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (moment) ...[
          _GuideRow(
            symbol: '+',
            description: localizedUiText(context, _addedMomentText),
            color: const Color(0xFF2E7D32),
          ),
          const SizedBox(height: 10),
          _GuideRow(
            symbol: '\u2212',
            description: localizedUiText(context, _removedMomentText),
            color: const Color(0xFFC62828),
          ),
          const SizedBox(height: 14),
        ],
        _GuideRow(
          symbol: VdpSymbols.always,
          label: context.l10n.associationAlways,
          description: localizedUiText(
            context,
            moment ? _fixedMomentText : _fixedMatrixText,
          ),
          color: VdpColors.always,
        ),
        const SizedBox(height: 10),
        _GuideRow(
          symbol: VdpSymbols.sometimes,
          label: context.l10n.associationSometimes,
          description: localizedUiText(
            context,
            moment ? _variableMomentText : _variableMatrixText,
          ),
          color: VdpColors.sometimes,
        ),
        const SizedBox(height: 10),
        _GuideRow(
          symbol: VdpSymbols.never,
          label: context.l10n.associationNever,
          description: localizedUiText(
            context,
            moment ? _absentMomentText : _absentMatrixText,
          ),
          color: VdpColors.never,
        ),
      ],
    );
  }
}

class _GuideRow extends StatelessWidget {
  const _GuideRow({
    required this.symbol,
    required this.description,
    required this.color,
    this.label,
  });

  final String symbol;
  final String? label;
  final String description;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 34,
          child: Text(
            symbol,
            style: theme.textTheme.titleMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (label != null)
                Text(
                  label!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              Text(
                description,
                style: theme.textTheme.bodySmall?.copyWith(height: 1.35),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// English is the intentional fallback for guide copy that has not yet been
// authored for a UI locale. The first translations follow the requested
// priority: Sinhala, Chinese, Hindi, Japanese, then Vietnamese for its source
// UI. The existing ARB association labels remain available in every locale.
const _addedMomentText = <String, String>{
  'en': 'Appears compared with the previous moment.',
  'si': 'පෙර ක්ෂණයට වඩා මෙම ක්ෂණයේ ඇති වේ.',
  'zh': '与前一刹那相比，此刻出现。',
  'zh_TW': '與前一剎那相比，此刻出現。',
  'hi': 'पिछले क्षण की तुलना में इस क्षण उत्पन्न।',
  'ja': '前の瞬間と比べて、この瞬間に生起します。',
  'vi': 'So với sát-na trước, tâm sở này xuất hiện.',
};

const _removedMomentText = <String, String>{
  'en': 'Disappears compared with the previous moment.',
  'si': 'පෙර ක්ෂණයේ තිබූ නමුත් මෙම ක්ෂණයේ නැති වේ.',
  'zh': '与前一刹那相比，此刻消失。',
  'zh_TW': '與前一剎那相比，此刻消失。',
  'hi': 'पिछले क्षण में था, इस क्षण समाप्त।',
  'ja': '前の瞬間にはあったが、この瞬間に消滅します。',
  'vi': 'So với sát-na trước, tâm sở này đã tắt.',
};

const _fixedMomentText = <String, String>{
  'en': 'Present in every allowed citta at this moment.',
  'si': 'මෙම අවස්ථාවෙහි අනුමත සෑම සිතකම පවතී.',
  'zh': '此刻在所有允许的心中均存在。',
  'zh_TW': '此刻在所有允許的心中均存在。',
  'hi': 'इस क्षण प्रत्येक अनुमत चित्त में उपस्थित।',
  'ja': 'この瞬間、許可されたすべての心に存在します。',
  'vi': 'Ở sát-na này, tâm sở có mặt trong mọi tâm được phép.',
};

const _fixedMatrixText = <String, String>{
  'en': 'Always associated with the citta.',
  'si': 'මෙම සිත හා නියත වශයෙන් සම්බන්ධ.',
  'zh': '始终与此心相应。',
  'zh_TW': '始終與此心相應。',
  'hi': 'हमेशा इस चित्त से संबंधित।',
  'ja': 'この心と必ず相応します。',
  'vi': 'Luôn tương ưng với tâm này.',
};

const _variableMomentText = <String, String>{
  'en': 'May be present, depending on which citta arises.',
  'si': 'සිත අනුව මෙම ක්ෂණයේ පෙනී විය හැකිය.',
  'zh': '取决于具体的心，此刻可能出现。',
  'zh_TW': '取決於具体的心，此刻可能出現。',
  'hi': 'किस चित्त के उत्पन्न होने पर निर्भर, इस क्षण उपस्थित हो सकता है।',
  'ja': 'どの心が生起するかによって、この瞬間に存在する場合があります。',
  'vi': 'Có thể có mặt tùy theo tâm phát sinh.',
};

const _variableMatrixText = <String, String>{
  'en': 'Sometimes associated with the citta.',
  'si': 'සමහර විට මෙම සිත හා සම්බන්ධ.',
  'zh': '有时与此心相应。',
  'zh_TW': '有時與此心相應。',
  'hi': 'कभी-कभी इस चित्त से संबंधित।',
  'ja': 'この心と場合により相応します。',
  'vi': 'Đôi khi tương ưng với tâm này.',
};

const _absentMomentText = <String, String>{
  'en': 'Not present at this moment.',
  'si': 'මෙම අවස්ථාවෙහි නැත.',
  'zh': '此刻不存在。',
  'zh_TW': '此刻不存在。',
  'hi': 'इस क्षण उपस्थित नहीं।',
  'ja': 'この瞬間には存在しません。',
  'vi': 'Không có mặt ở sát-na này.',
};

const _absentMatrixText = <String, String>{
  'en': 'Not associated with the citta.',
  'si': 'මෙම සිත හා සම්බන්ධ නොවේ.',
  'zh': '与此心不相应。',
  'zh_TW': '與此心不相應。',
  'hi': 'इस चित्त से संबंधित नहीं।',
  'ja': 'この心と相応しません。',
  'vi': 'Không tương ưng với tâm này.',
};
