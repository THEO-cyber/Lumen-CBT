import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lumen/application/gamification/load_hall_of_fame_use_case.dart';
import 'package:lumen/l10n/app_localizations.dart';
import 'package:lumen/presentation/providers/session_controller.dart';
import 'package:lumen/presentation/providers/use_case_providers.dart';
import 'package:lumen/presentation/screens/shared/empty_state.dart';
import 'package:lumen/presentation/theme/lumen_theme.dart';

/// Ranks a student's own class by average released-result percentage
/// (the gamification Hall of Fame). Read-only; nothing here is scored or
/// changed by viewing it.
class HallOfFameScreen extends ConsumerWidget {
  const HallOfFameScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final session = ref.watch(sessionProvider);
    if (session is! StudentSession) {
      return const Center(child: CircularProgressIndicator());
    }
    final classId = session.account.profile.classId;
    final selfId = session.account.user.id;

    return FutureBuilder<List<HallOfFameEntry>>(
      future: ref.read(loadHallOfFameUseCaseProvider).call(classId: classId),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final entries = snapshot.data!;
        if (entries.isEmpty) {
          return EmptyState(icon: Icons.emoji_events_outlined, message: l10n.hallOfFameEmpty);
        }
        return ListView.separated(
          padding: const EdgeInsets.all(LumenSpacing.lg),
          itemCount: entries.length,
          separatorBuilder: (_, _) => const Divider(),
          itemBuilder: (context, index) {
            final entry = entries[index];
            final isSelf = entry.student.user.id == selfId;
            final rank = index + 1;
            return ListTile(
              tileColor: isSelf ? LumenColors.primary.withValues(alpha: 0.08) : null,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(LumenRadius.sm)),
              leading: _RankBadge(rank: rank),
              title: Text(
                entry.student.user.fullName,
                style: TextStyle(fontWeight: isSelf ? FontWeight.w700 : FontWeight.w500),
              ),
              subtitle: Text(l10n.hallOfFameResultCount(entry.completedCount)),
              trailing: Text(
                '${entry.averagePercentage.toStringAsFixed(1)}%',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            );
          },
        );
      },
    );
  }
}

class _RankBadge extends StatelessWidget {
  const _RankBadge({required this.rank});

  final int rank;

  @override
  Widget build(BuildContext context) {
    final color = switch (rank) {
      1 => const Color(0xFFD4AF37),
      2 => const Color(0xFFA7A7AD),
      3 => const Color(0xFFB08D57),
      _ => LumenColors.textSecondary,
    };
    return CircleAvatar(
      backgroundColor: color.withValues(alpha: 0.18),
      foregroundColor: color,
      child: Text('$rank', style: const TextStyle(fontWeight: FontWeight.w700)),
    );
  }
}
