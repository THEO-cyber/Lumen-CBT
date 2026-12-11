import 'package:equatable/equatable.dart';

import 'package:lumen/core/failures.dart';
import 'package:lumen/core/result.dart';
import 'package:lumen/domain/entities/attempt.dart';
import 'package:lumen/domain/entities/exam_result.dart';
import 'package:lumen/domain/entities/student_account.dart';
import 'package:lumen/domain/enums.dart';
import 'package:lumen/domain/repositories/attempt_repository.dart';
import 'package:lumen/domain/repositories/exam_repository.dart';
import 'package:lumen/domain/repositories/result_repository.dart';
import 'package:lumen/domain/repositories/student_repository.dart';

/// One assigned student's standing on one exam: their latest attempt (if
/// they have started one), its result (if graded), and any essay answers
/// still awaiting a teacher's mark. Backs the admin/teacher exam-detail
/// screen's Monitor, Marking and Results tabs with a single query, rather
/// than three separate N+1 passes over the same student list.
class ExamAttemptOverview extends Equatable {
  const ExamAttemptOverview({
    required this.student,
    this.attempt,
    this.result,
    required this.pendingEssays,
  });

  final StudentAccount student;
  final Attempt? attempt;
  final ExamResult? result;
  final List<Answer> pendingEssays;

  bool get hasPendingEssays => pendingEssays.isNotEmpty;

  @override
  List<Object?> get props => [student, attempt, result, pendingEssays];
}

class LoadExamAttemptsOverviewUseCase {
  LoadExamAttemptsOverviewUseCase({
    required ExamRepository examRepository,
    required AttemptRepository attemptRepository,
    required ResultRepository resultRepository,
    required StudentRepository studentRepository,
  })  : _exams = examRepository,
        _attempts = attemptRepository,
        _results = resultRepository,
        _students = studentRepository;

  final ExamRepository _exams;
  final AttemptRepository _attempts;
  final ResultRepository _results;
  final StudentRepository _students;

  Future<Result<List<ExamAttemptOverview>>> call({required String examId}) async {
    final exam = await _exams.findById(examId);
    if (exam == null) {
      return const Result.err(NotFoundFailure('Exam not found'));
    }

    final studentIds = await _exams.listAssignedStudentIds(examId);
    final overviews = <ExamAttemptOverview>[];
    for (final studentId in studentIds) {
      final student = await _students.findByUserId(studentId);
      if (student == null) continue;

      final attempt = await _attempts.findLatestForExamAndStudent(examId, studentId);
      ExamResult? result;
      var pendingEssays = const <Answer>[];
      if (attempt != null) {
        result = await _results.findByAttemptId(attempt.id);
        if (attempt.status == AttemptStatus.partiallyGraded) {
          final answers = await _attempts.listAnswers(attempt.id);
          pendingEssays = answers
              .where((a) => a.questionType == QuestionType.essay && a.marksAwarded == null)
              .toList();
        }
      }
      overviews.add(ExamAttemptOverview(
        student: student,
        attempt: attempt,
        result: result,
        pendingEssays: pendingEssays,
      ));
    }
    return Result.ok(overviews);
  }
}
