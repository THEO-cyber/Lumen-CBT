import 'package:equatable/equatable.dart';

import 'package:lumen/core/clock.dart';
import 'package:lumen/core/failures.dart';
import 'package:lumen/core/id_generator.dart';
import 'package:lumen/core/result.dart';
import 'package:lumen/core/security/credential_generator.dart';
import 'package:lumen/core/security/password_hasher.dart';
import 'package:lumen/domain/entities/student_account.dart';
import 'package:lumen/domain/entities/user_account.dart';
import 'package:lumen/domain/enums.dart';
import 'package:lumen/domain/repositories/academic_repository.dart';
import 'package:lumen/domain/repositories/student_repository.dart';

/// One row of input, whether typed by hand (single creation, FR-AUTH-03)
/// or parsed from a class-list CSV (bulk creation, same FR).
class StudentRowInput extends Equatable {
  const StudentRowInput({
    required this.fullName,
    required this.classId,
    this.gender,
    this.matricule,
  });

  final String fullName;
  final String classId;
  final String? gender;
  final String? matricule;

  @override
  List<Object?> get props => [fullName, classId, gender, matricule];
}

/// A newly created student login, ready to print on a slip (FR-AUTH-05).
class GeneratedStudentLogin {
  const GeneratedStudentLogin({required this.account});

  final StudentAccount account;
}

/// FR-AUTH-03/04: generates one or many student logins from a class list,
/// with the readable exam-number pattern in [CredentialGenerator].
/// Validates every row before creating any of them, so a bad row in a
/// big bulk import never leaves a half-created batch.
class GenerateStudentLoginsUseCase {
  GenerateStudentLoginsUseCase({
    required StudentRepository studentRepository,
    required AcademicRepository academicRepository,
    required PasswordHasher passwordHasher,
    required IdGenerator idGenerator,
    required Clock clock,
    CredentialGenerator? credentialGenerator,
    this.maxGenerationAttempts = 25,
  })  : _students = studentRepository,
        _academic = academicRepository,
        _hasher = passwordHasher,
        _ids = idGenerator,
        _clock = clock,
        _credentials = credentialGenerator ?? CredentialGenerator();

  final StudentRepository _students;
  final AcademicRepository _academic;
  final PasswordHasher _hasher;
  final IdGenerator _ids;
  final Clock _clock;
  final CredentialGenerator _credentials;
  final int maxGenerationAttempts;

  Future<Result<List<GeneratedStudentLogin>>> call({
    required List<StudentRowInput> rows,
    String schoolPrefix = 'LMN',
  }) async {
    if (rows.isEmpty) {
      return const Result.err(ValidationFailure('No student rows were provided'));
    }

    final fieldErrors = <String, String>{};
    final classNamesById = <String, String>{};
    for (var i = 0; i < rows.length; i++) {
      final row = rows[i];
      if (row.fullName.trim().isEmpty) {
        fieldErrors['row[$i].fullName'] = 'Name is required';
        continue;
      }
      if (!classNamesById.containsKey(row.classId)) {
        final schoolClass = await _academic.findClassById(row.classId);
        if (schoolClass == null) {
          fieldErrors['row[$i].classId'] = 'Class not found: ${row.classId}';
          continue;
        }
        classNamesById[row.classId] = schoolClass.name;
      }
    }
    if (fieldErrors.isNotEmpty) {
      return Result.err(ValidationFailure(
        '${fieldErrors.length} row(s) failed validation',
        fieldErrors: fieldErrors,
      ));
    }

    final created = <GeneratedStudentLogin>[];
    for (final row in rows) {
      final className = classNamesById[row.classId]!;
      final examNumber = await _generateUniqueExamNumber(className, schoolPrefix);
      if (examNumber == null) {
        return const Result.err(UnexpectedFailure(
          'Could not generate a unique exam number after several attempts; try again',
        ));
      }

      // Students authenticate with only the exam number, so passwordHash
      // and pinHash never need to be checked; both are set to the hash
      // of an unused random secret so nothing meaningful sits in a
      // security-relevant column.
      final unusedSecretHash = await _hasher.hash(_credentials.generateTemporaryPassword());
      final now = _clock.now();
      final userId = _ids.generate();

      final account = StudentAccount(
        user: UserAccount(
          id: userId,
          role: UserRole.student,
          username: examNumber,
          passwordHash: unusedSecretHash,
          fullName: row.fullName,
          status: AccountStatus.active,
          failedLogins: 0,
          mustChangePassword: false,
          createdAt: now,
          updatedAt: now,
        ),
        profile: StudentProfile(
          userId: userId,
          examNumber: examNumber,
          pinHash: unusedSecretHash,
          classId: row.classId,
          gender: row.gender,
          matricule: row.matricule,
          createdAt: now,
          updatedAt: now,
        ),
      );
      await _students.create(account);
      created.add(GeneratedStudentLogin(account: account));
    }
    return Result.ok(created);
  }

  Future<String?> _generateUniqueExamNumber(String className, String schoolPrefix) async {
    for (var attempt = 0; attempt < maxGenerationAttempts; attempt++) {
      final candidate = _credentials.generateExamNumber(
        className: className,
        schoolPrefix: schoolPrefix,
      );
      if (!await _students.examNumberExists(candidate)) return candidate;
    }
    return null;
  }
}
