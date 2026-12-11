import 'package:lumen/core/failures.dart';
import 'package:lumen/domain/entities/answer_key.dart';
import 'package:lumen/domain/entities/question.dart';
import 'package:lumen/domain/enums.dart';

/// Shared by [CreateQuestionUseCase] and [UpdateQuestionUseCase] (FR-EX-01,
/// FR-EX-02): every question type needs enough content to be scoreable
/// before it can enter the bank, regardless of whether it is being
/// created or edited.
ValidationFailure? validateQuestion(Question question) {
  final fieldErrors = <String, String>{};

  if (question.stem.trim().isEmpty) {
    fieldErrors['stem'] = 'The question stem cannot be empty';
  }
  if (question.marks <= 0) {
    fieldErrors['marks'] = 'Marks must be positive';
  }

  if (question.isChoiceBased) {
    _validateOptions(question, fieldErrors);
  } else {
    _validateAnswerKey(question, fieldErrors);
  }

  if (fieldErrors.isEmpty) return null;
  return ValidationFailure('Question failed validation', fieldErrors: fieldErrors);
}

void _validateOptions(Question question, Map<String, String> fieldErrors) {
  if (question.options.length < 2) {
    fieldErrors['options'] = 'Provide at least two options';
    return;
  }
  if (question.options.any((o) => o.label.trim().isEmpty)) {
    fieldErrors['options'] = 'Every option needs a label';
    return;
  }
  final correctCount = question.correctOptions.length;
  switch (question.type) {
    case QuestionType.trueFalse:
      if (question.options.length != 2) {
        fieldErrors['options'] = 'A true/false question must have exactly two options';
      } else if (correctCount != 1) {
        fieldErrors['options'] = 'Exactly one option must be marked correct';
      }
    case QuestionType.singleChoice:
      if (correctCount != 1) {
        fieldErrors['options'] = 'Exactly one option must be marked correct';
      }
    case QuestionType.multiSelect:
      if (correctCount < 1) {
        fieldErrors['options'] = 'At least one option must be marked correct';
      }
    case QuestionType.fillIn:
    case QuestionType.numeric:
    case QuestionType.matching:
    case QuestionType.essay:
      break; // unreachable: isChoiceBased is false for these
  }
}

void _validateAnswerKey(Question question, Map<String, String> fieldErrors) {
  final key = question.answerKey;
  switch (question.type) {
    case QuestionType.fillIn:
      if (key is! FillInAnswerKey || key.acceptedAnswers.isEmpty) {
        fieldErrors['answerKey'] = 'Provide at least one accepted answer';
      }
    case QuestionType.numeric:
      if (key is! NumericAnswerKey) {
        fieldErrors['answerKey'] = 'Provide the correct numeric value and tolerance';
      }
    case QuestionType.matching:
      if (key is! MatchingAnswerKey || key.correctPairs.isEmpty) {
        fieldErrors['answerKey'] = 'Provide at least one matching pair';
      }
    case QuestionType.essay:
      break; // optional rubric only; marking is always manual (FR-RS-07)
    case QuestionType.singleChoice:
    case QuestionType.multiSelect:
    case QuestionType.trueFalse:
      break; // unreachable: isChoiceBased is true for these
  }
}
