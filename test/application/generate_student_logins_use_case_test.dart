import 'package:flutter_test/flutter_test.dart';
import 'package:lumen/application/students/generate_student_logins_use_case.dart';
import 'package:lumen/core/failures.dart';
import 'package:lumen/domain/entities/academic.dart';
import 'package:lumen/domain/entities/school.dart';

import '../support/fake_clock.dart';
import '../support/test_container.dart';

void main() {
  late TestContainer c;
  late FakeClock clock;
  late GenerateStudentLoginsUseCase useCase;

  setUp(() async {
    c = TestContainer();
    clock = FakeClock(DateTime.utc(2026, 1, 1));
    useCase = GenerateStudentLoginsUseCase(
      studentRepository: c.studentRepository,
      academicRepository: c.academicRepository,
      passwordHasher: c.passwordHasher,
      idGenerator: c.idGenerator,
      clock: clock,
    );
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
  });
  tearDown(() => c.close());

  test('creates a single login with a generated exam number', () async {
    final result = await useCase.call(rows: const [
      StudentRowInput(fullName: 'Ada Lovelace', classId: 'class-1'),
    ]);

    expect(result.isOk, isTrue);
    final login = result.valueOrNull!.single;
    expect(login.account.profile.examNumber, startsWith('LMN-FORM-'));

    final found = await c.studentRepository.findByExamNumber(login.account.profile.examNumber);
    expect(found, isNotNull);
  });

  test('creates a bulk batch with distinct exam numbers', () async {
    final result = await useCase.call(rows: List.generate(
      10,
      (i) => StudentRowInput(fullName: 'Student $i', classId: 'class-1'),
    ));

    expect(result.isOk, isTrue);
    final examNumbers = result.valueOrNull!.map((l) => l.account.profile.examNumber).toSet();
    expect(examNumbers, hasLength(10));
  });

  test('rejects the whole batch if any row references an unknown class, creating nothing',
      () async {
    final result = await useCase.call(rows: const [
      StudentRowInput(fullName: 'Valid Student', classId: 'class-1'),
      StudentRowInput(fullName: 'Bad Student', classId: 'no-such-class'),
    ]);

    expect(result.failureOrNull, isA<ValidationFailure>());
    final accounts = await c.studentRepository.listByClass('class-1');
    expect(accounts, isEmpty, reason: 'no partial writes on a failed batch');
  });

  test('rejects an empty row list', () async {
    final result = await useCase.call(rows: const []);
    expect(result.failureOrNull, isA<ValidationFailure>());
  });
}
