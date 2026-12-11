import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lumen/domain/entities/exam_result.dart';
import 'package:lumen/presentation/screens/admin/academic_setup_screen.dart';
import 'package:lumen/presentation/screens/admin/admin_home_screen.dart';
import 'package:lumen/presentation/screens/admin/admin_shell.dart';
import 'package:lumen/presentation/screens/admin/audit_log_screen.dart';
import 'package:lumen/presentation/screens/admin/teachers_screen.dart';
import 'package:lumen/presentation/screens/auth/change_password_screen.dart';
import 'package:lumen/presentation/screens/auth/login_screen.dart';
import 'package:lumen/presentation/screens/setup/setup_wizard_screen.dart';
import 'package:lumen/presentation/screens/shared/about_screen.dart';
import 'package:lumen/presentation/screens/shared/exams_list_screen.dart';
import 'package:lumen/presentation/screens/shared/question_bank_screen.dart';
import 'package:lumen/presentation/screens/shared/results_upload_screen.dart';
import 'package:lumen/presentation/screens/shared/statistics_screen.dart';
import 'package:lumen/presentation/screens/shared/students_screen.dart';
import 'package:lumen/presentation/screens/shared/teacher_scoped_subjects.dart';
import 'package:lumen/presentation/screens/splash/splash_screen.dart';
import 'package:lumen/presentation/screens/student/exam_start_screen.dart';
import 'package:lumen/presentation/screens/student/exam_taking_screen.dart';
import 'package:lumen/presentation/screens/student/flashcards_screen.dart';
import 'package:lumen/presentation/screens/student/hall_of_fame_screen.dart';
import 'package:lumen/presentation/screens/student/result_screen.dart';
import 'package:lumen/presentation/screens/student/student_home_screen.dart';
import 'package:lumen/presentation/screens/student/student_shell.dart';
import 'package:lumen/presentation/screens/teacher/teacher_home_screen.dart';
import 'package:lumen/presentation/screens/teacher/teacher_shell.dart';

/// Whether first-launch setup (FR-AUTH-01) is still required. Resolved
/// once in `main()` (it depends on whether any user row exists yet) and
/// overridden before [routerProvider] is ever read.
final needsSetupProvider = Provider<bool>(
  (ref) => throw UnimplementedError('needsSetupProvider must be overridden in main()'),
);

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),
      GoRoute(path: '/setup', builder: (context, state) => const SetupWizardScreen()),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/change-password',
        builder: (context, state) => ChangePasswordScreen(forced: state.extra as bool? ?? false),
      ),
      ShellRoute(
        builder: (context, state, child) => AdminShell(currentPath: state.uri.path, child: child),
        routes: [
          GoRoute(path: '/admin', builder: (context, state) => const AdminHomeScreen()),
          GoRoute(path: '/admin/academic', builder: (context, state) => const AcademicSetupScreen()),
          GoRoute(path: '/admin/students', builder: (context, state) => const StudentsScreen()),
          GoRoute(path: '/admin/teachers', builder: (context, state) => const TeachersScreen()),
          GoRoute(path: '/admin/questions', builder: (context, state) => const QuestionBankScreen()),
          GoRoute(path: '/admin/exams', builder: (context, state) => const ExamsListScreen()),
          GoRoute(path: '/admin/statistics', builder: (context, state) => const StatisticsScreen()),
          GoRoute(path: '/admin/results-upload', builder: (context, state) => const ResultsUploadScreen()),
          GoRoute(path: '/admin/audit-log', builder: (context, state) => const AuditLogScreen()),
          GoRoute(path: '/admin/about', builder: (context, state) => const AboutScreen()),
        ],
      ),
      ShellRoute(
        builder: (context, state, child) => TeacherShell(currentPath: state.uri.path, child: child),
        routes: [
          GoRoute(path: '/teacher', builder: (context, state) => const TeacherHomeScreen()),
          GoRoute(path: '/teacher/students', builder: (context, state) => const StudentsScreen()),
          GoRoute(
            path: '/teacher/questions',
            builder: (context, state) => TeacherScopedSubjects(
              builder: (context, subjectIds) => QuestionBankScreen(allowedSubjectIds: subjectIds),
            ),
          ),
          GoRoute(
            path: '/teacher/exams',
            builder: (context, state) => TeacherScopedSubjects(
              builder: (context, subjectIds) => ExamsListScreen(allowedSubjectIds: subjectIds),
            ),
          ),
          GoRoute(path: '/teacher/results-upload', builder: (context, state) => const ResultsUploadScreen()),
          GoRoute(
            path: '/teacher/statistics',
            builder: (context, state) => TeacherScopedSubjects(
              builder: (context, subjectIds) => StatisticsScreen(allowedSubjectIds: subjectIds),
            ),
          ),
          GoRoute(path: '/teacher/about', builder: (context, state) => const AboutScreen()),
        ],
      ),
      ShellRoute(
        builder: (context, state, child) => StudentShell(currentPath: state.uri.path, child: child),
        routes: [
          GoRoute(path: '/student', builder: (context, state) => const StudentHomeScreen()),
          GoRoute(path: '/student/flashcards', builder: (context, state) => const FlashcardsScreen()),
          GoRoute(path: '/student/hall-of-fame', builder: (context, state) => const HallOfFameScreen()),
          GoRoute(path: '/student/about', builder: (context, state) => const AboutScreen()),
        ],
      ),
      GoRoute(
        path: '/student/exam/:examId',
        builder: (context, state) => ExamStartScreen(examId: state.pathParameters['examId']!),
      ),
      GoRoute(
        path: '/student/exam/:examId/take',
        builder: (context, state) => ExamTakingScreen(examId: state.pathParameters['examId']!),
      ),
      GoRoute(
        path: '/student/result',
        builder: (context, state) => ResultScreen(result: state.extra! as ExamResult),
      ),
    ],
  );
});
