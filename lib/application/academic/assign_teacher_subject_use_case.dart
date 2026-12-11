import 'package:lumen/core/failures.dart';
import 'package:lumen/core/result.dart';
import 'package:lumen/domain/entities/academic.dart';
import 'package:lumen/domain/enums.dart';
import 'package:lumen/domain/repositories/academic_repository.dart';
import 'package:lumen/domain/repositories/user_repository.dart';

/// Grants a teacher permission over one subject within one class,
/// backing the "Teacher: own subjects" rows in the permission table.
class AssignTeacherSubjectUseCase {
  AssignTeacherSubjectUseCase({
    required AcademicRepository academicRepository,
    required UserRepository userRepository,
  })  : _academic = academicRepository,
        _users = userRepository;

  final AcademicRepository _academic;
  final UserRepository _users;

  Future<Result<TeacherSubject>> call({required TeacherSubject link}) async {
    final teacher = await _users.findById(link.teacherId);
    if (teacher == null || teacher.role != UserRole.teacher) {
      return const Result.err(ValidationFailure('Teacher not found'));
    }
    final subject = await _academic.findSubjectById(link.subjectId);
    if (subject == null) {
      return const Result.err(NotFoundFailure('Subject not found'));
    }
    final schoolClass = await _academic.findClassById(link.classId);
    if (schoolClass == null) {
      return const Result.err(NotFoundFailure('Class not found'));
    }
    await _academic.assignTeacherSubject(link);
    return Result.ok(link);
  }
}
