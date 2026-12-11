import 'package:flutter_test/flutter_test.dart';
import 'package:lumen/application/academic/assign_teacher_subject_use_case.dart';
import 'package:lumen/application/academic/create_class_use_case.dart';
import 'package:lumen/application/academic/create_subject_use_case.dart';
import 'package:lumen/application/academic/create_topic_use_case.dart';
import 'package:lumen/application/questions/create_question_use_case.dart';
import 'package:lumen/application/questions/update_question_use_case.dart';
import 'package:lumen/application/students/generate_student_logins_use_case.dart';
import 'package:lumen/application/students/parse_student_csv_use_case.dart';
import 'package:lumen/core/failures.dart';
import 'package:lumen/domain/entities/academic.dart';
import 'package:lumen/domain/entities/answer_key.dart';
import 'package:lumen/domain/entities/question.dart';
import 'package:lumen/domain/entities/school.dart';
import 'package:lumen/domain/entities/user_account.dart';
import 'package:lumen/domain/enums.dart';

import '../support/fake_clock.dart';
import '../support/test_container.dart';

Question _question({
  required String id,
  QuestionType type = QuestionType.singleChoice,
  double marks = 5,
  List<QuestionOption> options = const [],
  AnswerKey? answerKey,
}) =>
    Question(
      id: id,
      subjectId: 'subject-1',
      type: type,
      stem: 'Stem $id',
      marks: marks,
      difficulty: Difficulty.easy,
      answerKey: answerKey,
      options: options,
      createdAt: DateTime.utc(2026, 1, 1),
      updatedAt: DateTime.utc(2026, 1, 1),
    );

List<QuestionOption> _options(String qId, List<bool> correctness) => [
      for (var i = 0; i < correctness.length; i++)
        QuestionOption(
          id: '$qId-$i',
          questionId: qId,
          label: String.fromCharCode(65 + i),
          text: 'Option $i',
          isCorrect: correctness[i],
          order: i,
        ),
    ];

void main() {
  late TestContainer c;
  late FakeClock clock;

  setUp(() async {
    c = TestContainer();
    clock = FakeClock(DateTime.utc(2026, 1, 1));
    await c.schoolRepository.createSession(AcademicSession(
      id: 'session-1',
      name: '2025/2026',
      isActive: true,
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

  group('CreateClassUseCase', () {
    CreateClassUseCase useCase() => CreateClassUseCase(
          academicRepository: c.academicRepository,
          schoolRepository: c.schoolRepository,
        );

    test('creates a class within an existing session', () async {
      final result = await useCase().call(
        schoolClass: SchoolClass(
          id: 'class-1',
          name: 'Form 4A',
          level: 'Form 4',
          sessionId: 'session-1',
          createdAt: clock.now(),
        ),
      );

      expect(result.isOk, isTrue);
      expect(await c.academicRepository.findClassById('class-1'), isNotNull);
    });

    test('rejects an empty name', () async {
      final result = await useCase().call(
        schoolClass: SchoolClass(
          id: 'class-1',
          name: '  ',
          level: 'Form 4',
          sessionId: 'session-1',
          createdAt: clock.now(),
        ),
      );
      expect(result.failureOrNull, isA<ValidationFailure>());
    });

    test('rejects an unknown session', () async {
      final result = await useCase().call(
        schoolClass: SchoolClass(
          id: 'class-1',
          name: 'Form 4A',
          level: 'Form 4',
          sessionId: 'no-such-session',
          createdAt: clock.now(),
        ),
      );
      expect(result.failureOrNull, isA<ValidationFailure>());
    });
  });

  group('CreateSubjectUseCase', () {
    CreateSubjectUseCase useCase() => CreateSubjectUseCase(academicRepository: c.academicRepository);

    test('creates a subject', () async {
      final result = await useCase().call(
        subject: Subject(id: 'subject-2', name: 'Physics', code: 'PHY', createdAt: clock.now()),
      );
      expect(result.isOk, isTrue);
    });

    test('rejects a duplicate subject code, case-insensitively', () async {
      final result = await useCase().call(
        subject: Subject(id: 'subject-2', name: 'Maths Again', code: 'math', createdAt: clock.now()),
      );
      expect(result.failureOrNull, isA<ConflictFailure>());
    });

    test('rejects an empty code', () async {
      final result = await useCase().call(
        subject: Subject(id: 'subject-2', name: 'Physics', code: ' ', createdAt: clock.now()),
      );
      expect(result.failureOrNull, isA<ValidationFailure>());
    });
  });

  group('CreateTopicUseCase', () {
    CreateTopicUseCase useCase() => CreateTopicUseCase(academicRepository: c.academicRepository);

    test('creates a topic under an existing subject', () async {
      final result =
          await useCase().call(topic: const Topic(id: 'topic-1', subjectId: 'subject-1', name: 'Algebra'));
      expect(result.isOk, isTrue);
    });

    test('rejects an unknown subject', () async {
      final result =
          await useCase().call(topic: const Topic(id: 'topic-1', subjectId: 'no-such-subject', name: 'Algebra'));
      expect(result.failureOrNull, isA<NotFoundFailure>());
    });
  });

  group('AssignTeacherSubjectUseCase', () {
    AssignTeacherSubjectUseCase useCase() => AssignTeacherSubjectUseCase(
          academicRepository: c.academicRepository,
          userRepository: c.userRepository,
        );

    setUp(() async {
      await c.academicRepository.createClass(SchoolClass(
        id: 'class-1',
        name: 'Form 4A',
        level: 'Form 4',
        sessionId: 'session-1',
        createdAt: clock.now(),
      ));
      await c.userRepository.insert(UserAccount(
        id: 'teacher-1',
        role: UserRole.teacher,
        username: 'teacher-1',
        passwordHash: 'unused',
        fullName: 'Teacher One',
        status: AccountStatus.active,
        failedLogins: 0,
        mustChangePassword: false,
        createdAt: clock.now(),
        updatedAt: clock.now(),
      ));
    });

    test('assigns a teacher to a subject within a class', () async {
      final result = await useCase().call(
        link: const TeacherSubject(id: 'link-1', teacherId: 'teacher-1', subjectId: 'subject-1', classId: 'class-1'),
      );
      expect(result.isOk, isTrue);
      expect(await c.academicRepository.listTeacherSubjects('teacher-1'), hasLength(1));
    });

    test('rejects a non-teacher actor', () async {
      await c.userRepository.insert(UserAccount(
        id: 'student-9',
        role: UserRole.student,
        username: 'student-9',
        passwordHash: 'unused',
        fullName: 'Student Nine',
        status: AccountStatus.active,
        failedLogins: 0,
        mustChangePassword: false,
        createdAt: clock.now(),
        updatedAt: clock.now(),
      ));
      final result = await useCase().call(
        link: const TeacherSubject(id: 'link-1', teacherId: 'student-9', subjectId: 'subject-1', classId: 'class-1'),
      );
      expect(result.failureOrNull, isA<ValidationFailure>());
    });

    test('rejects an unknown class', () async {
      final result = await useCase().call(
        link: const TeacherSubject(
            id: 'link-1', teacherId: 'teacher-1', subjectId: 'subject-1', classId: 'no-such-class'),
      );
      expect(result.failureOrNull, isA<NotFoundFailure>());
    });
  });

  group('CreateQuestionUseCase / UpdateQuestionUseCase', () {
    CreateQuestionUseCase createUseCase() =>
        CreateQuestionUseCase(questionRepository: c.questionRepository);
    UpdateQuestionUseCase updateUseCase() =>
        UpdateQuestionUseCase(questionRepository: c.questionRepository);

    test('creates a valid singleChoice question', () async {
      final result = await createUseCase().call(
        question: _question(id: 'q1', options: _options('q1', [true, false, false])),
      );
      expect(result.isOk, isTrue);
    });

    test('rejects a singleChoice question with two correct options', () async {
      final result = await createUseCase().call(
        question: _question(id: 'q1', options: _options('q1', [true, true, false])),
      );
      expect(result.failureOrNull, isA<ValidationFailure>());
    });

    test('rejects a trueFalse question without exactly two options', () async {
      final result = await createUseCase().call(
        question: _question(
          id: 'q1',
          type: QuestionType.trueFalse,
          options: _options('q1', [true, false, false]),
        ),
      );
      expect(result.failureOrNull, isA<ValidationFailure>());
    });

    test('rejects a multiSelect question with no correct options', () async {
      final result = await createUseCase().call(
        question: _question(
          id: 'q1',
          type: QuestionType.multiSelect,
          options: _options('q1', [false, false, false]),
        ),
      );
      expect(result.failureOrNull, isA<ValidationFailure>());
    });

    test('creates a valid fillIn question with an answer key', () async {
      final result = await createUseCase().call(
        question: _question(
          id: 'q1',
          type: QuestionType.fillIn,
          answerKey: const FillInAnswerKey(['paris']),
        ),
      );
      expect(result.isOk, isTrue);
    });

    test('rejects a fillIn question with no accepted answers', () async {
      final result = await createUseCase().call(
        question: _question(id: 'q1', type: QuestionType.fillIn),
      );
      expect(result.failureOrNull, isA<ValidationFailure>());
    });

    test('rejects a numeric question with no answer key', () async {
      final result = await createUseCase().call(
        question: _question(id: 'q1', type: QuestionType.numeric),
      );
      expect(result.failureOrNull, isA<ValidationFailure>());
    });

    test('rejects a matching question with an empty answer key', () async {
      final result = await createUseCase().call(
        question: _question(
          id: 'q1',
          type: QuestionType.matching,
          answerKey: const MatchingAnswerKey({}),
        ),
      );
      expect(result.failureOrNull, isA<ValidationFailure>());
    });

    test('creates a valid essay question without any answer key', () async {
      final result = await createUseCase().call(
        question: _question(id: 'q1', type: QuestionType.essay),
      );
      expect(result.isOk, isTrue);
    });

    test('updates an existing question', () async {
      await createUseCase().call(
        question: _question(id: 'q1', options: _options('q1', [true, false])),
      );
      final updated = _question(id: 'q1', marks: 9, options: _options('q1', [true, false]));

      final result = await updateUseCase().call(question: updated);

      expect(result.isOk, isTrue);
      expect((await c.questionRepository.findById('q1'))!.marks, 9);
    });

    test('refuses to update a question that does not exist', () async {
      final result = await updateUseCase().call(
        question: _question(id: 'no-such-question', options: _options('q1', [true, false])),
      );
      expect(result.failureOrNull, isA<NotFoundFailure>());
    });
  });

  group('ParseStudentCsvUseCase', () {
    ParseStudentCsvUseCase useCase() => ParseStudentCsvUseCase(academicRepository: c.academicRepository);

    setUp(() async {
      await c.academicRepository.createClass(SchoolClass(
        id: 'class-1',
        name: 'Form 4A',
        level: 'Form 4',
        sessionId: 'session-1',
        createdAt: clock.now(),
      ));
    });

    test('parses valid rows, resolving class names to ids', () async {
      const csv = 'fullName,className,gender,matricule\n'
          'Ada Lovelace,Form 4A,F,MAT001\n'
          'Alan Turing,Form 4A,M,\n';

      final result = await useCase().call(csvContent: csv);

      expect(result.isOk, isTrue);
      final rows = result.valueOrNull!;
      expect(rows, hasLength(2));
      expect(rows[0], const StudentRowInput(
        fullName: 'Ada Lovelace',
        classId: 'class-1',
        gender: 'F',
        matricule: 'MAT001',
      ));
      expect(rows[1].matricule, isNull);
    });

    test('handles CRLF line endings and trailing blank lines', () async {
      const csv = 'fullName,className\r\nAda Lovelace,Form 4A\r\n\r\n';
      final result = await useCase().call(csvContent: csv);
      expect(result.isOk, isTrue);
      expect(result.valueOrNull, hasLength(1));
    });

    test('rejects a CSV missing the required header columns', () async {
      const csv = 'name,class\nAda,Form 4A\n';
      final result = await useCase().call(csvContent: csv);
      expect(result.failureOrNull, isA<ValidationFailure>());
    });

    test('reports a row with an unknown class without parsing any rows', () async {
      const csv = 'fullName,className\n'
          'Ada Lovelace,Form 4A\n'
          'Bad Row,No Such Class\n';

      final result = await useCase().call(csvContent: csv);

      final failure = result.failureOrNull;
      expect(failure, isA<ValidationFailure>());
      expect((failure as ValidationFailure).fieldErrors, containsPair('row 3', contains('No Such Class')));
    });

    test('rejects an empty file', () async {
      final result = await useCase().call(csvContent: '');
      expect(result.failureOrNull, isA<ValidationFailure>());
    });
  });
}
