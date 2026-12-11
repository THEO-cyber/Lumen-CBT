import 'package:flutter_test/flutter_test.dart';
import 'package:lumen/application/attempts/grade_attempt_use_case.dart';
import 'package:lumen/application/attempts/save_answer_use_case.dart';
import 'package:lumen/application/attempts/start_attempt_use_case.dart';
import 'package:lumen/application/attempts/submit_attempt_use_case.dart';
import 'package:lumen/application/exams/create_exam_use_case.dart';
import 'package:lumen/application/exams/load_exam_attempts_overview_use_case.dart';
import 'package:lumen/application/exams/publish_exam_use_case.dart';
import 'package:lumen/core/failures.dart';
import 'package:lumen/domain/entities/academic.dart';
import 'package:lumen/domain/entities/exam.dart';
import 'package:lumen/domain/entities/question.dart';
import 'package:lumen/domain/entities/question_response.dart';
import 'package:lumen/domain/entities/school.dart';
import 'package:lumen/domain/entities/student_account.dart';
import 'package:lumen/domain/entities/user_account.dart';
import 'package:lumen/domain/enums.dart';

import '../support/fake_clock.dart';
import '../support/test_container.dart';

void main() {
  late TestContainer c;
  late FakeClock clock;

  setUp(() async {
    c = TestContainer();
    clock = FakeClock(DateTime.utc(2026, 1, 1, 8));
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

    Future<void> seedStudent(String id) async {
      final pinHash = await c.passwordHasher.hash('482910');
      await c.studentRepository.create(StudentAccount(
        user: UserAccount(
          id: id,
          role: UserRole.student,
          username: id,
          passwordHash: 'unused',
          fullName: 'Student $id',
          status: AccountStatus.active,
          failedLogins: 0,
          mustChangePassword: false,
          createdAt: clock.now(),
          updatedAt: clock.now(),
        ),
        profile: StudentProfile(
          userId: id,
          examNumber: 'EXM-$id',
          pinHash: pinHash,
          classId: 'class-1',
          createdAt: clock.now(),
          updatedAt: clock.now(),
        ),
      ));
    }

    await seedStudent('student-1');
    await seedStudent('student-2');

    final choiceQuestion = Question(
      id: 'q-choice',
      subjectId: 'subject-1',
      type: QuestionType.singleChoice,
      stem: 'Pick the right one',
      marks: 5,
      difficulty: Difficulty.easy,
      options: const [
        QuestionOption(id: 'q-choice-a', questionId: 'q-choice', label: 'A', text: 'yes', isCorrect: true, order: 0),
        QuestionOption(id: 'q-choice-b', questionId: 'q-choice', label: 'B', text: 'no', isCorrect: false, order: 1),
      ],
      createdAt: clock.now(),
      updatedAt: clock.now(),
    );
    final essayQuestion = Question(
      id: 'q-essay',
      subjectId: 'subject-1',
      type: QuestionType.essay,
      stem: 'Explain yourself',
      marks: 10,
      difficulty: Difficulty.medium,
      options: const [],
      createdAt: clock.now(),
      updatedAt: clock.now(),
    );
    await c.questionRepository.create(choiceQuestion);
    await c.questionRepository.create(essayQuestion);

    await CreateExamUseCase(
      examRepository: c.examRepository,
      questionRepository: c.questionRepository,
      idGenerator: c.idGenerator,
    ).call(
      draftExam: Exam(
        id: 'exam-1',
        title: 'Mid Term',
        subjectId: 'subject-1',
        classId: 'class-1',
        durationMin: 30,
        windowOpen: clock.now(),
        windowClose: clock.now().add(const Duration(hours: 2)),
        passMark: 10,
        numberOfQuestions: 0,
        shuffleQuestions: false,
        shuffleOptions: false,
        navigationMode: NavigationMode.free,
        releasePolicy: ReleasePolicy.immediateWithCorrections,
        status: ExamStatus.draft,
        createdAt: clock.now(),
        updatedAt: clock.now(),
      ),
      questionIds: ['q-choice', 'q-essay'],
    );
    await PublishExamUseCase(
      examRepository: c.examRepository,
      questionRepository: c.questionRepository,
      clock: clock,
    ).call(examId: 'exam-1');
    await c.examRepository.assignStudents('exam-1', ['student-1', 'student-2']);
  });
  tearDown(() => c.close());

  LoadExamAttemptsOverviewUseCase useCase() => LoadExamAttemptsOverviewUseCase(
        examRepository: c.examRepository,
        attemptRepository: c.attemptRepository,
        resultRepository: c.resultRepository,
        studentRepository: c.studentRepository,
      );

  test('reports a submitted attempt with a pending essay alongside a student who never started', () async {
    final started = await StartAttemptUseCase(
      examRepository: c.examRepository,
      attemptRepository: c.attemptRepository,
      auditLogRepository: c.auditLogRepository,
      idGenerator: c.idGenerator,
      clock: clock,
      deviceId: c.deviceId,
    ).call(examId: 'exam-1', studentId: 'student-1');
    final attempt = started.valueOrNull!;

    await SaveAnswerUseCase(
      attemptRepository: c.attemptRepository,
      idGenerator: c.idGenerator,
      clock: clock,
    ).call(
      attemptId: attempt.id,
      questionId: 'q-choice',
      questionType: QuestionType.singleChoice,
      response: const ChoiceResponse({'q-choice-a'}),
    );
    await SaveAnswerUseCase(
      attemptRepository: c.attemptRepository,
      idGenerator: c.idGenerator,
      clock: clock,
    ).call(
      attemptId: attempt.id,
      questionId: 'q-essay',
      questionType: QuestionType.essay,
      response: const EssayResponse('My essay answer.'),
    );
    await SubmitAttemptUseCase(
      attemptRepository: c.attemptRepository,
      auditLogRepository: c.auditLogRepository,
      gradeAttemptUseCase: GradeAttemptUseCase(
        attemptRepository: c.attemptRepository,
        examRepository: c.examRepository,
        resultRepository: c.resultRepository,
        schoolRepository: c.schoolRepository,
        idGenerator: c.idGenerator,
        clock: clock,
      ),
      idGenerator: c.idGenerator,
      clock: clock,
      deviceId: c.deviceId,
    ).call(attemptId: attempt.id);

    final result = await useCase().call(examId: 'exam-1');
    expect(result.isOk, isTrue);
    final overviews = {for (final o in result.valueOrNull!) o.student.user.id: o};

    final submitted = overviews['student-1']!;
    expect(submitted.attempt!.status, AttemptStatus.partiallyGraded);
    expect(submitted.pendingEssays, hasLength(1));
    expect(submitted.pendingEssays.single.questionId, 'q-essay');
    expect(submitted.result, isNotNull);
    expect(submitted.result!.isReleased, isFalse);

    final notStarted = overviews['student-2']!;
    expect(notStarted.attempt, isNull);
    expect(notStarted.result, isNull);
    expect(notStarted.pendingEssays, isEmpty);
  });

  test('fails for an unknown exam', () async {
    final result = await useCase().call(examId: 'missing');
    expect(result.failureOrNull, isA<NotFoundFailure>());
  });
}
