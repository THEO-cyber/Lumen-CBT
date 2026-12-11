import 'package:flutter/material.dart';

import 'package:lumen/l10n/app_localizations.dart';
import 'package:lumen/presentation/widgets/app_shell.dart';

/// The persistent sidebar + status bar chrome around every `/admin/*`
/// route (see [AppShell]).
class AdminShell extends StatelessWidget {
  const AdminShell({required this.currentPath, required this.child, super.key});

  final String currentPath;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppShell(
      currentPath: currentPath,
      brandLabel: l10n.adminHomeTitle,
      destinations: [
        ShellDestination(path: '/admin', icon: Icons.dashboard_outlined, label: l10n.commonDashboard),
        ShellDestination(path: '/admin/academic', icon: Icons.school_outlined, label: l10n.adminCardAcademicTitle),
        ShellDestination(path: '/admin/students', icon: Icons.groups_outlined, label: l10n.adminCardStudentsTitle),
        ShellDestination(path: '/admin/teachers', icon: Icons.person_outline, label: l10n.adminCardTeachersTitle),
        ShellDestination(path: '/admin/questions', icon: Icons.quiz_outlined, label: l10n.adminCardQuestionsTitle),
        ShellDestination(path: '/admin/exams', icon: Icons.assignment_outlined, label: l10n.adminCardExamsTitle),
        ShellDestination(
          path: '/admin/statistics',
          icon: Icons.insights_outlined,
          label: l10n.adminCardStatisticsTitle,
        ),
        ShellDestination(
          path: '/admin/results-upload',
          icon: Icons.upload_file_outlined,
          label: l10n.adminCardResultsUploadTitle,
        ),
        ShellDestination(path: '/admin/audit-log', icon: Icons.history, label: l10n.adminCardAuditLogTitle),
        ShellDestination(path: '/admin/about', icon: Icons.info_outline, label: l10n.aboutNavTitle),
      ],
      child: child,
    );
  }
}
