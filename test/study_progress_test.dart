import 'package:flutter_test/flutter_test.dart';
import 'package:vdp_app/data/models/study_module.dart';

/// P0 — Tiến độ thực học & lộ trình tuần tự.
///
/// Bao phủ các thay đổi của đợt "cơ chế" trong đánh giá lộ trình tab Học:
///
///   1. `ModuleProgress.studyProgress` = 40% mục đã đọc + 60% điểm quiz tốt
///      nhất (bản ghi cũ chưa có `sectionTotal` → giữ nguyên ngữ nghĩa quiz);
///   2. `UserProgress.overallProgress` tính trên TẤT CẢ module của lộ trình
///      (module chưa chạm tới = 0%) — không còn "1/17 module = 100%";
///   3. Khóa prereq thật sự: prereq chưa học → khóa; prereq ≥ 80% → mở;
///      `allModulesUnlocked` vẫn mở tất cả;
///   4. "Đến hạn ôn" MỘT nguồn duy nhất: lịch SM-2 `nextReviewDue`.
void main() {
  StudyModule module(
    String id, {
    List<String> prereqs = const [],
    int order = 1,
  }) =>
      StudyModule(
        id: id,
        title: id,
        titlePali: id,
        description: '',
        prerequisiteIds: prereqs,
        recommendedOrder: order,
        colorCode: 0xFF000000,
        icon: '🌱',
      );

  ModuleProgress progress({
    int quiz = 0,
    int? best,
    List<String> read = const [],
    int sectionTotal = 0,
    DateTime? nextReviewDue,
  }) =>
      ModuleProgress(
        moduleId: 'M1_BASICS',
        quizScore: quiz,
        bestQuizScore: best ?? quiz,
        readSectionIds: read,
        sectionTotal: sectionTotal,
        nextReviewDue: nextReviewDue,
      );

  group('studyProgress (40% đọc + 60% quiz tốt nhất)', () {
    test('đọc một nửa mục + quiz 100 → đúng 80%', () {
      final p = progress(
        quiz: 100,
        sectionTotal: 10,
        read: const ['a', 'b', 'c', 'd', 'e'],
      );
      expect(p.completionPercentage, closeTo(80.0, 0.001));
    });

    test('quiz 100 nhưng chưa mở mục nào → 60% (chưa đạt ngưỡng 80)', () {
      final p = progress(quiz: 100, sectionTotal: 10);
      expect(p.completionPercentage, closeTo(60.0, 0.001));
      expect(p.completionPercentage, lessThan(80));
    });

    test('làm lại trượt không hạ tiến độ (giữ điểm tốt nhất)', () {
      final first = progress(quiz: 90, sectionTotal: 4, read: const [
        's1',
        's2',
        's3',
        's4',
      ]);
      // Điểm tốt nhất 90, đọc đủ 4/4 → 0.4*100 + 0.6*90 = 94.
      expect(first.completionPercentage, closeTo(94.0, 0.001));
      // Bản ghi "quizScore mới = 40" không ảnh hưởng vì best vẫn là 90.
      final afterRetry = ModuleProgress(
        moduleId: first.moduleId,
        quizScore: 40,
        bestQuizScore: first.bestQuizScore,
        readSectionIds: first.readSectionIds,
        sectionTotal: first.sectionTotal,
      );
      expect(afterRetry.completionPercentage, closeTo(94.0, 0.001));
    });

    test('bản ghi cũ (chưa đếm mục) → giữ nguyên ngữ nghĩa chỉ-quiz', () {
      final legacy = progress(quiz: 85);
      expect(legacy.sectionTotal, 0);
      expect(legacy.completionPercentage, closeTo(85.0, 0.001));
    });
  });

  group('overallProgress — mẫu số là TẤT CẢ module', () {
    test('1 module đạt 100% → ~100/17 %, không phải 100%', () {
      final user = UserProgress(
        moduleProgress: {
          'M1_BASICS': progress(quiz: 100, sectionTotal: 1, read: const ['s']),
        },
        lastStudied: DateTime.now(),
      );
      final expected = 100.0 / kStudyModules.length;
      expect(user.overallProgress * 100, closeTo(expected, 0.001));
      expect(user.overallProgress, lessThan(0.1));
    });

    test('moduleProgress rỗng → 0%', () {
      final user = UserProgress(
        moduleProgress: const {},
        lastStudied: DateTime.now(),
      );
      expect(user.overallProgress, 0.0);
    });
  });

  group('Khóa lộ trình tuần tự (prereq)', () {
    final m1 = module('M1_BASICS', order: 1);
    final m11 = module('M11_BIET_CANH', prereqs: const ['M1_BASICS'], order: 2);

    test('người mới: M1 mở, module có prereq bị khóa', () {
      final user = UserProgress(
        moduleProgress: const {},
        lastStudied: DateTime.now(),
      );
      expect(user.isModuleUnlocked(m1, [m1, m11]), isTrue);
      expect(user.isModuleUnlocked(m11, [m1, m11]), isFalse);
    });

    test('prereq đã học < 80% → vẫn khóa; ≥ 80% → mở', () {
      final below = UserProgress(
        moduleProgress: {'M1_BASICS': progress(quiz: 50)},
        lastStudied: DateTime.now(),
      );
      expect(below.isModuleUnlocked(m11, [m1, m11]), isFalse);

      final atLeast = UserProgress(
        moduleProgress: {'M1_BASICS': progress(quiz: 80)},
        lastStudied: DateTime.now(),
      );
      expect(atLeast.isModuleUnlocked(m11, [m1, m11]), isTrue);
    });

    test('allModulesUnlocked (công tắc Cài đặt) mở tất cả', () {
      final free = UserProgress(
        moduleProgress: const {},
        lastStudied: DateTime.now(),
        allModulesUnlocked: true,
      );
      expect(free.isModuleUnlocked(m11, [m1, m11]), isTrue);
    });

    test('lock explanation lists only unfinished prerequisites', () {
      final below = UserProgress(
        moduleProgress: {'M1_BASICS': progress(quiz: 50)},
        lastStudied: DateTime.now(),
      );
      expect(
        below
            .incompletePrerequisites(m11, [m1, m11])
            .map((item) => item.id),
        ['M1_BASICS'],
      );

      final atLeast = UserProgress(
        moduleProgress: {'M1_BASICS': progress(quiz: 80)},
        lastStudied: DateTime.now(),
      );
      expect(atLeast.incompletePrerequisites(m11, [m1, m11]), isEmpty);

      final free = UserProgress(
        moduleProgress: const {},
        lastStudied: DateTime.now(),
        allModulesUnlocked: true,
      );
      expect(free.incompletePrerequisites(m11, [m1, m11]), isEmpty);
    });
  });

  group('Đến hạn ôn — một nguồn SM-2 (nextReviewDue)', () {
    final m1 = module('M1_BASICS');

    test('chưa từng ôn (nextReviewDue null) → không đến hạn', () {
      final user = UserProgress(
        moduleProgress: {'M1_BASICS': progress(quiz: 90)},
        lastStudied: DateTime.now(),
      );
      expect(user.isModuleDueForReview(m1), isFalse);
    });

    test('lịch SM-2 đã tới → đến hạn; còn tương lai → chưa', () {
      final due = UserProgress(
        moduleProgress: {
          'M1_BASICS': progress(
            quiz: 90,
            nextReviewDue: DateTime.now().subtract(const Duration(days: 1)),
          ),
        },
        lastStudied: DateTime.now(),
      );
      expect(due.isModuleDueForReview(m1), isTrue);

      final soon = UserProgress(
        moduleProgress: {
          'M1_BASICS': progress(
            quiz: 90,
            nextReviewDue: DateTime.now().add(const Duration(days: 3)),
          ),
        },
        lastStudied: DateTime.now(),
      );
      expect(soon.isModuleDueForReview(m1), isFalse);
    });
  });
}
