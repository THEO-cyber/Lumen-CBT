import 'package:flutter_test/flutter_test.dart';
import 'package:lumen/application/auth/change_password_use_case.dart';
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
    await c.userRepository.insert(UserAccount(
      id: 'teacher-1',
      role: UserRole.teacher,
      username: 'gmballa',
      passwordHash: await c.passwordHasher.hash('Temp1234'),
      fullName: 'Grace Mballa',
      status: AccountStatus.active,
      failedLogins: 0,
      mustChangePassword: true,
      createdAt: clock.now(),
      updatedAt: clock.now(),
    ));
  });
  tearDown(() => c.close());

  ChangePasswordUseCase useCase() => ChangePasswordUseCase(
        userRepository: c.userRepository,
        passwordHasher: c.passwordHasher,
        clock: clock,
      );

  group('ChangePasswordUseCase', () {
    test('changes the password and clears mustChangePassword', () async {
      final result = await useCase().call(
        userId: 'teacher-1',
        currentPassword: 'Temp1234',
        newPassword: 'NewPass9',
      );

      expect(result.isOk, isTrue);
      expect(result.valueOrNull!.mustChangePassword, isFalse);

      final stored = await c.userRepository.findById('teacher-1');
      expect(await c.passwordHasher.verify('NewPass9', stored!.passwordHash), isTrue);
      expect(await c.passwordHasher.verify('Temp1234', stored.passwordHash), isFalse);
    });

    test('rejects an incorrect current password', () async {
      final result = await useCase().call(
        userId: 'teacher-1',
        currentPassword: 'WrongPass1',
        newPassword: 'NewPass9',
      );
      expect(result.isErr, isTrue);

      final stored = await c.userRepository.findById('teacher-1');
      expect(stored!.mustChangePassword, isTrue);
    });

    test('rejects a new password that fails the strength policy', () async {
      final result = await useCase().call(
        userId: 'teacher-1',
        currentPassword: 'Temp1234',
        newPassword: 'short',
      );
      expect(result.isErr, isTrue);
    });

    test('rejects a new password identical to the current one', () async {
      final result = await useCase().call(
        userId: 'teacher-1',
        currentPassword: 'Temp1234',
        newPassword: 'Temp1234',
      );
      expect(result.isErr, isTrue);
    });

    test('fails for an unknown user id', () async {
      final result = await useCase().call(
        userId: 'nope',
        currentPassword: 'Temp1234',
        newPassword: 'NewPass9',
      );
      expect(result.isErr, isTrue);
    });
  });
}
