import 'package:flutter_test/flutter_test.dart';
import 'package:lumen/application/academic/create_teacher_use_case.dart';
import 'package:lumen/application/auth/password_policy.dart';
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

  CreateTeacherUseCase useCase() => CreateTeacherUseCase(
        userRepository: c.userRepository,
        passwordHasher: c.passwordHasher,
        idGenerator: c.idGenerator,
        clock: clock,
      );

  group('CreateTeacherUseCase', () {
    test('creates a teacher account with a strong one-time password that must be changed', () async {
      final result = await useCase().call(fullName: 'Grace Mballa', username: 'gmballa');

      expect(result.isOk, isTrue);
      final generated = result.valueOrNull!;
      expect(generated.account.role, UserRole.teacher);
      expect(generated.account.username, 'gmballa');
      expect(generated.account.mustChangePassword, isTrue);
      expect(const PasswordPolicy().isStrong(generated.plainPassword), isTrue);

      final stored = await c.userRepository.findByUsername('gmballa');
      expect(stored, isNotNull);
      expect(stored!.role, UserRole.teacher);
    });

    test('rejects a blank full name', () async {
      final result = await useCase().call(fullName: '  ', username: 'gmballa');
      expect(result.isErr, isTrue);
    });

    test('rejects a username that is already taken', () async {
      await useCase().call(fullName: 'Grace Mballa', username: 'gmballa');
      final result = await useCase().call(fullName: 'Another Teacher', username: 'gmballa');
      expect(result.isErr, isTrue);
    });
  });
}
