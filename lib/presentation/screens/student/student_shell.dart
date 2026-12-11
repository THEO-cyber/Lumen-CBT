import 'package:flutter/material.dart';

import 'package:lumen/l10n/app_localizations.dart';
import 'package:lumen/presentation/widgets/app_shell.dart';

/// The persistent sidebar + status bar chrome around every `/student/*`
/// browsing route (see [AppShell]). Excludes `/student/exam/:examId` and
/// `/student/result`, which stay outside any shell - full-window, no
/// sidebar, so nothing distracts from an in-progress exam or its result.
class StudentShell extends StatelessWidget {
  const StudentShell({required this.currentPath, required this.child, super.key});

  final String currentPath;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppShell(
      currentPath: currentPath,
      brandLabel: l10n.studentHomeTitle,
      showChangePassword: false,
      destinations: [
        ShellDestination(path: '/student', icon: Icons.dashboard_outlined, label: l10n.commonDashboard),
        ShellDestination(
          path: '/student/flashcards',
          icon: Icons.style_outlined,
          label: l10n.studentFlashcardsTitle,
        ),
        ShellDestination(
          path: '/student/hall-of-fame',
          icon: Icons.emoji_events_outlined,
          label: l10n.studentHallOfFameTitle,
        ),
        ShellDestination(path: '/student/about', icon: Icons.info_outline, label: l10n.aboutNavTitle),
      ],
      child: child,
    );
  }
}
