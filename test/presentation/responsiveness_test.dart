import 'package:flutter/material.dart' hide NavigationMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lumen/application/exams/create_exam_use_case.dart';
import 'package:lumen/application/exams/publish_exam_use_case.dart';
import 'package:lumen/domain/entities/academic.dart';
import 'package:lumen/domain/entities/answer_key.dart';
import 'package:lumen/domain/entities/exam.dart';
import 'package:lumen/domain/entities/question.dart';
import 'package:lumen/domain/entities/question_response.dart';
import 'package:lumen/domain/entities/school.dart';
import 'package:lumen/domain/entities/student_account.dart';
import 'package:lumen/domain/entities/user_account.dart';
import 'package:lumen/domain/enums.dart';
import 'package:lumen/l10n/app_localizations.dart';
import 'package:lumen/presentation/providers/core_providers.dart';
import 'package:lumen/presentation/providers/session_controller.dart';
import 'package:lumen/presentation/providers/use_case_providers.dart';
import 'package:lumen/presentation/router/app_router.dart';
import 'package:lumen/presentation/screens/auth/login_screen.dart';
import 'package:lumen/presentation/screens/setup/setup_wizard_screen.dart';
import 'package:lumen/presentation/screens/shared/exam_detail_screen.dart';

import '../support/fake_clock.dart';
import '../support/test_container.dart';

/// Every screen reachable from a signed-in role's sidebar, plus the
/// stand-alone auth/exam-detail screens, is pumped at two realistic
/// desktop window sizes and checked for layout-overflow exceptions.
///
/// 1100x720 is `main.dart`'s enforced minimum window size (below it the
/// sidebar shells and the widest fixed-width dialog - 640px, the question
/// CSV import sheet - no longer have room to lay out), so it is the
/// tightest size a real user can ever resize to; 1366x768 is the most
/// common classroom laptop resolution. If neither overflows, nothing
/// between or above them can either - shrinking only ever removes space.
void main() {
  group('no screen overflows at the minimum or a typical window size', () {
    for (final size in const [Size(1100, 720), Size(1366, 768)]) {
      testWidgets('at ${size.width.toInt()}x${size.height.toInt()}', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final c = TestContainer();
        addTearDown(c.close);
        final clock = FakeClock(DateTime.utc(2026, 1, 1, 8));
        final seed = await _seedRichData(c, clock);

        final container = ProviderContainer(overrides: [
          appDatabaseProvider.overrideWithValue(c.db),
          deviceIdProvider.overrideWithValue(c.deviceId),
          clockProvider.overrideWithValue(clock),
          needsSetupProvider.overrideWithValue(false),
          sessionProvider.overrideWith(() => _FixedSession(StaffSession(seed.admin))),
        ]);
        addTearDown(container.dispose);
        final router = container.read(routerProvider);

        Future<void> visit(String path) async {
          router.go(path);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: 'overflow while viewing $path');
        }

        router.go('/admin');
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp.router(
              routerConfig: router,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'overflow while viewing /admin');

        for (final path in const [
          '/admin/academic',
          '/admin/students',
          '/admin/teachers',
          '/admin/questions',
          '/admin/exams',
          '/admin/statistics',
          '/admin/results-upload',
          '/admin/audit-log',
          '/admin/about',
        ]) {
          await visit(path);
        }

        (container.read(sessionProvider.notifier) as _FixedSession).set(StaffSession(seed.teacher));
        for (final path in const [
          '/teacher',
          '/teacher/students',
          '/teacher/questions',
          '/teacher/exams',
          '/teacher/statistics',
          '/teacher/results-upload',
          '/teacher/about',
        ]) {
          await visit(path);
        }

        (container.read(sessionProvider.notifier) as _FixedSession)
            .set(StudentSession(seed.students[0]));
        for (final path in const [
          '/student',
          '/student/flashcards',
          '/student/hall-of-fame',
          '/student/about',
        ]) {
          await visit(path);
        }
      });

      testWidgets('exam detail (all tabs) at ${size.width.toInt()}x${size.height.toInt()}',
          (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final c = TestContainer();
        addTearDown(c.close);
        final clock = FakeClock(DateTime.utc(2026, 1, 1, 8));
        final seed = await _seedRichData(c, clock);

        // Pushed via Navigator from an already-settled screen, exactly as
        // ExamsListScreen reaches it in the real app: never the literal
        // first-frame `home` of a fresh MaterialApp, which trips a
        // framework assertion about inherited-widget lookups during the
        // very first mount that has nothing to do with this screen.
        await tester.pumpWidget(ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(c.db),
            deviceIdProvider.overrideWithValue(c.deviceId),
            clockProvider.overrideWithValue(clock),
            sessionProvider.overrideWith(() => _FixedSession(StaffSession(seed.admin))),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => ExamDetailScreen(examId: seed.examId)),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ));
        await tester.pumpAndSettle();
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'overflow on exam detail Overview tab');

        final l10n = await AppLocalizations.delegate.load(const Locale('en'));
        for (final tabLabel in [
          l10n.examTabStudents,
          l10n.examTabMonitor,
          l10n.examTabMarking,
          l10n.examTabResults,
          l10n.examTabItemAnalysis,
        ]) {
          await tester.tap(find.text(tabLabel));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: 'overflow on exam detail tab "$tabLabel"');
        }
      });
    }

    testWidgets('login and setup-wizard screens', (tester) async {
      final c = TestContainer();
      addTearDown(c.close);
      final clock = FakeClock(DateTime.utc(2026, 1, 1, 8));

      for (final size in const [Size(1100, 720), Size(1366, 768)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;

        await tester.pumpWidget(ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(c.db),
            deviceIdProvider.overrideWithValue(c.deviceId),
            clockProvider.overrideWithValue(clock),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const LoginScreen(),
          ),
        ));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'overflow on LoginScreen at $size');

        await tester.pumpWidget(ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(c.db),
            deviceIdProvider.overrideWithValue(c.deviceId),
            clockProvider.overrideWithValue(clock),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const SetupWizardScreen(),
          ),
        ));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'overflow on SetupWizardScreen at $size');
      }
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
    });
  });
}

/// A [SessionController] a test can reassign after the widget tree is
/// already built, so one pumped app can be driven through admin, teacher
/// and student sessions in turn without rebuilding it each time.
class _FixedSession extends SessionController {
  _FixedSession(this._initial);
  final SessionState _initial;

  @override
  SessionState build() => _initial;

  void set(SessionState next) => state = next;
}

class _SeedResult {
  _SeedResult({required this.admin, required this.teacher, required this.students, required this.examId});
  final UserAccount admin;
  final UserAccount teacher;
  final List<StudentAccount> students;
  final String examId;
}

Future<_SeedResult> _seedRichData(TestContainer c, FakeClock clock) async {
  await c.schoolRepository.saveSchool(School(
    id: 'school-1',
    name: 'Lumen Demo College',
    gradeScaleId: 'gce-a-u',
    motto: 'Knowledge Lights the Way',
    locale: 'en',
    createdAt: clock.now(),
    updatedAt: clock.now(),
  ));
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
  await c.academicRepository.createClass(SchoolClass(
    id: 'class-2',
    name: 'Form 5B',
    level: 'Form 5',
    sessionId: 'session-1',
    createdAt: clock.now(),
  ));
  await c.academicRepository.createSubject(Subject(
    id: 'subject-1',
    name: 'Mathematics',
    code: 'MATH',
    createdAt: clock.now(),
  ));
  await c.academicRepository.createSubject(Subject(
    id: 'subject-2',
    name: 'Physics',
    code: 'PHY',
    createdAt: clock.now(),
  ));

  final admin = UserAccount(
    id: 'admin-1',
    role: UserRole.superAdmin,
    username: 'admin',
    passwordHash: 'unused',
    fullName: 'Grace Enow',
    status: AccountStatus.active,
    failedLogins: 0,
    mustChangePassword: false,
    createdAt: clock.now(),
    updatedAt: clock.now(),
  );
  await c.userRepository.insert(admin);

  final teacher = UserAccount(
    id: 'teacher-1',
    role: UserRole.teacher,
    username: 'tfonki',
    passwordHash: 'unused',
    fullName: 'Tabi Fonki',
    status: AccountStatus.active,
    failedLogins: 0,
    mustChangePassword: false,
    createdAt: clock.now(),
    updatedAt: clock.now(),
  );
  await c.userRepository.insert(teacher);
  await c.academicRepository.assignTeacherSubject(const TeacherSubject(
    id: 'ts-1',
    teacherId: 'teacher-1',
    subjectId: 'subject-1',
    classId: 'class-1',
  ));

  final studentNames = ['Amara Nkeng Fotso', 'Bo', 'Chidi Okafor'];
  final students = <StudentAccount>[];
  for (var i = 0; i < studentNames.length; i++) {
    final id = 'student-${i + 1}';
    final account = StudentAccount(
      user: UserAccount(
        id: id,
        role: UserRole.student,
        username: 'LMN-F4A-${1000 + i}',
        passwordHash: 'unused-for-students',
        fullName: studentNames[i],
        status: AccountStatus.active,
        failedLogins: 0,
        mustChangePassword: false,
        createdAt: clock.now(),
        updatedAt: clock.now(),
      ),
      profile: StudentProfile(
        userId: id,
        examNumber: 'LMN-F4A-${1000 + i}',
        pinHash: 'unused',
        classId: 'class-1',
        createdAt: clock.now(),
        updatedAt: clock.now(),
      ),
    );
    await c.studentRepository.create(account);
    students.add(account);
  }

  final q1 = Question(
    id: 'q1',
    subjectId: 'subject-1',
    type: QuestionType.singleChoice,
    stem: 'What is 6 x 7?',
    marks: 5,
    difficulty: Difficulty.easy,
    options: const [
      QuestionOption(id: 'q1-a', questionId: 'q1', label: 'A', text: '42', isCorrect: true, order: 0),
      QuestionOption(id: 'q1-b', questionId: 'q1', label: 'B', text: '36', isCorrect: false, order: 1),
    ],
    createdAt: clock.now(),
    updatedAt: clock.now(),
  );
  final q2 = Question(
    id: 'q2',
    subjectId: 'subject-1',
    type: QuestionType.numeric,
    stem: 'What is the value of pi, to one decimal place?',
    marks: 5,
    difficulty: Difficulty.medium,
    answerKey: const NumericAnswerKey(value: 3.1, tolerance: 0.05),
    options: const [],
    createdAt: clock.now(),
    updatedAt: clock.now(),
  );
  await c.questionRepository.create(q1);
  await c.questionRepository.create(q2);

  await CreateExamUseCase(
    examRepository: c.examRepository,
    questionRepository: c.questionRepository,
    idGenerator: c.idGenerator,
  ).call(
    draftExam: Exam(
      id: 'exam-1',
      title: 'Mid-term Mathematics Quiz',
      subjectId: 'subject-1',
      classId: 'class-1',
      durationMin: 45,
      windowOpen: clock.now(),
      windowClose: clock.now().add(const Duration(hours: 4)),
      instructions: 'Answer every question. No electronic aids other than this calculator.',
      passMark: 5,
      numberOfQuestions: 0,
      shuffleQuestions: false,
      shuffleOptions: false,
      navigationMode: NavigationMode.free,
      releasePolicy: ReleasePolicy.immediateWithCorrections,
      status: ExamStatus.draft,
      createdAt: clock.now(),
      updatedAt: clock.now(),
    ),
    questionIds: ['q1', 'q2'],
  );
  await PublishExamUseCase(
    examRepository: c.examRepository,
    questionRepository: c.questionRepository,
    clock: clock,
  ).call(examId: 'exam-1');
  await c.examRepository.assignStudents('exam-1', students.map((s) => s.user.id).toList());

  final useCases = ProviderContainer(overrides: [
    appDatabaseProvider.overrideWithValue(c.db),
    deviceIdProvider.overrideWithValue(c.deviceId),
    clockProvider.overrideWithValue(clock),
  ]);
  try {
    // student-1: answers both correctly -> full marks, a pass.
    final attempt1 =
        (await useCases.read(startAttemptUseCaseProvider).call(examId: 'exam-1', studentId: 'student-1'))
            .valueOrNull!;
    await useCases.read(saveAnswerUseCaseProvider).call(
          attemptId: attempt1.id,
          questionId: 'q1',
          questionType: QuestionType.singleChoice,
          response: const ChoiceResponse({'q1-a'}),
        );
    await useCases.read(saveAnswerUseCaseProvider).call(
          attemptId: attempt1.id,
          questionId: 'q2',
          questionType: QuestionType.numeric,
          response: const NumericResponse(3.1),
        );
    await useCases.read(submitAttemptUseCaseProvider).call(attemptId: attempt1.id);

    // student-2: answers wrong / leaves blank -> a fail, for contrast.
    final attempt2 =
        (await useCases.read(startAttemptUseCaseProvider).call(examId: 'exam-1', studentId: 'student-2'))
            .valueOrNull!;
    await useCases.read(saveAnswerUseCaseProvider).call(
          attemptId: attempt2.id,
          questionId: 'q1',
          questionType: QuestionType.singleChoice,
          response: const ChoiceResponse({'q1-b'}),
        );
    await useCases.read(submitAttemptUseCaseProvider).call(attemptId: attempt2.id);
    // student-3 is left with no attempt at all, to exercise the "pending" case.
  } finally {
    useCases.dispose();
  }

  return _SeedResult(admin: admin, teacher: teacher, students: students, examId: 'exam-1');
}
