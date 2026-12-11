import 'package:lumen/core/clock.dart';
import 'package:lumen/core/failures.dart';
import 'package:lumen/core/id_generator.dart';
import 'package:lumen/core/result.dart';
import 'package:lumen/domain/attempt_state_machine.dart';
import 'package:lumen/domain/entities/attempt.dart';
import 'package:lumen/domain/entities/audit_log_entry.dart';
import 'package:lumen/domain/repositories/attempt_repository.dart';
import 'package:lumen/domain/repositories/audit_log_repository.dart';
import 'package:lumen/domain/repositories/exam_repository.dart';

/// FR-SA-06: lets a SuperAdmin send an auto- or admin-submitted attempt
/// back to the student, once only ([Attempt.reopenCount] guards this,
/// since the transition table allows `adminReopens` from either status
/// but says nothing about how many times). The student gets a fresh full
/// duration from the moment of reopening, still capped by the exam
/// window, rather than whatever sliver of the original deadline remained.
class ReopenAttemptUseCase {
  ReopenAttemptUseCase({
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

  static const _machine = AttemptStateMachine();

  Future<Result<Attempt>> call({
    required String attemptId,
    required String actorId,
    required String reason,
  }) async {
    if (reason.trim().isEmpty) {
      return const Result.err(ValidationFailure('A reason is required to reopen an attempt'));
    }
    final attempt = await _attempts.findById(attemptId);
    if (attempt == null) {
      return const Result.err(NotFoundFailure('Attempt not found'));
    }
    if (attempt.reopenCount > 0) {
      return const Result.err(InvalidStateFailure('An attempt may only be reopened once'));
    }
    if (!_machine.canFire(attempt.status, AttemptEvent.adminReopens)) {
      return Result.err(InvalidStateFailure(
        'Cannot reopen an attempt that is ${attempt.status.name}',
      ));
    }
    final exam = await _exams.findById(attempt.examId);
    if (exam == null) {
      return const Result.err(UnexpectedFailure('Exam no longer exists'));
    }

    final now = _clock.now();
    final byDuration = now.add(Duration(minutes: exam.durationMin));
    final reopened = Attempt(
      id: attempt.id,
      examId: attempt.examId,
      studentId: attempt.studentId,
      status: _machine.next(attempt.status, AttemptEvent.adminReopens)!,
      startedAt: attempt.startedAt,
      deadlineAt: byDuration.isBefore(exam.windowClose) ? byDuration : exam.windowClose,
      submittedAt: null,
      submitType: null,
      extraTimeSec: attempt.extraTimeSec,
      questionOrder: attempt.questionOrder,
      focusLossCount: attempt.focusLossCount,
      isPreview: attempt.isPreview,
      reopenCount: attempt.reopenCount + 1,
    );
    await _attempts.save(reopened);

    await _auditLog.append(AuditLogEntry(
      id: _ids.generate(),
      actorId: actorId,
      action: 'attempt.reopen',
      entity: 'attempt',
      entityId: attempt.id,
      reason: reason,
      at: now,
      deviceId: _deviceId,
    ));

    return Result.ok(reopened);
  }
}
