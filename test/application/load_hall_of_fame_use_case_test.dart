import 'package:flutter_test/flutter_test.dart';
import 'package:lumen/application/gamification/load_hall_of_fame_use_case.dart';
import 'package:lumen/domain/entities/academic.dart';
import 'package:lumen/domain/entities/exam_result.dart';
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

    await seedStudent('s1');
    await seedStudent('s2');
    await seedStudent('s3');

    Future<void> seedResult(String id, String studentId, double score, {bool released = true}) =>
        c.resultRepository.create(ExamResult(
          id: id,
          studentId: studentId,
          score: score,
          maxScore: 100,
          grade: 'A',
          isPass: score >= 50,
          source: ResultSource.cbt,
          releasedAt: released ? clock.now() : null,
          timeUsedSec: 600,
          createdAt: clock.now(),
        ));

    await seedResult('r1', 's1', 90);
    await seedResult('r2', 's1', 70);
    await seedResult('r3', 's2', 95);
    await seedResult('r4', 's3', 10, released: false);
  });
  tearDown(() => c.close());

  LoadHallOfFameUseCase useCase() => LoadHallOfFameUseCase(
        studentRepository: c.studentRepository,
        resultRepository: c.resultRepository,
      );

  test('ranks by average percentage, excludes students with no released results', () async {
    final entries = await useCase().call(classId: 'class-1');
    expect(entries.map((e) => e.student.user.id), ['s2', 's1']);
    expect(entries[0].averagePercentage, closeTo(95, 1e-9));
    expect(entries[1].averagePercentage, closeTo(80, 1e-9));
    expect(entries[1].completedCount, 2);
  });

  test('minCompleted filters out students below the threshold', () async {
    final entries = await useCase().call(classId: 'class-1', minCompleted: 2);
    expect(entries.map((e) => e.student.user.id), ['s1']);
  });
}
