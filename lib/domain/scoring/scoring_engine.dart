import 'package:lumen/domain/entities/question.dart';
import 'package:lumen/domain/entities/question_response.dart';
import 'package:lumen/domain/enums.dart';
import 'package:lumen/domain/scoring/scoring_strategy.dart';

/// Picks the right [ScoringStrategy] for a [QuestionType] and totals an
/// attempt's score (section 7.4):
/// `percentage = (sum marks awarded / sum marks available) x 100`.
class ScoringEngine {
  const ScoringEngine();

  static const _strategies = <QuestionType, ScoringStrategy>{
    QuestionType.singleChoice: SingleChoiceScorer(),
    QuestionType.trueFalse: SingleChoiceScorer(),
    QuestionType.multiSelect: MultiSelectScorer(),
    QuestionType.fillIn: FillInScorer(),
    QuestionType.numeric: NumericScorer(),
    QuestionType.matching: MatchingScorer(),
    QuestionType.essay: EssayScorer(),
  };

  ScoredAnswer scoreOne({
    required Question question,
    required double marksAvailable,
    required QuestionResponse? response,
    double? negativeMarkPerWrong,
  }) {
    final strategy = _strategies[question.type];
    if (strategy == null) {
      throw StateError('No scoring strategy for ${question.type}');
    }
    return strategy.score(
      question: question,
      marksAvailable: marksAvailable,
      response: response,
      negativeMarkPerWrong: negativeMarkPerWrong,
    );
  }
}

/// Aggregate score across every question in an attempt.
class AttemptScore {
  const AttemptScore({
    required this.marksAwarded,
    required this.marksAvailable,
    required this.hasUnmarkedEssays,
  });

  final double marksAwarded;
  final double marksAvailable;
  final bool hasUnmarkedEssays;

  double get percentage =>
      marksAvailable <= 0 ? 0 : (marksAwarded / marksAvailable).clamp(0, 1) * 100;
}
