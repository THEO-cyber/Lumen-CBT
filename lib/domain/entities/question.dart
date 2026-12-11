import 'package:equatable/equatable.dart';

import 'package:lumen/domain/entities/answer_key.dart';
import 'package:lumen/domain/enums.dart';

/// A bank question (FR-EX-01, FR-EX-02). For choice-based types
/// (singleChoice, multiSelect, trueFalse) correctness lives on
/// [QuestionOption.isCorrect]; other types carry an [answerKey].
class Question extends Equatable {
  const Question({
    required this.id,
    required this.subjectId,
    required this.type,
    required this.stem,
    this.mediaPath,
    required this.marks,
    required this.difficulty,
    this.topicId,
    this.explanation,
    this.answerKey,
    required this.options,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  }) : assert(
          answerKey == null ||
              type == QuestionType.fillIn ||
              type == QuestionType.numeric ||
              type == QuestionType.matching ||
              type == QuestionType.essay,
          'Only fillIn/numeric/matching/essay questions carry an answerKey',
        );

  final String id;
  final String subjectId;
  final QuestionType type;
  final String stem;
  final String? mediaPath;
  final double marks;
  final Difficulty difficulty;
  final String? topicId;

  /// Shown in the corrections view (FR-RS-03).
  final String? explanation;
  final AnswerKey? answerKey;
  final List<QuestionOption> options;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  bool get isChoiceBased =>
      type == QuestionType.singleChoice ||
      type == QuestionType.multiSelect ||
      type == QuestionType.trueFalse;

  List<QuestionOption> get correctOptions =>
      options.where((o) => o.isCorrect).toList();

  /// Used to swap in a per-student display order for [options] (see
  /// [OptionShuffler]) without touching anything that affects scoring.
  Question copyWith({List<QuestionOption>? options}) => Question(
        id: id,
        subjectId: subjectId,
        type: type,
        stem: stem,
        mediaPath: mediaPath,
        marks: marks,
        difficulty: difficulty,
        topicId: topicId,
        explanation: explanation,
        answerKey: answerKey,
        options: options ?? this.options,
        createdAt: createdAt,
        updatedAt: updatedAt,
        deletedAt: deletedAt,
      );

  @override
  List<Object?> get props => [
        id,
        subjectId,
        type,
        stem,
        mediaPath,
        marks,
        difficulty,
        topicId,
        explanation,
        answerKey,
        options,
        createdAt,
        updatedAt,
        deletedAt,
      ];
}

class QuestionOption extends Equatable {
  const QuestionOption({
    required this.id,
    required this.questionId,
    required this.label,
    required this.text,
    required this.isCorrect,
    required this.order,
    this.matchGroup,
  });

  final String id;
  final String questionId;

  /// Display label, e.g. "A", "B" ... used for the keyboard shortcut
  /// (FR-TK-13: A to E picks an option).
  final String label;
  final String text;
  final bool isCorrect;
  final int order;

  /// For [QuestionType.matching]: `"left"` or `"right"`, so the same
  /// options table can hold both columns of a matching question.
  final String? matchGroup;

  @override
  List<Object?> get props =>
      [id, questionId, label, text, isCorrect, order, matchGroup];
}
