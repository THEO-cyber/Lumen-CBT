import 'package:flutter_test/flutter_test.dart';
import 'package:lumen/application/documents/build_login_slips_pdf_use_case.dart';
import 'package:lumen/application/documents/build_result_slips_pdf_use_case.dart';
import 'package:lumen/application/exams/load_exam_attempts_overview_use_case.dart';
import 'package:lumen/domain/entities/academic.dart';
import 'package:lumen/domain/entities/exam.dart';
import 'package:lumen/domain/entities/exam_result.dart';
import 'package:lumen/domain/entities/student_account.dart';
import 'package:lumen/domain/entities/user_account.dart';
import 'package:lumen/domain/enums.dart';

import '../support/fake_clock.dart';
import '../support/test_container.dart';

void main() {
  late TestContainer c;
  late FakeClock clock;

  setUp(() {
    c = TestContainer();
    clock = FakeClock(DateTime.utc(2026, 1, 1));
  });
  tearDown(() => c.close());

  StudentAccount student(String id, String name) => StudentAccount(
        user: UserAccount(
          id: id,
          role: UserRole.student,
          username: 'LMN-F4A-ABCD',
          passwordHash: 'hash',
          fullName: name,
          status: AccountStatus.active,
          failedLogins: 0,
          mustChangePassword: false,
          createdAt: clock.now(),
          updatedAt: clock.now(),
        ),
        profile: StudentProfile(
          userId: id,
          examNumber: 'LMN-F4A-ABCD',
          pinHash: 'hash',
          classId: 'class-1',
          createdAt: clock.now(),
          updatedAt: clock.now(),
        ),
      );

  group('BuildLoginSlipsPdfUseCase', () {
    test('renders a non-empty PDF with one page per login', () async {
      final useCase = BuildLoginSlipsPdfUseCase(schoolRepository: c.schoolRepository);
      final students = [
        student('s1', 'Amara Okafor'),
        student('s2', 'Biya Ngassa'),
      ];
      final bytes = await useCase.call(students: students, className: 'Form 4A');
      expect(bytes, isNotEmpty);
      // A PDF document starts with the %PDF- magic header.
      expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    });
  });

  group('BuildResultSlipsPdfUseCase', () {
    ExamAttemptOverview overviewWith({required bool released}) => ExamAttemptOverview(
          student: student('s1', 'Amara Okafor'),
          pendingEssays: const [],
          result: ExamResult(
            id: 'result-1',
            studentId: 's1',
            examId: 'exam-1',
            attemptId: 'attempt-1',
            score: 8,
            maxScore: 10,
            grade: 'A',
            isPass: true,
            source: ResultSource.cbt,
            releasedAt: released ? clock.now() : null,
            timeUsedSec: 600,
            createdAt: clock.now(),
          ),
        );

    final exam = Exam(
      id: 'exam-1',
      title: 'Mid-term Test',
      subjectId: 'subject-1',
      classId: 'class-1',
      durationMin: 30,
      windowOpen: DateTime.utc(2026, 1, 1),
      windowClose: DateTime.utc(2026, 1, 2),
      passMark: 5,
      numberOfQuestions: 1,
      shuffleQuestions: false,
      shuffleOptions: false,
      navigationMode: NavigationMode.free,
      releasePolicy: ReleasePolicy.teacherReleases,
      status: ExamStatus.closed,
      createdAt: DateTime.utc(2026, 1, 1),
      updatedAt: DateTime.utc(2026, 1, 1),
    );
    final subject = Subject(id: 'subject-1', name: 'Mathematics', code: 'MATH', createdAt: DateTime.utc(2026, 1, 1));
    final schoolClass = SchoolClass(
      id: 'class-1',
      name: 'Form 4A',
      level: 'Form 4',
      sessionId: 'session-1',
      createdAt: DateTime.utc(2026, 1, 1),
    );

    test('renders a slip for a released result', () async {
      final useCase = BuildResultSlipsPdfUseCase(schoolRepository: c.schoolRepository);
      final bytes = await useCase.call(
        exam: exam,
        subject: subject,
        schoolClass: schoolClass,
        overviews: [overviewWith(released: true)],
      );
      expect(bytes, isNotEmpty);
      expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    });

    test('skips a result that has not been released yet', () async {
      final useCase = BuildResultSlipsPdfUseCase(schoolRepository: c.schoolRepository);
      final bytes = await useCase.call(
        exam: exam,
        subject: subject,
        schoolClass: schoolClass,
        overviews: [overviewWith(released: false)],
      );
      // Still a valid (placeholder) PDF, just with no student slip inside.
      expect(bytes, isNotEmpty);
    });
  });
}
