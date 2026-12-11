import 'package:equatable/equatable.dart';

import 'package:lumen/domain/enums.dart';

/// A student's response to one question, shaped per question type.
/// Persisted as JSON in `answers.response`.
sealed class QuestionResponse extends Equatable {
  const QuestionResponse();

  Map<String, dynamic> toJson();

  bool get isBlank;

  static QuestionResponse fromJson(
    QuestionType type,
    Map<String, dynamic> json,
  ) =>
      switch (type) {
        QuestionType.singleChoice ||
        QuestionType.multiSelect ||
        QuestionType.trueFalse =>
          ChoiceResponse.fromJson(json),
        QuestionType.fillIn => FillInResponse.fromJson(json),
        QuestionType.numeric => NumericResponse.fromJson(json),
        QuestionType.matching => MatchingResponse.fromJson(json),
        QuestionType.essay => EssayResponse.fromJson(json),
      };
}

/// Used by singleChoice, multiSelect and trueFalse alike: the set of
/// option ids the student picked (size 0 or 1 for single-answer types).
final class ChoiceResponse extends QuestionResponse {
  const ChoiceResponse(this.selectedOptionIds);

  final Set<String> selectedOptionIds;

  factory ChoiceResponse.fromJson(Map<String, dynamic> json) => ChoiceResponse(
        (json['optionIds'] as List? ?? const []).map((e) => e.toString()).toSet(),
      );

  @override
  Map<String, dynamic> toJson() =>
      {'optionIds': selectedOptionIds.toList()..sort()};

  @override
  bool get isBlank => selectedOptionIds.isEmpty;

  @override
  List<Object?> get props => [selectedOptionIds];
}

final class FillInResponse extends QuestionResponse {
  const FillInResponse(this.text);

  final String text;

  factory FillInResponse.fromJson(Map<String, dynamic> json) =>
      FillInResponse(json['text'] as String? ?? '');

  @override
  Map<String, dynamic> toJson() => {'text': text};

  @override
  bool get isBlank => text.trim().isEmpty;

  @override
  List<Object?> get props => [text];
}

final class NumericResponse extends QuestionResponse {
  const NumericResponse(this.value);

  final double? value;

  factory NumericResponse.fromJson(Map<String, dynamic> json) =>
      NumericResponse((json['value'] as num?)?.toDouble());

  @override
  Map<String, dynamic> toJson() => {'value': value};

  @override
  bool get isBlank => value == null;

  @override
  List<Object?> get props => [value];
}

final class MatchingResponse extends QuestionResponse {
  const MatchingResponse(this.pairs);

  /// left option id -> right option id
  final Map<String, String> pairs;

  factory MatchingResponse.fromJson(Map<String, dynamic> json) =>
      MatchingResponse(Map<String, String>.from(json['pairs'] as Map? ?? const {}));

  @override
  Map<String, dynamic> toJson() => {'pairs': pairs};

  @override
  bool get isBlank => pairs.isEmpty;

  @override
  List<Object?> get props => [pairs];
}

final class EssayResponse extends QuestionResponse {
  const EssayResponse(this.text);

  final String text;

  factory EssayResponse.fromJson(Map<String, dynamic> json) =>
      EssayResponse(json['text'] as String? ?? '');

  @override
  Map<String, dynamic> toJson() => {'text': text};

  @override
  bool get isBlank => text.trim().isEmpty;

  @override
  List<Object?> get props => [text];
}
