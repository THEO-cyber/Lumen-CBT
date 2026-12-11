import 'package:flutter_test/flutter_test.dart';
import 'package:lumen/application/attempts/grade_attempt_use_case.dart';
import 'package:lumen/application/attempts/save_answer_use_case.dart';
import 'package:lumen/application/attempts/start_attempt_use_case.dart';
import 'package:lumen/application/attempts/submit_attempt_use_case.dart';
import 'package:lumen/application/exams/analyze_exam_items_use_case.dart';
import 'package:lumen/application/exams/create_exam_use_case.dart';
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

    await seedStudent('top');
    await seedStudent('mid');
    await seedStudent('bottom');

    Question choiceQuestion(String id, double marks) => Question(
          id: id,
          subjectId: 'subject-1',
          type: QuestionType.singleChoice,
          stem: 'Question $id',
          marks: marks,
          difficulty: Difficulty.easy,
          options: [
            QuestionOption(id: '$id-a', questionId: id, label: 'A', text: 'yes', isCorrect: true, order: 0),
            QuestionOption(id: '$id-b', questionId: id, label: 'B', text: 'no', isCorrect: false, order: 1),
          ],
          createdAt: clock.now(),
          updatedAt: clock.now(),
        );

    // D1/D2 drive the overall ranking; T is the item under test, answered
    // the opposite way by the top and bottom scorers so it comes out with
    // a clearly negative discrimination index.
    await c.questionRepository.create(choiceQuestion('d1', 10));
    await c.questionRepository.create(choiceQuestion('d2', 10));
    await c.questionRepository.create(choiceQuestion('t', 5));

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
      questionIds: ['d1', 'd2', 't'],
    );
    await PublishExamUseCase(
      examRepository: c.examRepository,
      questionRepository: c.questionRepository,
      clock: clock,
    ).call(examId: 'exam-1');
    await c.examRepository.assignStudents('exam-1', ['top', 'mid', 'bottom']);
  });
  tearDown(() => c.close());

  AnalyzeExamItemsUseCase useCase() => AnalyzeExamItemsUseCase(
        examRepository: c.examRepository,
        attemptRepository: c.attemptRepository,
        resultRepository: c.resultRepository,
      );

  Future<void> submitAttempt(String studentId, {required bool d1, required bool d2, required bool t}) async {
    final started = await StartAttemptUseCase(
      examRepository: c.examRepository,
      attemptRepository: c.attemptRepository,
      auditLogRepository: c.auditLogRepository,
      idGenerator: c.idGenerator,
      clock: clock,
      deviceId: c.deviceId,
    ).call(examId: 'exam-1', studentId: studentId);
    final attempt = started.valueOrNull!;

    Future<void> answer(String questionId, bool correct) => SaveAnswerUseCase(
          attemptRepository: c.attemptRepository,
          idGenerator: c.idGenerator,
          clock: clock,
        ).call(
          attemptId: attempt.id,
          questionId: questionId,
          questionType: QuestionType.singleChoice,
          response: ChoiceResponse({correct ? '$questionId-a' : '$questionId-b'}),
        );

    await answer('d1', d1);
    await answer('d2', d2);
    await answer('t', t);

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
  }

  test('computes difficulty and discrimination from the upper/lower 27% groups', () async {
    // top: 20/25 (80%), mid: 15/25 (60%), bottom: 5/25 (20%) - a strict,
    // tie-free ranking so the upper/lower groups are unambiguous.
    await submitAttempt('top', d1: true, d2: true, t: false);
    await submitAttempt('mid', d1: true, d2: false, t: true);
    await submitAttempt('bottom', d1: false, d2: false, t: true);

    final result = await useCase().call(examId: 'exam-1');
    expect(result.isOk, isTrue);
    final analysis = result.valueOrNull!;
    expect(analysis.gradedAttemptCount, 3);

    final byId = {for (final item in analysis.items) item.questionId: item};

    final d1 = byId['d1']!;
    expect(d1.respondedCount, 3);
    expect(d1.difficultyIndex, closeTo(2 / 3, 1e-9));
    expect(d1.discriminationIndex, closeTo(1.0, 1e-9));

    final d2 = byId['d2']!;
    expect(d2.difficultyIndex, closeTo(1 / 3, 1e-9));
    expect(d2.discriminationIndex, closeTo(1.0, 1e-9));

    // top got it wrong, bottom got it right: a clearly negative
    // discriminator despite a respectable overall difficulty.
    final t = byId['t']!;
    expect(t.difficultyIndex, closeTo(2 / 3, 1e-9));
    expect(t.discriminationIndex, closeTo(-1.0, 1e-9));
  });

  test('leaves discriminationIndex null with fewer than two graded attempts', () async {
    await submitAttempt('top', d1: true, d2: true, t: false);

    final result = await useCase().call(examId: 'exam-1');
    final analysis = result.valueOrNull!;
    expect(analysis.gradedAttemptCount, 1);
    for (final item in analysis.items) {
      expect(item.discriminationIndex, isNull);
      expect(item.difficultyIndex, isNotNull);
    }
  });

  test('fails for an unknown exam', () async {
    final result = await useCase().call(examId: 'missing');
    expect(result.failureOrNull, isA<NotFoundFailure>());
  });
}
