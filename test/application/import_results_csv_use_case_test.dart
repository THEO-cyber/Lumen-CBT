import 'package:flutter_test/flutter_test.dart';
import 'package:lumen/application/results/import_results_csv_use_case.dart';
import 'package:lumen/application/students/generate_student_logins_use_case.dart';
import 'package:lumen/domain/entities/academic.dart';
import 'package:lumen/domain/entities/school.dart';
import 'package:lumen/domain/enums.dart';

import '../support/fake_clock.dart';
import '../support/test_container.dart';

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
    await c.academicRepository.createClass(SchoolClass(
      id: 'class-1',
      name: 'Form 4A',
      level: 'Form 4',
      sessionId: 'session-1',
      createdAt: clock.now(),
    ));
  });
  tearDown(() => c.close());

  ImportResultsCsvUseCase useCase() => ImportResultsCsvUseCase(
        studentRepository: c.studentRepository,
        resultRepository: c.resultRepository,
        schoolRepository: c.schoolRepository,
        idGenerator: c.idGenerator,
        clock: clock,
      );

  Future<GeneratedStudentLogin> createStudent(String name) async {
    final generated = await GenerateStudentLoginsUseCase(
      studentRepository: c.studentRepository,
      academicRepository: c.academicRepository,
      passwordHasher: c.passwordHasher,
      idGenerator: c.idGenerator,
      clock: clock,
    ).call(rows: [StudentRowInput(fullName: name, classId: 'class-1')]);
    return generated.valueOrNull!.single;
  }

  group('ImportResultsCsvUseCase', () {
    test('creates upload-sourced results, grading each against the max score', () async {
      final alice = await createStudent('Alice Mballa');
      final bob = await createStudent('Bob Fomum');
      final csv = [
        'examNumber,score,remark',
        '${alice.account.profile.examNumber},18,Excellent',
        '${bob.account.profile.examNumber},6,',
      ].join('\n');

      final result = await useCase().call(
        assessmentTitle: 'Mock Exam 1',
        maxScore: 20,
        csvContent: csv,
      );

      expect(result.isOk, isTrue, reason: result.failureOrNull?.message);
      final results = result.valueOrNull!;
      expect(results.length, 2);
      expect(results[0].score, 18);
      expect(results[0].source, ResultSource.upload);
      expect(results[0].isPass, isTrue);
      expect(results[0].remark, 'Mock Exam 1 - Excellent');
      expect(results[0].isReleased, isTrue);
      expect(results[1].score, 6);
      expect(results[1].isPass, isFalse);
      expect(results[1].remark, 'Mock Exam 1');

      final stored = await c.resultRepository.listForStudent(alice.account.user.id);
      expect(stored, hasLength(1));
    });

    test('rejects the whole batch when one row has an unknown exam number, creating nothing', () async {
      final alice = await createStudent('Alice Mballa');
      final csv = [
        'examNumber,score',
        '${alice.account.profile.examNumber},15',
        'LMN-F4A-ZZZZ,10',
      ].join('\n');

      final result = await useCase().call(assessmentTitle: 'Mock Exam 1', maxScore: 20, csvContent: csv);
      expect(result.isErr, isTrue);
      final stored = await c.resultRepository.listForStudent(alice.account.user.id);
      expect(stored, isEmpty);
    });

    test('rejects a score above the max score', () async {
      final alice = await createStudent('Alice Mballa');
      final csv = ['examNumber,score', '${alice.account.profile.examNumber},25'].join('\n');
      final result = await useCase().call(assessmentTitle: 'Mock Exam 1', maxScore: 20, csvContent: csv);
      expect(result.isErr, isTrue);
    });

    test('rejects a blank assessment title', () async {
      final result = await useCase().call(assessmentTitle: '  ', maxScore: 20, csvContent: 'examNumber,score');
      expect(result.isErr, isTrue);
    });

    test('rejects a CSV missing required header columns', () async {
      final result = await useCase().call(
        assessmentTitle: 'Mock Exam 1',
        maxScore: 20,
        csvContent: 'name,marks\nAlice,15',
      );
      expect(result.isErr, isTrue);
    });
  });
}
