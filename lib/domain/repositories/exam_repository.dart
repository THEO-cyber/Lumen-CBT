import 'package:lumen/domain/entities/exam.dart';
import 'package:lumen/domain/entities/question.dart';
import 'package:lumen/domain/enums.dart';

abstract class ExamRepository {
  Future<void> create(Exam exam);
  Future<void> update(Exam exam);
  Future<Exam?> findById(String id);
  Future<List<Exam>> listForClass(String classId);
  Future<List<Exam>> listForSubjects(Set<String> subjectIds);

  /// Every exam on record, for school-wide statistics.
  Future<List<Exam>> listAll();

  /// Used by the window-transition sweep (scheduled -> open -> closed).
  Future<List<Exam>> listByStatus(ExamStatus status);

  /// Replaces the full ExamQuestion set for a draft exam (pre-publish only;
  /// enforcement of "draft only" lives in the use case).
  Future<void> setQuestions(String examId, List<ExamQuestion> questions);
  Future<List<ExamQuestion>> listExamQuestions(String examId);

  /// Publishes the exam: sets its status and freezes [snapshots] (keyed by
  /// `exam_questions.id`) in one transaction (FR-EX-11).
  Future<void> publish(Exam publishedExam, Map<String, Question> snapshots);

  Future<void> assignStudents(String examId, List<String> studentIds);
  Future<List<String>> listAssignedStudentIds(String examId);
  Future<List<String>> listAssignedExamIds(String studentId);
  Future<bool> isStudentAssigned(String examId, String studentId);
}
