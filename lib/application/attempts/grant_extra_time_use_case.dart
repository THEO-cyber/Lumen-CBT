import 'package:lumen/core/clock.dart';
import 'package:lumen/core/failures.dart';
import 'package:lumen/core/id_generator.dart';
import 'package:lumen/core/result.dart';
import 'package:lumen/domain/entities/attempt.dart';
import 'package:lumen/domain/entities/audit_log_entry.dart';
import 'package:lumen/domain/repositories/attempt_repository.dart';
import 'package:lumen/domain/repositories/audit_log_repository.dart';
import 'package:lumen/domain/repositories/exam_repository.dart';

/// FR-SA-05: extends a stuck or disadvantaged student's deadline by
/// [extraSeconds], still capped at the exam's window close so extra time
/// can never let a student answer after the exam has closed for everyone.
/// Audit-logged with the actor's reason (NFR-13).
class GrantExtraTimeUseCase {
  GrantExtraTimeUseCase({
    required AttemptRepository attemptRepository,
    required ExamRepository examRepository,
    required AuditLogRepository auditLogRepository,
    required IdGenerator idGenerator,
    required Clock clock,
    required String deviceId,
  })  : _attempts = attemptRepository,
        _exams = examRepository,
        _auditLog = auditLogRepository,
        _ids = idGenerator,
        _clock = clock,
        _deviceId = deviceId;

  final AttemptRepository _attempts;
  final ExamRepository _exams;
  final AuditLogRepository _auditLog;
  final IdGenerator _ids;
  final Clock _clock;
  final String _deviceId;

  Future<Result<Attempt>> call({
    required String attemptId,
    required int extraSeconds,
    required String actorId,
    required String reason,
  }) async {
    if (extraSeconds <= 0) {
      return const Result.err(ValidationFailure('Extra time must be a positive number of seconds'));
    }
    if (reason.trim().isEmpty) {
      return const Result.err(ValidationFailure('A reason is required to grant extra time'));
    }
    final attempt = await _attempts.findById(attemptId);
    if (attempt == null) {
      return const Result.err(NotFoundFailure('Attempt not found'));
    }
    if (!attempt.isActive) {
      return const Result.err(
        InvalidStateFailure('Cannot grant extra time to an attempt that is no longer in progress'),
      );
    }
    final exam = await _exams.findById(attempt.examId);
    if (exam == null) {
      return const Result.err(UnexpectedFailure('Exam no longer exists'));
    }

    final now = _clock.now();
    final extended = attempt.deadlineAt.add(Duration(seconds: extraSeconds));
    final updated = attempt.copyWith(
      deadlineAt: extended.isBefore(exam.windowClose) ? extended : exam.windowClose,
      extraTimeSec: attempt.extraTimeSec + extraSeconds,
    );
    await _attempts.save(updated);

    await _auditLog.append(AuditLogEntry(
      id: _ids.generate(),
      actorId: actorId,
      action: 'attempt.grant_extra_time',
      entity: 'attempt',
      entityId: attempt.id,
      before: {'deadlineAt': attempt.deadlineAt.toIso8601String()},
      after: {'deadlineAt': updated.deadlineAt.toIso8601String(), 'extraSeconds': extraSeconds},
      reason: reason,
      at: now,
      deviceId: _deviceId,
    ));

    return Result.ok(updated);
  }
}
