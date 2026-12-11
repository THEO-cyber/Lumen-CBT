import 'package:lumen/application/auth/password_policy.dart';
import 'package:lumen/core/clock.dart';
import 'package:lumen/core/failures.dart';
import 'package:lumen/core/id_generator.dart';
import 'package:lumen/core/result.dart';
import 'package:lumen/core/security/credential_generator.dart';
import 'package:lumen/core/security/password_hasher.dart';
import 'package:lumen/domain/entities/user_account.dart';
import 'package:lumen/domain/enums.dart';
import 'package:lumen/domain/repositories/user_repository.dart';

/// A newly created teacher login plus its one-time-visible temporary
/// password - never stored or retrievable in plaintext again after this.
class GeneratedTeacherLogin {
  const GeneratedTeacherLogin({required this.account, required this.plainPassword});

  final UserAccount account;
  final String plainPassword;
}

/// FR-SA-03/FR-AUTH-09: a SuperAdmin creates a teacher account with a
/// system-generated temporary password; the teacher must change it at
/// first login ([UserAccount.mustChangePassword]).
class CreateTeacherUseCase {
  CreateTeacherUseCase({
    required UserRepository userRepository,
    required PasswordHasher passwordHasher,
    required IdGenerator idGenerator,
    required Clock clock,
    CredentialGenerator? credentialGenerator,
    this.passwordPolicy = const PasswordPolicy(),
  })  : _users = userRepository,
        _hasher = passwordHasher,
        _ids = idGenerator,
        _clock = clock,
        _credentials = credentialGenerator ?? CredentialGenerator();

  final UserRepository _users;
  final PasswordHasher _hasher;
  final IdGenerator _ids;
  final Clock _clock;
  final CredentialGenerator _credentials;
  final PasswordPolicy passwordPolicy;

  Future<Result<GeneratedTeacherLogin>> call({
    required String fullName,
    required String username,
  }) async {
    if (fullName.trim().isEmpty) {
      return const Result.err(
        ValidationFailure('Full name is required', fieldErrors: {'fullName': 'Required'}),
      );
    }
    final trimmedUsername = username.trim();
    if (trimmedUsername.isEmpty) {
      return const Result.err(
        ValidationFailure('Username is required', fieldErrors: {'username': 'Required'}),
      );
    }
    if (await _users.findByUsername(trimmedUsername) != null) {
      return const Result.err(ConflictFailure('That username is already taken'));
    }

    final now = _clock.now();
    final password = _credentials.generateTemporaryPassword();
    assert(passwordPolicy.isStrong(password));
    final account = UserAccount(
      id: _ids.generate(),
      role: UserRole.teacher,
      username: trimmedUsername,
      passwordHash: await _hasher.hash(password),
      fullName: fullName.trim(),
      status: AccountStatus.active,
      failedLogins: 0,
      mustChangePassword: true,
      createdAt: now,
      updatedAt: now,
    );
    await _users.insert(account);
    return Result.ok(GeneratedTeacherLogin(account: account, plainPassword: password));
  }
}
