import 'package:flutter/material.dart' hide NavigationMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:lumen/application/attempts/start_attempt_use_case.dart';
import 'package:lumen/application/exams/create_exam_use_case.dart';
import 'package:lumen/application/exams/publish_exam_use_case.dart';
import 'package:lumen/domain/entities/academic.dart';
import 'package:lumen/domain/entities/exam.dart';
import 'package:lumen/domain/entities/question.dart';
import 'package:lumen/domain/entities/school.dart';
import 'package:lumen/domain/entities/student_account.dart';
import 'package:lumen/domain/entities/user_account.dart';
import 'package:lumen/domain/enums.dart';
import 'package:lumen/l10n/app_localizations.dart';
import 'package:lumen/presentation/providers/core_providers.dart';
import 'package:lumen/presentation/providers/session_controller.dart';
import 'package:lumen/presentation/screens/student/exam_start_screen.dart';

import '../support/fake_clock.dart';
import '../support/test_container.dart';

class _LoggedInController extends SessionController {
  _LoggedInController(this._initial);
  final SessionState _initial;

  @override
  SessionState build() => _initial;
}

Future<void> _seedAcademic(TestContainer c, FakeClock clock) async {
  await c.schoolRepository.createSession(AcademicSession(
    id: 'session-1',
    name: '2025/2026',
    isActive: true,
    createdAt: clock.now(),
  ));
  await c.academicRepository.createClass(SchoolClass(
    id: 'class-1',
    name: 'Form 4A',
    level: 'Form 4',
    sessionId: 'session-1',
    createdAt: clock.now(),
  ));
  await c.academicRepository.createSubject(Subject(
    id: 'subject-1',
    name: 'Mathematics',
    code: 'MATH',
    createdAt: clock.now(),
  ));
}

Future<void> _seedExam(TestContainer c, FakeClock clock) async {
  final question = Question(
    id: 'q1',
    subjectId: 'subject-1',
    type: QuestionType.singleChoice,
    stem: 'What is 2 + 2?',
    marks: 5,
    difficulty: Difficulty.easy,
    options: const [
      QuestionOption(id: 'q1-a', questionId: 'q1', label: 'A', text: '4', isCorrect: true, order: 0),
      QuestionOption(id: 'q1-b', questionId: 'q1', label: 'B', text: '5', isCorrect: false, order: 1),
    ],
    createdAt: clock.now(),
    updatedAt: clock.now(),
  );
  await c.questionRepository.create(question);
  await CreateExamUseCase(
    examRepository: c.examRepository,
    questionRepository: c.questionRepository,
    idGenerator: c.idGenerator,
  ).call(
    draftExam: Exam(
      id: 'exam-1',
      title: 'Arithmetic Quiz',
      subjectId: 'subject-1',
      classId: 'class-1',
      durationMin: 30,
      windowOpen: clock.now(),
      windowClose: clock.now().add(const Duration(hours: 2)),
      passMark: 3,
      numberOfQuestions: 0,
      shuffleQuestions: false,
      shuffleOptions: false,
      navigationMode: NavigationMode.free,
      releasePolicy: ReleasePolicy.immediateWithCorrections,
      status: ExamStatus.draft,
      createdAt: clock.now(),
      updatedAt: clock.now(),
    ),
    questionIds: ['q1'],
  );
  await PublishExamUseCase(
    examRepository: c.examRepository,
    questionRepository: c.questionRepository,
    clock: clock,
  ).call(examId: 'exam-1');
  await c.examRepository.assignStudents('exam-1', ['student-1']);
}

Future<StudentAccount> _seedStudent(TestContainer c, FakeClock clock) async {
  final pinHash = await c.passwordHasher.hash('482910');
  final studentAccount = StudentAccount(
    user: UserAccount(
      id: 'student-1',
      role: UserRole.student,
      username: 'LMN-F4A-7K3M',
      passwordHash: 'unused-for-students',
      fullName: 'Student One',
      status: AccountStatus.active,
      failedLogins: 0,
      mustChangePassword: false,
      createdAt: clock.now(),
      updatedAt: clock.now(),
    ),
    profile: StudentProfile(
      userId: 'student-1',
      examNumber: 'LMN-F4A-7K3M',
      pinHash: pinHash,
      classId: 'class-1',
      createdAt: clock.now(),
      updatedAt: clock.now(),
    ),
  );
  await c.studentRepository.create(studentAccount);
  return studentAccount;
}

GoRouter _buildRouter() => GoRouter(
      initialLocation: '/student/exam/exam-1',
      routes: [
        GoRoute(
          path: '/student/exam/:examId',
          builder: (context, state) => ExamStartScreen(examId: state.pathParameters['examId']!),
        ),
        GoRoute(
          path: '/student/exam/:examId/take',
          builder: (context, state) => const Text('EXAM TAKING SCREEN'),
        ),
        GoRoute(path: '/student', builder: (context, state) => const Text('STUDENT HOME')),
      ],
    );

void main() {
  testWidgets('shows student and exam info, then starts the exam on confirmation', (tester) async {
    final c = TestContainer();
    addTearDown(c.close);
    final clock = FakeClock(DateTime.utc(2026, 1, 1, 8));
    await _seedAcademic(c, clock);
    final studentAccount = await _seedStudent(c, clock);
    await _seedExam(c, clock);

    await tester.pumpWidget(ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(c.db),
        deviceIdProvider.overrideWithValue(c.deviceId),
        clockProvider.overrideWithValue(clock),
        sessionProvider.overrideWith(() => _LoggedInController(StudentSession(studentAccount))),
      ],
      child: MaterialApp.router(
        routerConfig: _buildRouter(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ));
    await tester.pumpAndSettle();

    // Student info.
    expect(find.text('Student One'), findsOneWidget);
    expect(find.text('LMN-F4A-7K3M'), findsOneWidget);
    expect(find.text('Form 4A'), findsOneWidget);

    // Exam info.
    expect(find.text('Arithmetic Quiz'), findsOneWidget);
    expect(find.text('Mathematics'), findsOneWidget);
    expect(find.text('30 minutes'), findsOneWidget);

    // Nothing started yet: no attempt row exists until Start is pressed.
    final before = await c.attemptRepository.findActiveForExamAndStudent('exam-1', 'student-1');
    expect(before, isNull);

    expect(find.text('Start exam'), findsOneWidget);
    await tester.ensureVisible(find.text('Start exam'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start exam'));
    await tester.pumpAndSettle();

    expect(find.text('EXAM TAKING SCREEN'), findsOneWidget);
  });

  testWidgets('offers Resume (not Start) when an attempt is already in progress', (tester) async {
    final c = TestContainer();
    addTearDown(c.close);
    final clock = FakeClock(DateTime.utc(2026, 1, 1, 8));
    await _seedAcademic(c, clock);
    final studentAccount = await _seedStudent(c, clock);
    await _seedExam(c, clock);

    await StartAttemptUseCase(
      examRepository: c.examRepository,
      attemptRepository: c.attemptRepository,
      auditLogRepository: c.auditLogRepository,
      idGenerator: c.idGenerator,
      clock: clock,
      deviceId: c.deviceId,
    ).call(examId: 'exam-1', studentId: 'student-1');

    await tester.pumpWidget(ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(c.db),
        deviceIdProvider.overrideWithValue(c.deviceId),
        clockProvider.overrideWithValue(clock),
        sessionProvider.overrideWith(() => _LoggedInController(StudentSession(studentAccount))),
      ],
      child: MaterialApp.router(
        routerConfig: _buildRouter(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Resume exam'), findsOneWidget);
    expect(find.text('Start exam'), findsNothing);
    expect(find.textContaining('30:00'), findsOneWidget);
  });
}
