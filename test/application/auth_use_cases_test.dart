import 'package:flutter_test/flutter_test.dart';
import 'package:lumen/application/auth/setup_super_admin_use_case.dart';
import 'package:lumen/application/auth/staff_login_use_case.dart';
import 'package:lumen/application/auth/student_login_use_case.dart';
import 'package:lumen/core/failures.dart';
import 'package:lumen/domain/entities/academic.dart';
import 'package:lumen/domain/entities/school.dart';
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
    clock = FakeClock(DateTime.utc(2026, 1, 1, 8));
  });
  tearDown(() => c.close());

  group('SetupSuperAdminUseCase', () {
    SetupSuperAdminUseCase useCase() => SetupSuperAdminUseCase(
          userRepository: c.userRepository,
          schoolRepository: c.schoolRepository,
          passwordHasher: c.passwordHasher,
          idGenerator: c.idGenerator,
          clock: clock,
        );

    test('creates the school and SuperAdmin on first run', () async {
      final result = await useCase().call(
        schoolName: 'Lumen Demo School',
        adminFullName: 'Ada Lovelace',
        adminUsername: 'admin',
        adminPassword: 'Str0ngPass!',
      );

      expect(result.isOk, isTrue);
      final school = await c.schoolRepository.getSchool();
      expect(school!.name, 'Lumen Demo School');
      final session = await c.schoolRepository.getActiveSession();
      expect(session, isNotNull);
    });

    test('refuses to run a second time', () async {
      await useCase().call(
        schoolName: 'School',
        adminFullName: 'Admin One',
        adminUsername: 'admin',
        adminPassword: 'Str0ngPass!',
      );
      final second = await useCase().call(
        schoolName: 'School',
        adminFullName: 'Admin Two',
        adminUsername: 'admin2',
        adminPassword: 'Str0ngPass!',
      );
      expect(second.failureOrNull, isA<ConflictFailure>());
    });

    test('rejects a weak password', () async {
      final result = await useCase().call(
        schoolName: 'School',
        adminFullName: 'Admin',
        adminUsername: 'admin',
        adminPassword: 'weak',
      );
      expect(result.failureOrNull, isA<ValidationFailure>());
    });
  });

  group('StaffLoginUseCase lockout (FR-AUTH-07)', () {
    StaffLoginUseCase useCase() => StaffLoginUseCase(
          userRepository: c.userRepository,
          passwordHasher: c.passwordHasher,
          clock: clock,
        );

    Future<void> seedTeacher() async {
      final hash = await c.passwordHasher.hash('CorrectPass1');
      await c.userRepository.insert(UserAccount(
        id: 'teacher-1',
        role: UserRole.teacher,
        username: 'tnguema',
        passwordHash: hash,
        fullName: 'Teacher Nguema',
        status: AccountStatus.active,
        failedLogins: 0,
        mustChangePassword: false,
        createdAt: clock.now(),
        updatedAt: clock.now(),
      ));
    }

    test('succeeds with the right password and resets failedLogins', () async {
      await seedTeacher();
      final result = await useCase().call(username: 'tnguema', password: 'CorrectPass1');
      expect(result.isOk, isTrue);
      expect(result.valueOrNull!.failedLogins, 0);
    });

    test('fails with a wrong password without revealing which field was wrong', () async {
      await seedTeacher();
      final result = await useCase().call(username: 'tnguema', password: 'wrong');
      expect(result.failureOrNull, isA<AuthFailure>());
      expect((result.failureOrNull as AuthFailure).message, 'Incorrect username or password');
    });

    test('an unknown username gives the exact same generic message', () async {
      final result = await useCase().call(username: 'nobody', password: 'whatever');
      expect((result.failureOrNull as AuthFailure).message, 'Incorrect username or password');
    });

    test('locks the account after 5 failed attempts, 10-minute window', () async {
      await seedTeacher();
      for (var i = 0; i < 5; i++) {
        await useCase().call(username: 'tnguema', password: 'wrong');
      }
      // Even the correct password is now rejected...
      final stillLocked = await useCase().call(username: 'tnguema', password: 'CorrectPass1');
      expect(stillLocked.failureOrNull, isA<AuthFailure>());
      expect((stillLocked.failureOrNull as AuthFailure).message, contains('locked'));

      // ...until the 10 minutes pass, after which it self-clears.
      clock.advance(const Duration(minutes: 10, seconds: 1));
      final afterWindow = await useCase().call(username: 'tnguema', password: 'CorrectPass1');
      expect(afterWindow.isOk, isTrue);
    });
  });

  group('StudentLoginUseCase (FR-AUTH-02)', () {
    StudentLoginUseCase useCase() => StudentLoginUseCase(
          studentRepository: c.studentRepository,
          userRepository: c.userRepository,
          clock: clock,
        );

    Future<void> seedStudent() async {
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
      final pinHash = await c.passwordHasher.hash('482910');
      await c.studentRepository.create(StudentAccount(
        user: UserAccount(
          id: 'student-1',
          role: UserRole.student,
          username: 'LMN-F4A-7K3M',
          passwordHash: 'unused-for-students',
          fullName: 'Student One',
          status: AccountStatus.active,
          failedLogins: 0,
          mustChangePassword: false,
          createdAt: clock.now(),
          updatedAt: clock.now(),
        ),
        profile: StudentProfile(
          userId: 'student-1',
          examNumber: 'LMN-F4A-7K3M',
          pinHash: pinHash,
          classId: 'class-1',
          createdAt: clock.now(),
          updatedAt: clock.now(),
        ),
      ));
    }

    test('logs in with just the exam number', () async {
      await seedStudent();
      final result = await useCase().call(examNumber: 'LMN-F4A-7K3M');
      expect(result.isOk, isTrue);
      expect(result.valueOrNull!.profile.classId, 'class-1');
    });

    test('rejects an unknown exam number', () async {
      await seedStudent();
      final result = await useCase().call(examNumber: 'LMN-F4A-9999');
      expect(result.failureOrNull, isA<AuthFailure>());
    });
  });
}
