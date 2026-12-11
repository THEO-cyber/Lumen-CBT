import 'package:lumen/application/auth/password_policy.dart';
import 'package:lumen/core/clock.dart';
import 'package:lumen/core/failures.dart';
import 'package:lumen/core/id_generator.dart';
import 'package:lumen/core/result.dart';
import 'package:lumen/core/security/password_hasher.dart';
import 'package:lumen/domain/entities/school.dart';
import 'package:lumen/domain/entities/user_account.dart';
import 'package:lumen/domain/enums.dart';
import 'package:lumen/domain/repositories/school_repository.dart';
import 'package:lumen/domain/repositories/user_repository.dart';

/// FR-AUTH-01: on first launch, a setup wizard creates the SuperAdmin and
/// the school profile together. Refuses to run a second time.
class SetupSuperAdminUseCase {
  SetupSuperAdminUseCase({
    required UserRepository userRepository,
    required SchoolRepository schoolRepository,
    required PasswordHasher passwordHasher,
    required IdGenerator idGenerator,
    required Clock clock,
    PasswordPolicy passwordPolicy = const PasswordPolicy(),
  })  : _users = userRepository,
        _schools = schoolRepository,
        _hasher = passwordHasher,
        _ids = idGenerator,
        _clock = clock,
        _passwordPolicy = passwordPolicy;

  final UserRepository _users;
  final SchoolRepository _schools;
  final PasswordHasher _hasher;
  final IdGenerator _ids;
  final Clock _clock;
  final PasswordPolicy _passwordPolicy;

  Future<Result<UserAccount>> call({
    required String schoolName,
    required String adminFullName,
    required String adminUsername,
    required String adminPassword,
    String locale = 'en',
    String gradeScaleId = 'gce-a-u',
    String? motto,
  }) async {
    if (await _users.anyUserExists()) {
      return const Result.err(
        ConflictFailure('Setup has already been completed on this installation'),
      );
    }
    final violations = _passwordPolicy.violations(adminPassword);
    if (violations.isNotEmpty) {
      return Result.err(ValidationFailure(
        'Password is not strong enough',
        fieldErrors: {'adminPassword': violations.join('; ')},
      ));
    }
    if (adminUsername.trim().isEmpty) {
      return const Result.err(ValidationFailure(
        'Username is required',
        fieldErrors: {'adminUsername': 'Required'},
      ));
    }

    final now = _clock.now();
    await _schools.saveSchool(School(
      id: _ids.generate(),
      name: schoolName,
      gradeScaleId: gradeScaleId,
      locale: locale,
      motto: motto,
      createdAt: now,
      updatedAt: now,
    ));
    await _schools.createSession(AcademicSession(
      id: _ids.generate(),
      name: _defaultSessionName(now),
      isActive: true,
      createdAt: now,
    ));

    final admin = UserAccount(
      id: _ids.generate(),
      role: UserRole.superAdmin,
      username: adminUsername.trim(),
      passwordHash: await _hasher.hash(adminPassword),
      fullName: adminFullName,
      status: AccountStatus.active,
      failedLogins: 0,
      mustChangePassword: false,
      createdAt: now,
      updatedAt: now,
    );
    await _users.insert(admin);
    return Result.ok(admin);
  }

  String _defaultSessionName(DateTime now) {
    // Academic sessions in Cameroon run September to July.
    final startYear = now.month >= 9 ? now.year : now.year - 1;
    return '$startYear/${startYear + 1}';
  }
}
