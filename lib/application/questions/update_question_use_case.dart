import 'package:lumen/core/failures.dart';
import 'package:lumen/core/result.dart';
import 'package:lumen/application/questions/question_validator.dart';
import 'package:lumen/domain/entities/question.dart';
import 'package:lumen/domain/repositories/question_repository.dart';

/// FR-EX-01/02: edits a bank question. Safe to call even if the question
/// is already used by a published exam — [ExamRepository.publish] froze a
/// separate snapshot at publish time, so this can never alter a paper
/// that already went out (see [QuestionRepository.update]'s doc comment).
class UpdateQuestionUseCase {
  UpdateQuestionUseCase({required QuestionRepository questionRepository}) : _questions = questionRepository;

  final QuestionRepository _questions;

  Future<Result<Question>> call({required Question question}) async {
    final existing = await _questions.findById(question.id);
    if (existing == null) {
      return const Result.err(NotFoundFailure('Question not found'));
    }
    final failure = validateQuestion(question);
    if (failure != null) {
      return Result.err(failure);
    }
    await _questions.update(question);
    return Result.ok(question);
  }
}
