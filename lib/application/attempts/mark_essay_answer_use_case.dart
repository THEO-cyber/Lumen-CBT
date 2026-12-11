import 'package:lumen/core/clock.dart';
import 'package:lumen/core/failures.dart';
import 'package:lumen/core/id_generator.dart';
import 'package:lumen/core/result.dart';
import 'package:lumen/application/attempts/grade_attempt_use_case.dart';
import 'package:lumen/domain/entities/attempt.dart';
import 'package:lumen/domain/entities/audit_log_entry.dart';
import 'package:lumen/domain/entities/exam.dart';
import 'package:lumen/domain/enums.dart';
import 'package:lumen/domain/repositories/attempt_repository.dart';
import 'package:lumen/domain/repositories/audit_log_repository.dart';
import 'package:lumen/domain/repositories/exam_repository.dart';

/// FR-RS-07: a teacher scores one essay answer by hand. Once every essay
/// in the attempt has a mark, this re-invokes [GradeAttemptUseCase] so the
/// attempt leaves `partiallyGraded` in exactly the same code path used for
/// the original auto-score.
class MarkEssayAnswerUseCase {
  MarkEssayAnswerUseCase({
    required AttemptRepository attemptRepository,
    required ExamRepository examRepository,
    required AuditLogRepository auditLogRepository,
    required GradeAttemptUseCase gradeAttemptUseCase,
    required IdGenerator idGenerator,
    required Clock clock,
    required String deviceId,
  })  : _attempts = attemptRepository,
        _exams = examRepository,
        _auditLog = auditLogRepository,
        _grade = gradeAttemptUseCase,
        _ids = idGenerator,
        _clock = clock,
        _deviceId = deviceId;

  final AttemptRepository _attempts;
  final ExamRepository _exams;
  final AuditLogRepository _auditLog;
  final GradeAttemptUseCase _grade;
  final IdGenerator _ids;
  final Clock _clock;
  final String _deviceId;

  Future<Result<Attempt>> call({
    required String attemptId,
    required String questionId,
    required double marksAwarded,
    required String actorId,
  }) async {
    if (marksAwarded < 0) {
      return const Result.err(ValidationFailure('Marks cannot be negative'));
    }
    final attempt = await _attempts.findById(attemptId);
    if (attempt == null) {
      return const Result.err(NotFoundFailure('Attempt not found'));
    }
    if (attempt.status != AttemptStatus.partiallyGraded && attempt.status != AttemptStatus.graded) {
      return Result.err(InvalidStateFailure(
        'Cannot mark an essay on an attempt that is ${attempt.status.name}',
      ));
    }
    final answer = await _attempts.findAnswer(attemptId, questionId);
    if (answer == null) {
      return const Result.err(NotFoundFailure('No answer found for this question'));
    }
    if (answer.questionType != QuestionType.essay) {
      return const Result.err(ValidationFailure('Only essay answers can be marked manually'));
    }

    final examQuestions = await _exams.listExamQuestions(attempt.examId);
    ExamQuestion? matching;
    for (final eq in examQuestions) {
      if (eq.questionId == questionId) {
        matching = eq;
        break;
      }
    }
    if (matching == null || matching.snapshot == null) {
      return const Result.err(UnexpectedFailure('Question snapshot not found for this exam'));
    }
    final available = matching.marksFor(matching.snapshot!);
    if (marksAwarded > available) {
      return Result.err(ValidationFailure('Marks cannot exceed the $available available for this question'));
    }

    final now = _clock.now();
    await _attempts.upsertAnswer(Answer(
      id: answer.id,
      attemptId: answer.attemptId,
      questionId: answer.questionId,
      questionType: answer.questionType,
      response: answer.response,
      isFlagged: answer.isFlagged,
      savedAt: answer.savedAt,
      marksAwarded: marksAwarded,
    ));

    await _auditLog.append(AuditLogEntry(
      id: _ids.generate(),
      actorId: actorId,
      action: 'attempt.mark_essay',
      entity: 'attempt',
      entityId: attempt.id,
      after: {'questionId': questionId, 'marksAwarded': marksAwarded},
      at: now,
      deviceId: _deviceId,
    ));

    final remaining = await _attempts.listAnswers(attemptId);
    final stillPending = remaining.any(
      (a) => a.questionType == QuestionType.essay && a.marksAwarded == null,
    );
    if (!stillPending) {
      final graded = await _grade(attemptId: attemptId);
      if (graded.isErr) {
        return Result.err(graded.failureOrNull!);
      }
    }

    final finalAttempt = await _attempts.findById(attemptId);
    return Result.ok(finalAttempt ?? attempt);
  }
}
