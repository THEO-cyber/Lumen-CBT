import 'package:flutter_test/flutter_test.dart';
import 'package:lumen/application/exams/assign_students_use_case.dart';
import 'package:lumen/application/exams/create_exam_use_case.dart';
import 'package:lumen/application/exams/publish_exam_use_case.dart';
import 'package:lumen/application/exams/refresh_exam_window_statuses_use_case.dart';
import 'package:lumen/core/failures.dart';
import 'package:lumen/domain/entities/academic.dart';
import 'package:lumen/domain/entities/exam.dart';
import 'package:lumen/domain/entities/question.dart';
import 'package:lumen/domain/entities/school.dart';
import 'package:lumen/domain/entities/user_account.dart';
import 'package:lumen/domain/enums.dart';

import '../support/fake_clock.dart';
import '../support/test_container.dart';

Exam _draftExam({
  required DateTime windowOpen,
  required DateTime windowClose,
  int numberOfQuestions = 0,
}) =>
    Exam(
      id: 'exam-1',
      title: 'Mid Term',
      subjectId: 'subject-1',
      classId: 'class-1',
      durationMin: 30,
      windowOpen: windowOpen,
      windowClose: windowClose,
      passMark: 50,
      numberOfQuestions: numberOfQuestions,
      shuffleQuestions: true,
      shuffleOptions: true,
      navigationMode: NavigationMode.free,
      releasePolicy: ReleasePolicy.immediateWithCorrections,
      status: ExamStatus.draft,
      createdAt: windowOpen,
      updatedAt: windowOpen,
    );

Question _question(String id, {double marks = 2}) => Question(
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
  });
  tearDown(() => c.close());

  group('CreateExamUseCase', () {
    CreateExamUseCase useCase() => CreateExamUseCase(
          examRepository: c.examRepository,
          questionRepository: c.questionRepository,
          idGenerator: c.idGenerator,
        );

    test('creates an exam with manually chosen questions, in order', () async {
      for (final id in ['q1', 'q2', 'q3']) {
        await c.questionRepository.create(_question(id));
      }
      final exam = _draftExam(
        windowOpen: clock.now(),
        windowClose: clock.now().add(const Duration(days: 1)),
      );

      final result = await useCase().call(draftExam: exam, questionIds: ['q3', 'q1', 'q2']);

      expect(result.isOk, isTrue);
      final examQuestions = await c.examRepository.listExamQuestions('exam-1');
      expect(examQuestions.map((e) => e.questionId).toList(), ['q3', 'q1', 'q2']);
    });

    test('draws N questions per criterion from the bank (FR-EX-06)', () async {
      for (var i = 0; i < 5; i++) {
        await c.questionRepository.create(_question('easy-$i'));
      }
      final exam = _draftExam(
        windowOpen: clock.now(),
        windowClose: clock.now().add(const Duration(days: 1)),
      );

      final result = await useCase().call(
        draftExam: exam,
        drawCriteria: const [DrawCriterion(difficulty: Difficulty.easy, count: 3)],
      );

      expect(result.isOk, isTrue);
      final examQuestions = await c.examRepository.listExamQuestions('exam-1');
      expect(examQuestions, hasLength(3));
    });

    test('fails validation when the bank cannot supply enough questions', () async {
      await c.questionRepository.create(_question('only-one'));
      final exam = _draftExam(
        windowOpen: clock.now(),
        windowClose: clock.now().add(const Duration(days: 1)),
      );

      final result = await useCase().call(
        draftExam: exam,
        drawCriteria: const [DrawCriterion(difficulty: Difficulty.easy, count: 5)],
      );

      expect(result.failureOrNull, isA<ValidationFailure>());
    });

    test('rejects a window that opens after it closes', () async {
      final exam = _draftExam(
        windowOpen: clock.now().add(const Duration(days: 1)),
        windowClose: clock.now(),
      );
      final result = await useCase().call(draftExam: exam, questionIds: const ['q1']);
      expect(result.failureOrNull, isA<ValidationFailure>());
    });
  });

  group('PublishExamUseCase', () {
    late CreateExamUseCase createExam;
    late PublishExamUseCase publishExam;

    setUp(() {
      createExam = CreateExamUseCase(
        examRepository: c.examRepository,
        questionRepository: c.questionRepository,
        idGenerator: c.idGenerator,
      );
      publishExam = PublishExamUseCase(
        examRepository: c.examRepository,
        questionRepository: c.questionRepository,
        clock: clock,
      );
    });

    test('freezes a snapshot, computes totalMarks, and moves to scheduled', () async {
      await c.questionRepository.create(_question('q1', marks: 3));
      await c.questionRepository.create(_question('q2', marks: 5));
      await createExam.call(
        draftExam: _draftExam(
          windowOpen: clock.now(),
          windowClose: clock.now().add(const Duration(days: 1)),
        ),
        questionIds: ['q1', 'q2'],
      );

      final result = await publishExam.call(examId: 'exam-1');

      expect(result.isOk, isTrue);
      expect(result.valueOrNull!.status, ExamStatus.scheduled);
      expect(result.valueOrNull!.totalMarks, 8);

      final examQuestions = await c.examRepository.listExamQuestions('exam-1');
      expect(examQuestions.every((eq) => eq.snapshot != null), isTrue);
    });

    test('refuses to publish an exam with no questions', () async {
      await c.examRepository.create(_draftExam(
        windowOpen: clock.now(),
        windowClose: clock.now().add(const Duration(days: 1)),
      ));
      final result = await publishExam.call(examId: 'exam-1');
      expect(result.failureOrNull, isA<ValidationFailure>());
    });

    test('refuses to publish an already-published exam', () async {
      await c.questionRepository.create(_question('q1'));
      await createExam.call(
        draftExam: _draftExam(
          windowOpen: clock.now(),
          windowClose: clock.now().add(const Duration(days: 1)),
        ),
        questionIds: ['q1'],
      );
      await publishExam.call(examId: 'exam-1');
      final second = await publishExam.call(examId: 'exam-1');
      expect(second.failureOrNull, isA<InvalidStateFailure>());
    });
  });

  group('AssignStudentsToExamUseCase', () {
    test('assigns students and they show up as assigned', () async {
      await c.examRepository.create(_draftExam(
        windowOpen: clock.now(),
        windowClose: clock.now().add(const Duration(days: 1)),
      ));
      for (final id in ['s1', 's2']) {
        await c.userRepository.insert(UserAccount(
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
        ));
      }
      final useCase = AssignStudentsToExamUseCase(examRepository: c.examRepository);

      final result = await useCase.call(examId: 'exam-1', studentIds: ['s1', 's2']);

      expect(result.isOk, isTrue);
      expect(await c.examRepository.isStudentAssigned('exam-1', 's1'), isTrue);
      expect(await c.examRepository.listAssignedExamIds('s1'), ['exam-1']);
    });
  });

  group('RefreshExamWindowStatusesUseCase', () {
    test('flips scheduled -> open -> closed as the clock advances', () async {
      await c.questionRepository.create(_question('q1'));
      final createExam = CreateExamUseCase(
        examRepository: c.examRepository,
        questionRepository: c.questionRepository,
        idGenerator: c.idGenerator,
      );
      final publishExam = PublishExamUseCase(
        examRepository: c.examRepository,
        questionRepository: c.questionRepository,
        clock: clock,
      );
      await createExam.call(
        draftExam: _draftExam(
          windowOpen: clock.now().add(const Duration(hours: 1)),
          windowClose: clock.now().add(const Duration(hours: 2)),
        ),
        questionIds: ['q1'],
      );
      await publishExam.call(examId: 'exam-1');

      final sweep = RefreshExamWindowStatusesUseCase(
        examRepository: c.examRepository,
        clock: clock,
      );

      expect(await sweep.call(), 0); // window hasn't opened yet

      clock.advance(const Duration(hours: 1, minutes: 1));
      expect(await sweep.call(), 1);
      expect((await c.examRepository.findById('exam-1'))!.status, ExamStatus.open);

      clock.advance(const Duration(hours: 1));
      expect(await sweep.call(), 1);
      expect((await c.examRepository.findById('exam-1'))!.status, ExamStatus.closed);
    });
  });
}
