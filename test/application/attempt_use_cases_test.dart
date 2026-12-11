import 'package:flutter_test/flutter_test.dart';
import 'package:lumen/application/attempts/auto_submit_expired_attempts_use_case.dart';
import 'package:lumen/application/attempts/determine_student_destination_use_case.dart';
import 'package:lumen/application/attempts/force_submit_attempt_use_case.dart';
import 'package:lumen/application/attempts/grade_attempt_use_case.dart';
import 'package:lumen/application/attempts/grant_extra_time_use_case.dart';
import 'package:lumen/application/attempts/mark_essay_answer_use_case.dart';
import 'package:lumen/application/attempts/release_result_use_case.dart';
import 'package:lumen/application/attempts/reopen_attempt_use_case.dart';
import 'package:lumen/application/attempts/save_answer_use_case.dart';
import 'package:lumen/application/attempts/start_attempt_use_case.dart';
import 'package:lumen/application/attempts/submit_attempt_use_case.dart';
import 'package:lumen/application/exams/create_exam_use_case.dart';
import 'package:lumen/application/exams/publish_exam_use_case.dart';
import 'package:lumen/core/failures.dart';
import 'package:lumen/domain/entities/academic.dart';
import 'package:lumen/domain/entities/attempt.dart';
import 'package:lumen/domain/entities/exam.dart';
import 'package:lumen/domain/entities/question.dart';
import 'package:lumen/domain/entities/question_response.dart';
import 'package:lumen/domain/entities/school.dart';
import 'package:lumen/domain/entities/user_account.dart';
import 'package:lumen/domain/enums.dart';

import '../support/fake_clock.dart';
import '../support/test_container.dart';

Exam _draftExam({
  required DateTime windowOpen,
  required DateTime windowClose,
  int durationMin = 30,
  ReleasePolicy releasePolicy = ReleasePolicy.immediateWithCorrections,
  double passMark = 5,
}) =>
    Exam(
      id: 'exam-1',
      title: 'Mid Term',
      subjectId: 'subject-1',
      classId: 'class-1',
      durationMin: durationMin,
      windowOpen: windowOpen,
      windowClose: windowClose,
      passMark: passMark,
      numberOfQuestions: 0,
      shuffleQuestions: false,
      shuffleOptions: true,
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
      options: [
        QuestionOption(id: '$id-a', questionId: id, label: 'A', text: 'yes', isCorrect: true, order: 0),
        QuestionOption(id: '$id-b', questionId: id, label: 'B', text: 'no', isCorrect: false, order: 1),
      ],
      createdAt: DateTime.utc(2026, 1, 1),
      updatedAt: DateTime.utc(2026, 1, 1),
    );

Question _essayQuestion(String id, {double marks = 10}) => Question(
      id: id,
      subjectId: 'subject-1',
      type: QuestionType.essay,
      stem: 'Essay $id',
      marks: marks,
      difficulty: Difficulty.medium,
      options: const [],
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
    for (final id in ['student-1', 'teacher-1']) {
      await c.userRepository.insert(UserAccount(
        id: id,
        role: id == 'student-1' ? UserRole.student : UserRole.teacher,
        username: id,
        passwordHash: 'unused',
        fullName: id,
        status: AccountStatus.active,
        failedLogins: 0,
        mustChangePassword: false,
        createdAt: clock.now(),
        updatedAt: clock.now(),
      ));
    }
  });
  tearDown(() => c.close());

  Future<void> createPublishAssign({
    required List<Question> questions,
    required Exam draft,
    bool assign = true,
  }) async {
    for (final q in questions) {
      await c.questionRepository.create(q);
    }
    final createExam = CreateExamUseCase(
      examRepository: c.examRepository,
      questionRepository: c.questionRepository,
      idGenerator: c.idGenerator,
    );
    await createExam.call(draftExam: draft, questionIds: questions.map((q) => q.id).toList());
    final publishExam = PublishExamUseCase(
      examRepository: c.examRepository,
      questionRepository: c.questionRepository,
      clock: clock,
    );
    await publishExam.call(examId: draft.id);
    if (assign) {
      await c.examRepository.assignStudents(draft.id, ['student-1']);
    }
  }

  StartAttemptUseCase startAttemptUseCase() => StartAttemptUseCase(
        examRepository: c.examRepository,
        attemptRepository: c.attemptRepository,
        auditLogRepository: c.auditLogRepository,
        idGenerator: c.idGenerator,
        clock: clock,
        deviceId: c.deviceId,
      );

  GradeAttemptUseCase gradeAttemptUseCase() => GradeAttemptUseCase(
        attemptRepository: c.attemptRepository,
        examRepository: c.examRepository,
        resultRepository: c.resultRepository,
        schoolRepository: c.schoolRepository,
        idGenerator: c.idGenerator,
        clock: clock,
      );

  Future<Attempt> startAttempt({String studentId = 'student-1'}) async {
    final result = await startAttemptUseCase().call(examId: 'exam-1', studentId: studentId);
    return result.valueOrNull!;
  }

  group('StartAttemptUseCase', () {
    test('starts a new attempt for an assigned student inside the window', () async {
      await createPublishAssign(
        questions: [_choiceQuestion('q1')],
        draft: _draftExam(windowOpen: clock.now(), windowClose: clock.now().add(const Duration(hours: 2))),
      );

      final result = await startAttemptUseCase().call(examId: 'exam-1', studentId: 'student-1');

      expect(result.isOk, isTrue);
      final attempt = result.valueOrNull!;
      expect(attempt.status, AttemptStatus.inProgress);
      expect(attempt.questionOrder, hasLength(1));
      expect(attempt.deadlineAt, clock.now().add(const Duration(minutes: 30)));
      final logs = await c.auditLogRepository.listForEntity('attempt', attempt.id);
      expect(logs.single.action, 'attempt.start');
    });

    test('resumes an existing in-progress attempt instead of creating a new one', () async {
      await createPublishAssign(
        questions: [_choiceQuestion('q1')],
        draft: _draftExam(windowOpen: clock.now(), windowClose: clock.now().add(const Duration(hours: 2))),
      );

      final first = await startAttemptUseCase().call(examId: 'exam-1', studentId: 'student-1');
      final second = await startAttemptUseCase().call(examId: 'exam-1', studentId: 'student-1');

      expect(second.valueOrNull!.id, first.valueOrNull!.id);
    });

    test('rejects a student who is not assigned to the exam', () async {
      await createPublishAssign(
        questions: [_choiceQuestion('q1')],
        draft: _draftExam(windowOpen: clock.now(), windowClose: clock.now().add(const Duration(hours: 2))),
        assign: false,
      );

      final result = await startAttemptUseCase().call(examId: 'exam-1', studentId: 'student-1');

      expect(result.failureOrNull, isA<PermissionFailure>());
    });

    test('rejects starting before the exam window opens', () async {
      await createPublishAssign(
        questions: [_choiceQuestion('q1')],
        draft: _draftExam(
          windowOpen: clock.now().add(const Duration(hours: 1)),
          windowClose: clock.now().add(const Duration(hours: 2)),
        ),
      );

      final result = await startAttemptUseCase().call(examId: 'exam-1', studentId: 'student-1');

      expect(result.failureOrNull, isA<TimingFailure>());
    });

    test('rejects restarting after the attempt has already finished', () async {
      await createPublishAssign(
        questions: [_choiceQuestion('q1')],
        draft: _draftExam(windowOpen: clock.now(), windowClose: clock.now().add(const Duration(hours: 2))),
      );
      final attempt = await startAttempt();
      await c.attemptRepository.save(attempt.copyWith(
        status: AttemptStatus.submitted,
        submittedAt: clock.now(),
        submitType: SubmitType.manual,
      ));

      final result = await startAttemptUseCase().call(examId: 'exam-1', studentId: 'student-1');

      expect(result.failureOrNull, isA<InvalidStateFailure>());
    });

    test('a preview attempt bypasses assignment and window checks', () async {
      await createPublishAssign(
        questions: [_choiceQuestion('q1')],
        draft: _draftExam(
          windowOpen: clock.now().add(const Duration(hours: 1)),
          windowClose: clock.now().add(const Duration(hours: 2)),
        ),
        assign: false,
      );

      final result =
          await startAttemptUseCase().call(examId: 'exam-1', studentId: 'teacher-1', isPreview: true);

      expect(result.isOk, isTrue);
      expect(result.valueOrNull!.isPreview, isTrue);
      expect(await c.auditLogRepository.listForEntity('attempt', result.valueOrNull!.id), isEmpty);
    });

    test('caps the deadline at the window close rather than the full duration', () async {
      await createPublishAssign(
        questions: [_choiceQuestion('q1')],
        draft: _draftExam(
          durationMin: 120,
          windowOpen: clock.now(),
          windowClose: clock.now().add(const Duration(minutes: 20)),
        ),
      );

      final attempt = await startAttempt();

      expect(attempt.deadlineAt, clock.now().add(const Duration(minutes: 20)));
    });
  });

  group('SaveAnswerUseCase', () {
    SaveAnswerUseCase useCase({Duration lateGracePeriod = const Duration(seconds: 5)}) =>
        SaveAnswerUseCase(
          attemptRepository: c.attemptRepository,
          idGenerator: c.idGenerator,
          clock: clock,
          lateGracePeriod: lateGracePeriod,
        );

    test('saves a new, unscored answer', () async {
      await createPublishAssign(
        questions: [_choiceQuestion('q1')],
        draft: _draftExam(windowOpen: clock.now(), windowClose: clock.now().add(const Duration(hours: 2))),
      );
      final attempt = await startAttempt();

      final result = await useCase().call(
        attemptId: attempt.id,
        questionId: 'q1',
        questionType: QuestionType.singleChoice,
        response: const ChoiceResponse({'q1-a'}),
      );

      expect(result.isOk, isTrue);
      expect(result.valueOrNull!.marksAwarded, isNull);
    });

    test('resaving the same question updates the row instead of duplicating it', () async {
      await createPublishAssign(
        questions: [_choiceQuestion('q1')],
        draft: _draftExam(windowOpen: clock.now(), windowClose: clock.now().add(const Duration(hours: 2))),
      );
      final attempt = await startAttempt();

      await useCase().call(
        attemptId: attempt.id,
        questionId: 'q1',
        questionType: QuestionType.singleChoice,
        response: const ChoiceResponse({'q1-a'}),
      );
      await useCase().call(
        attemptId: attempt.id,
        questionId: 'q1',
        questionType: QuestionType.singleChoice,
        response: const ChoiceResponse({'q1-b'}),
      );

      final answers = await c.attemptRepository.listAnswers(attempt.id);
      expect(answers, hasLength(1));
      expect((answers.single.response as ChoiceResponse).selectedOptionIds, {'q1-b'});
    });

    test('rejects a save once the attempt is no longer in progress', () async {
      await createPublishAssign(
        questions: [_choiceQuestion('q1')],
        draft: _draftExam(windowOpen: clock.now(), windowClose: clock.now().add(const Duration(hours: 2))),
      );
      final attempt = await startAttempt();
      await c.attemptRepository.save(attempt.copyWith(
        status: AttemptStatus.submitted,
        submittedAt: clock.now(),
        submitType: SubmitType.manual,
      ));

      final result = await useCase().call(
        attemptId: attempt.id,
        questionId: 'q1',
        questionType: QuestionType.singleChoice,
        response: const ChoiceResponse({'q1-a'}),
      );

      expect(result.failureOrNull, isA<InvalidStateFailure>());
    });

    test('rejects a save arriving after the deadline and its grace period', () async {
      await createPublishAssign(
        questions: [_choiceQuestion('q1')],
        draft: _draftExam(
          durationMin: 30,
          windowOpen: clock.now(),
          windowClose: clock.now().add(const Duration(hours: 2)),
        ),
      );
      final attempt = await startAttempt();
      clock.advance(const Duration(minutes: 30, seconds: 6));

      final result = await useCase().call(
        attemptId: attempt.id,
        questionId: 'q1',
        questionType: QuestionType.singleChoice,
        response: const ChoiceResponse({'q1-a'}),
      );

      expect(result.failureOrNull, isA<TimingFailure>());
    });

    test('accepts a save that lands inside the grace period', () async {
      await createPublishAssign(
        questions: [_choiceQuestion('q1')],
        draft: _draftExam(
          durationMin: 30,
          windowOpen: clock.now(),
          windowClose: clock.now().add(const Duration(hours: 2)),
        ),
      );
      final attempt = await startAttempt();
      clock.advance(const Duration(minutes: 30, seconds: 3));

      final result = await useCase().call(
        attemptId: attempt.id,
        questionId: 'q1',
        questionType: QuestionType.singleChoice,
        response: const ChoiceResponse({'q1-a'}),
      );

      expect(result.isOk, isTrue);
    });
  });

  group('GradeAttemptUseCase', () {
    test('scores a submitted attempt and releases it immediately', () async {
      await createPublishAssign(
        questions: [_choiceQuestion('q1', marks: 5), _choiceQuestion('q2', marks: 5)],
        draft: _draftExam(
          windowOpen: clock.now(),
          windowClose: clock.now().add(const Duration(hours: 2)),
          passMark: 5,
        ),
      );
      final attempt = await startAttempt();
      await c.attemptRepository.upsertAnswer(Answer(
        id: c.idGenerator.generate(),
        attemptId: attempt.id,
        questionId: 'q1',
        questionType: QuestionType.singleChoice,
        response: const ChoiceResponse({'q1-a'}),
        isFlagged: false,
        savedAt: clock.now(),
      ));
      await c.attemptRepository.save(attempt.copyWith(
        status: AttemptStatus.submitted,
        submittedAt: clock.now(),
        submitType: SubmitType.manual,
      ));

      final result = await gradeAttemptUseCase().call(attemptId: attempt.id);

      expect(result.isOk, isTrue);
      final examResult = result.valueOrNull!;
      expect(examResult.score, 5);
      expect(examResult.maxScore, 10);
      expect(examResult.isPass, isTrue);
      expect(examResult.isReleased, isTrue);
      final graded = await c.attemptRepository.findById(attempt.id);
      expect(graded!.status, AttemptStatus.released);
    });

    test('an unmarked, non-blank essay leaves the attempt partiallyGraded', () async {
      await createPublishAssign(
        questions: [_essayQuestion('e1', marks: 10)],
        draft: _draftExam(windowOpen: clock.now(), windowClose: clock.now().add(const Duration(hours: 2))),
      );
      final attempt = await startAttempt();
      await c.attemptRepository.upsertAnswer(Answer(
        id: c.idGenerator.generate(),
        attemptId: attempt.id,
        questionId: 'e1',
        questionType: QuestionType.essay,
        response: const EssayResponse('my answer'),
        isFlagged: false,
        savedAt: clock.now(),
      ));
      await c.attemptRepository.save(attempt.copyWith(
        status: AttemptStatus.submitted,
        submittedAt: clock.now(),
        submitType: SubmitType.manual,
      ));

      final result = await gradeAttemptUseCase().call(attemptId: attempt.id);

      expect(result.isOk, isTrue);
      expect(result.valueOrNull!.isReleased, isFalse);
      final graded = await c.attemptRepository.findById(attempt.id);
      expect(graded!.status, AttemptStatus.partiallyGraded);
      final answer = await c.attemptRepository.findAnswer(attempt.id, 'e1');
      expect(answer!.marksAwarded, isNull);
    });

    test('refuses to grade an attempt that is still in progress', () async {
      await createPublishAssign(
        questions: [_choiceQuestion('q1')],
        draft: _draftExam(windowOpen: clock.now(), windowClose: clock.now().add(const Duration(hours: 2))),
      );
      final attempt = await startAttempt();

      final result = await gradeAttemptUseCase().call(attemptId: attempt.id);

      expect(result.failureOrNull, isA<InvalidStateFailure>());
    });

    test('a teacherReleases policy stops at graded without releasing', () async {
      await createPublishAssign(
        questions: [_choiceQuestion('q1', marks: 5)],
        draft: _draftExam(
          windowOpen: clock.now(),
          windowClose: clock.now().add(const Duration(hours: 2)),
          releasePolicy: ReleasePolicy.teacherReleases,
        ),
      );
      final attempt = await startAttempt();
      await c.attemptRepository.save(attempt.copyWith(
        status: AttemptStatus.submitted,
        submittedAt: clock.now(),
        submitType: SubmitType.manual,
      ));

      final result = await gradeAttemptUseCase().call(attemptId: attempt.id);

      expect(result.valueOrNull!.isReleased, isFalse);
      expect((await c.attemptRepository.findById(attempt.id))!.status, AttemptStatus.graded);
    });
  });

  group('SubmitAttemptUseCase', () {
    SubmitAttemptUseCase useCase() => SubmitAttemptUseCase(
          attemptRepository: c.attemptRepository,
          auditLogRepository: c.auditLogRepository,
          gradeAttemptUseCase: gradeAttemptUseCase(),
          idGenerator: c.idGenerator,
          clock: clock,
          deviceId: c.deviceId,
        );

    test('submits and grades an attempt in one call', () async {
      await createPublishAssign(
        questions: [_choiceQuestion('q1', marks: 5)],
        draft: _draftExam(
          windowOpen: clock.now(),
          windowClose: clock.now().add(const Duration(hours: 2)),
          passMark: 5,
        ),
      );
      final attempt = await startAttempt();
      await c.attemptRepository.upsertAnswer(Answer(
        id: c.idGenerator.generate(),
        attemptId: attempt.id,
        questionId: 'q1',
        questionType: QuestionType.singleChoice,
        response: const ChoiceResponse({'q1-a'}),
        isFlagged: false,
        savedAt: clock.now(),
      ));

      final result = await useCase().call(attemptId: attempt.id);

      expect(result.isOk, isTrue);
      expect(result.valueOrNull!.status, AttemptStatus.released);
      expect(result.valueOrNull!.submitType, SubmitType.manual);
      final logs = await c.auditLogRepository.listForEntity('attempt', attempt.id);
      expect(logs.any((l) => l.action == 'attempt.submit'), isTrue);
    });

    test('rejects submitting an attempt that is not in progress', () async {
      await createPublishAssign(
        questions: [_choiceQuestion('q1')],
        draft: _draftExam(windowOpen: clock.now(), windowClose: clock.now().add(const Duration(hours: 2))),
      );
      final attempt = await startAttempt();
      await useCase().call(attemptId: attempt.id);

      final result = await useCase().call(attemptId: attempt.id);

      expect(result.failureOrNull, isA<InvalidStateFailure>());
    });
  });

  group('AutoSubmitExpiredAttemptsUseCase', () {
    AutoSubmitExpiredAttemptsUseCase useCase() => AutoSubmitExpiredAttemptsUseCase(
          attemptRepository: c.attemptRepository,
          auditLogRepository: c.auditLogRepository,
          gradeAttemptUseCase: gradeAttemptUseCase(),
          idGenerator: c.idGenerator,
          clock: clock,
          deviceId: c.deviceId,
        );

    test('auto-submits and grades attempts past their deadline, exactly once', () async {
      await createPublishAssign(
        questions: [_choiceQuestion('q1')],
        draft: _draftExam(
          durationMin: 10,
          windowOpen: clock.now(),
          windowClose: clock.now().add(const Duration(hours: 2)),
        ),
      );
      final attempt = await startAttempt();
      clock.advance(const Duration(minutes: 11));

      final firstPass = await useCase().call();

      expect(firstPass, 1);
      final graded = await c.attemptRepository.findById(attempt.id);
      expect(graded!.submitType, SubmitType.auto);
      expect(graded.status, isNot(AttemptStatus.inProgress));
      final logs = await c.auditLogRepository.listForEntity('attempt', attempt.id);
      expect(logs.any((l) => l.action == 'attempt.auto_submit'), isTrue);

      final secondPass = await useCase().call();
      expect(secondPass, 0);
    });
  });

  group('ForceSubmitAttemptUseCase', () {
    ForceSubmitAttemptUseCase useCase() => ForceSubmitAttemptUseCase(
          attemptRepository: c.attemptRepository,
          auditLogRepository: c.auditLogRepository,
          gradeAttemptUseCase: gradeAttemptUseCase(),
          idGenerator: c.idGenerator,
          clock: clock,
          deviceId: c.deviceId,
        );

    test('force-submits a stuck attempt with a reason and grades it', () async {
      await createPublishAssign(
        questions: [_choiceQuestion('q1')],
        draft: _draftExam(windowOpen: clock.now(), windowClose: clock.now().add(const Duration(hours: 2))),
      );
      final attempt = await startAttempt();

      final result = await useCase().call(
        attemptId: attempt.id,
        actorId: 'teacher-1',
        reason: 'Student reported a frozen laptop',
      );

      expect(result.isOk, isTrue);
      expect(result.valueOrNull!.submitType, SubmitType.admin);
      final logs = await c.auditLogRepository.listForEntity('attempt', attempt.id);
      final entry = logs.firstWhere((l) => l.action == 'attempt.force_submit');
      expect(entry.reason, 'Student reported a frozen laptop');
    });

    test('rejects an empty reason', () async {
      await createPublishAssign(
        questions: [_choiceQuestion('q1')],
        draft: _draftExam(windowOpen: clock.now(), windowClose: clock.now().add(const Duration(hours: 2))),
      );
      final attempt = await startAttempt();

      final result = await useCase().call(attemptId: attempt.id, actorId: 'teacher-1', reason: '  ');

      expect(result.failureOrNull, isA<ValidationFailure>());
    });
  });

  group('GrantExtraTimeUseCase', () {
    GrantExtraTimeUseCase useCase() => GrantExtraTimeUseCase(
          attemptRepository: c.attemptRepository,
          examRepository: c.examRepository,
          auditLogRepository: c.auditLogRepository,
          idGenerator: c.idGenerator,
          clock: clock,
          deviceId: c.deviceId,
        );

    test('extends the deadline and records the reason', () async {
      await createPublishAssign(
        questions: [_choiceQuestion('q1')],
        draft: _draftExam(
          durationMin: 30,
          windowOpen: clock.now(),
          windowClose: clock.now().add(const Duration(hours: 2)),
        ),
      );
      final attempt = await startAttempt();
      final originalDeadline = attempt.deadlineAt;

      final result = await useCase().call(
        attemptId: attempt.id,
        extraSeconds: 300,
        actorId: 'teacher-1',
        reason: 'Power outage',
      );

      expect(result.isOk, isTrue);
      expect(result.valueOrNull!.deadlineAt, originalDeadline.add(const Duration(seconds: 300)));
      expect(result.valueOrNull!.extraTimeSec, 300);
    });

    test('caps the extended deadline at the exam window close', () async {
      await createPublishAssign(
        questions: [_choiceQuestion('q1')],
        draft: _draftExam(
          durationMin: 30,
          windowOpen: clock.now(),
          windowClose: clock.now().add(const Duration(minutes: 35)),
        ),
      );
      final attempt = await startAttempt();

      final result = await useCase().call(
        attemptId: attempt.id,
        extraSeconds: 3600,
        actorId: 'teacher-1',
        reason: 'Power outage',
      );

      expect(result.valueOrNull!.deadlineAt, clock.now().add(const Duration(minutes: 35)));
    });

    test('rejects a non-active attempt', () async {
      await createPublishAssign(
        questions: [_choiceQuestion('q1')],
        draft: _draftExam(windowOpen: clock.now(), windowClose: clock.now().add(const Duration(hours: 2))),
      );
      final attempt = await startAttempt();
      await c.attemptRepository.save(attempt.copyWith(
        status: AttemptStatus.submitted,
        submittedAt: clock.now(),
        submitType: SubmitType.manual,
      ));

      final result = await useCase().call(
        attemptId: attempt.id,
        extraSeconds: 60,
        actorId: 'teacher-1',
        reason: 'Too late',
      );

      expect(result.failureOrNull, isA<InvalidStateFailure>());
    });
  });

  group('ReopenAttemptUseCase', () {
    ReopenAttemptUseCase useCase() => ReopenAttemptUseCase(
          attemptRepository: c.attemptRepository,
          examRepository: c.examRepository,
          auditLogRepository: c.auditLogRepository,
          idGenerator: c.idGenerator,
          clock: clock,
          deviceId: c.deviceId,
        );

    test('reopens an attempt stuck at autoSubmitted (grading never ran), with a fresh deadline',
        () async {
      // Simulates recovery from a crash between auto-submit and grading:
      // GradeAttemptUseCase normally runs synchronously right after submit
      // (see AutoSubmitExpiredAttemptsUseCase), so autoSubmitted/
      // adminSubmitted are not visited for long in the happy path - this
      // is the narrow window `adminReopens` exists for.
      await createPublishAssign(
        questions: [_choiceQuestion('q1')],
        draft: _draftExam(
          durationMin: 10,
          windowOpen: clock.now(),
          windowClose: clock.now().add(const Duration(hours: 2)),
        ),
      );
      final attempt = await startAttempt();
      clock.advance(const Duration(minutes: 11));
      await c.attemptRepository.save(attempt.copyWith(
        status: AttemptStatus.autoSubmitted,
        submittedAt: attempt.deadlineAt,
        submitType: SubmitType.auto,
      ));

      final result = await useCase().call(
        attemptId: attempt.id,
        actorId: 'teacher-1',
        reason: 'Laptop crashed mid-exam',
      );

      expect(result.isOk, isTrue);
      final reopened = result.valueOrNull!;
      expect(reopened.status, AttemptStatus.inProgress);
      expect(reopened.reopenCount, 1);
      expect(reopened.submittedAt, isNull);
      expect(reopened.deadlineAt, clock.now().add(const Duration(minutes: 10)));

      final second = await useCase().call(
        attemptId: attempt.id,
        actorId: 'teacher-1',
        reason: 'Again',
      );
      expect(second.failureOrNull, isA<InvalidStateFailure>());
    });

    test('refuses to reopen an attempt that was manually submitted', () async {
      await createPublishAssign(
        questions: [_choiceQuestion('q1')],
        draft: _draftExam(windowOpen: clock.now(), windowClose: clock.now().add(const Duration(hours: 2))),
      );
      final attempt = await startAttempt();
      await SubmitAttemptUseCase(
        attemptRepository: c.attemptRepository,
        auditLogRepository: c.auditLogRepository,
        gradeAttemptUseCase: gradeAttemptUseCase(),
        idGenerator: c.idGenerator,
        clock: clock,
        deviceId: c.deviceId,
      ).call(attemptId: attempt.id);

      final result = await useCase().call(attemptId: attempt.id, actorId: 'teacher-1', reason: 'Why not');

      expect(result.failureOrNull, isA<InvalidStateFailure>());
    });
  });

  group('MarkEssayAnswerUseCase', () {
    MarkEssayAnswerUseCase useCase() => MarkEssayAnswerUseCase(
          attemptRepository: c.attemptRepository,
          examRepository: c.examRepository,
          auditLogRepository: c.auditLogRepository,
          gradeAttemptUseCase: gradeAttemptUseCase(),
          idGenerator: c.idGenerator,
          clock: clock,
          deviceId: c.deviceId,
        );

    test('marking the last pending essay finishes grading and releases the result', () async {
      await createPublishAssign(
        questions: [_essayQuestion('e1', marks: 10)],
        draft: _draftExam(
          windowOpen: clock.now(),
          windowClose: clock.now().add(const Duration(hours: 2)),
          passMark: 5,
        ),
      );
      final attempt = await startAttempt();
      await c.attemptRepository.upsertAnswer(Answer(
        id: c.idGenerator.generate(),
        attemptId: attempt.id,
        questionId: 'e1',
        questionType: QuestionType.essay,
        response: const EssayResponse('a full essay'),
        isFlagged: false,
        savedAt: clock.now(),
      ));
      await c.attemptRepository.save(attempt.copyWith(
        status: AttemptStatus.submitted,
        submittedAt: clock.now(),
        submitType: SubmitType.manual,
      ));
      await gradeAttemptUseCase().call(attemptId: attempt.id);

      final result =
          await useCase().call(attemptId: attempt.id, questionId: 'e1', marksAwarded: 7, actorId: 'teacher-1');

      expect(result.isOk, isTrue);
      expect(result.valueOrNull!.status, AttemptStatus.released);
      final examResult = await c.resultRepository.findByAttemptId(attempt.id);
      expect(examResult!.score, 7);
      expect(examResult.isReleased, isTrue);
    });

    test('an attempt with two essays stays partiallyGraded until both are marked', () async {
      await createPublishAssign(
        questions: [_essayQuestion('e1', marks: 10), _essayQuestion('e2', marks: 10)],
        draft: _draftExam(windowOpen: clock.now(), windowClose: clock.now().add(const Duration(hours: 2))),
      );
      final attempt = await startAttempt();
      for (final qId in ['e1', 'e2']) {
        await c.attemptRepository.upsertAnswer(Answer(
          id: c.idGenerator.generate(),
          attemptId: attempt.id,
          questionId: qId,
          questionType: QuestionType.essay,
          response: const EssayResponse('an answer'),
          isFlagged: false,
          savedAt: clock.now(),
        ));
      }
      await c.attemptRepository.save(attempt.copyWith(
        status: AttemptStatus.submitted,
        submittedAt: clock.now(),
        submitType: SubmitType.manual,
      ));
      await gradeAttemptUseCase().call(attemptId: attempt.id);

      final afterFirst =
          await useCase().call(attemptId: attempt.id, questionId: 'e1', marksAwarded: 6, actorId: 'teacher-1');
      expect(afterFirst.valueOrNull!.status, AttemptStatus.partiallyGraded);

      final afterSecond =
          await useCase().call(attemptId: attempt.id, questionId: 'e2', marksAwarded: 8, actorId: 'teacher-1');
      expect(afterSecond.valueOrNull!.status, AttemptStatus.released);
    });

    test('rejects marking a non-essay answer', () async {
      // Mixes in an essay so the attempt lands on partiallyGraded (not
      // released) by the time we try to mark the choice question -
      // otherwise the exam would auto-release on grading (no essay to
      // hold it back) and the attempt-status check would fire first.
      await createPublishAssign(
        questions: [_choiceQuestion('q1'), _essayQuestion('e1')],
        draft: _draftExam(windowOpen: clock.now(), windowClose: clock.now().add(const Duration(hours: 2))),
      );
      final attempt = await startAttempt();
      await c.attemptRepository.upsertAnswer(Answer(
        id: c.idGenerator.generate(),
        attemptId: attempt.id,
        questionId: 'q1',
        questionType: QuestionType.singleChoice,
        response: const ChoiceResponse({'q1-a'}),
        isFlagged: false,
        savedAt: clock.now(),
      ));
      await c.attemptRepository.upsertAnswer(Answer(
        id: c.idGenerator.generate(),
        attemptId: attempt.id,
        questionId: 'e1',
        questionType: QuestionType.essay,
        response: const EssayResponse('an essay'),
        isFlagged: false,
        savedAt: clock.now(),
      ));
      await c.attemptRepository.save(attempt.copyWith(
        status: AttemptStatus.submitted,
        submittedAt: clock.now(),
        submitType: SubmitType.manual,
      ));
      await gradeAttemptUseCase().call(attemptId: attempt.id);

      final result =
          await useCase().call(attemptId: attempt.id, questionId: 'q1', marksAwarded: 1, actorId: 'teacher-1');

      expect(result.failureOrNull, isA<ValidationFailure>());
    });

    test('rejects marks that exceed the marks available for the question', () async {
      await createPublishAssign(
        questions: [_essayQuestion('e1', marks: 10)],
        draft: _draftExam(
          windowOpen: clock.now(),
          windowClose: clock.now().add(const Duration(hours: 2)),
          releasePolicy: ReleasePolicy.teacherReleases,
        ),
      );
      final attempt = await startAttempt();
      await c.attemptRepository.upsertAnswer(Answer(
        id: c.idGenerator.generate(),
        attemptId: attempt.id,
        questionId: 'e1',
        questionType: QuestionType.essay,
        response: const EssayResponse('an answer'),
        isFlagged: false,
        savedAt: clock.now(),
      ));
      await c.attemptRepository.save(attempt.copyWith(
        status: AttemptStatus.submitted,
        submittedAt: clock.now(),
        submitType: SubmitType.manual,
      ));
      await gradeAttemptUseCase().call(attemptId: attempt.id);

      final result =
          await useCase().call(attemptId: attempt.id, questionId: 'e1', marksAwarded: 99, actorId: 'teacher-1');

      expect(result.failureOrNull, isA<ValidationFailure>());
    });
  });

  group('ReleaseResultUseCase', () {
    ReleaseResultUseCase useCase() => ReleaseResultUseCase(
          attemptRepository: c.attemptRepository,
          resultRepository: c.resultRepository,
          auditLogRepository: c.auditLogRepository,
          idGenerator: c.idGenerator,
          clock: clock,
          deviceId: c.deviceId,
        );

    test('releases a fully graded teacherReleases attempt', () async {
      await createPublishAssign(
        questions: [_choiceQuestion('q1', marks: 5)],
        draft: _draftExam(
          windowOpen: clock.now(),
          windowClose: clock.now().add(const Duration(hours: 2)),
          releasePolicy: ReleasePolicy.teacherReleases,
          passMark: 5,
        ),
      );
      final attempt = await startAttempt();
      await c.attemptRepository.upsertAnswer(Answer(
        id: c.idGenerator.generate(),
        attemptId: attempt.id,
        questionId: 'q1',
        questionType: QuestionType.singleChoice,
        response: const ChoiceResponse({'q1-a'}),
        isFlagged: false,
        savedAt: clock.now(),
      ));
      await c.attemptRepository.save(attempt.copyWith(
        status: AttemptStatus.submitted,
        submittedAt: clock.now(),
        submitType: SubmitType.manual,
      ));
      await gradeAttemptUseCase().call(attemptId: attempt.id);

      final result = await useCase().call(attemptId: attempt.id, actorId: 'teacher-1');

      expect(result.isOk, isTrue);
      expect(result.valueOrNull!.isReleased, isTrue);
      expect((await c.attemptRepository.findById(attempt.id))!.status, AttemptStatus.released);
    });

    test('refuses to release an attempt that still has unmarked essays', () async {
      await createPublishAssign(
        questions: [_essayQuestion('e1')],
        draft: _draftExam(
          windowOpen: clock.now(),
          windowClose: clock.now().add(const Duration(hours: 2)),
          releasePolicy: ReleasePolicy.teacherReleases,
        ),
      );
      final attempt = await startAttempt();
      await c.attemptRepository.upsertAnswer(Answer(
        id: c.idGenerator.generate(),
        attemptId: attempt.id,
        questionId: 'e1',
        questionType: QuestionType.essay,
        response: const EssayResponse('an answer'),
        isFlagged: false,
        savedAt: clock.now(),
      ));
      await c.attemptRepository.save(attempt.copyWith(
        status: AttemptStatus.submitted,
        submittedAt: clock.now(),
        submitType: SubmitType.manual,
      ));
      await gradeAttemptUseCase().call(attemptId: attempt.id);

      final result = await useCase().call(attemptId: attempt.id, actorId: 'teacher-1');

      expect(result.failureOrNull, isA<InvalidStateFailure>());
    });
  });

  group('DetermineStudentDestinationUseCase', () {
    DetermineStudentDestinationUseCase useCase() => DetermineStudentDestinationUseCase(
          examRepository: c.examRepository,
          attemptRepository: c.attemptRepository,
          resultRepository: c.resultRepository,
          clock: clock,
        );

    test('returns NoExamAvailable when nothing is assigned', () async {
      final destination = await useCase().call(studentId: 'student-1');
      expect(destination, isA<NoExamAvailable>());
    });

    test('returns EnterExam to start a newly opened, never-attempted exam', () async {
      await createPublishAssign(
        questions: [_choiceQuestion('q1')],
        draft: _draftExam(windowOpen: clock.now(), windowClose: clock.now().add(const Duration(hours: 2))),
      );

      final destination = await useCase().call(studentId: 'student-1');

      expect(destination, isA<EnterExam>());
      expect((destination as EnterExam).resumingAttempt, isNull);
    });

    test('returns EnterExam to resume an in-progress attempt', () async {
      await createPublishAssign(
        questions: [_choiceQuestion('q1')],
        draft: _draftExam(windowOpen: clock.now(), windowClose: clock.now().add(const Duration(hours: 2))),
      );
      await startAttempt();

      final destination = await useCase().call(studentId: 'student-1');

      expect(destination, isA<EnterExam>());
      expect((destination as EnterExam).resumingAttempt, isNotNull);
    });

    test('returns ResultPending when graded but not yet released', () async {
      await createPublishAssign(
        questions: [_choiceQuestion('q1')],
        draft: _draftExam(
          windowOpen: clock.now(),
          windowClose: clock.now().add(const Duration(hours: 2)),
          releasePolicy: ReleasePolicy.teacherReleases,
        ),
      );
      final attempt = await startAttempt();
      await SubmitAttemptUseCase(
        attemptRepository: c.attemptRepository,
        auditLogRepository: c.auditLogRepository,
        gradeAttemptUseCase: gradeAttemptUseCase(),
        idGenerator: c.idGenerator,
        clock: clock,
        deviceId: c.deviceId,
      ).call(attemptId: attempt.id);

      final destination = await useCase().call(studentId: 'student-1');

      expect(destination, isA<ResultPending>());
    });

    test('returns ViewResult once the result has been released', () async {
      await createPublishAssign(
        questions: [_choiceQuestion('q1')],
        draft: _draftExam(windowOpen: clock.now(), windowClose: clock.now().add(const Duration(hours: 2))),
      );
      final attempt = await startAttempt();
      await SubmitAttemptUseCase(
        attemptRepository: c.attemptRepository,
        auditLogRepository: c.auditLogRepository,
        gradeAttemptUseCase: gradeAttemptUseCase(),
        idGenerator: c.idGenerator,
        clock: clock,
        deviceId: c.deviceId,
      ).call(attemptId: attempt.id);

      final destination = await useCase().call(studentId: 'student-1');

      expect(destination, isA<ViewResult>());
    });
  });
}
