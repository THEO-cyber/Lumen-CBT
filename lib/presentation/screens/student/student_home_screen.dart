import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lumen/application/attempts/determine_student_destination_use_case.dart';
import 'package:lumen/domain/gamification/daily_quote.dart';
import 'package:lumen/domain/gamification/gamification_calculator.dart';
import 'package:lumen/l10n/app_localizations.dart';
import 'package:lumen/presentation/providers/core_providers.dart';
import 'package:lumen/presentation/providers/session_controller.dart';
import 'package:lumen/presentation/providers/use_case_providers.dart';
import 'package:lumen/presentation/screens/shared/lumen_hero_header.dart';
import 'package:lumen/presentation/theme/lumen_theme.dart';

class StudentHomeScreen extends ConsumerWidget {
  const StudentHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final session = ref.watch(sessionProvider);
    if (session is! StudentSession) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(LumenSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
            LumenHeroHeader(
              title: l10n.commonWelcome(session.account.user.fullName),
              subtitle: l10n.studentHomeTitle,
              icon: Icons.auto_stories_rounded,
            ),
            const SizedBox(height: LumenSpacing.sm),
            _DailyQuoteBanner(quote: DailyQuote.forDate(ref.read(clockProvider).now())),
            const SizedBox(height: LumenSpacing.md),
            FutureBuilder<StudentGamificationProfile>(
              future: ref.read(loadStudentGamificationUseCaseProvider).call(studentId: session.account.user.id),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  );
                }
                return _GamificationCard(profile: snapshot.data!);
              },
            ),
            const SizedBox(height: LumenSpacing.md),
            FutureBuilder<StudentDestination>(
              future: ref
                  .read(determineStudentDestinationUseCaseProvider)
                  .call(studentId: session.account.user.id),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  );
                }
                return _DestinationCard(destination: snapshot.data!);
              },
            ),
            const SizedBox(height: LumenSpacing.md),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(LumenSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l10n.studentFlashcardsTitle, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: LumenSpacing.xs),
                    Text(
                      l10n.studentFlashcardsSubtitle,
                      style: const TextStyle(color: LumenColors.textSecondary),
                    ),
                    const SizedBox(height: LumenSpacing.sm),
                    OutlinedButton(
                      onPressed: () => context.go('/student/flashcards'),
                      child: Text(l10n.studentFlashcardsButton),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: LumenSpacing.md),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(LumenSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l10n.studentHallOfFameTitle, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: LumenSpacing.xs),
                    Text(
                      l10n.studentHallOfFameSubtitle,
                      style: const TextStyle(color: LumenColors.textSecondary),
                    ),
                    const SizedBox(height: LumenSpacing.sm),
                    OutlinedButton(
                      onPressed: () => context.go('/student/hall-of-fame'),
                      child: Text(l10n.studentHallOfFameButton),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
  }
}

class _DailyQuoteBanner extends StatelessWidget {
  const _DailyQuoteBanner({required this.quote});

  final String quote;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(LumenSpacing.sm),
      decoration: BoxDecoration(
        color: LumenColors.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(LumenRadius.sm),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.format_quote, size: 18, color: LumenColors.primary),
          const SizedBox(width: LumenSpacing.xs),
          Expanded(
            child: Text(
              quote,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic),
            ),
          ),
        ],
      ),
    );
  }
}

String _badgeLabel(AppLocalizations l10n, GamificationBadge badge) => switch (badge) {
      GamificationBadge.firstExam => l10n.badgeFirstExamLabel,
      GamificationBadge.onARoll => l10n.badgeOnARollLabel,
      GamificationBadge.unstoppable => l10n.badgeUnstoppableLabel,
      GamificationBadge.highAchiever => l10n.badgeHighAchieverLabel,
      GamificationBadge.perfectScore => l10n.badgePerfectScoreLabel,
      GamificationBadge.honorRoll => l10n.badgeHonorRollLabel,
    };

String _badgeDescription(AppLocalizations l10n, GamificationBadge badge) => switch (badge) {
      GamificationBadge.firstExam => l10n.badgeFirstExamDescription,
      GamificationBadge.onARoll => l10n.badgeOnARollDescription,
      GamificationBadge.unstoppable => l10n.badgeUnstoppableDescription,
      GamificationBadge.highAchiever => l10n.badgeHighAchieverDescription,
      GamificationBadge.perfectScore => l10n.badgePerfectScoreDescription,
      GamificationBadge.honorRoll => l10n.badgeHonorRollDescription,
    };

class _GamificationCard extends StatelessWidget {
  const _GamificationCard({required this.profile});

  final StudentGamificationProfile profile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(LumenSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Text(
                  l10n.gamificationLevelLine(profile.level, profile.levelTitle),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const Spacer(),
                Text(l10n.gamificationXp(profile.totalXp), style: const TextStyle(color: LumenColors.textSecondary)),
              ],
            ),
            const SizedBox(height: LumenSpacing.xs),
            ClipRRect(
              borderRadius: BorderRadius.circular(LumenRadius.sm),
              child: LinearProgressIndicator(
                value: profile.xpIntoLevel / profile.xpPerLevel,
                minHeight: 8,
              ),
            ),
            const SizedBox(height: LumenSpacing.xs),
            Text(
              l10n.gamificationProgressLine(profile.xpIntoLevel, profile.xpPerLevel) +
                  (profile.currentStreak > 0 ? '  -  ${l10n.gamificationStreak(profile.currentStreak)}' : ''),
              style: const TextStyle(color: LumenColors.textSecondary),
            ),
            if (profile.badges.isNotEmpty) ...[
              const SizedBox(height: LumenSpacing.sm),
              Wrap(
                spacing: LumenSpacing.xs,
                runSpacing: LumenSpacing.xs,
                children: [
                  for (final badge in profile.badges)
                    Tooltip(
                      message: _badgeDescription(l10n, badge),
                      child: Chip(
                        avatar: const Icon(Icons.military_tech, size: 16),
                        label: Text(_badgeLabel(l10n, badge)),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DestinationCard extends StatelessWidget {
  const _DestinationCard({required this.destination});

  final StudentDestination destination;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (title, subtitle, action) = switch (destination) {
      EnterExam(exam: final exam, resumingAttempt: final attempt) => (
          attempt != null ? l10n.destResumeExam(exam.title) : l10n.destReadyToStart(exam.title),
          l10n.destDurationMinutes(exam.durationMin),
          (
            attempt != null ? l10n.destResumeExamButton : l10n.destEnterExamButton,
            (BuildContext c) => c.go('/student/exam/${exam.id}'),
          ),
        ),
      ResultPending() => (
          l10n.destResultPendingTitle,
          l10n.destResultPendingSubtitle,
          null,
        ),
      ViewResult(result: final result) => (
          l10n.destResultAvailable(result.grade, result.percentage.toStringAsFixed(1)),
          result.isPass ? l10n.destPass : l10n.destNotPass,
          (l10n.destViewResultButton, (BuildContext c) => c.go('/student/result', extra: result)),
        ),
      NoExamAvailable() => (l10n.destNoExamTitle, l10n.destNoExamSubtitle, null),
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(LumenSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: LumenSpacing.xs),
            Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
            if (action != null) ...[
              const SizedBox(height: LumenSpacing.sm),
              ElevatedButton(
                onPressed: () => action.$2(context),
                child: Text(action.$1),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
