import 'package:lumen/core/clock.dart';
import 'package:lumen/core/failures.dart';
import 'package:lumen/core/id_generator.dart';
import 'package:lumen/core/result.dart';
import 'package:lumen/domain/entities/attempt.dart';
import 'package:lumen/domain/entities/question_response.dart';
import 'package:lumen/domain/enums.dart';
import 'package:lumen/domain/repositories/attempt_repository.dart';

/// FR-TK-04: autosaves the instant a student answers or flags a question.
/// Upserted (never duplicated) per `unique(attempt_id, question_id)`.
///
/// Section 7.1 step 7: a save arriving more than [lateGracePeriod] past
/// the deadline is rejected outright rather than silently accepted, since
/// by then the background worker may already be auto-submitting the
/// attempt from under it; a few seconds of grace absorbs ordinary network/
/// disk latency on the last click before time runs out.
class SaveAnswerUseCase {
  SaveAnswerUseCase({
    required AttemptRepository attemptRepository,
    required IdGenerator idGenerator,
    required Clock clock,
    this.lateGracePeriod = const Duration(seconds: 5),
  })  : _attempts = attemptRepository,
        _ids = idGenerator,
        _clock = clock;

  final AttemptRepository _attempts;
  final IdGenerator _ids;
  final Clock _clock;
  final Duration lateGracePeriod;

  Future<Result<Answer>> call({
    required String attemptId,
    required String questionId,
    required QuestionType questionType,
    required QuestionResponse response,
    bool? isFlagged,
  }) async {
    final attempt = await _attempts.findById(attemptId);
    if (attempt == null) {
      return const Result.err(NotFoundFailure('Attempt not found'));
    }
    if (!attempt.isActive) {
      return const Result.err(
        InvalidStateFailure('This attempt is no longer in progress'),
      );
    }
    final now = _clock.now();
    if (now.isAfter(attempt.deadlineAt.add(lateGracePeriod))) {
      return const Result.err(TimingFailure('The time allowed for this attempt has ended'));
    }

    final existing = await _attempts.findAnswer(attemptId, questionId);
    final answer = Answer(
      id: existing?.id ?? _ids.generate(),
      attemptId: attemptId,
      questionId: questionId,
      questionType: questionType,
      response: response,
      isFlagged: isFlagged ?? existing?.isFlagged ?? false,
      savedAt: now,
      // Always unscored until the attempt is graded post-submit.
      marksAwarded: null,
    );
    await _attempts.upsertAnswer(answer);
    return Result.ok(answer);
  }
}
