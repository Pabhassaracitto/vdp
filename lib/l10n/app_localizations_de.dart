// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appName => 'AbhiDhamma';

  @override
  String get appTagline => 'Abhidhamma Piṭaka';

  @override
  String get initializing => 'Wird initialisiert…';

  @override
  String get loadingDoctrineData => 'Dhamma-Daten werden geladen und geprüft…';

  @override
  String get loadingTakingLonger =>
      'Startup is taking longer than expected. Dhamma data may be being optimized for your device.';

  @override
  String get unknownError => 'Unknown error';

  @override
  String get dataError => 'Data error';

  @override
  String get invalidData => 'Invalid data';

  @override
  String get invalidDataDescription =>
      'The system detected a violation of the Dhamma validation rules. Please contact the editorial team to review the data.';

  @override
  String get navMatrix => 'Matrix';

  @override
  String get navStudy => 'Lernen';

  @override
  String get navConditions => 'Bedingtes Entstehen';

  @override
  String get navMindProcess => 'Geistesprozess';

  @override
  String get navSettings => 'Einstellungen';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get save => 'Speichern';

  @override
  String get delete => 'Löschen';

  @override
  String get close => 'Schließen';

  @override
  String get start => 'Start';

  @override
  String get next => 'Weiter';

  @override
  String get done => 'Fertig';

  @override
  String get skip => 'Überspringen';

  @override
  String get apply => 'Anwenden';

  @override
  String get undo => 'Rückgängig';

  @override
  String get reset => 'Zurücksetzen';

  @override
  String get all => 'Alle';

  @override
  String get hide => 'Ausblenden';

  @override
  String get learn => 'Lernen';

  @override
  String get notes => 'Notizen';

  @override
  String errorWithMessage(Object message) {
    return 'Error: $message';
  }

  @override
  String get languageSection => 'Sprachen';

  @override
  String get interfaceLanguage => 'Sprache der Oberfläche';

  @override
  String get interfaceLanguageSubtitle =>
      'Gerätesprache verwenden oder manuell wählen';

  @override
  String get contentLanguage => 'Sprache der Lerninhalte';

  @override
  String get contentLanguageSubtitle =>
      'Unabhängig von der Sprache der Oberfläche';

  @override
  String get systemDefault => 'Systemstandard';

  @override
  String get systemDefaultSubtitle =>
      'Auf diesem Gerät gewählte Sprache verwenden';

  @override
  String get languagePickerTitle => 'Sprache';

  @override
  String get languagePickerSearchHint => 'Nach Sprache oder Code suchen';

  @override
  String get languageChangePreviewTitle => 'Sprache der Oberfläche ändern?';

  @override
  String languageChangePreviewBody(Object language) {
    return 'Die Oberfläche wechselt zu $language. Lerninhalte bleiben unverändert.';
  }

  @override
  String languageChangedTo(Object language) {
    return 'Sprache geändert zu $language';
  }

  @override
  String get holdGlobeToReset =>
      'Press and hold the globe for 3 seconds to restore the system language';

  @override
  String get restoredSystemLanguage => 'Systemsprache wiederhergestellt';

  @override
  String get contentVietnamese => 'Vietnamesisch';

  @override
  String get contentEnglish => 'Englisch';

  @override
  String get translationReviewNotice =>
      'Die Dhamma-Inhalte in dieser Sprache sind eine internationale Studienübersetzung. Maßgeblich bleiben die Pāḷi-Begriffe.';

  @override
  String get contentDraftNotice =>
      'Diese Übersetzung ist ein Entwurf und noch nicht lehrmäßig geprüft. Bitte vor der Verwendung mit dem Pāḷi abgleichen.';

  @override
  String get settingsAccessibility => 'Barrierefreiheit';

  @override
  String get highContrastMode => 'Hoher Kontrast';

  @override
  String get highContrastSubtitle =>
      'Increase color contrast for people with low vision';

  @override
  String get screenReaderHints => 'Hinweise für Screenreader';

  @override
  String get screenReaderHintsSubtitle =>
      'Provide more detail for TalkBack and VoiceOver';

  @override
  String get textSize => 'Textgröße';

  @override
  String get textScale => 'Textskalierung';

  @override
  String get studyProgress => 'Lernfortschritt';

  @override
  String get unlockAllLessons => 'Alle Lektionen freischalten';

  @override
  String get unlockAllLessonsSubtitle =>
      'The guided path builds a strong foundation. Experienced learners can unlock every lesson.';

  @override
  String get resetProgress => 'Fortschritt zurücksetzen';

  @override
  String get resetProgressSubtitle => 'Delete all study data';

  @override
  String get showDataWarningAgain => 'Show data warning again';

  @override
  String get showDataWarningAgainSubtitle =>
      'Restore the Matrix warning banner';

  @override
  String get dataWarningEnabled => 'Data warning enabled';

  @override
  String get aboutApp => 'Über die App';

  @override
  String get version => 'Version';

  @override
  String get sourceMaterial => 'Quellenmaterial';

  @override
  String get sourceMaterialValue => 'King Milanda A curriculum — Abhidhamma';

  @override
  String get editorialPrinciples => 'Redaktionsgrundsätze';

  @override
  String get resetProgressQuestion => 'Reset progress?';

  @override
  String get resetProgressWarning =>
      'All study progress and quiz scores will be deleted. This action cannot be undone.';

  @override
  String get progressResetSuccess => 'Study progress reset';

  @override
  String get unlockLessonsQuestion => 'Unlock all lessons?';

  @override
  String get unlockLessonsWarning =>
      'The guided path is the most effective way to build a sound Abhidhamma foundation. This option is intended for experienced learners.';

  @override
  String get keepGuidedPath => 'Keep guided path';

  @override
  String get unlock => 'Unlock';

  @override
  String modulesCompleted(Object completed, Object total) {
    return '$completed / $total modules completed';
  }

  @override
  String mostRecentModule(Object module) {
    return 'Most recent module: $module';
  }

  @override
  String lastStudied(Object date) {
    return 'Last studied: $date';
  }

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String daysAgo(Object count) {
    return '$count days ago';
  }

  @override
  String get onboardingVisualTitle => 'See Clearly';

  @override
  String get onboardingVisualSubtitle => 'Citta × Cetasika Matrix';

  @override
  String get onboardingVisualBody =>
      'Explore 121 cittas and 52 cetasikas in an interactive matrix. Color, shape, and text encode every association accessibly.';

  @override
  String get onboardingCausalityTitle => 'Understand Deeply';

  @override
  String get onboardingCausalitySubtitle => 'Dependent Origination';

  @override
  String get onboardingCausalityBody =>
      'Explore the twelve links of dependent origination and classifications of kamma through connected learning views.';

  @override
  String get onboardingExploreTitle => 'Discover for Yourself';

  @override
  String get onboardingExploreSubtitle => 'A Non-linear Study Path';

  @override
  String get onboardingExploreBody =>
      'Choose your path through ten connected modules. Active recall, quizzes, and review help knowledge endure.';

  @override
  String get beginExploring => 'Begin exploring';

  @override
  String get matrixTitle => 'Abhidhamma-Matrix';

  @override
  String matrixSemantics(Object count) {
    return 'Abhidhamma Matrix showing $count cittas';
  }

  @override
  String get rotateScreen => 'Bildschirm drehen';

  @override
  String get rotationHint =>
      'If the screen does not rotate, enable Auto-rotate in device settings.';

  @override
  String get highContrast => 'Hoher Kontrast';

  @override
  String get help => 'Hilfe';

  @override
  String get searchCittaCetasika => 'Citta oder Cetasika suchen…';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get citta => 'Citta';

  @override
  String get cetasika => 'Cetasika';

  @override
  String get unwholesome => 'Unwholesome';

  @override
  String get rootless => 'Rootless';

  @override
  String get senseSphereBeautiful => 'Sense-sphere beautiful';

  @override
  String get formSphere => 'Form sphere';

  @override
  String get formlessSphere => 'Formless sphere';

  @override
  String get supramundane => 'Supramundane';

  @override
  String get legend => 'Legend:';

  @override
  String get associationAlways => 'Invariable';

  @override
  String get associationSometimes => 'Variable';

  @override
  String get associationNever => 'Absent';

  @override
  String dataWarningsCount(Object count) {
    return '$count data warnings';
  }

  @override
  String get matrixHelpTitle => 'Matrix guide';

  @override
  String get howToRead => 'How to read:';

  @override
  String get matrixHelpRead =>
      '• Rows: Citta\n• Columns: Cetasika\n• Intersections: association';

  @override
  String get symbols => 'Symbols:';

  @override
  String get matrixHelpSymbols => '✦ = Invariable\n◎ = Variable\n✕ = Absent';

  @override
  String get tips => 'Tips:';

  @override
  String get matrixHelpTips =>
      '• Tap a citta for details\n• Tap a cetasika for conflicts\n• Use filters to narrow the view\n• Rotate for more space';

  @override
  String get matrixListenCittas => 'Alle Cittas anhören';

  @override
  String get matrixListenCetasikas => 'Alle Cetasikas anhören';

  @override
  String get matrixListenFromHint =>
      'Zum Anhören ab diesem Element lange drücken';

  @override
  String get matrixListenHelpBody =>
      'Halten Sie eine Citta-Zeile oder eine Cetasika-Spalte lange gedrückt, um ab diesem Element zu hören. Tippen Sie auf das Kopfhörersymbol in der Tabellenecke, um die ganze Liste zu hören.';

  @override
  String get understood => 'Got it';

  @override
  String get dataWarningTitle => 'Data warning';

  @override
  String get allFilters => 'All';

  @override
  String get defilements => 'Defilements';

  @override
  String get kamma => 'Kamma';

  @override
  String get result => 'Ergebnis';

  @override
  String get conditionsTitle => 'Bedingtes Entstehen';

  @override
  String get conditionDetails => 'Dependent-origination details:';

  @override
  String get lastConditionDescription =>
      'This is the final resultant link in this life-cycle and starts no new condition.';

  @override
  String conditionLinkDescription(Object effect, Object explanation) {
    return '• Conditions: $effect\n  Explanation: $explanation';
  }

  @override
  String get conditionsTabLinks => '12 Glieder';

  @override
  String get conditionsTabPaccaya => '24 Bedingungen';

  @override
  String get paccayaTitle => 'The 24 Conditional Relations (Patthana)';

  @override
  String get paccayaIntro =>
      'Part B of the Paccaya-sangaha-vibhaga: how phenomena condition one another. Part A is the 12 links of Dependent Origination.';

  @override
  String get paccayaDefinition => 'Definition';

  @override
  String get paccayaConditioningStates =>
      'Conditioning states (paccaya-dhamma)';

  @override
  String get paccayaConditionedStates => 'Conditioned states (paccayuppanna)';

  @override
  String get paccayaSubdivisions => 'Subdivisions';

  @override
  String get paccayaInPaticca => 'Operates in these links';

  @override
  String get paccayaEmpty => 'No condition matches this filter.';

  @override
  String get paccayaSearchHint => 'Search a condition…';

  @override
  String get paccayaSourceNotice =>
      'Source: Paṭṭhāna (Abhidhamma Piṭaka VII) and Visuddhimagga ch. XVII. No Pa-Auk text enumerates the 24 conditions; Vietnamese terms await senior review.';

  @override
  String get paccayaSources => 'Sources';

  @override
  String paccayaCount(Object count) {
    return '$count conditions';
  }

  @override
  String get relatedDhammas => 'Related dhammas';

  @override
  String get paccayaGroupRootObject => 'Root & object';

  @override
  String get paccayaGroupContinuity => 'Continuity';

  @override
  String get paccayaGroupConascence => 'Conascence & support';

  @override
  String get paccayaGroupTimeRelation => 'Arising order';

  @override
  String get paccayaGroupKammaVipaka => 'Kamma & result';

  @override
  String get paccayaGroupGeneral => 'General';

  @override
  String get kiepPast => 'Past life';

  @override
  String get kiepPresent => 'This life';

  @override
  String get kiepFuture => 'Future life';

  @override
  String get kammaTitle => 'Kamma';

  @override
  String get mindProcessTitle => 'Geistesprozess';

  @override
  String get paliLabel => 'Pāḷi:';

  @override
  String get stopPronunciation => 'Stop pronunciation';

  @override
  String get listenPaliPronunciation => 'Listen to Pāḷi pronunciation';

  @override
  String get ttsUnavailable =>
      'Speech synthesis is not supported on this device.';

  @override
  String get dragHandleSemantics => 'Drag to resize';

  @override
  String cittaNumber(Object number) {
    return 'Citta $number';
  }

  @override
  String get doctrine => 'Dhamma explanation';

  @override
  String get examples => 'Examples';

  @override
  String fixedCetasikasCount(Object count) {
    return 'Invariable cetasikas ($count)';
  }

  @override
  String variableCetasikasCount(Object count) {
    return 'Variable cetasikas ($count)';
  }

  @override
  String get personalNote => 'Personal note';

  @override
  String get personalNoteHint => 'Enter your note…';

  @override
  String get wholesome => 'Wholesome';

  @override
  String get functional => 'Functional';

  @override
  String get pleasantFeeling => 'Pleasant bodily feeling';

  @override
  String get unpleasantFeeling => 'Painful bodily feeling';

  @override
  String get neutralFeeling => 'Equanimous feeling';

  @override
  String get joyfulFeeling => 'Joyful feeling';

  @override
  String get alwaysAssociated => 'Always associated';

  @override
  String get mayBeAssociated => 'May be associated';

  @override
  String get fourfoldDefinition => 'Fourfold definition';

  @override
  String get characteristic => 'Characteristic';

  @override
  String get functionLabel => 'Function';

  @override
  String get manifestation => 'Manifestation';

  @override
  String get proximateCause => 'Proximate cause';

  @override
  String get doctrinalConflicts => 'Doctrinal conflicts';

  @override
  String rulesCount(Object count) {
    return '$count rules';
  }

  @override
  String get universalCetasikas => '7 universals';

  @override
  String get occasionalCetasikas => '6 occasionals';

  @override
  String get unwholesomeCetasikas => '14 unwholesome';

  @override
  String get beautifulCetasikas => '25 beautiful';

  @override
  String rowCittaSemantics(Object displayIndex, Object name, Object order,
      Object group, Object feeling, Object action) {
    return 'Citta row $displayIndex: $name; canonical number $order; group $group; feeling $feeling. $action';
  }

  @override
  String cetasikaSemantics(
      Object name, Object pali, Object group, Object state) {
    return 'Cetasika $name ($pali), group $group. $state Tap for details.';
  }

  @override
  String get selected => 'Selected';

  @override
  String get dimmedByConflict => 'Dimmed because of a conflict';

  @override
  String get matrixCornerSemantics =>
      'Matrix corner: rows are cittas and columns are cetasikas';

  @override
  String associationSemantics(
      Object association, Object cittaId, Object cetasikaId) {
    return '$association: citta $cittaId with cetasika $cetasikaId';
  }

  @override
  String get tapForDetails => 'Tap for details';

  @override
  String get studyPath => 'Lernpfad';

  @override
  String get bookmarksAndNotes => 'Lesezeichen & Notizen';

  @override
  String get overallProgress => 'Gesamtfortschritt';

  @override
  String savedItemsCount(Object count) {
    return '$count saved items';
  }

  @override
  String get cittaTab => 'Cittas';

  @override
  String get cetasikaTab => 'Cetasikas';

  @override
  String get notesTab => 'Notes';

  @override
  String get noBookmarkedCittas => 'No bookmarked cittas';

  @override
  String get bookmarkCittaHint =>
      'Open a lesson and tap the bookmark icon to save one';

  @override
  String get loadingCittas => 'Loading cittas…';

  @override
  String get noBookmarkedCetasikas => 'No bookmarked cetasikas';

  @override
  String get loadingCetasikas => 'Loading cetasikas…';

  @override
  String get noNotes => 'No notes yet';

  @override
  String get addNoteHint =>
      'Tap the edit icon in a lesson to add a personal note';

  @override
  String get deleteNoteQuestion => 'Delete note?';

  @override
  String get deleteNoteWarning =>
      'This note will be permanently deleted. Are you sure?';

  @override
  String get addNote => 'Add note';

  @override
  String get removeBookmark => 'Remove bookmark';

  @override
  String get editNote => 'Edit note';

  @override
  String get deleteNote => 'Delete note';

  @override
  String get noteUpdated => 'Note updated';

  @override
  String get noteSaved => 'Note saved';

  @override
  String get editNoteTitle => 'Edit note';

  @override
  String get addNoteTitle => 'Add note';

  @override
  String get studyNoteHint =>
      'Write your note about this item…\n\nExample: this citta appears during meditation when…';

  @override
  String charactersCount(Object current, Object maximum) {
    return '$current / $maximum characters';
  }

  @override
  String get update => 'Update';

  @override
  String get saveNote => 'Save note';

  @override
  String studyProgressPercent(Object percent) {
    return 'Study progress: $percent%';
  }

  @override
  String get modulesCompletedShort => 'Modules\ncompleted';

  @override
  String get recommendedNext => 'Recommended next';

  @override
  String get progressOverview => 'Progress overview';

  @override
  String get totalModules => 'Total modules';

  @override
  String get dueForReview => 'Due for review';

  @override
  String get learnTab => 'Lernen';

  @override
  String get reviewTab => 'Wiederholen';

  @override
  String get testTab => 'Test';

  @override
  String get moduleHasNoData =>
      'This module has no citta/cetasika data. Please check the JSON data.';

  @override
  String cittasInModule(Object count) {
    return 'Cittas in this module — $count';
  }

  @override
  String cetasikasInModule(Object count) {
    return 'Cetasikas in this module — $count';
  }

  @override
  String kammasInModule(Object count) {
    return 'Kamma — $count';
  }

  @override
  String paticcasInModule(Object count) {
    return 'Dependent origination — $count';
  }

  @override
  String rupasInModule(Object count) {
    return 'Material phenomena — $count';
  }

  @override
  String vithisInModule(Object count) {
    return 'Cognitive processes — $count';
  }

  @override
  String reviewCetasikaQuestion(Object name, Object pali) {
    return 'What does cetasika “$name” ($pali) mean?';
  }

  @override
  String reviewKammaQuestion(Object name, Object pali) {
    return 'What should you remember about the kamma “$name” ($pali)?';
  }

  @override
  String reviewPaticcaQuestion(Object name, Object pali) {
    return 'What should you remember about the dependent-origination link “$name” ($pali)?';
  }

  @override
  String reviewRupaQuestion(Object name, Object pali) {
    return 'What should you remember about the material phenomenon “$name” ($pali)?';
  }

  @override
  String reviewVithiQuestion(Object name, Object pali) {
    return 'What should you remember about the cognitive process “$name” ($pali)?';
  }

  @override
  String groupAnswer(Object group) {
    return 'Group: $group';
  }

  @override
  String reviewCittaQuestion(Object name) {
    return 'Which group and feeling does citta “$name” have?';
  }

  @override
  String cittaReviewAnswer(Object sphere, Object feeling, Object pali) {
    return 'Sphere: $sphere\nFeeling: $feeling\nPāḷi: $pali';
  }

  @override
  String get noReviewContent =>
      'This module has no review content yet. Please come back later.';

  @override
  String reviewedCount(Object revealed, Object total) {
    return '$revealed / $total reviewed';
  }

  @override
  String get reviewComplete =>
      'You reviewed all the content. Take the quiz to check your understanding.';

  @override
  String get tapToReveal => 'Tap to reveal the answer';

  @override
  String answerLabel(Object answer) {
    return 'Answer: $answer';
  }

  @override
  String get revealAnswer => 'Reveal answer';

  @override
  String moduleQuizTitle(Object module) {
    return 'Quiz\n$module';
  }

  @override
  String moduleContentCount(Object count) {
    return '$count items in this module';
  }

  @override
  String get quizMaximumDescription =>
      'Up to 10 multiple-choice questions covering this module';

  @override
  String get startQuiz => 'Start quiz';

  @override
  String cittasCount(Object count) {
    return '$count cittas';
  }

  @override
  String cetasikasCount(Object count) {
    return '$count cetasikas';
  }

  @override
  String noteForItem(Object name) {
    return 'Note: $name';
  }

  @override
  String get chooseLevel => 'Stufe wählen';

  @override
  String quizLevelDescription(Object count) {
    return 'Each level generates up to $count questions from this module';
  }

  @override
  String get insufficientQuizData =>
      'This module does not have enough data to create questions.';

  @override
  String get explanation => 'Erklärung';

  @override
  String get nextQuestion => 'Nächste Frage';

  @override
  String get viewResults => 'Ergebnisse anzeigen';

  @override
  String correctAnswers(Object score, Object total) {
    return '$score / $total correct';
  }

  @override
  String get quizExcellent => 'Excellent! You have mastered this module.';

  @override
  String get quizTryAgain => 'Review the material and try again.';

  @override
  String get tryAgain => 'Erneut versuchen';

  @override
  String quizInsufficientDataMessage(Object module) {
    return 'Module “$module” does not have enough data to create questions.';
  }

  @override
  String get quizTypeCetasikaGroup => 'Cetasika classification';

  @override
  String get quizTypeFeeling => 'Feeling recognition';

  @override
  String get quizTypeConflict => 'Doctrinal conflict';

  @override
  String get quizTypeSphere => 'Sphere';

  @override
  String get beginner => 'Anfänger';

  @override
  String get beginnerDescription => 'Basic cetasika groups and feelings';

  @override
  String get intermediate => 'Mittel';

  @override
  String get intermediateDescription => 'Includes cetasika conflicts';

  @override
  String get advanced => 'Fortgeschritten';

  @override
  String get advancedDescription => 'Includes spheres and all question types';

  @override
  String get trueLabel => 'True';

  @override
  String get falseLabel => 'False';

  @override
  String get trueOrFalse => 'True or false?';

  @override
  String quizCetasikaGroupQuestion(Object name, Object pali) {
    return 'Which group contains “$name” ($pali)?';
  }

  @override
  String quizCetasikaGroupExplanation(
      Object name, Object group, Object description) {
    return '“$name” belongs to $group.\n$description';
  }

  @override
  String quizCetasikaClaim(Object name, Object pali, Object group) {
    return '“$name” ($pali) belongs to $group. True or false?';
  }

  @override
  String quizCittaFeelingQuestion(Object name) {
    return 'What feeling accompanies citta “$name”?';
  }

  @override
  String quizCittaFeelingExplanation(Object name, Object feeling) {
    return '“$name” has $feeling.';
  }

  @override
  String quizCittaFeelingClaim(Object name, Object feeling) {
    return 'Citta “$name” has $feeling. True or false?';
  }

  @override
  String get conflictNo => 'No — they conflict';

  @override
  String get conflictAlwaysYes => 'Yes — they always arise together';

  @override
  String get conflictSometimesYes => 'Yes — they sometimes arise together';

  @override
  String quizConflictQuestion(Object first, Object second) {
    return 'Can “$first” and “$second” arise together in one citta?';
  }

  @override
  String quizSphereQuestion(Object name) {
    return 'To which sphere does citta “$name” belong?';
  }

  @override
  String quizSphereExplanation(Object name, Object sphere) {
    return '“$name” belongs to $sphere.';
  }

  @override
  String quizSphereClaim(Object name, Object sphere) {
    return 'Citta “$name” belongs to $sphere. True or false?';
  }

  @override
  String get phaseFoundation => 'Phase 1 — Foundation';

  @override
  String get phaseCausality => 'Phase 2 — Form, Meditation & Überweltliches';

  @override
  String get phaseMastery => 'Phase 3 — Kausalität & Geistesprozess';

  @override
  String get contentFallbackNotice =>
      'This item is not translated yet; showing the English study text.';

  @override
  String get listenAll => 'Alles anhören';

  @override
  String get listeningQueue => 'Hörliste';

  @override
  String get listenFromHere => 'Von hier anhören';

  @override
  String get nowPlaying => 'Wird abgespielt';

  @override
  String get repeatOff => 'Wiederholung aus';

  @override
  String get repeatOne => 'Diesen Abschnitt wiederholen';

  @override
  String get repeatAll => 'Alles wiederholen';

  @override
  String get listenAgain => 'Noch einmal anhören';

  @override
  String get playbackSpeed => 'Geschwindigkeit';

  @override
  String get resumeListening => 'Weiterhören';

  @override
  String get minutesShort => 'Min.';

  @override
  String get playAudio => 'Abspielen';

  @override
  String get pauseAudio => 'Pausieren';

  @override
  String get previousTrack => 'Vorheriger Abschnitt';

  @override
  String get sleepTimer => 'Sleep timer';

  @override
  String get sleepTimerOff => 'Off';

  @override
  String get sleepTimer15 => '15 minutes';

  @override
  String get sleepTimer30 => '30 minutes';

  @override
  String get sleepTimer60 => '60 minutes';

  @override
  String sleepTimerRemaining(Object minutes) {
    return 'Sleep timer: $minutes min';
  }

  @override
  String get audioModelUnavailable =>
      'Neural voice unavailable; using device voice';

  @override
  String get realDuration => 'Duration';

  @override
  String get estimatedDuration => 'Estimated duration';

  @override
  String get continueListening => 'Continue listening';

  @override
  String get audioBackgroundLimit =>
      'Background audio depends on the installed voice engine';

  @override
  String get karaokeSettingsTitle => 'Wiedergabe & Hervorhebung';

  @override
  String get karaokeModeTitle => 'Karaoke-Modus';

  @override
  String get karaokeModeSubtitle =>
      'Den gelesenen Text während des Hörens hervorheben';

  @override
  String get karaokeLineHighlightTitle => 'Aktuelle Zeile hervorheben';

  @override
  String get karaokeLineHighlightSubtitle =>
      'Den aktuell gelesenen Absatz schattieren';

  @override
  String get karaokeWordHighlightTitle => 'Wortweise Hervorhebung';

  @override
  String get karaokeWordHighlightSubtitle =>
      'Jedes Wort beim Vorlesen hervorheben (geschätztes Timing)';

  @override
  String get audioFloatingGoTo => 'Zur aktuellen Wiedergabe';

  @override
  String get audioFloatingHide => 'Player ausblenden';

  @override
  String get audioFloatingRestore => 'Player anzeigen';

  @override
  String get audioFloatingClose => 'Player schließen';

  @override
  String get playModeTitle => 'Wiedergabemodus';

  @override
  String get playModeOnce => 'Nur dieser Eintrag';

  @override
  String get playModeSequence => 'Fortlaufend';

  @override
  String get playModeOnceHint => 'Stoppt, wenn der aktuelle Eintrag zu Ende ist';

  @override
  String get playModeRepeatOneHint => 'Wiederholt den aktuellen Eintrag';

  @override
  String get playModeSequenceHint => 'Liest die folgenden Einträge weiter, stoppt am Listenende';

  @override
  String get playModeRepeatAllHint => 'Liest weiter und beginnt am Ende wieder von vorn';

  @override
  String get audioBubbleExpand => 'Player erweitern';

  @override
  String get audioBubbleCollapse => 'Player einklappen';

  @override
  String get studyTreeExpandAll => 'Alle ausklappen';

  @override
  String get studyTreeCollapseAll => 'Alle einklappen';

  @override
  String get reviewGradeForgot => 'Vergessen';

  @override
  String get reviewGradeRemembered => 'Erinnert';
}
