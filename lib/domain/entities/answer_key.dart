import 'package:equatable/equatable.dart';

import 'package:lumen/domain/enums.dart';

/// The "correct answer" for question types that cannot be expressed purely
/// as a set of options with an `isCorrect` flag (singleChoice, multiSelect
/// and trueFalse are fully described by [QuestionOption.isCorrect] and need
/// no [AnswerKey]).
///
/// Persisted as JSON in the `questions.answer_key` column.
sealed class AnswerKey extends Equatable {
  const AnswerKey();

  Map<String, dynamic> toJson();

  static AnswerKey? fromJson(QuestionType type, Map<String, dynamic>? json) {
    if (json == null) return null;
    return switch (type) {
      QuestionType.fillIn => FillInAnswerKey.fromJson(json),
      QuestionType.numeric => NumericAnswerKey.fromJson(json),
      QuestionType.matching => MatchingAnswerKey.fromJson(json),
      QuestionType.essay => EssayAnswerKey.fromJson(json),
      QuestionType.singleChoice ||
      QuestionType.multiSelect ||
      QuestionType.trueFalse =>
        null,
    };
  }
}

/// Accepted answers are matched case-insensitively with surrounding
/// whitespace trimmed (section 7.4 scoring rules).
final class FillInAnswerKey extends AnswerKey {
  const FillInAnswerKey(this.acceptedAnswers);

  final List<String> acceptedAnswers;

  factory FillInAnswerKey.fromJson(Map<String, dynamic> json) =>
      FillInAnswerKey(
        (json['acceptedAnswers'] as List? ?? const [])
            .map((e) => e.toString())
            .toList(),
      );

  @override
  Map<String, dynamic> toJson() => {'acceptedAnswers': acceptedAnswers};

  @override
  List<Object?> get props => [acceptedAnswers];
}

final class NumericAnswerKey extends AnswerKey {
  const NumericAnswerKey({required this.value, required this.tolerance});

  final double value;
  final double tolerance;

  factory NumericAnswerKey.fromJson(Map<String, dynamic> json) =>
      NumericAnswerKey(
        value: (json['value'] as num).toDouble(),
        tolerance: (json['tolerance'] as num).toDouble(),
      );

  @override
  Map<String, dynamic> toJson() => {'value': value, 'tolerance': tolerance};

  @override
  List<Object?> get props => [value, tolerance];
}

/// Maps a left-column option id to the right-column option id it pairs
/// with. Marks are split equally across pairs (section 7.4).
final class MatchingAnswerKey extends AnswerKey {
  const MatchingAnswerKey(this.correctPairs);

  final Map<String, String> correctPairs;

  factory MatchingAnswerKey.fromJson(Map<String, dynamic> json) =>
      MatchingAnswerKey(
        Map<String, String>.from(json['correctPairs'] as Map? ?? const {}),
      );

  @override
  Map<String, dynamic> toJson() => {'correctPairs': correctPairs};

  @override
  List<Object?> get props => [correctPairs];
}

/// Essays carry only an optional rubric; marking is manual (FR-RS-07).
final class EssayAnswerKey extends AnswerKey {
  const EssayAnswerKey({this.rubric});

  final String? rubric;

  factory EssayAnswerKey.fromJson(Map<String, dynamic> json) =>
      EssayAnswerKey(rubric: json['rubric'] as String?);

  @override
  Map<String, dynamic> toJson() => {'rubric': rubric};

  @override
  List<Object?> get props => [rubric];
}
