// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appName => 'AbhiDhamma';

  @override
  String get appTagline => 'Abhidhamma Piṭaka';

  @override
  String get initializing => 'Инициализация…';

  @override
  String get loadingDoctrineData => 'Загрузка и проверка данных Дхаммы…';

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
  String get navMatrix => 'Матрица';

  @override
  String get navStudy => 'Обучение';

  @override
  String get navConditions => 'Зависимое возникновение';

  @override
  String get navMindProcess => 'Процесс ума';

  @override
  String get navSettings => 'Настройки';

  @override
  String get cancel => 'Отмена';

  @override
  String get save => 'Сохранить';

  @override
  String get delete => 'Удалить';

  @override
  String get close => 'Закрыть';

  @override
  String get start => 'Начать';

  @override
  String get next => 'Далее';

  @override
  String get done => 'Готово';

  @override
  String get skip => 'Пропустить';

  @override
  String get apply => 'Применить';

  @override
  String get undo => 'Отменить';

  @override
  String get reset => 'Сбросить';

  @override
  String get all => 'Все';

  @override
  String get hide => 'Скрыть';

  @override
  String get learn => 'Учиться';

  @override
  String get notes => 'Заметки';

  @override
  String errorWithMessage(Object message) {
    return 'Error: $message';
  }

  @override
  String get languageSection => 'Языки';

  @override
  String get interfaceLanguage => 'Язык интерфейса';

  @override
  String get interfaceLanguageSubtitle =>
      'Использовать язык устройства или выбрать вручную';

  @override
  String get contentLanguage => 'Язык учебных материалов';

  @override
  String get contentLanguageSubtitle => 'Не зависит от языка интерфейса';

  @override
  String get systemDefault => 'Системный язык';

  @override
  String get systemDefaultSubtitle => 'Использовать язык этого устройства';

  @override
  String get languagePickerTitle => 'Язык';

  @override
  String get languagePickerSearchHint => 'Поиск по названию или коду языка';

  @override
  String get languageChangePreviewTitle => 'Изменить язык интерфейса?';

  @override
  String languageChangePreviewBody(Object language) {
    return 'Интерфейс переключится на $language. Учебные материалы не изменятся.';
  }

  @override
  String languageChangedTo(Object language) {
    return 'Язык изменён на $language';
  }

  @override
  String get holdGlobeToReset =>
      'Press and hold the globe for 3 seconds to restore the system language';

  @override
  String get restoredSystemLanguage => 'Системный язык восстановлен';

  @override
  String get contentVietnamese => 'Вьетнамский';

  @override
  String get contentEnglish => 'Английский';

  @override
  String get translationReviewNotice =>
      'Содержание Дхаммы на этом языке — международный учебный перевод. Авторитетными остаются термины на пали.';

  @override
  String get contentDraftNotice =>
      'Этот перевод — черновик, ожидающий доктринальной проверки. Сверьтесь с пали, прежде чем на него полагаться.';

  @override
  String get settingsAccessibility => 'Специальные возможности';

  @override
  String get highContrastMode => 'Высокая контрастность';

  @override
  String get highContrastSubtitle =>
      'Increase color contrast for people with low vision';

  @override
  String get screenReaderHints => 'Подсказки для экранного диктора';

  @override
  String get screenReaderHintsSubtitle =>
      'Provide more detail for TalkBack and VoiceOver';

  @override
  String get textSize => 'Размер текста';

  @override
  String get textScale => 'Масштаб текста';

  @override
  String get studyProgress => 'Прогресс обучения';

  @override
  String get unlockAllLessons => 'Открыть все уроки';

  @override
  String get unlockAllLessonsSubtitle =>
      'The guided path builds a strong foundation. Experienced learners can unlock every lesson.';

  @override
  String get resetProgress => 'Сбросить прогресс';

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
  String get aboutApp => 'О приложении';

  @override
  String get version => 'Версия';

  @override
  String get sourceMaterial => 'Исходный материал';

  @override
  String get sourceMaterialValue => 'King Milanda A curriculum — Abhidhamma';

  @override
  String get editorialPrinciples => 'Редакционные принципы';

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
  String get matrixTitle => 'Матрица Абхидхаммы';

  @override
  String matrixSemantics(Object count) {
    return 'Abhidhamma Matrix showing $count cittas';
  }

  @override
  String get rotateScreen => 'Повернуть экран';

  @override
  String get rotationHint =>
      'If the screen does not rotate, enable Auto-rotate in device settings.';

  @override
  String get highContrast => 'Высокая контрастность';

  @override
  String get help => 'Справка';

  @override
  String get searchCittaCetasika => 'Поиск читты или четасики…';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get citta => 'Читта';

  @override
  String get cetasika => 'Четасика';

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
  String get matrixListenCittas => 'Слушать все читта';

  @override
  String get matrixListenCetasikas => 'Слушать все четасика';

  @override
  String get matrixListenFromHint =>
      'Долгое нажатие — слушать с этого элемента';

  @override
  String get matrixListenHelpBody =>
      'Долгое нажатие на строку читта или столбец четасика — слушать с этого элемента. Нажмите значок наушников в углу таблицы, чтобы прослушать весь список.';

  @override
  String get understood => 'Got it';

  @override
  String get dataWarningTitle => 'Data warning';

  @override
  String get allFilters => 'All';

  @override
  String get defilements => 'Defilements';

  @override
  String get kamma => 'Камма';

  @override
  String get result => 'Результат';

  @override
  String get conditionsTitle => 'Зависимое возникновение';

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
  String get conditionsTabLinks => '12 звеньев';

  @override
  String get conditionsTabPaccaya => '24 условия';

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
  String get mindProcessTitle => 'Процесс ума';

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
  String get studyPath => 'Путь обучения';

  @override
  String get bookmarksAndNotes => 'Закладки и заметки';

  @override
  String get overallProgress => 'Общий прогресс';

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
  String get learnTab => 'Учиться';

  @override
  String get reviewTab => 'Повторение';

  @override
  String get testTab => 'Тест';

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
  String get chooseLevel => 'Выбрать уровень';

  @override
  String quizLevelDescription(Object count) {
    return 'Each level generates up to $count questions from this module';
  }

  @override
  String get insufficientQuizData =>
      'This module does not have enough data to create questions.';

  @override
  String get explanation => 'Объяснение';

  @override
  String get nextQuestion => 'Следующий вопрос';

  @override
  String get viewResults => 'Результаты';

  @override
  String correctAnswers(Object score, Object total) {
    return '$score / $total correct';
  }

  @override
  String get quizExcellent => 'Excellent! You have mastered this module.';

  @override
  String get quizTryAgain => 'Review the material and try again.';

  @override
  String get tryAgain => 'Повторить';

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
  String get beginner => 'Начальный';

  @override
  String get beginnerDescription => 'Basic cetasika groups and feelings';

  @override
  String get intermediate => 'Средний';

  @override
  String get intermediateDescription => 'Includes cetasika conflicts';

  @override
  String get advanced => 'Продвинутый';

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
  String get phaseCausality => 'Фаза 2 — Форма, медитация и сверхмирское';

  @override
  String get phaseMastery => 'Фаза 3 — Причины и умственный процесс';

  @override
  String get contentFallbackNotice =>
      'This item is not translated yet; showing the English study text.';

  @override
  String get listenAll => 'Слушать всё';

  @override
  String get listeningQueue => 'Список прослушивания';

  @override
  String get listenFromHere => 'Слушать отсюда';

  @override
  String get nowPlaying => 'Сейчас играет';

  @override
  String get repeatOff => 'Повтор выключен';

  @override
  String get repeatOne => 'Повторять этот раздел';

  @override
  String get repeatAll => 'Повторять всё';

  @override
  String get listenAgain => 'Послушать ещё раз';

  @override
  String get playbackSpeed => 'Скорость';

  @override
  String get resumeListening => 'Продолжить слушать';

  @override
  String get minutesShort => 'мин';

  @override
  String get playAudio => 'Воспроизвести';

  @override
  String get pauseAudio => 'Пауза';

  @override
  String get previousTrack => 'Предыдущий раздел';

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
  String get karaokeSettingsTitle => 'Воспроизведение и подсветка';

  @override
  String get karaokeModeTitle => 'Режим караоке';

  @override
  String get karaokeModeSubtitle =>
      'Подсвечивать читаемый текст при прослушивании';

  @override
  String get karaokeLineHighlightTitle => 'Подсвечивать текущую строку';

  @override
  String get karaokeLineHighlightSubtitle => 'Затенять читаемый абзац';

  @override
  String get karaokeWordHighlightTitle => 'Подсвечивать каждое слово';

  @override
  String get karaokeWordHighlightSubtitle =>
      'Подсвечивать слова по мере их чтения';

  @override
  String get audioFloatingGoTo => 'Перейти к текущей записи';

  @override
  String get audioFloatingHide => 'Скрыть плеер';

  @override
  String get audioFloatingRestore => 'Показать плеер';

  @override
  String get audioFloatingClose => 'Закрыть плеер';

  @override
  String get playModeTitle => 'Режим воспроизведения';

  @override
  String get playModeOnce => 'Только этот элемент';

  @override
  String get playModeSequence => 'Подряд';

  @override
  String get playModeOnceHint => 'Остановится, когда текущий элемент закончится';

  @override
  String get playModeRepeatOneHint => 'Повторяет текущий элемент';

  @override
  String get playModeSequenceHint => 'Продолжит следующие элементы и остановится в конце списка';

  @override
  String get playModeRepeatAllHint => 'Продолжит и вернётся к началу в конце списка';

  @override
  String get audioBubbleExpand => 'Развернуть плеер';

  @override
  String get audioBubbleCollapse => 'Свернуть плеер';

  @override
  String get studyTreeExpandAll => 'Развернуть всё';

  @override
  String get studyTreeCollapseAll => 'Свернуть всё';

  @override
  String get reviewGradeForgot => 'Забыл';

  @override
  String get reviewGradeRemembered => 'Помню';
}
