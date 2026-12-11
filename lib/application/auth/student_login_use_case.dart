import 'package:lumen/application/auth/account_lockout_policy.dart';
import 'package:lumen/core/clock.dart';
import 'package:lumen/core/failures.dart';
import 'package:lumen/core/result.dart';
import 'package:lumen/domain/entities/student_account.dart';
import 'package:lumen/domain/repositories/student_repository.dart';
import 'package:lumen/domain/repositories/user_repository.dart';

/// FR-AUTH-02: a student authenticates with only the exam number a
/// Teacher or SuperAdmin generated for their current sitting - there is
/// no second factor, since the number itself is random, printed on a
/// slip, and rotated before every new exam (FR-AUTH-04). FR-AUTH-07
/// lockout still applies, for an account a SuperAdmin has locked.
class StudentLoginUseCase {
  StudentLoginUseCase({
    required StudentRepository studentRepository,
    required UserRepository userRepository,
    required Clock clock,
    AccountLockoutPolicy lockoutPolicy = const AccountLockoutPolicy(),
  })  : _students = studentRepository,
        _users = userRepository,
        _clock = clock,
        _lockout = lockoutPolicy;

  final StudentRepository _students;
  final UserRepository _users;
  final Clock _clock;
  final AccountLockoutPolicy _lockout;

  static const _genericFailure = AuthFailure('Exam number not recognized');

  Future<Result<StudentAccount>> call({required String examNumber}) async {
    final now = _clock.now();
    final account = await _students.findByExamNumber(examNumber.trim());
    if (account == null) return const Result.err(_genericFailure);

    final user = _lockout.clearExpiredLockout(account.user, now);
    if (_lockout.isLocked(user, now)) {
      return Result.err(AuthFailure(
        'Account locked until ${user.lockedUntil}. Ask the SuperAdmin to unlock it.',
      ));
    }

    final updated = _lockout.recordSuccess(user);
    await _users.update(updated);
    return Result.ok(StudentAccount(user: updated, profile: account.profile));
  }
}
