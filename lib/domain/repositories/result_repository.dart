import 'package:lumen/domain/entities/exam_result.dart';

abstract class ResultRepository {
  Future<void> create(ExamResult result);
  Future<void> update(ExamResult result);
  Future<ExamResult?> findByAttemptId(String attemptId);
  Future<ExamResult?> findByStudentAndExam(String studentId, String examId);
  Future<List<ExamResult>> listForStudent(String studentId);

  /// Every result on record, for school-wide statistics.
  Future<List<ExamResult>> listAll();
}
