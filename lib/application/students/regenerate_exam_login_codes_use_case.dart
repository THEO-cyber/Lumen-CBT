import 'package:lumen/core/clock.dart';
import 'package:lumen/core/failures.dart';
import 'package:lumen/core/result.dart';
import 'package:lumen/core/security/credential_generator.dart';
import 'package:lumen/domain/entities/student_account.dart';
import 'package:lumen/domain/repositories/academic_repository.dart';
import 'package:lumen/domain/repositories/student_repository.dart';

/// A student's freshly regenerated exam number, ready to print on a slip.
class RegeneratedLogin {
  const RegeneratedLogin({required this.account});

  final StudentAccount account;
}

/// FR-AUTH-04: issues a brand-new exam number to each given student,
/// invalidating whatever number they used before - so a new sitting
/// always needs a fresh code from a Teacher or SuperAdmin. Used both for
/// one student (a lost-code replacement) and for every student assigned
/// to an exam at once (a new login-codes round for that sitting).
///
/// Generates every candidate number before writing any of them, so a
/// rare exhausted-attempts failure never leaves a partially regenerated
/// batch.
class RegenerateExamLoginCodesUseCase {
  RegenerateExamLoginCodesUseCase({
    required StudentRepository studentRepository,
    required AcademicRepository academicRepository,
    required Clock clock,
    CredentialGenerator? credentialGenerator,
    this.maxGenerationAttempts = 25,
  })  : _students = studentRepository,
        _academic = academicRepository,
        _clock = clock,
        _credentials = credentialGenerator ?? CredentialGenerator();

  final StudentRepository _students;
  final AcademicRepository _academic;
  final Clock _clock;
  final CredentialGenerator _credentials;
  final int maxGenerationAttempts;

  Future<Result<List<RegeneratedLogin>>> call({
    required List<String> studentIds,
    String schoolPrefix = 'LMN',
  }) async {
    if (studentIds.isEmpty) {
      return const Result.err(ValidationFailure('No students to generate codes for'));
    }

    final accounts = <StudentAccount>[];
    for (final id in studentIds) {
      final account = await _students.findByUserId(id);
      if (account == null) {
        return Result.err(NotFoundFailure('Student not found: $id'));
      }
      accounts.add(account);
    }

    final classNames = <String, String>{};
    final reservedThisBatch = <String>{};
    final regenerated = <RegeneratedLogin>[];
    for (final account in accounts) {
      final classId = account.profile.classId;
      final className = classNames[classId] ??=
          (await _academic.findClassById(classId))?.name ?? 'GEN';

      String? candidate;
      for (var attempt = 0; attempt < maxGenerationAttempts; attempt++) {
        final tryNumber = _credentials.generateExamNumber(
          className: className,
          schoolPrefix: schoolPrefix,
        );
        if (reservedThisBatch.contains(tryNumber)) continue;
        if (await _students.examNumberExists(tryNumber)) continue;
        candidate = tryNumber;
        break;
      }
      if (candidate == null) {
        return const Result.err(UnexpectedFailure(
          'Could not generate a unique exam number after several attempts; try again',
        ));
      }

      reservedThisBatch.add(candidate);
      final newProfile = account.profile.copyWith(examNumber: candidate, updatedAt: _clock.now());
      regenerated.add(RegeneratedLogin(account: StudentAccount(user: account.user, profile: newProfile)));
    }

    for (final login in regenerated) {
      await _students.updateProfile(login.account.profile);
    }
    return Result.ok(regenerated);
  }
}
