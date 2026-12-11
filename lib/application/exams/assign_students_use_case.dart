import 'package:lumen/core/failures.dart';
import 'package:lumen/core/result.dart';
import 'package:lumen/domain/repositories/exam_repository.dart';

/// Lets an exam reach specific students (section 2.2's "ExamAssignment").
class AssignStudentsToExamUseCase {
  AssignStudentsToExamUseCase({required ExamRepository examRepository})
      : _exams = examRepository;

  final ExamRepository _exams;

  Future<Result<void>> call({
    required String examId,
    required List<String> studentIds,
  }) async {
    final exam = await _exams.findById(examId);
    if (exam == null) {
      return const Result.err(NotFoundFailure('Exam not found'));
    }
    if (studentIds.isEmpty) {
      return const Result.err(ValidationFailure('No students were provided'));
    }
    await _exams.assignStudents(examId, studentIds);
    return const Result.ok(null);
  }
}
