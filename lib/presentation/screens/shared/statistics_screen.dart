import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lumen/application/reports/load_school_statistics_use_case.dart';
import 'package:lumen/l10n/app_localizations.dart';
import 'package:lumen/presentation/providers/use_case_providers.dart';
import 'package:lumen/presentation/screens/shared/empty_state.dart';
import 'package:lumen/presentation/screens/shared/stat_tile.dart';
import 'package:lumen/presentation/theme/lumen_theme.dart';

/// Results and performance across the school (SuperAdmin, no filter) or
/// across one teacher's own subjects ([allowedSubjectIds]) - the
/// dedicated page behind the dashboards' KPI summary and the sidebar's
/// "Statistics" destination.
class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({this.allowedSubjectIds, super.key});

  final Set<String>? allowedSubjectIds;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return FutureBuilder<SchoolStatistics>(
      future: ref.read(loadSchoolStatisticsUseCaseProvider).call(allowedSubjectIds: allowedSubjectIds),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final stats = snapshot.data!;
        if (stats.totalResults == 0) {
          return EmptyState(icon: Icons.insights_outlined, message: l10n.statisticsNoData);
        }
        return SingleChildScrollView(
          padding: const EdgeInsets.all(LumenSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _kpiRow(l10n, stats),
              const SizedBox(height: LumenSpacing.lg),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _classSection(l10n, stats)),
                  const SizedBox(width: LumenSpacing.lg),
                  Expanded(child: _subjectSection(l10n, stats)),
                ],
              ),
              const SizedBox(height: LumenSpacing.lg),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _scoreDistributionSection(l10n, stats)),
                  const SizedBox(width: LumenSpacing.lg),
                  Expanded(child: _topPerformersSection(l10n, stats)),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _kpiRow(AppLocalizations l10n, SchoolStatistics stats) {
    return GridView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      // See admin_home_screen.dart's identical StatTile grid for why this
      // uses a fixed tile height instead of childAspectRatio.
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
          value: '${stats.overallAveragePercentage.toStringAsFixed(1)}%',
          label: l10n.statKpiAveragePercentage,
          color: LumenColors.success,
        ),
      ],
    );
  }

  Widget _sectionCard(String title, Widget child) {
    return Container(
      padding: const EdgeInsets.all(LumenSpacing.md),
      decoration: BoxDecoration(
        color: LumenColors.surface,
        borderRadius: BorderRadius.circular(LumenRadius.md),
        border: Border.all(color: LumenColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
          const SizedBox(height: LumenSpacing.sm),
          child,
        ],
      ),
    );
  }

  Widget _performanceRow(String label, String trailing, double fraction, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
              Text(trailing, style: const TextStyle(fontSize: 12, color: LumenColors.textSecondary)),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(LumenRadius.sm),
            child: LinearProgressIndicator(
              value: fraction.clamp(0, 1),
              minHeight: 7,
              backgroundColor: LumenColors.background,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _classSection(AppLocalizations l10n, SchoolStatistics stats) {
    return _sectionCard(
      l10n.statisticsClassPerformanceSection,
      Column(
        children: [
          for (final c in stats.classBreakdown)
            _performanceRow(
              c.className,
              '${c.averagePercentage.toStringAsFixed(1)}% - ${(c.passRate * 100).toStringAsFixed(0)}% pass',
              c.averagePercentage / 100,
              LumenColors.primary,
            ),
        ],
      ),
    );
  }

  Widget _subjectSection(AppLocalizations l10n, SchoolStatistics stats) {
    return _sectionCard(
      l10n.statisticsSubjectPerformanceSection,
      Column(
        children: [
          for (final s in stats.subjectBreakdown)
            _performanceRow(
              s.subjectName,
              '${s.averagePercentage.toStringAsFixed(1)}% - ${(s.passRate * 100).toStringAsFixed(0)}% pass',
              s.averagePercentage / 100,
              LumenColors.accentSky,
            ),
        ],
      ),
    );
  }

  Widget _scoreDistributionSection(AppLocalizations l10n, SchoolStatistics stats) {
    final maxCount = stats.scoreDistribution.fold<int>(1, (m, b) => b.count > m ? b.count : m);
    return _sectionCard(
      l10n.statisticsScoreDistributionSection,
      SizedBox(
        // A little above the theoretical 8(min bar)+100(max bar growth)+
        // two short text lines: real font metrics (ascent/descent) run a
        // few pixels taller than the nominal font sizes below suggest.
        height: 176,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final band in stats.scoreDistribution)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text('${band.count}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        height: 8 + 100 * (band.count / maxCount),
                        decoration: BoxDecoration(
                          color: LumenColors.accentGold,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(LumenRadius.sm)),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(band.label, style: const TextStyle(fontSize: 10, color: LumenColors.textSecondary)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _topPerformersSection(AppLocalizations l10n, SchoolStatistics stats) {
    return _sectionCard(
      l10n.statisticsTopPerformersSection,
      Column(
        children: [
          for (var i = 0; i < stats.topPerformers.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 13,
                    backgroundColor: LumenColors.primary.withValues(alpha: 0.12),
                    foregroundColor: LumenColors.primary,
                    child: Text('${i + 1}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(width: LumenSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(stats.topPerformers[i].fullName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        Text(stats.topPerformers[i].className, style: const TextStyle(fontSize: 11, color: LumenColors.textSecondary)),
                      ],
                    ),
                  ),
                  Text(
                    '${stats.topPerformers[i].averagePercentage.toStringAsFixed(1)}%',
                    style: const TextStyle(fontWeight: FontWeight.w700, color: LumenColors.success),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
