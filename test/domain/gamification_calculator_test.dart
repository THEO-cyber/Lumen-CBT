import 'package:flutter_test/flutter_test.dart';
import 'package:lumen/domain/entities/exam_result.dart';
import 'package:lumen/domain/enums.dart';
import 'package:lumen/domain/gamification/gamification_calculator.dart';

ExamResult _result({
  required double score,
  required double maxScore,
  bool isPass = false,
  bool released = true,
  DateTime? createdAt,
}) {
  final at = createdAt ?? DateTime.utc(2026, 1, 1);
  return ExamResult(
    id: 'r-${at.microsecondsSinceEpoch}',
    studentId: 'student-1',
    score: score,
    maxScore: maxScore,
    grade: 'A',
    isPass: isPass,
    source: ResultSource.cbt,
    releasedAt: released ? at : null,
    timeUsedSec: 600,
    createdAt: at,
  );
}

void main() {
  const calculator = GamificationCalculator();

  group('xpFor', () {
    test('a middling, non-passing score earns completion + score-share xp only', () {
      final xp = calculator.xpFor(_result(score: 50, maxScore: 100, isPass: false));
      expect(xp, 10 + 25); // 10 completion + round(50/2)
    });

    test('a pass adds the pass bonus', () {
      final xp = calculator.xpFor(_result(score: 50, maxScore: 100, isPass: true));
      expect(xp, 10 + 25 + 20);
    });

    test('a perfect score adds both the pass and perfect bonuses', () {
      final xp = calculator.xpFor(_result(score: 100, maxScore: 100, isPass: true));
      expect(xp, 10 + 50 + 20 + 30);
    });
  });

  group('profileFor', () {
    test('an unreleased result contributes nothing', () {
      final profile = calculator.profileFor([
        _result(score: 100, maxScore: 100, isPass: true, released: false),
      ]);
      expect(profile.totalXp, 0);
      expect(profile.completedCount, 0);
      expect(profile.currentStreak, 0);
      expect(profile.averagePercentage, 0);
      expect(profile.badges, isEmpty);
    });

    test('level and xpIntoLevel follow the 100-xp-per-level ladder', () {
      // Two results whose xp (55 + 55 = 110) crosses one level boundary.
      final profile = calculator.profileFor([
        _result(score: 50, maxScore: 100, isPass: true, createdAt: DateTime.utc(2026, 1, 1)),
        _result(score: 50, maxScore: 100, isPass: true, createdAt: DateTime.utc(2026, 1, 2)),
      ]);
      expect(profile.totalXp, 110);
      expect(profile.level, 2);
      expect(profile.levelTitle, 'Apprentice');
      expect(profile.xpIntoLevel, 10);
    });

    test('the current streak counts consecutive passes back from the most recent result', () {
      final results = [
        _result(score: 60, maxScore: 100, isPass: true, createdAt: DateTime.utc(2026, 1, 1)),
        _result(score: 60, maxScore: 100, isPass: true, createdAt: DateTime.utc(2026, 1, 2)),
        _result(score: 20, maxScore: 100, isPass: false, createdAt: DateTime.utc(2026, 1, 3)),
        _result(score: 60, maxScore: 100, isPass: true, createdAt: DateTime.utc(2026, 1, 4)),
        _result(score: 60, maxScore: 100, isPass: true, createdAt: DateTime.utc(2026, 1, 5)),
        _result(score: 60, maxScore: 100, isPass: true, createdAt: DateTime.utc(2026, 1, 6)),
      ];
      final profile = calculator.profileFor(results..shuffle());
      expect(profile.currentStreak, 3);
    });

    test('onARoll and unstoppable badges award at streak 3 and 7', () {
      final sevenPasses = List.generate(
        7,
        (i) => _result(score: 60, maxScore: 100, isPass: true, createdAt: DateTime.utc(2026, 1, i + 1)),
      );
      final profile = calculator.profileFor(sevenPasses);
      expect(profile.currentStreak, 7);
      expect(profile.badges, containsAll([GamificationBadge.onARoll, GamificationBadge.unstoppable]));
    });

    test('highAchiever and perfectScore badges need just one qualifying result', () {
      final profile = calculator.profileFor([
        _result(score: 95, maxScore: 100, isPass: true, createdAt: DateTime.utc(2026, 1, 1)),
      ]);
      expect(profile.badges, contains(GamificationBadge.highAchiever));
      expect(profile.badges, isNot(contains(GamificationBadge.perfectScore)));

      final perfect = calculator.profileFor([
        _result(score: 100, maxScore: 100, isPass: true, createdAt: DateTime.utc(2026, 1, 1)),
      ]);
      expect(perfect.badges, contains(GamificationBadge.perfectScore));
    });

    test('honorRoll needs at least 3 results averaging 80% or more', () {
      final twoPerfect = calculator.profileFor([
        _result(score: 100, maxScore: 100, isPass: true, createdAt: DateTime.utc(2026, 1, 1)),
        _result(score: 100, maxScore: 100, isPass: true, createdAt: DateTime.utc(2026, 1, 2)),
      ]);
      expect(twoPerfect.badges, isNot(contains(GamificationBadge.honorRoll)));

      final threeAtEighty = calculator.profileFor([
        _result(score: 80, maxScore: 100, isPass: true, createdAt: DateTime.utc(2026, 1, 1)),
        _result(score: 80, maxScore: 100, isPass: true, createdAt: DateTime.utc(2026, 1, 2)),
        _result(score: 80, maxScore: 100, isPass: true, createdAt: DateTime.utc(2026, 1, 3)),
      ]);
      expect(threeAtEighty.badges, contains(GamificationBadge.honorRoll));

      final threeBelowEighty = calculator.profileFor([
        _result(score: 79, maxScore: 100, isPass: true, createdAt: DateTime.utc(2026, 1, 1)),
        _result(score: 79, maxScore: 100, isPass: true, createdAt: DateTime.utc(2026, 1, 2)),
        _result(score: 79, maxScore: 100, isPass: true, createdAt: DateTime.utc(2026, 1, 3)),
      ]);
      expect(threeBelowEighty.badges, isNot(contains(GamificationBadge.honorRoll)));
    });
  });
}
