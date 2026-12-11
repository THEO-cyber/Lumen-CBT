import 'package:equatable/equatable.dart';

import 'package:lumen/core/failures.dart';
import 'package:lumen/core/result.dart';
import 'package:lumen/domain/entities/attempt.dart';
import 'package:lumen/domain/entities/exam.dart';
import 'package:lumen/domain/option_shuffler.dart';
import 'package:lumen/domain/repositories/attempt_repository.dart';
import 'package:lumen/domain/repositories/exam_repository.dart';

/// Everything the exam-taking screen needs to render one sitting: the
/// attempt itself, its exam, the frozen question snapshots in the exact
/// order the student sees them (FR-TK-07), and whatever answers are
/// already saved (so a resumed attempt restores the student's prior
/// picks rather than showing blank questions).
class AttemptSession extends Equatable {
  const AttemptSession({
    required this.attempt,
    required this.exam,
    required this.questions,
    required this.answers,
  });

  final Attempt attempt;
  final Exam exam;

  /// Ordered per [Attempt.questionOrder]; each entry's [ExamQuestion.snapshot]
  /// is guaranteed non-null because only published exams can be attempted.
  final List<ExamQuestion> questions;

  /// Keyed by `questions[i].questionId`.
  final Map<String, Answer> answers;

  @override
  List<Object?> get props => [attempt, exam, questions, answers];
}

/// Assembles an [AttemptSession] by joining the attempt's fixed question
/// order against the exam's question set and whatever has been saved so
/// far. Kept in the application layer because this join is itself a rule
/// (section 7.1 step 7: a resumed attempt must see the same order and the
/// same answers it left off with) rather than a plain lookup.
class LoadAttemptSessionUseCase {
  LoadAttemptSessionUseCase({
    required ExamRepository examRepository,
    required AttemptRepository attemptRepository,
    OptionShuffler? optionShuffler,
  })  : _exams = examRepository,
        _attempts = attemptRepository,
        _optionShuffler = optionShuffler ?? const OptionShuffler();

  final ExamRepository _exams;
  final AttemptRepository _attempts;
  final OptionShuffler _optionShuffler;

  Future<Result<AttemptSession>> call({required String attemptId}) async {
    final attempt = await _attempts.findById(attemptId);
    if (attempt == null) {
      return const Result.err(NotFoundFailure('Attempt not found'));
    }
    final exam = await _exams.findById(attempt.examId);
    if (exam == null) {
      return const Result.err(UnexpectedFailure('Exam no longer exists'));
    }

    final all = await _exams.listExamQuestions(attempt.examId);
    final byId = {for (final eq in all) eq.id: eq};
    final ordered = attempt.questionOrder
        .map((id) => byId[id])
        .whereType<ExamQuestion>()
        .where((eq) => eq.snapshot != null)
        .toList();
    if (ordered.length != attempt.questionOrder.length) {
      return const Result.err(
        UnexpectedFailure('A published exam question is missing its frozen snapshot'),
      );
    }

    // FR-TK-01 / anti-malpractice: on top of each student's own question
    // order (randomised once in StartAttemptUseCase), each question's own
    // option order is independently re-derived per attempt when the exam
    // asks for it, so a row of computers sitting the same exam never
    // shows the same "A, B, C, D" on two screens. Deterministic in
    // (attemptId, questionId), so a resumed attempt sees exactly the
    // order it already showed. The presentation layer trusts this order
    // outright and must never re-sort it back to authored order.
    final display = ordered.map((eq) {
      final question = eq.snapshot!;
      final authored = [...question.options]..sort((a, b) => a.order.compareTo(b.order));
      final displayOrder = _optionShuffler.shuffle(
        attemptId: attempt.id,
        question: question.copyWith(options: authored),
        enabled: exam.shuffleOptions,
      );
      return eq.copyWith(snapshot: question.copyWith(options: displayOrder));
    }).toList();

    final answers = await _attempts.listAnswers(attemptId);
    return Result.ok(AttemptSession(
      attempt: attempt,
      exam: exam,
      questions: display,
      answers: {for (final a in answers) a.questionId: a},
    ));
  }
}
