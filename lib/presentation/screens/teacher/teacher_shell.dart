import 'package:flutter/material.dart';

import 'package:lumen/l10n/app_localizations.dart';
import 'package:lumen/presentation/widgets/app_shell.dart';

/// The persistent sidebar + status bar chrome around every `/teacher/*`
/// route (see [AppShell]).
class TeacherShell extends StatelessWidget {
  const TeacherShell({required this.currentPath, required this.child, super.key});

  final String currentPath;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppShell(
      currentPath: currentPath,
      brandLabel: l10n.teacherHomeTitle,
      destinations: [
        ShellDestination(path: '/teacher', icon: Icons.dashboard_outlined, label: l10n.commonDashboard),
        ShellDestination(path: '/teacher/students', icon: Icons.groups_outlined, label: l10n.adminCardStudentsTitle),
        ShellDestination(path: '/teacher/questions', icon: Icons.quiz_outlined, label: l10n.teacherCardQuestionsTitle),
        ShellDestination(path: '/teacher/exams', icon: Icons.assignment_outlined, label: l10n.teacherCardExamsTitle),
        ShellDestination(
          path: '/teacher/results-upload',
          icon: Icons.upload_file_outlined,
          label: l10n.adminCardResultsUploadTitle,
        ),
        ShellDestination(
          path: '/teacher/statistics',
          icon: Icons.insights_outlined,
          label: l10n.teacherCardStatisticsTitle,
        ),
        ShellDestination(path: '/teacher/about', icon: Icons.info_outline, label: l10n.aboutNavTitle),
      ],
      child: child,
    );
  }
}
