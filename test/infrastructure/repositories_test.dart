import 'package:flutter_test/flutter_test.dart';
import 'package:lumen/domain/entities/answer_key.dart';
import 'package:lumen/domain/entities/attempt.dart';
import 'package:lumen/domain/entities/audit_log_entry.dart';
import 'package:lumen/domain/entities/exam.dart';
import 'package:lumen/domain/entities/question.dart';
import 'package:lumen/domain/entities/question_response.dart';
import 'package:lumen/domain/entities/student_account.dart';
import 'package:lumen/domain/entities/user_account.dart';
import 'package:lumen/domain/enums.dart';
import 'package:lumen/domain/repositories/attempt_repository.dart';
import 'package:lumen/infrastructure/db/app_database.dart';
import 'package:lumen/infrastructure/repositories/drift_attempt_repository.dart';
import 'package:lumen/infrastructure/repositories/drift_audit_log_repository.dart';
import 'package:lumen/infrastructure/repositories/drift_exam_repository.dart';
import 'package:lumen/infrastructure/repositories/drift_question_repository.dart';
import 'package:lumen/infrastructure/repositories/drift_student_repository.dart';

const _deviceId = 'test-device';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.memory());
  tearDown(() => db.close());

  final now = DateTime.utc(2026, 1, 1, 8);

  group('DriftQuestionRepository', () {
    test('round-trips a numeric question with its AnswerKey and options', () async {
      final repo = DriftQuestionRepository(db, deviceId: _deviceId);
      await _seedAcademic(db, now);
      final question = Question(
        id: 'q1',
        subjectId: 'subject-1',
        type: QuestionType.numeric,
        stem: 'Value of pi to 2dp?',
        marks: 4,
        difficulty: Difficulty.medium,
        answerKey: const NumericAnswerKey(value: 3.14, tolerance: 0.01),
        options: const [],
        createdAt: now,
        updatedAt: now,
      );
      await repo.create(question);

      final loaded = await repo.findById('q1');
      expect(loaded, isNotNull);
      expect(loaded!.answerKey, const NumericAnswerKey(value: 3.14, tolerance: 0.01));
    });

    test('round-trips a multiSelect question with options', () async {
      final repo = DriftQuestionRepository(db, deviceId: _deviceId);
      await _seedAcademic(db, now);
      final question = Question(
        id: 'q2',
        subjectId: 'subject-1',
        type: QuestionType.multiSelect,
        stem: 'Pick primes',
        marks: 3,
        difficulty: Difficulty.easy,
        options: [
          QuestionOption(
              id: 'o1', questionId: 'q2', label: 'A', text: '2', isCorrect: true, order: 0),
          QuestionOption(
              id: 'o2', questionId: 'q2', label: 'B', text: '4', isCorrect: false, order: 1),
          QuestionOption(
              id: 'o3', questionId: 'q2', label: 'C', text: '3', isCorrect: true, order: 2),
        ],
        createdAt: now,
        updatedAt: now,
      );
      await repo.create(question);

      final loaded = await repo.findById('q2');
      expect(loaded!.options, hasLength(3));
      expect(loaded.correctOptions.map((o) => o.text), containsAll(['2', '3']));
    });
  });

  group('DriftExamRepository publish snapshot', () {
    test('freezes question content at publish time', () async {
      final questionRepo = DriftQuestionRepository(db, deviceId: _deviceId);
      final examRepo = DriftExamRepository(db, deviceId: _deviceId);
      await _seedAcademic(db, now);

      final question = Question(
        id: 'q1',
        subjectId: 'subject-1',
        type: QuestionType.singleChoice,
        stem: 'Original stem',
        marks: 2,
        difficulty: Difficulty.easy,
        options: [
          QuestionOption(
              id: 'o1', questionId: 'q1', label: 'A', text: 'yes', isCorrect: true, order: 0),
          QuestionOption(
              id: 'o2', questionId: 'q1', label: 'B', text: 'no', isCorrect: false, order: 1),
        ],
        createdAt: now,
        updatedAt: now,
      );
      await questionRepo.create(question);

      final exam = Exam(
        id: 'exam-1',
        title: 'Mid Term',
        subjectId: 'subject-1',
        classId: 'class-1',
        durationMin: 30,
        windowOpen: now,
        windowClose: now.add(const Duration(days: 1)),
        passMark: 50,
        numberOfQuestions: 1,
        shuffleQuestions: false,
        shuffleOptions: false,
        navigationMode: NavigationMode.free,
        releasePolicy: ReleasePolicy.immediateWithCorrections,
        status: ExamStatus.draft,
        createdAt: now,
        updatedAt: now,
      );
      await examRepo.create(exam);
      await examRepo.setQuestions(exam.id, [
        const ExamQuestion(id: 'eq1', examId: 'exam-1', questionId: 'q1', order: 0),
      ]);

      await examRepo.publish(
        exam.copyWith(status: ExamStatus.scheduled),
        {'eq1': question},
      );

      // The bank question changes after publishing...
      await questionRepo.update(Question(
        id: 'q1',
        subjectId: 'subject-1',
        type: QuestionType.singleChoice,
        stem: 'EDITED stem',
        marks: 2,
        difficulty: Difficulty.easy,
        options: question.options,
        createdAt: now,
        updatedAt: now,
      ));

      // ...but the exam's frozen snapshot must not reflect the edit.
      final examQuestions = await examRepo.listExamQuestions('exam-1');
      expect(examQuestions.single.snapshot!.stem, 'Original stem');

      final liveQuestion = await questionRepo.findById('q1');
      expect(liveQuestion!.stem, 'EDITED stem');
    });
  });

  group('DriftAttemptRepository', () {
    test('rejects a second in-progress attempt for the same exam/student',
        () async {
      final attemptRepo = DriftAttemptRepository(db, deviceId: _deviceId);
      await _seedAcademic(db, now);
      await _seedStudentAndExam(db, now);

      final attempt = Attempt(
        id: 'attempt-1',
        examId: 'exam-1',
        studentId: 'student-1',
        status: AttemptStatus.inProgress,
        startedAt: now,
        deadlineAt: now.add(const Duration(minutes: 30)),
        extraTimeSec: 0,
        questionOrder: const ['eq1'],
        focusLossCount: 0,
        isPreview: false,
        reopenCount: 0,
      );
      await attemptRepo.create(attempt);

      final second = Attempt(
        id: 'attempt-2',
        examId: 'exam-1',
        studentId: 'student-1',
        status: AttemptStatus.inProgress,
        startedAt: now,
        deadlineAt: now.add(const Duration(minutes: 30)),
        extraTimeSec: 0,
        questionOrder: const ['eq1'],
        focusLossCount: 0,
        isPreview: false,
        reopenCount: 0,
      );
      await expectLater(
        attemptRepo.create(second),
        throwsA(isA<ConflictFailureException>()),
      );
    });

    test('upsertAnswer round-trips a fillIn response without confusing it for essay',
        () async {
      final attemptRepo = DriftAttemptRepository(db, deviceId: _deviceId);
      await _seedAcademic(db, now);
      await _seedStudentAndExam(db, now);
      await attemptRepo.create(Attempt(
        id: 'attempt-1',
        examId: 'exam-1',
        studentId: 'student-1',
        status: AttemptStatus.inProgress,
        startedAt: now,
        deadlineAt: now.add(const Duration(minutes: 30)),
        extraTimeSec: 0,
        questionOrder: const ['eq1'],
        focusLossCount: 0,
        isPreview: false,
        reopenCount: 0,
      ));

      await attemptRepo.upsertAnswer(Answer(
        id: 'ans1',
        attemptId: 'attempt-1',
        questionId: 'q1',
        questionType: QuestionType.fillIn,
        response: const FillInResponse('Yaounde'),
        isFlagged: false,
        savedAt: now,
      ));

      final loaded = await attemptRepo.findAnswer('attempt-1', 'q1');
      expect(loaded!.response, isA<FillInResponse>());
      expect((loaded.response as FillInResponse).text, 'Yaounde');

      // Upserting again (same attempt+question) replaces, never duplicates.
      await attemptRepo.upsertAnswer(Answer(
        id: 'ans1',
        attemptId: 'attempt-1',
        questionId: 'q1',
        questionType: QuestionType.fillIn,
        response: const FillInResponse('Douala'),
        isFlagged: true,
        savedAt: now.add(const Duration(seconds: 1)),
      ));
      final answers = await attemptRepo.listAnswers('attempt-1');
      expect(answers, hasLength(1));
      expect((answers.single.response as FillInResponse).text, 'Douala');
    });

    test('listExpiredInProgress only returns attempts past their deadline', () async {
      final attemptRepo = DriftAttemptRepository(db, deviceId: _deviceId);
      await _seedAcademic(db, now);
      await _seedStudentAndExam(db, now);
      await attemptRepo.create(Attempt(
        id: 'attempt-1',
        examId: 'exam-1',
        studentId: 'student-1',
        status: AttemptStatus.inProgress,
        startedAt: now,
        deadlineAt: now.add(const Duration(minutes: 30)),
        extraTimeSec: 0,
        questionOrder: const ['eq1'],
        focusLossCount: 0,
        isPreview: false,
        reopenCount: 0,
      ));

      expect(await attemptRepo.listExpiredInProgress(now), isEmpty);
      expect(
        await attemptRepo.listExpiredInProgress(now.add(const Duration(minutes: 31))),
        hasLength(1),
      );
    });
  });

  group('DriftStudentRepository', () {
    test('creates and finds a student account by exam number', () async {
      final repo = DriftStudentRepository(db, deviceId: _deviceId);
      await _seedAcademic(db, now);

      final account = StudentAccount(
        user: UserAccount(
          id: 'student-1',
          role: UserRole.student,
          username: 'LMN-F4A-7K3M',
          passwordHash: 'unused',
          fullName: 'Ada Lovelace',
          status: AccountStatus.active,
          failedLogins: 0,
          mustChangePassword: false,
          createdAt: now,
          updatedAt: now,
        ),
        profile: StudentProfile(
          userId: 'student-1',
          examNumber: 'LMN-F4A-7K3M',
          pinHash: 'hashed-pin',
          classId: 'class-1',
          createdAt: now,
          updatedAt: now,
        ),
      );
      await repo.create(account);

      final found = await repo.findByExamNumber('LMN-F4A-7K3M');
      expect(found, isNotNull);
      expect(found!.user.fullName, 'Ada Lovelace');
      expect(found.profile.classId, 'class-1');
    });
  });

  group('DriftAuditLogRepository', () {
    test('append-only log entries are readable afterwards', () async {
      await _seedAcademic(db, now);
      await _seedStudentAndExam(db, now);
      final repo = DriftAuditLogRepository(db);
      await repo.append(AuditLogEntry(
        id: 'log-1',
        actorId: 'student-1',
        action: 'attempt.force_submit',
        entity: 'attempt',
        entityId: 'attempt-1',
        before: const {'status': 'inProgress'},
        after: const {'status': 'adminSubmitted'},
        reason: 'Power cut in lab 2',
        at: now,
        deviceId: _deviceId,
      ));
      final rows = await repo.listForEntity('attempt', 'attempt-1');
      expect(rows, hasLength(1));
      expect(rows.single.action, 'attempt.force_submit');
      expect(rows.single.reason, 'Power cut in lab 2');
    });
  });
}

Future<void> _seedAcademic(AppDatabase db, DateTime now) async {
  await db.into(db.academicSessions).insert(AcademicSessionsCompanion.insert(
        id: 'session-1',
        name: '2025/2026',
        createdAt: now,
        updatedAt: now,
        originDeviceId: _deviceId,
      ));
  await db.into(db.schoolClasses).insert(SchoolClassesCompanion.insert(
        id: 'class-1',
        name: 'Form 4A',
        level: 'Form 4',
        sessionId: 'session-1',
        createdAt: now,
        updatedAt: now,
        originDeviceId: _deviceId,
      ));
  await db.into(db.subjects).insert(SubjectsCompanion.insert(
        id: 'subject-1',
        name: 'Mathematics',
        code: 'MATH',
        createdAt: now,
        updatedAt: now,
        originDeviceId: _deviceId,
      ));
}

Future<void> _seedStudentAndExam(AppDatabase db, DateTime now) async {
  await db.into(db.users).insert(UsersCompanion.insert(
        id: 'student-1',
        role: 'student',
        username: 'LMN-F4A-7K3M',
        passwordHash: 'unused',
        fullName: 'Ada Lovelace',
        createdAt: now,
        updatedAt: now,
        originDeviceId: _deviceId,
      ));
  await db.into(db.questions).insert(QuestionsCompanion.insert(
        id: 'q1',
        subjectId: 'subject-1',
        type: 'singleChoice',
        stem: '2 + 2 = ?',
        marks: 1,
        difficulty: 'easy',
        createdAt: now,
        updatedAt: now,
        originDeviceId: _deviceId,
      ));
  await db.into(db.exams).insert(ExamsCompanion.insert(
        id: 'exam-1',
        title: 'Mid Term',
        subjectId: 'subject-1',
        classId: 'class-1',
        durationMin: 30,
        windowOpen: now,
        windowClose: now.add(const Duration(days: 1)),
        passMark: 50,
        numberOfQuestions: 1,
        createdAt: now,
        updatedAt: now,
        originDeviceId: _deviceId,
      ));
  await db.into(db.examQuestions).insert(ExamQuestionsCompanion.insert(
        id: 'eq1',
        examId: 'exam-1',
        questionId: 'q1',
        sortOrder: 0,
        createdAt: now,
        updatedAt: now,
        originDeviceId: _deviceId,
      ));
}
