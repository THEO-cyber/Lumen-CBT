import 'package:equatable/equatable.dart';

import 'package:lumen/domain/entities/exam_result.dart';

/// Badges are computed fresh every time, never persisted, so there is no
/// separate ledger that could drift out of sync with the results that
/// earned them.
enum GamificationBadge {
  firstExam,
  onARoll,
  unstoppable,
  highAchiever,
  perfectScore,
  honorRoll,
}

class StudentGamificationProfile extends Equatable {
  const StudentGamificationProfile({
    required this.totalXp,
    required this.level,
    required this.levelTitle,
    required this.xpIntoLevel,
    required this.xpPerLevel,
    required this.currentStreak,
    required this.badges,
    required this.averagePercentage,
    required this.completedCount,
  });

  final int totalXp;
  final int level;
  final String levelTitle;

  /// XP earned within the current level, for a progress bar: always in
  /// `[0, xpPerLevel)`.
  final int xpIntoLevel;
  final int xpPerLevel;

  /// Consecutive passed results, most recent first, broken by the first
  /// fail encountered walking backwards - a "current win streak" rather
  /// than a calendar-day streak, since exams are not a daily event.
  final int currentStreak;
  final List<GamificationBadge> badges;
  final double averagePercentage;
  final int completedCount;

  @override
  List<Object?> get props => [
        totalXp,
        level,
        levelTitle,
        xpIntoLevel,
        xpPerLevel,
        currentStreak,
        badges,
        averagePercentage,
        completedCount,
      ];
}

/// Turns a student's released exam results into a gamification profile
/// (XP, level, win streak, badges). An unreleased result carries no
/// signal here, the same way it carries none anywhere else the student
/// can see: they have not seen it yet, so it cannot have motivated them.
class GamificationCalculator {
  const GamificationCalculator();

  static const xpPerLevel = 100;
  static const _levelTitles = [
    'Newcomer',
    'Apprentice',
    'Scholar',
    'Achiever',
    'Expert',
    'Master',
    'Luminary',
  ];

  /// A flat completion bonus (showing up and finishing matters), a share
  /// of the score itself, and bonuses for passing or for a perfect mark.
  int xpFor(ExamResult result) {
    var xp = 10 + (result.percentage / 2).round();
    if (result.isPass) xp += 20;
    if (result.percentage >= 99.99) xp += 30;
    return xp;
  }

  StudentGamificationProfile profileFor(List<ExamResult> results) {
    final released = results.where((r) => r.isReleased).toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    final totalXp = released.fold<int>(0, (sum, r) => sum + xpFor(r));
    final level = 1 + totalXp ~/ xpPerLevel;
    final levelTitle = _levelTitles[(level - 1).clamp(0, _levelTitles.length - 1)];

    var streak = 0;
    for (final result in released.reversed) {
      if (!result.isPass) break;
      streak++;
    }

    final averagePercentage = released.isEmpty
        ? 0.0
        : released.map((r) => r.percentage).reduce((a, b) => a + b) / released.length;

    final badges = <GamificationBadge>[
      if (released.isNotEmpty) GamificationBadge.firstExam,
      if (streak >= 3) GamificationBadge.onARoll,
      if (streak >= 7) GamificationBadge.unstoppable,
      if (released.any((r) => r.percentage >= 90)) GamificationBadge.highAchiever,
      if (released.any((r) => r.percentage >= 99.99)) GamificationBadge.perfectScore,
      // Guarded by a minimum count so one lucky result cannot earn this.
      if (released.length >= 3 && averagePercentage >= 80) GamificationBadge.honorRoll,
    ];

    return StudentGamificationProfile(
      totalXp: totalXp,
      level: level,
      levelTitle: levelTitle,
      xpIntoLevel: totalXp % xpPerLevel,
      xpPerLevel: xpPerLevel,
      currentStreak: streak,
      badges: badges,
      averagePercentage: averagePercentage,
      completedCount: released.length,
    );
  }
}
