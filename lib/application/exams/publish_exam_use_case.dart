import 'package:lumen/core/clock.dart';
import 'package:lumen/core/failures.dart';
import 'package:lumen/core/result.dart';
import 'package:lumen/domain/entities/exam.dart';
import 'package:lumen/domain/enums.dart';
import 'package:lumen/domain/repositories/exam_repository.dart';
import 'package:lumen/domain/repositories/question_repository.dart';

/// FR-EX-11: publishing freezes every linked question into a JSON
/// snapshot so later bank edits never change a paper that has already
/// gone out (and, by extension, never change a past correction either).
class PublishExamUseCase {
  PublishExamUseCase({
    required ExamRepository examRepository,
    required QuestionRepository questionRepository,
    required Clock clock,
  })  : _exams = examRepository,
        _questions = questionRepository,
        _clock = clock;

  final ExamRepository _exams;
  final QuestionRepository _questions;
  final Clock _clock;

  Future<Result<Exam>> call({required String examId}) async {
    final exam = await _exams.findById(examId);
    if (exam == null) {
      return const Result.err(NotFoundFailure('Exam not found'));
    }
    if (exam.status != ExamStatus.draft && exam.status != ExamStatus.pendingApproval) {
      return Result.err(InvalidStateFailure(
        'Exam is ${exam.status.name}; only a draft or pending-approval exam can be published',
      ));
    }

    final examQuestions = await _exams.listExamQuestions(examId);
    if (examQuestions.isEmpty) {
      return const Result.err(
        ValidationFailure('Exam has no questions to publish'),
      );
    }

    final questions = await _questions.findByIds(
      examQuestions.map((eq) => eq.questionId).toList(),
    );
    final questionsById = {for (final q in questions) q.id: q};
    final missing = examQuestions.where((eq) => !questionsById.containsKey(eq.questionId));
    if (missing.isNotEmpty) {
      return const Result.err(
        UnexpectedFailure('One or more linked questions no longer exist in the bank'),
      );
    }

    final snapshots = {
      for (final eq in examQuestions) eq.id: questionsById[eq.questionId]!,
    };
    final totalMarks = examQuestions.fold<double>(
      0,
      (sum, eq) => sum + eq.marksFor(questionsById[eq.questionId]!),
    );

    final published = exam.copyWith(
      status: ExamStatus.scheduled,
      totalMarks: totalMarks,
      numberOfQuestions: examQuestions.length,
      updatedAt: _clock.now(),
    );
    await _exams.publish(published, snapshots);
    return Result.ok(published);
  }
}
