import 'package:lumen/application/auth/password_policy.dart';
import 'package:lumen/core/clock.dart';
import 'package:lumen/core/failures.dart';
import 'package:lumen/core/result.dart';
import 'package:lumen/core/security/password_hasher.dart';
import 'package:lumen/domain/entities/user_account.dart';
import 'package:lumen/domain/repositories/user_repository.dart';

/// FR-AUTH-09: lets a SuperAdmin or Teacher change their own password,
/// either voluntarily (from their account menu) or because
/// [UserAccount.mustChangePassword] forced the flow right after login.
/// Either way this is the only place a password is ever updated after
/// account creation, so it is also what clears that flag.
class ChangePasswordUseCase {
  ChangePasswordUseCase({
    required UserRepository userRepository,
    required PasswordHasher passwordHasher,
    required Clock clock,
    this.passwordPolicy = const PasswordPolicy(),
  })  : _users = userRepository,
        _hasher = passwordHasher,
        _clock = clock;

  final UserRepository _users;
  final PasswordHasher _hasher;
  final Clock _clock;
  final PasswordPolicy passwordPolicy;

  Future<Result<UserAccount>> call({
    required String userId,
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = await _users.findById(userId);
    if (user == null) {
      return const Result.err(NotFoundFailure('Account not found'));
    }

    final currentIsValid = await _hasher.verify(currentPassword, user.passwordHash);
    if (!currentIsValid) {
      return const Result.err(AuthFailure('Current password is incorrect'));
    }

    final violations = passwordPolicy.violations(newPassword);
    if (violations.isNotEmpty) {
      return Result.err(
        ValidationFailure('Password does not meet requirements',
            fieldErrors: {'newPassword': violations.join('; ')}),
      );
    }

    if (newPassword == currentPassword) {
      return const Result.err(
        ValidationFailure('New password must be different from the current one',
            fieldErrors: {'newPassword': 'Choose a different password'}),
      );
    }

    final updated = user.copyWith(
      passwordHash: await _hasher.hash(newPassword),
      mustChangePassword: false,
      updatedAt: _clock.now(),
    );
    await _users.update(updated);
    return Result.ok(updated);
  }
}
