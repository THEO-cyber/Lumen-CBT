import 'package:equatable/equatable.dart';

import 'package:lumen/core/failures.dart';
import 'package:lumen/core/result.dart';
import 'package:lumen/domain/entities/attempt.dart';
import 'package:lumen/domain/entities/exam.dart';
import 'package:lumen/domain/entities/exam_result.dart';
import 'package:lumen/domain/entities/question.dart';
import 'package:lumen/domain/enums.dart';
import 'package:lumen/domain/repositories/attempt_repository.dart';
import 'package:lumen/domain/repositories/exam_repository.dart';

/// One row of the corrections view (FR-RS-03): a frozen question snapshot
/// alongside what the student answered and how it was marked.
class QuestionBreakdown extends Equatable {
  const QuestionBreakdown({
    required this.question,
    required this.marksAvailable,
    required this.answer,
    required this.marksAwarded,
  });

  final Question question;
  final double marksAvailable;

  /// Null if the student left this question blank.
  final Answer? answer;

  /// Null only if an essay is somehow still unmarked; [LoadResultDetailsUseCase]
  /// should never reach that state since results are only released once an
  /// attempt leaves `partiallyGraded` (see [ReleaseResultUseCase]), but the
  /// corrections view must still render something rather than crash if it does.
  final double? marksAwarded;

  bool get isFullMarks => marksAwarded != null && marksAwarded! >= marksAvailable && marksAvailable > 0;

  @override
  List<Object?> get props => [question, marksAvailable, answer, marksAwarded];
}

class ResultDetails extends Equatable {
  const ResultDetails({required this.result, this.exam, required this.breakdown});

  final ExamResult result;

  /// Null for a result whose [ExamResult.source] is not [ResultSource.cbt]
  /// (an uploaded or manually-entered result has no exam to break down).
  final Exam? exam;

  /// Empty when there is nothing to show: no exam, or the exam's
  /// [ReleasePolicy] is `scoreOnly` (FR-EX-09 — score only, no corrections).
  final List<QuestionBreakdown> breakdown;

  @override
  List<Object?> get props => [result, exam, breakdown];
}

/// Assembles the student-facing corrections view for an already-released
/// [ExamResult]. Takes the result as input rather than looking it up by id,
/// since every caller already has it in hand (from
/// [DetermineStudentDestinationUseCase] or a results list).
class LoadResultDetailsUseCase {
  LoadResultDetailsUseCase({
    required ExamRepository examRepository,
    required AttemptRepository attemptRepository,
  })  : _exams = examRepository,
        _attempts = attemptRepository;

  final ExamRepository _exams;
  final AttemptRepository _attempts;

  Future<Result<ResultDetails>> call({required ExamResult result}) async {
    final examId = result.examId;
    final attemptId = result.attemptId;
    if (result.source != ResultSource.cbt || examId == null || attemptId == null) {
      return Result.ok(ResultDetails(result: result, breakdown: const []));
    }

    final exam = await _exams.findById(examId);
    if (exam == null) {
      return const Result.err(UnexpectedFailure('Exam no longer exists'));
    }
    if (exam.releasePolicy == ReleasePolicy.scoreOnly) {
      return Result.ok(ResultDetails(result: result, exam: exam, breakdown: const []));
    }

    final examQuestions = await _exams.listExamQuestions(examId);
    final ordered = [...examQuestions]..sort((a, b) => a.order.compareTo(b.order));
    final answers = await _attempts.listAnswers(attemptId);
    final answersByQuestionId = {for (final a in answers) a.questionId: a};

    final breakdown = <QuestionBreakdown>[];
    for (final eq in ordered) {
      final question = eq.snapshot;
      if (question == null) continue;
      final answer = answersByQuestionId[eq.questionId];
      breakdown.add(QuestionBreakdown(
        question: question,
        marksAvailable: eq.marksFor(question),
        answer: answer,
        marksAwarded: answer?.marksAwarded,
      ));
    }

    return Result.ok(ResultDetails(result: result, exam: exam, breakdown: breakdown));
  }
}
