import 'package:lumen/domain/entities/question.dart';
import 'package:lumen/domain/enums.dart';

abstract class QuestionRepository {
  /// Inserts the question and its options as one unit.
  Future<void> create(Question question);

  /// Inserts every question (with its options) as one transaction, for
  /// bulk CSV import (FR-EX-01) - either every question in [questions]
  /// is added, or none are, so a failure partway through a large import
  /// never leaves a half-created batch.
  Future<void> createMany(List<Question> questions);

  /// Replaces the question and its options as one unit. Callers must
  /// check [Question] is not frozen into a published exam snapshot first;
  /// the repository itself does not know about exams.
  Future<void> update(Question question);

  Future<Question?> findById(String id);
  Future<List<Question>> findByIds(List<String> ids);

  Future<List<Question>> listBySubject(
    String subjectId, {
    String? topicId,
    Difficulty? difficulty,
    QuestionType? type,
  });
}
