import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/l10n.dart';
import '../theme/lazy_fonts.dart';
import 'content_languages.dart';
import 'locale_controller.dart';
import 'ui_locale_text.dart';

class LanguageSettingsSection extends ConsumerWidget {
  const LanguageSettingsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(localeSettingsProvider);
    // The content-language dropdown shows every endonym; fetch the remaining
    // script fonts now (idempotent, loaded in the background).
    LazyFonts.ensureAll();
    // Fall back to English rather than crashing if a preference somehow holds
    // a tag that is no longer in the registry.
    final activeContent = contentLanguageFor(settings.contentLocale) ??
        contentLanguageFor('en')!;
    final currentLanguage = settings.uiLocale == null
        ? context.l10n.systemDefault
        : AppLanguage.fromTag(
              AppLanguage.localeTag(settings.uiLocale!),
            )?.safeDisplayName ??
            context.l10n.systemDefault;

    return Column(
      children: [
        ListTile(
          leading: GestureDetector(
            onLongPress: () => _restoreSystemLanguage(context, ref),
            child: Text(
              AppLanguage.fromTag(
                    AppLanguage.localeTag(
                      settings.uiLocale ?? Localizations.localeOf(context),
                    ),
                  )?.flagEmoji ??
                  '🌐',
              style: const TextStyle(fontSize: 24),
            ),
          ),
          title: Text(context.l10n.interfaceLanguage),
          subtitle: Text(currentLanguage),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => showSafeLanguagePicker(context, ref),
          onLongPress: () => _restoreSystemLanguage(context, ref),
        ),
        ListTile(
          leading: const Icon(Icons.menu_book_rounded),
          title: Text(context.l10n.contentLanguage),
          subtitle: Text(context.l10n.contentLanguageSubtitle),
          trailing: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: activeContent.tag,
              // Endonyms are stable across every UI locale, so the learner can
              // always recognise their own language here.
              items: [
                for (final language in selectableContentLanguages)
                  DropdownMenuItem(
                    value: language.tag,
                    child: Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        language.needsReviewWarning
                            ? '${language.nativeName} · ${_LanguageUiText.draftBadge(context)}'
                            : language.nativeName,
                      ),
                    ),
                  ),
              ],
              onChanged: (value) {
                if (value != null) {
                  ref
                      .read(localeSettingsProvider.notifier)
                      .setContentLocale(value);
                }
              },
            ),
          ),
        ),
        // Any content language other than the Vietnamese source is a
        // translation, so the Pāḷi-is-authoritative notice applies to all of
        // them. Draft languages get the stronger unreviewed warning.
        if (activeContent.status != ContentTranslationStatus.source)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(72, 0, 20, 12),
            child: Text(
              activeContent.needsReviewWarning
                  ? '${context.l10n.contentDraftNotice}\n'
                      '${context.l10n.translationReviewNotice}'
                  : context.l10n.translationReviewNotice,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
      ],
    );
  }

  Future<void> _restoreSystemLanguage(
    BuildContext context,
    WidgetRef ref,
  ) async {
    await ref.read(localeSettingsProvider.notifier).setUiLocale(null);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.restoredSystemLanguage)),
      );
    }
  }
}

class _LanguageSelection {
  final AppLanguage? language;
  final bool systemDefault;

  const _LanguageSelection.language(this.language) : systemDefault = false;
  const _LanguageSelection.system()
      : language = null,
        systemDefault = true;
}

Future<void> showSafeLanguagePicker(
  BuildContext context,
  WidgetRef ref,
) async {
  // The picker lists every language by its endonym.
  LazyFonts.ensureAll();
  final selection = await showModalBottomSheet<_LanguageSelection>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const _LanguagePickerSheet(),
  );
  if (selection == null || !context.mounted) return;

  final displayName = selection.systemDefault
      ? context.l10n.systemDefault
      : selection.language!.safeDisplayName;
  final accepted = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          icon: const Icon(Icons.language_rounded),
          title: Text(context.l10n.languageChangePreviewTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.l10n.languageChangePreviewBody(displayName)),
              const SizedBox(height: 12),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  displayName,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          actions: [
            TextButton.icon(
              onPressed: () => Navigator.pop(dialogContext, false),
              icon: const Icon(Icons.arrow_back),
              label: Text(context.l10n.cancel),
            ),
            FilledButton.icon(
              onPressed: () => Navigator.pop(dialogContext, true),
              icon: const Icon(Icons.check),
              label: Text(context.l10n.apply),
            ),
          ],
        ),
      ) ??
      false;
  if (!accepted || !context.mounted) return;

  final previous = ref.read(localeSettingsProvider).uiLocale;
  await ref.read(localeSettingsProvider.notifier).setUiLocale(
        selection.systemDefault ? null : selection.language!.locale,
      );
  if (!context.mounted) return;

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text('✓ ${context.l10n.languageChangedTo(displayName)}'),
      action: SnackBarAction(
        label: '↶ ${context.l10n.undo}',
        onPressed: () => ref
            .read(localeSettingsProvider.notifier)
            .setUiLocale(previous),
      ),
      duration: const Duration(seconds: 8),
    ),
  );
}

class _LanguageUiText {
  const _LanguageUiText._();

  static String draftBadge(BuildContext context) => localizedUiText(
        context,
        const {
          'en': 'Draft',
          'vi': 'Bản nháp',
          'zh': '草稿',
          'zh_TW': '草稿',
          'hi': 'मसौदा',
          'my': 'မူကြမ်း',
          'si': 'කෙටුම්පත',
          'ar': 'مسودة',
          'bn': 'খসড়া',
          'bo': 'འཆར་ཟིན།',
          'de': 'Entwurf',
          'es': 'Borrador',
          'fr': 'Brouillon',
          'id': 'Draf',
          'it': 'Bozza',
          'ja': '下書き',
          'km': 'ព្រាង',
          'ko': '초안',
          'lo': 'ຮ່າງ',
          'mn': 'Ноорог',
          'mr': 'मसुदा',
          'pt': 'Rascunho',
          'ru': 'Черновик',
          'ta': 'வரைவு',
          'te': 'ముసాయిదా',
          'th': 'ฉบับร่าง',
        },
      );
}

class _LanguagePickerSheet extends StatefulWidget {
  const _LanguagePickerSheet();

  @override
  State<_LanguagePickerSheet> createState() => _LanguagePickerSheetState();
}

class _LanguagePickerSheetState extends State<_LanguagePickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final languages = supportedAppLanguages
        .where((language) => language.matches(_query))
        .toList(growable: false);

    return FractionallySizedBox(
      heightFactor: 0.9,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 8, 8),
            child: Row(
              children: [
                const Icon(Icons.language_rounded),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    context.l10n.languagePickerTitle,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  tooltip: context.l10n.close,
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              autofocus: false,
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(
                hintText: context.l10n.languagePickerSearchHint,
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.settings_suggest_rounded),
            title: Text(context.l10n.systemDefault),
            subtitle: Text(context.l10n.systemDefaultSubtitle),
            onTap: () => Navigator.pop(
              context,
              const _LanguageSelection.system(),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.builder(
              itemCount: languages.length,
              itemBuilder: (context, index) {
                final language = languages[index];
                return ListTile(
                  leading: SizedBox(
                    width: 40,
                    child: Center(
                      child: Text(
                        language.flagEmoji,
                        textDirection: TextDirection.ltr,
                        style: const TextStyle(fontSize: 25),
                      ),
                    ),
                  ),
                  title: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(language.safeDisplayName),
                  ),
                  onTap: () => Navigator.pop(
                    context,
                    _LanguageSelection.language(language),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
