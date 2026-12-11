import 'package:lumen/core/failures.dart';
import 'package:lumen/core/result.dart';
import 'package:lumen/domain/entities/academic.dart';
import 'package:lumen/domain/repositories/academic_repository.dart';

/// FR-SA-02: creates a subject. [Subject.code] must be unique (it is the
/// short label teachers and exam pickers use to find it).
class CreateSubjectUseCase {
  CreateSubjectUseCase({required AcademicRepository academicRepository}) : _academic = academicRepository;

  final AcademicRepository _academic;

  Future<Result<Subject>> call({required Subject subject}) async {
    if (subject.name.trim().isEmpty) {
      return const Result.err(ValidationFailure('Subject name cannot be empty'));
    }
    if (subject.code.trim().isEmpty) {
      return const Result.err(ValidationFailure('Subject code cannot be empty'));
    }
    final existing = await _academic.listSubjects();
    final duplicate = existing.any((s) => s.code.toLowerCase() == subject.code.toLowerCase());
    if (duplicate) {
      return Result.err(ConflictFailure('A subject with code "${subject.code}" already exists'));
    }
    await _academic.createSubject(subject);
    return Result.ok(subject);
  }
}
