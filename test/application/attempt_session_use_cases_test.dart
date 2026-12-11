import 'package:flutter_test/flutter_test.dart';
import 'package:lumen/application/attempts/grade_attempt_use_case.dart';
import 'package:lumen/application/attempts/load_attempt_session_use_case.dart';
import 'package:lumen/application/attempts/load_result_details_use_case.dart';
import 'package:lumen/application/attempts/record_focus_loss_use_case.dart';
import 'package:lumen/application/attempts/save_answer_use_case.dart';
import 'package:lumen/application/attempts/start_attempt_use_case.dart';
import 'package:lumen/application/attempts/submit_attempt_use_case.dart';
import 'package:lumen/application/exams/create_exam_use_case.dart';
import 'package:lumen/application/exams/publish_exam_use_case.dart';
import 'package:lumen/core/failures.dart';
import 'package:lumen/domain/entities/academic.dart';
import 'package:lumen/domain/entities/attempt.dart';
import 'package:lumen/domain/entities/exam.dart';
import 'package:lumen/domain/entities/exam_result.dart';
import 'package:lumen/domain/entities/question.dart';
import 'package:lumen/domain/entities/question_response.dart';
import 'package:lumen/domain/entities/school.dart';
import 'package:lumen/domain/entities/user_account.dart';
import 'package:lumen/domain/enums.dart';
import 'package:lumen/domain/option_shuffler.dart';

import '../support/fake_clock.dart';
import '../support/test_container.dart';

Exam _draftExam({
  required DateTime windowOpen,
  required DateTime windowClose,
  ReleasePolicy releasePolicy = ReleasePolicy.immediateWithCorrections,
  bool shuffleOptions = false,
}) =>
    Exam(
      id: 'exam-1',
      title: 'Mid Term',
      subjectId: 'subject-1',
      classId: 'class-1',
      durationMin: 30,
      windowOpen: windowOpen,
      windowClose: windowClose,
      passMark: 5,
      numberOfQuestions: 0,
      shuffleQuestions: false,
      shuffleOptions: shuffleOptions,
      navigationMode: NavigationMode.free,
      releasePolicy: releasePolicy,
      status: ExamStatus.draft,
      createdAt: windowOpen,
      updatedAt: windowOpen,
    );

Question _choiceQuestion(String id, {double marks = 5}) => Question(
      id: id,
      subjectId: 'subject-1',
      type: QuestionType.singleChoice,
      stem: 'Question $id',
      marks: marks,
      difficulty: Difficulty.easy,
      explanation: 'Because $id says so',
      options: [
        QuestionOption(id: '$id-a', questionId: id, label: 'A', text: 'yes', isCorrect: true, order: 0),
        QuestionOption(id: '$id-b', questionId: id, label: 'B', text: 'no', isCorrect: false, order: 1),
      ],
      createdAt: DateTime.utc(2026, 1, 1),
      updatedAt: DateTime.utc(2026, 1, 1),
    );

/// Four options, so a coincidental identical shuffle is unlikely enough
/// (1 in 24) that it never shows up in practice, while still letting the
/// shuffling tests assert an exact, deterministically-derived order
/// rather than merely "probably different".
Question _choiceQuestionFourOptions(String id) => Question(
      id: id,
      subjectId: 'subject-1',
      type: QuestionType.singleChoice,
      stem: 'Question $id',
      marks: 5,
      difficulty: Difficulty.easy,
      options: [
        for (final letter in ['a', 'b', 'c', 'd'])
          QuestionOption(
            id: '$id-$letter',
            questionId: id,
            label: letter.toUpperCase(),
            text: letter,
            isCorrect: letter == 'a',
            order: ['a', 'b', 'c', 'd'].indexOf(letter),
          ),
      ],
      createdAt: DateTime.utc(2026, 1, 1),
      updatedAt: DateTime.utc(2026, 1, 1),
    );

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
    await c.userRepository.insert(UserAccount(
      id: 'student-1',
      role: UserRole.student,
      username: 'student-1',
      passwordHash: 'unused',
      fullName: 'Student One',
      status: AccountStatus.active,
      failedLogins: 0,
      mustChangePassword: false,
      createdAt: clock.now(),
      updatedAt: clock.now(),
    ));
  });
  tearDown(() => c.close());

  Future<Attempt> createPublishAssignStart({
    ReleasePolicy releasePolicy = ReleasePolicy.immediateWithCorrections,
    bool shuffleOptions = false,
    Question? question,
  }) async {
    final q = question ?? _choiceQuestion('q1');
    await c.questionRepository.create(q);
    await CreateExamUseCase(
      examRepository: c.examRepository,
      questionRepository: c.questionRepository,
      idGenerator: c.idGenerator,
    ).call(
      draftExam: _draftExam(
        windowOpen: clock.now(),
        windowClose: clock.now().add(const Duration(hours: 2)),
        releasePolicy: releasePolicy,
        shuffleOptions: shuffleOptions,
      ),
      questionIds: ['q1'],
    );
    await PublishExamUseCase(
      examRepository: c.examRepository,
      questionRepository: c.questionRepository,
      clock: clock,
    ).call(examId: 'exam-1');
    await c.examRepository.assignStudents('exam-1', ['student-1']);

    final started = await StartAttemptUseCase(
      examRepository: c.examRepository,
      attemptRepository: c.attemptRepository,
      auditLogRepository: c.auditLogRepository,
      idGenerator: c.idGenerator,
      clock: clock,
      deviceId: c.deviceId,
    ).call(examId: 'exam-1', studentId: 'student-1');
    return started.valueOrNull!;
  }

  group('LoadAttemptSessionUseCase', () {
    test('returns the exam, ordered questions and saved answers', () async {
      final attempt = await createPublishAssignStart();
      await SaveAnswerUseCase(
        attemptRepository: c.attemptRepository,
        idGenerator: c.idGenerator,
        clock: clock,
      ).call(
        attemptId: attempt.id,
        questionId: 'q1',
        questionType: QuestionType.singleChoice,
        response: const ChoiceResponse({'q1-a'}),
      );

      final result = await LoadAttemptSessionUseCase(
        examRepository: c.examRepository,
        attemptRepository: c.attemptRepository,
      ).call(attemptId: attempt.id);

      expect(result.isOk, isTrue);
      final session = result.valueOrNull!;
      expect(session.exam.id, 'exam-1');
      expect(session.questions, hasLength(1));
      expect(session.questions.single.snapshot!.id, 'q1');
      expect(session.answers['q1']!.response, const ChoiceResponse({'q1-a'}));
    });

    test('fails for an unknown attempt', () async {
      final result = await LoadAttemptSessionUseCase(
        examRepository: c.examRepository,
        attemptRepository: c.attemptRepository,
      ).call(attemptId: 'missing');

      expect(result.failureOrNull, isA<NotFoundFailure>());
    });
  });

  group('LoadAttemptSessionUseCase option shuffling (anti-malpractice)', () {
    test('keeps the authored option order when the exam does not enable shuffling', () async {
      final attempt = await createPublishAssignStart(question: _choiceQuestionFourOptions('q1'));

      final result = await LoadAttemptSessionUseCase(
        examRepository: c.examRepository,
        attemptRepository: c.attemptRepository,
      ).call(attemptId: attempt.id);

      final options = result.valueOrNull!.questions.single.snapshot!.options;
      expect(options.map((o) => o.id).toList(), ['q1-a', 'q1-b', 'q1-c', 'q1-d']);
    });

    test('derives this attempt\'s option order from its own attempt id when enabled', () async {
      final attempt = await createPublishAssignStart(
        shuffleOptions: true,
        question: _choiceQuestionFourOptions('q1'),
      );

      final result = await LoadAttemptSessionUseCase(
        examRepository: c.examRepository,
        attemptRepository: c.attemptRepository,
      ).call(attemptId: attempt.id);

      final options = result.valueOrNull!.questions.single.snapshot!.options;
      final expectedOrder = const OptionShuffler().shuffle(
        attemptId: attempt.id,
        question: _choiceQuestionFourOptions('q1'),
        enabled: true,
      );
      expect(options.map((o) => o.id).toList(), expectedOrder.map((o) => o.id).toList());
      // Sanity check this isn't accidentally testing a no-op: the whole
      // point is that two computers running the same exam show a
      // different "A, B, C, D" on screen.
      expect(options.map((o) => o.id).toList(), isNot(['q1-a', 'q1-b', 'q1-c', 'q1-d']));
    });

    test('shows the exact same option order again when a shuffled attempt is resumed', () async {
      final attempt = await createPublishAssignStart(
        shuffleOptions: true,
        question: _choiceQuestionFourOptions('q1'),
      );
      final useCase = LoadAttemptSessionUseCase(
        examRepository: c.examRepository,
        attemptRepository: c.attemptRepository,
      );

      final first = await useCase.call(attemptId: attempt.id);
      final second = await useCase.call(attemptId: attempt.id);

      final firstOrder = first.valueOrNull!.questions.single.snapshot!.options.map((o) => o.id).toList();
      final secondOrder = second.valueOrNull!.questions.single.snapshot!.options.map((o) => o.id).toList();
      expect(firstOrder, secondOrder);
    });
  });

  group('RecordFocusLossUseCase', () {
    test('increments focusLossCount on an active attempt', () async {
      final attempt = await createPublishAssignStart();
      final useCase = RecordFocusLossUseCase(attemptRepository: c.attemptRepository);

      await useCase.call(attemptId: attempt.id);
      await useCase.call(attemptId: attempt.id);

      final reloaded = await c.attemptRepository.findById(attempt.id);
      expect(reloaded!.focusLossCount, 2);
    });

    test('is a no-op for a finished attempt', () async {
      final attempt = await createPublishAssignStart();
      await c.attemptRepository.save(attempt.copyWith(
        status: AttemptStatus.submitted,
        submittedAt: clock.now(),
        submitType: SubmitType.manual,
      ));

      await RecordFocusLossUseCase(attemptRepository: c.attemptRepository)
          .call(attemptId: attempt.id);

      final reloaded = await c.attemptRepository.findById(attempt.id);
      expect(reloaded!.focusLossCount, 0);
    });

    test('is a no-op for an unknown attempt', () async {
      await RecordFocusLossUseCase(attemptRepository: c.attemptRepository)
          .call(attemptId: 'missing');
    });
  });

  group('LoadResultDetailsUseCase', () {
    Future<ExamResult> submitAndGrade(Attempt attempt) async {
      final submitted = await SubmitAttemptUseCase(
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
      return (await c.resultRepository.findByAttemptId(submitted.valueOrNull!.id))!;
    }

    test('returns a per-question breakdown when corrections are allowed', () async {
      final attempt = await createPublishAssignStart();
      await SaveAnswerUseCase(
        attemptRepository: c.attemptRepository,
        idGenerator: c.idGenerator,
        clock: clock,
      ).call(
        attemptId: attempt.id,
        questionId: 'q1',
        questionType: QuestionType.singleChoice,
        response: const ChoiceResponse({'q1-a'}),
      );
      final result = await submitAndGrade(attempt);

      final details = await LoadResultDetailsUseCase(
        examRepository: c.examRepository,
        attemptRepository: c.attemptRepository,
      ).call(result: result);

      expect(details.isOk, isTrue);
      final value = details.valueOrNull!;
      expect(value.exam, isNotNull);
      expect(value.breakdown, hasLength(1));
      expect(value.breakdown.single.question.id, 'q1');
      expect(value.breakdown.single.isFullMarks, isTrue);
      expect(value.breakdown.single.marksAwarded, 5);
    });

    test('returns no breakdown when the release policy is scoreOnly', () async {
      final attempt = await createPublishAssignStart(releasePolicy: ReleasePolicy.scoreOnly);
      final result = await submitAndGrade(attempt);

      final details = await LoadResultDetailsUseCase(
        examRepository: c.examRepository,
        attemptRepository: c.attemptRepository,
      ).call(result: result);

      expect(details.valueOrNull!.exam, isNotNull);
      expect(details.valueOrNull!.breakdown, isEmpty);
    });

    test('returns no breakdown and no exam for a non-CBT result', () async {
      final uploaded = ExamResult(
        id: 'r-upload',
        studentId: 'student-1',
        score: 12,
        maxScore: 20,
        grade: 'B',
        isPass: true,
        source: ResultSource.upload,
        timeUsedSec: 0,
        createdAt: DateTime.utc(2026, 1, 1),
      );

      final details = await LoadResultDetailsUseCase(
        examRepository: c.examRepository,
        attemptRepository: c.attemptRepository,
      ).call(result: uploaded);

      expect(details.valueOrNull!.exam, isNull);
      expect(details.valueOrNull!.breakdown, isEmpty);
    });
  });
}
