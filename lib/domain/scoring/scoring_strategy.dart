import 'package:lumen/domain/entities/answer_key.dart';
import 'package:lumen/domain/entities/question.dart';
import 'package:lumen/domain/entities/question_response.dart';

/// The outcome of scoring a single answer.
class ScoredAnswer {
  const ScoredAnswer({required this.marksAwarded, required this.needsManualMarking});

  final double marksAwarded;

  /// True for an essay awaiting a teacher's score (FR-RS-07); the attempt
  /// stays `partiallyGraded` until every such answer is marked.
  final bool needsManualMarking;
}

/// Strategy pattern (section 3.3): each [QuestionType] has its own scorer,
/// so new types plug in without touching the others.
abstract class ScoringStrategy {
  ScoredAnswer score({
    required Question question,
    required double marksAvailable,
    required QuestionResponse? response,
    required double? negativeMarkPerWrong,
  });
}

/// Shared logic for singleChoice and trueFalse: full marks if the single
/// selected option is correct, else 0 (or the negative mark, if enabled and
/// the student answered).
class SingleChoiceScorer implements ScoringStrategy {
  const SingleChoiceScorer();

  @override
  ScoredAnswer score({
    required Question question,
    required double marksAvailable,
    required QuestionResponse? response,
    required double? negativeMarkPerWrong,
  }) {
    final selected = response is ChoiceResponse ? response.selectedOptionIds : const <String>{};
    if (selected.isEmpty) {
      return const ScoredAnswer(marksAwarded: 0, needsManualMarking: false);
    }
    final correctIds = question.correctOptions.map((o) => o.id).toSet();
    final isCorrect = selected.length == 1 && correctIds.containsAll(selected);
    if (isCorrect) {
      return ScoredAnswer(marksAwarded: marksAvailable, needsManualMarking: false);
    }
    final penalty = negativeMarkPerWrong ?? 0;
    return ScoredAnswer(marksAwarded: -penalty, needsManualMarking: false);
  }
}

/// Partial credit = marks x (correct picks - wrong picks) / total correct,
/// floored at 0 (section 7.4).
class MultiSelectScorer implements ScoringStrategy {
  const MultiSelectScorer();

  @override
  ScoredAnswer score({
    required Question question,
    required double marksAvailable,
    required QuestionResponse? response,
    required double? negativeMarkPerWrong,
  }) {
    final selected = response is ChoiceResponse ? response.selectedOptionIds : const <String>{};
    final correctIds = question.correctOptions.map((o) => o.id).toSet();
    if (selected.isEmpty || correctIds.isEmpty) {
      return const ScoredAnswer(marksAwarded: 0, needsManualMarking: false);
    }
    final correctPicks = selected.where(correctIds.contains).length;
    final wrongPicks = selected.length - correctPicks;
    final raw = marksAvailable * (correctPicks - wrongPicks) / correctIds.length;
    return ScoredAnswer(marksAwarded: raw < 0 ? 0 : raw, needsManualMarking: false);
  }
}

/// Case-insensitive match against the accepted-answer list, trimmed.
class FillInScorer implements ScoringStrategy {
  const FillInScorer();

  @override
  ScoredAnswer score({
    required Question question,
    required double marksAvailable,
    required QuestionResponse? response,
    required double? negativeMarkPerWrong,
  }) {
    final text = response is FillInResponse ? response.text.trim().toLowerCase() : '';
    if (text.isEmpty) {
      return const ScoredAnswer(marksAwarded: 0, needsManualMarking: false);
    }
    final key = question.answerKey;
    final accepted = key is FillInAnswerKey
        ? key.acceptedAnswers.map((a) => a.trim().toLowerCase()).toSet()
        : const <String>{};
    final isCorrect = accepted.contains(text);
    return ScoredAnswer(
      marksAwarded: isCorrect ? marksAvailable : 0,
      needsManualMarking: false,
    );
  }
}

/// Correct if within the configured tolerance (section 7.4).
class NumericScorer implements ScoringStrategy {
  const NumericScorer();

  @override
  ScoredAnswer score({
    required Question question,
    required double marksAvailable,
    required QuestionResponse? response,
    required double? negativeMarkPerWrong,
  }) {
    final value = response is NumericResponse ? response.value : null;
    final key = question.answerKey;
    if (value == null || key is! NumericAnswerKey) {
      return const ScoredAnswer(marksAwarded: 0, needsManualMarking: false);
    }
    final isCorrect = (value - key.value).abs() <= key.tolerance;
    return ScoredAnswer(
      marksAwarded: isCorrect ? marksAvailable : 0,
      needsManualMarking: false,
    );
  }
}

/// Marks split equally across pairs (section 7.4): each correctly matched
/// pair earns `marksAvailable / pairCount`.
class MatchingScorer implements ScoringStrategy {
  const MatchingScorer();

  @override
  ScoredAnswer score({
    required Question question,
    required double marksAvailable,
    required QuestionResponse? response,
    required double? negativeMarkPerWrong,
  }) {
    final key = question.answerKey;
    if (key is! MatchingAnswerKey || key.correctPairs.isEmpty) {
      return const ScoredAnswer(marksAwarded: 0, needsManualMarking: false);
    }
    final pairs = response is MatchingResponse ? response.pairs : const <String, String>{};
    final perPair = marksAvailable / key.correctPairs.length;
    var earned = 0.0;
    for (final entry in key.correctPairs.entries) {
      if (pairs[entry.key] == entry.value) earned += perPair;
    }
    return ScoredAnswer(marksAwarded: earned, needsManualMarking: false);
  }
}

/// Needs a teacher whenever the student actually wrote something; a blank
/// submission is simply 0 marks and nothing to mark (FR-RS-07).
class EssayScorer implements ScoringStrategy {
  const EssayScorer();

  @override
  ScoredAnswer score({
    required Question question,
    required double marksAvailable,
    required QuestionResponse? response,
    required double? negativeMarkPerWrong,
  }) {
    final isBlank = response == null || response.isBlank;
    return ScoredAnswer(marksAwarded: 0, needsManualMarking: !isBlank);
  }
}
