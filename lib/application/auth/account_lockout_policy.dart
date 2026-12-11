import 'package:lumen/domain/entities/user_account.dart';
import 'package:lumen/domain/enums.dart';

/// FR-AUTH-07: 5 failed logins lock the account for 10 minutes; the
/// SuperAdmin can unlock instantly (via a direct [UserAccount.copyWith]
/// elsewhere, not through this policy).
class AccountLockoutPolicy {
  const AccountLockoutPolicy({
    this.maxFailedAttempts = 5,
    this.lockoutDuration = const Duration(minutes: 10),
  });

  final int maxFailedAttempts;
  final Duration lockoutDuration;

  UserAccount recordFailure(UserAccount user, DateTime now) {
    final failedLogins = user.failedLogins + 1;
    if (failedLogins >= maxFailedAttempts) {
      return user.copyWith(
        failedLogins: failedLogins,
        status: AccountStatus.locked,
        lockedUntil: now.add(lockoutDuration),
      );
    }
    return user.copyWith(failedLogins: failedLogins);
  }

  UserAccount recordSuccess(UserAccount user) => user.copyWith(
        failedLogins: 0,
        status: AccountStatus.active,
        clearLockedUntil: true,
      );

  bool isLocked(UserAccount user, DateTime now) => user.isLockedAt(now);

  /// A lockout whose 10 minutes have elapsed is lifted before the next
  /// attempt is evaluated, rather than requiring the SuperAdmin to act.
  UserAccount clearExpiredLockout(UserAccount user, DateTime now) {
    if (user.status == AccountStatus.locked && !user.isLockedAt(now)) {
      return user.copyWith(
        status: AccountStatus.active,
        failedLogins: 0,
        clearLockedUntil: true,
      );
    }
    return user;
  }
}
