import 'package:lumen/core/result.dart';
import 'package:lumen/application/questions/question_validator.dart';
import 'package:lumen/domain/entities/question.dart';
import 'package:lumen/domain/repositories/question_repository.dart';

/// FR-EX-01/02: adds one question to the bank.
class CreateQuestionUseCase {
  CreateQuestionUseCase({required QuestionRepository questionRepository}) : _questions = questionRepository;

  final QuestionRepository _questions;

  Future<Result<Question>> call({required Question question}) async {
    final failure = validateQuestion(question);
    if (failure != null) {
      return Result.err(failure);
    }
    await _questions.create(question);
    return Result.ok(question);
  }
}
