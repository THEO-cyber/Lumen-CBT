import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lumen/application/reports/load_school_statistics_use_case.dart';
import 'package:lumen/l10n/app_localizations.dart';
import 'package:lumen/presentation/providers/session_controller.dart';
import 'package:lumen/presentation/providers/use_case_providers.dart';
import 'package:lumen/presentation/screens/shared/lumen_hero_header.dart';
import 'package:lumen/presentation/screens/shared/stat_tile.dart';
import 'package:lumen/presentation/screens/shared/teacher_scoped_subjects.dart';
import 'package:lumen/presentation/theme/lumen_theme.dart';

/// The `/teacher` dashboard: a greeting banner plus a live snapshot of
/// this teacher's own subjects' results (full detail lives on the
/// Statistics page) - real content, rather than another copy of
/// [TeacherShell]'s sidebar. Scoped via `subjectIdsForTeacher`
/// ([TeacherScopedSubjects]).
class TeacherHomeScreen extends ConsumerWidget {
  const TeacherHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final session = ref.watch(sessionProvider);
    final name = session is StaffSession ? session.user.fullName : l10n.teacherFallbackName;

    return Padding(
      padding: const EdgeInsets.all(LumenSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LumenHeroHeader(
            title: l10n.commonWelcome(name),
            subtitle: l10n.teacherHomeTitle,
            icon: Icons.co_present_rounded,
          ),
          const SizedBox(height: LumenSpacing.lg),
          Expanded(
            child: TeacherScopedSubjects(
              builder: (context, subjectIds) => subjectIds.isEmpty
                  ? Text(l10n.teacherNoSubjectsAssigned, style: const TextStyle(color: LumenColors.textSecondary))
                  : FutureBuilder<SchoolStatistics>(
                      future: ref.read(loadSchoolStatisticsUseCaseProvider).call(allowedSubjectIds: subjectIds),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        final stats = snapshot.data!;
                        return SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              GridView(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                // See admin_home_screen.dart's identical
                                // StatTile grid for why this uses a fixed
                                // tile height instead of childAspectRatio.
                                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                                  maxCrossAxisExtent: 260,
                                  mainAxisExtent: 104,
                                  mainAxisSpacing: LumenSpacing.md,
                                  crossAxisSpacing: LumenSpacing.md,
                                ),
                                children: [
                                  StatTile(
                                    icon: Icons.assignment_outlined,
                                    value: '${stats.totalExams}',
                                    label: l10n.statKpiExams,
                                    color: LumenColors.accentSky,
                                  ),
                                  StatTile(
                                    icon: Icons.trending_up_rounded,
                                    value: stats.totalResults == 0
                                        ? '-'
                                        : '${stats.overallAveragePercentage.toStringAsFixed(1)}%',
                                    label: l10n.statKpiAveragePercentage,
                                    color: LumenColors.success,
                                  ),
                                  StatTile(
                                    icon: Icons.task_alt_rounded,
                                    value: stats.totalResults == 0
                                        ? '-'
                                        : '${(stats.overallPassRate * 100).toStringAsFixed(0)}%',
                                    label: l10n.statKpiPassRate,
                                    color: LumenColors.accentGold,
                                  ),
                                ],
                              ),
                              const SizedBox(height: LumenSpacing.lg),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton.icon(
                                  onPressed: () => context.go('/teacher/statistics'),
                                  icon: const Icon(Icons.insights_outlined),
                                  label: Text(l10n.statisticsViewAllButton),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
