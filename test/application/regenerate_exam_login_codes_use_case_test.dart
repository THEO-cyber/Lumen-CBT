import 'package:flutter_test/flutter_test.dart';
import 'package:lumen/application/students/generate_student_logins_use_case.dart';
import 'package:lumen/application/students/regenerate_exam_login_codes_use_case.dart';
import 'package:lumen/core/failures.dart';
import 'package:lumen/domain/entities/academic.dart';
import 'package:lumen/domain/entities/school.dart';

import '../support/fake_clock.dart';
import '../support/test_container.dart';

void main() {
  late TestContainer c;
  late FakeClock clock;
  late RegenerateExamLoginCodesUseCase useCase;

  setUp(() async {
    c = TestContainer();
    clock = FakeClock(DateTime.utc(2026, 1, 1));
    useCase = RegenerateExamLoginCodesUseCase(
      studentRepository: c.studentRepository,
      academicRepository: c.academicRepository,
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

  Future<List<String>> seedStudents(int count) async {
    final result = await GenerateStudentLoginsUseCase(
      studentRepository: c.studentRepository,
      academicRepository: c.academicRepository,
      passwordHasher: c.passwordHasher,
      idGenerator: c.idGenerator,
      clock: clock,
    ).call(rows: List.generate(count, (i) => StudentRowInput(fullName: 'Student $i', classId: 'class-1')));
    return result.valueOrNull!.map((g) => g.account.user.id).toList();
  }

  test('issues a new exam number that replaces the old one', () async {
    final ids = await seedStudents(1);
    final before = await c.studentRepository.findByUserId(ids.single);
    final oldNumber = before!.profile.examNumber;

    final result = await useCase.call(studentIds: ids);
    expect(result.isOk, isTrue);
    final newNumber = result.valueOrNull!.single.account.profile.examNumber;
    expect(newNumber, isNot(equals(oldNumber)));

    // The old number no longer resolves to anything.
    expect(await c.studentRepository.findByExamNumber(oldNumber), isNull);
    final after = await c.studentRepository.findByExamNumber(newNumber);
    expect(after!.user.id, ids.single);
  });

  test('regenerates a whole batch with mutually distinct numbers', () async {
    final ids = await seedStudents(10);
    final result = await useCase.call(studentIds: ids);
    expect(result.isOk, isTrue);
    final numbers = result.valueOrNull!.map((l) => l.account.profile.examNumber).toSet();
    expect(numbers, hasLength(10));
  });

  test('rejects an empty student list', () async {
    final result = await useCase.call(studentIds: const []);
    expect(result.failureOrNull, isA<ValidationFailure>());
  });

  test('rejects an unknown student id, writing nothing', () async {
    final ids = await seedStudents(1);
    final before = (await c.studentRepository.findByUserId(ids.single))!.profile.examNumber;

    final result = await useCase.call(studentIds: [...ids, 'no-such-student']);
    expect(result.failureOrNull, isA<NotFoundFailure>());

    // The known student's number is untouched by the failed batch.
    final after = await c.studentRepository.findByUserId(ids.single);
    expect(after!.profile.examNumber, before);
  });
}
