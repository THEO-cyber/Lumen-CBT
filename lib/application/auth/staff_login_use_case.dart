import 'package:lumen/application/auth/account_lockout_policy.dart';
import 'package:lumen/core/clock.dart';
import 'package:lumen/core/failures.dart';
import 'package:lumen/core/result.dart';
import 'package:lumen/core/security/password_hasher.dart';
import 'package:lumen/domain/entities/user_account.dart';
import 'package:lumen/domain/repositories/user_repository.dart';

/// FR-AUTH-02 (username/password) + FR-AUTH-07 (lockout) for SuperAdmin
/// and Teacher accounts.
class StaffLoginUseCase {
  StaffLoginUseCase({
    required UserRepository userRepository,
    required PasswordHasher passwordHasher,
    required Clock clock,
    AccountLockoutPolicy lockoutPolicy = const AccountLockoutPolicy(),
  })  : _users = userRepository,
        _hasher = passwordHasher,
        _clock = clock,
        _lockout = lockoutPolicy;

  final UserRepository _users;
  final PasswordHasher _hasher;
  final Clock _clock;
  final AccountLockoutPolicy _lockout;

  static const _genericFailure = AuthFailure('Incorrect username or password');

  Future<Result<UserAccount>> call({
    required String username,
    required String password,
  }) async {
    final now = _clock.now();
    var user = await _users.findByUsername(username.trim());
    if (user == null) return const Result.err(_genericFailure);

    user = _lockout.clearExpiredLockout(user, now);
    if (_lockout.isLocked(user, now)) {
      return Result.err(AuthFailure(
        'Account locked until ${user.lockedUntil}. Ask the SuperAdmin to unlock it.',
      ));
    }

    final isValid = await _hasher.verify(password, user.passwordHash);
    if (!isValid) {
      await _users.update(_lockout.recordFailure(user, now));
      return const Result.err(_genericFailure);
    }

    final updated = _lockout.recordSuccess(user);
    await _users.update(updated);
    return Result.ok(updated);
  }
}
