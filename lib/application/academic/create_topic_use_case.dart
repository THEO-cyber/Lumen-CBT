import 'package:lumen/core/failures.dart';
import 'package:lumen/core/result.dart';
import 'package:lumen/domain/entities/academic.dart';
import 'package:lumen/domain/repositories/academic_repository.dart';

/// FR-EX-06 relies on topic tags for draw-by-topic, so a topic must
/// belong to a real subject.
class CreateTopicUseCase {
  CreateTopicUseCase({required AcademicRepository academicRepository}) : _academic = academicRepository;

  final AcademicRepository _academic;

  Future<Result<Topic>> call({required Topic topic}) async {
    if (topic.name.trim().isEmpty) {
      return const Result.err(ValidationFailure('Topic name cannot be empty'));
    }
    final subject = await _academic.findSubjectById(topic.subjectId);
    if (subject == null) {
      return const Result.err(NotFoundFailure('Subject not found'));
    }
    await _academic.createTopic(topic);
    return Result.ok(topic);
  }
}
