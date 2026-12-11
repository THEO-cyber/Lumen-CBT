import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lumen/application/reports/load_school_statistics_use_case.dart';
import 'package:lumen/l10n/app_localizations.dart';
import 'package:lumen/presentation/providers/session_controller.dart';
import 'package:lumen/presentation/providers/use_case_providers.dart';
import 'package:lumen/presentation/screens/shared/lumen_hero_header.dart';
import 'package:lumen/presentation/screens/shared/stat_tile.dart';
import 'package:lumen/presentation/theme/lumen_theme.dart';

/// The `/admin` dashboard: a greeting banner plus a live snapshot of
/// school-wide results (full detail lives on the Statistics page) -
/// real content, rather than another copy of [AdminShell]'s sidebar.
class AdminHomeScreen extends ConsumerWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final session = ref.watch(sessionProvider);
    final name = session is StaffSession ? session.user.fullName : l10n.adminFallbackName;

    return Padding(
      padding: const EdgeInsets.all(LumenSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LumenHeroHeader(
            title: l10n.commonWelcome(name),
            subtitle: l10n.adminHomeTitle,
            icon: Icons.admin_panel_settings_rounded,
          ),
          const SizedBox(height: LumenSpacing.lg),
          Expanded(
            child: FutureBuilder<SchoolStatistics>(
              future: ref.read(loadSchoolStatisticsUseCaseProvider).call(),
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
                        // A fixed tile height (rather than an aspect
                        // ratio derived from column width) so a narrower
                        // window shows fewer, still comfortably-sized
                        // columns instead of squeezing every tile's
                        // icon-and-two-line-text content into too little
                        // vertical space.
                        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 260,
                          mainAxisExtent: 104,
                          mainAxisSpacing: LumenSpacing.md,
                          crossAxisSpacing: LumenSpacing.md,
                        ),
                        children: [
                          StatTile(
                            icon: Icons.groups_outlined,
                            value: '${stats.totalStudents}',
                            label: l10n.statKpiStudents,
                            color: LumenColors.accentTeal,
                          ),
                          StatTile(
                            icon: Icons.person_outline,
                            value: '${stats.totalTeachers}',
                            label: l10n.statKpiTeachers,
                            color: LumenColors.accentViolet,
                          ),
                          StatTile(
                            icon: Icons.assignment_outlined,
                            value: '${stats.totalExams}',
                            label: l10n.statKpiExams,
                            color: LumenColors.accentSky,
                          ),
                          StatTile(
                            icon: Icons.trending_up_rounded,
                            value: stats.totalResults == 0 ? '-' : '${stats.overallAveragePercentage.toStringAsFixed(1)}%',
                            label: l10n.statKpiAveragePercentage,
                            color: LumenColors.success,
                          ),
                        ],
                      ),
                      const SizedBox(height: LumenSpacing.lg),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () => context.go('/admin/statistics'),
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
        ],
      ),
    );
  }
}
