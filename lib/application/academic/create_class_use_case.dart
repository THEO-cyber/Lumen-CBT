import 'package:lumen/core/failures.dart';
import 'package:lumen/core/result.dart';
import 'package:lumen/domain/entities/academic.dart';
import 'package:lumen/domain/repositories/academic_repository.dart';
import 'package:lumen/domain/repositories/school_repository.dart';

/// FR-SA-02: creates a class/form within an existing academic session.
class CreateClassUseCase {
  CreateClassUseCase({
    required AcademicRepository academicRepository,
    required SchoolRepository schoolRepository,
  })  : _academic = academicRepository,
        _schools = schoolRepository;

  final AcademicRepository _academic;
  final SchoolRepository _schools;

  Future<Result<SchoolClass>> call({required SchoolClass schoolClass}) async {
    if (schoolClass.name.trim().isEmpty) {
      return const Result.err(ValidationFailure('Class name cannot be empty'));
    }
    if (schoolClass.level.trim().isEmpty) {
      return const Result.err(ValidationFailure('Class level cannot be empty'));
    }
    final sessions = await _schools.listSessions();
    if (!sessions.any((s) => s.id == schoolClass.sessionId)) {
      return const Result.err(ValidationFailure('Unknown academic session'));
    }
    await _academic.createClass(schoolClass);
    return Result.ok(schoolClass);
  }
}
