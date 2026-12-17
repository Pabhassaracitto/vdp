// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Khmer Central Khmer (`km`).
class AppLocalizationsKm extends AppLocalizations {
  AppLocalizationsKm([String locale = 'km']) : super(locale);

  @override
  String get appName => 'AbhiDhamma';

  @override
  String get appTagline => 'Abhidhamma Piṭaka';

  @override
  String get initializing => 'Initializing…';

  @override
  String get loadingDoctrineData => 'Loading and validating Dhamma data…';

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
  String get navMatrix => 'ម៉ាទ្រីស';

  @override
  String get navStudy => 'សិក្សា';

  @override
  String get navConditions => 'បដិច្ចសមុប្បាទ';

  @override
  String get navMindProcess => 'ដំណើរចិត្ត';

  @override
  String get navSettings => 'ការកំណត់';

  @override
  String get cancel => 'បោះបង់';

  @override
  String get save => 'រក្សាទុក';

  @override
  String get delete => 'លុប';

  @override
  String get close => 'បិទ';

  @override
  String get start => 'ចាប់ផ្តើម';

  @override
  String get next => 'បន្ទាប់';

  @override
  String get done => 'រួចរាល់';

  @override
  String get skip => 'រំលង';

  @override
  String get apply => 'អនុវត្ត';

  @override
  String get undo => 'មិនធ្វើវិញ';

  @override
  String get reset => 'កំណត់ឡើងវិញ';

  @override
  String get all => 'ទាំងអស់';

  @override
  String get hide => 'Hide';

  @override
  String get learn => 'រៀន';

  @override
  String get notes => 'កំណត់ត្រា';

  @override
  String errorWithMessage(Object message) {
    return 'Error: $message';
  }

  @override
  String get languageSection => 'ភាសា';

  @override
  String get interfaceLanguage => 'ភាសាចំណុចប្រទាក់';

  @override
  String get interfaceLanguageSubtitle =>
      'Follow the device language or choose manually';

  @override
  String get contentLanguage => 'ភាសាមាតិកាសិក្សា';

  @override
  String get contentLanguageSubtitle => 'ឯករាជ្យពីភាសាចំណុចប្រទាក់';

  @override
  String get systemDefault => 'តាមប្រព័ន្ធ';

  @override
  String get systemDefaultSubtitle =>
      'Use the language selected on this device';

  @override
  String get languagePickerTitle => 'ភាសា';

  @override
  String get languagePickerSearchHint => 'Search by language name or code';

  @override
  String get languageChangePreviewTitle => 'Change interface language?';

  @override
  String languageChangePreviewBody(Object language) {
    return 'The interface will change to $language. Learning content remains unchanged.';
  }

  @override
  String languageChangedTo(Object language) {
    return 'Language changed to $language';
  }

  @override
  String get holdGlobeToReset =>
      'Press and hold the globe for 3 seconds to restore the system language';

  @override
  String get restoredSystemLanguage => 'Restored the system language';

  @override
  String get contentVietnamese => 'ភាសាវៀតណាម';

  @override
  String get contentEnglish => 'ភាសាអង់គ្លេស';

  @override
  String get translationReviewNotice =>
      'ខ្លឹមសារធម៌ជាភាសានេះ គឺជាការបកប្រែសម្រាប់ការសិក្សាអន្តរជាតិ។ ពាក្យបាលីនៅតែជាមូលដ្ឋានយោង។';

  @override
  String get contentDraftNotice =>
      'ការបកប្រែនេះជាសេចក្តីព្រាង កំពុងរង់ចាំការត្រួតពិនិត្យខាងធម៌។ សូមផ្ទៀងផ្ទាត់នឹងបាលីមុនពេលប្រើប្រាស់។';

  @override
  String get settingsAccessibility => 'លទ្ធភាពប្រើប្រាស់';

  @override
  String get highContrastMode => 'កម្រិតពណ៌ខ្ពស់';

  @override
  String get highContrastSubtitle =>
      'Increase color contrast for people with low vision';

  @override
  String get screenReaderHints => 'Screen reader hints';

  @override
  String get screenReaderHintsSubtitle =>
      'Provide more detail for TalkBack and VoiceOver';

  @override
  String get textSize => 'ទំហំអក្សរ';

  @override
  String get textScale => 'Text scale';

  @override
  String get studyProgress => 'វឌ្ឍនភាពសិក្សា';

  @override
  String get unlockAllLessons => 'Unlock all lessons';

  @override
  String get unlockAllLessonsSubtitle =>
      'The guided path builds a strong foundation. Experienced learners can unlock every lesson.';

  @override
  String get resetProgress => 'កំណត់វឌ្ឍនភាពឡើងវិញ';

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
  String get aboutApp => 'អំពីកម្មវិធី';

  @override
  String get version => 'កំណែ';

  @override
  String get sourceMaterial => 'ឯកសារប្រភព';

  @override
  String get sourceMaterialValue => 'King Milanda A curriculum — Abhidhamma';

  @override
  String get editorialPrinciples => 'គោលការណ៍កែសម្រួល';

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
  String get matrixTitle => 'ម៉ាទ្រីសអភិធម្ម';

  @override
  String matrixSemantics(Object count) {
    return 'Abhidhamma Matrix showing $count cittas';
  }

  @override
  String get rotateScreen => 'Rotate screen';

  @override
  String get rotationHint =>
      'If the screen does not rotate, enable Auto-rotate in device settings.';

  @override
  String get highContrast => 'High contrast';

  @override
  String get help => 'ជំនួយ';

  @override
  String get searchCittaCetasika => 'Search citta or cetasika…';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get citta => 'ចិត្ត';

  @override
  String get cetasika => 'ចេតសិក';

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
  String get matrixListenCittas => 'ស្ដាប់ចិត្តទាំងអស់';

  @override
  String get matrixListenCetasikas => 'ស្ដាប់ចេតសិកទាំងអស់';

  @override
  String get matrixListenFromHint => 'ចុចឱ្យជាប់ដើម្បីស្ដាប់ពីធាតុនេះ';

  @override
  String get matrixListenHelpBody =>
      'ចុចឱ្យជាប់លើជួរចិត្ត ឬជួរឈរចេតសិក ដើម្បីស្ដាប់ពីធាតុនោះ។ ប៉ះរូបតំណាងក្បាលត្រាក់នៅជ្រុងតារាង ដើម្បីស្ដាប់បញ្ជីទាំងមូល។';

  @override
  String get understood => 'Got it';

  @override
  String get dataWarningTitle => 'Data warning';

  @override
  String get allFilters => 'All';

  @override
  String get defilements => 'Defilements';

  @override
  String get kamma => 'កម្ម';

  @override
  String get result => 'ផល';

  @override
  String get conditionsTitle => 'បដិច្ចសមុប្បាទ';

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
  String get conditionsTabLinks => '១២ ខ្សែតំណ';

  @override
  String get conditionsTabPaccaya => '២៤ បច្ច័យ';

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
  String get mindProcessTitle => 'ដំណើរចិត្ត';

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
  String get studyPath => 'ផ្លូវសិក្សា';

  @override
  String get bookmarksAndNotes => 'Bookmarks & Notes';

  @override
  String get overallProgress => 'Overall progress';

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
  String get learnTab => 'រៀន';

  @override
  String get reviewTab => 'រំលឹក';

  @override
  String get testTab => 'តេស្ត';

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
  String get chooseLevel => 'ជ្រើសកម្រិត';

  @override
  String quizLevelDescription(Object count) {
    return 'Each level generates up to $count questions from this module';
  }

  @override
  String get insufficientQuizData =>
      'This module does not have enough data to create questions.';

  @override
  String get explanation => 'ការពន្យល់';

  @override
  String get nextQuestion => 'សំណួរបន្ទាប់';

  @override
  String get viewResults => 'View results';

  @override
  String correctAnswers(Object score, Object total) {
    return '$score / $total correct';
  }

  @override
  String get quizExcellent => 'Excellent! You have mastered this module.';

  @override
  String get quizTryAgain => 'Review the material and try again.';

  @override
  String get tryAgain => 'Try again';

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
  String get beginner => 'Beginner';

  @override
  String get beginnerDescription => 'Basic cetasika groups and feelings';

  @override
  String get intermediate => 'Intermediate';

  @override
  String get intermediateDescription => 'Includes cetasika conflicts';

  @override
  String get advanced => 'Advanced';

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
  String get phaseCausality => 'ជំហានទី ២ — រូប សមាធិ និងអពេជ្រិញ្ញ';

  @override
  String get phaseMastery => 'ជំហានទី ៣ — កម្ម និងផ្លូវចិត្ត';

  @override
  String get contentFallbackNotice =>
      'This item is not translated yet; showing the English study text.';

  @override
  String get listenAll => 'ស្ដាប់ទាំងអស់';

  @override
  String get listeningQueue => 'បញ្ជីស្ដាប់';

  @override
  String get listenFromHere => 'ស្ដាប់ពីទីនេះ';

  @override
  String get nowPlaying => 'កំពុងចាក់';

  @override
  String get repeatOff => 'មិនធ្វើម្ដងទៀតទេ';

  @override
  String get repeatOne => 'ធ្វើម្ដងទៀតផ្នែកនេះ';

  @override
  String get repeatAll => 'ធ្វើម្ដងទៀតទាំងអស់';

  @override
  String get listenAgain => 'ស្ដាប់ម្ដងទៀត';

  @override
  String get playbackSpeed => 'ល្បឿន';

  @override
  String get resumeListening => 'បន្តស្ដាប់';

  @override
  String get minutesShort => 'នាទី';

  @override
  String get playAudio => 'ចាក់';

  @override
  String get pauseAudio => 'ផ្អាក';

  @override
  String get previousTrack => 'ផ្នែកមុន';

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
  String get karaokeSettingsTitle => 'ការស្តាប់ និងការបន្លិច';

  @override
  String get karaokeModeTitle => 'របៀបខារ៉ាអូខេ';

  @override
  String get karaokeModeSubtitle => 'បន្លិចអត្ថបទដែលកំពុងអានពេលស្តាប់';

  @override
  String get karaokeLineHighlightTitle => 'បន្លិចបន្ទាត់បច្ចុប្បន្ន';

  @override
  String get karaokeLineHighlightSubtitle => 'ដាក់ស្រមោលកថាខណ្ឌដែលកំពុងអាន';

  @override
  String get karaokeWordHighlightTitle => 'បន្លិចពាក្យម្តងមួយៗ';

  @override
  String get karaokeWordHighlightSubtitle => 'បន្លិចពាក្យនីមួយៗតាមចង្វាក់អាន';

  @override
  String get audioFloatingGoTo => 'ទៅកាន់អ្វីដែលកំពុងចាក់';

  @override
  String get audioFloatingHide => 'លាក់ឧបករណ៍ចាក់';

  @override
  String get audioFloatingRestore => 'បង្ហាញឧបករណ៍ចាក់';

  @override
  String get audioFloatingClose => 'បិទឧបករណ៍ចាក់';

  @override
  String get playModeTitle => 'របៀបស្ដាប់';

  @override
  String get playModeOnce => 'តែធាតុនេះ';

  @override
  String get playModeSequence => 'ស្ដាប់បន្តបន្ទាប់';

  @override
  String get playModeOnceHint => 'ឈប់នៅពេលធាតុបច្ចុប្បន្នអានចប់';

  @override
  String get playModeRepeatOneHint => 'អានធាតុបច្ចុប្បន្នឡើងវិញ';

  @override
  String get playModeSequenceHint => 'បន្តទៅធាតុបន្ទាប់ ហើយឈប់នៅចុងបញ្ជី';

  @override
  String get playModeRepeatAllHint => 'បន្តអាន ហើយត្រឡប់ទៅដើមវិញនៅចុងបញ្ជី';

  @override
  String get audioBubbleExpand => 'ពង្រីកឧបករណ៍ចាក់';

  @override
  String get audioBubbleCollapse => 'បង្រួមឧបករណ៍ចាក់';

  @override
  String get studyTreeExpandAll => 'ពង្រីកទាំងអស់';

  @override
  String get studyTreeCollapseAll => 'បង្រួមទាំងអស់';

  @override
  String get reviewGradeForgot => 'មិនចាំ';

  @override
  String get reviewGradeRemembered => 'ចាំ';
}
