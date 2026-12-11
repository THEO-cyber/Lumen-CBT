import 'package:flutter_test/flutter_test.dart';
import 'package:lumen/application/reports/load_school_statistics_use_case.dart';
import 'package:lumen/domain/entities/academic.dart';
import 'package:lumen/domain/entities/exam.dart';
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
    clock = FakeClock(DateTime.utc(2026, 1, 1));

    await c.schoolRepository.createSession(
      AcademicSession(id: 'session-1', name: '2025/2026', isActive: true, createdAt: clock.now()),
    );
    await c.academicRepository.createClass(SchoolClass(
      id: 'class-1',
      name: 'Form 4A',
      level: 'Form 4',
      sessionId: 'session-1',
      createdAt: clock.now(),
    ));
    await c.academicRepository.createClass(SchoolClass(
      id: 'class-2',
      name: 'Form 5B',
      level: 'Form 5',
      sessionId: 'session-1',
      createdAt: clock.now(),
    ));
    await c.academicRepository.createSubject(
      Subject(id: 'subject-math', name: 'Mathematics', code: 'MATH', createdAt: clock.now()),
    );
    await c.academicRepository.createSubject(
      Subject(id: 'subject-ict', name: 'ICT', code: 'ICT', createdAt: clock.now()),
    );

    await c.userRepository.insert(UserAccount(
      id: 'teacher-1',
      role: UserRole.teacher,
      username: 'tnjoya',
      passwordHash: 'hash',
      fullName: 'Teacher Njoya',
      status: AccountStatus.active,
      failedLogins: 0,
      mustChangePassword: false,
      createdAt: clock.now(),
      updatedAt: clock.now(),
    ));

    Future<void> seedStudent(String id, String classId) => c.studentRepository.create(StudentAccount(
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
            pinHash: 'hash',
            classId: classId,
            createdAt: clock.now(),
            updatedAt: clock.now(),
          ),
        ));

    await seedStudent('s1', 'class-1');
    await seedStudent('s2', 'class-1');
    await seedStudent('s3', 'class-2');

    await c.examRepository.create(Exam(
      id: 'exam-math',
      title: 'Math Mid-term',
      subjectId: 'subject-math',
      classId: 'class-1',
      durationMin: 30,
      windowOpen: clock.now(),
      windowClose: clock.now().add(const Duration(days: 1)),
      passMark: 50,
      numberOfQuestions: 1,
      shuffleQuestions: false,
      shuffleOptions: false,
      navigationMode: NavigationMode.free,
      releasePolicy: ReleasePolicy.teacherReleases,
      status: ExamStatus.closed,
      createdAt: clock.now(),
      updatedAt: clock.now(),
    ));
    await c.examRepository.create(Exam(
      id: 'exam-ict',
      title: 'ICT Quiz',
      subjectId: 'subject-ict',
      classId: 'class-2',
      durationMin: 30,
      windowOpen: clock.now(),
      windowClose: clock.now().add(const Duration(days: 1)),
      passMark: 50,
      numberOfQuestions: 1,
      shuffleQuestions: false,
      shuffleOptions: false,
      navigationMode: NavigationMode.free,
      releasePolicy: ReleasePolicy.teacherReleases,
      status: ExamStatus.closed,
      createdAt: clock.now(),
      updatedAt: clock.now(),
    ));

    Future<void> seedResult(String id, String studentId, String? examId, double score) =>
        c.resultRepository.create(ExamResult(
          id: id,
          studentId: studentId,
          examId: examId,
          score: score,
          maxScore: 100,
          grade: score >= 50 ? 'B' : 'F',
          isPass: score >= 50,
          source: examId == null ? ResultSource.upload : ResultSource.cbt,
          releasedAt: clock.now(),
          timeUsedSec: 600,
          createdAt: clock.now(),
        ));

    await seedResult('r1', 's1', 'exam-math', 90);
    await seedResult('r2', 's2', 'exam-math', 40);
    await seedResult('r3', 's3', 'exam-ict', 70);
  });
  tearDown(() => c.close());

  LoadSchoolStatisticsUseCase useCase() => LoadSchoolStatisticsUseCase(
        studentRepository: c.studentRepository,
        resultRepository: c.resultRepository,
        examRepository: c.examRepository,
        academicRepository: c.academicRepository,
        userRepository: c.userRepository,
      );

  test('school-wide: aggregates every student, exam and result', () async {
    final stats = await useCase().call();

    expect(stats.totalStudents, 3);
    expect(stats.totalTeachers, 1);
    expect(stats.totalClasses, 2);
    expect(stats.totalExams, 2);
    expect(stats.totalResults, 3);
    expect(stats.overallAveragePercentage, closeTo((90 + 40 + 70) / 3, 1e-9));
    expect(stats.overallPassRate, closeTo(2 / 3, 1e-9));

    final classA = stats.classBreakdown.firstWhere((c) => c.classId == 'class-1');
    expect(classA.studentCount, 2);
    expect(classA.resultCount, 2);
    expect(classA.averagePercentage, closeTo(65, 1e-9));

    final math = stats.subjectBreakdown.firstWhere((s) => s.subjectId == 'subject-math');
    expect(math.resultCount, 2);
    expect(math.averagePercentage, closeTo(65, 1e-9));

    expect(stats.topPerformers.first.studentId, 's1');
  });

  test('scoped to one subject: only that subject\'s exams and results count', () async {
    final stats = await useCase().call(allowedSubjectIds: {'subject-ict'});

    expect(stats.totalExams, 1);
    expect(stats.totalResults, 1);
    expect(stats.totalStudents, 1);
    expect(stats.overallAveragePercentage, closeTo(70, 1e-9));
    expect(stats.subjectBreakdown.single.subjectId, 'subject-ict');
  });
}
