import 'package:lumen/core/clock.dart';
import 'package:lumen/core/id_generator.dart';
import 'package:lumen/application/attempts/grade_attempt_use_case.dart';
import 'package:lumen/domain/attempt_state_machine.dart';
import 'package:lumen/domain/entities/audit_log_entry.dart';
import 'package:lumen/domain/enums.dart';
import 'package:lumen/domain/repositories/attempt_repository.dart';
import 'package:lumen/domain/repositories/audit_log_repository.dart';

/// FR-TK-06: the crash-proof safety net. Meant to be polled every few
/// seconds by a background worker (not itself a `Timer` — that belongs to
/// the infrastructure layer) so a student who closes the laptop, loses
/// power, or simply never clicks submit is still cut off at their deadline.
///
/// Idempotent by construction: [AttemptRepository.listExpiredInProgress]
/// only ever returns attempts still `inProgress`, so an attempt this run
/// already auto-submitted is never picked up again.
class AutoSubmitExpiredAttemptsUseCase {
  AutoSubmitExpiredAttemptsUseCase({
    required AttemptRepository attemptRepository,
    required AuditLogRepository auditLogRepository,
    required GradeAttemptUseCase gradeAttemptUseCase,
    required IdGenerator idGenerator,
    required Clock clock,
    required String deviceId,
  })  : _attempts = attemptRepository,
        _auditLog = auditLogRepository,
        _grade = gradeAttemptUseCase,
        _ids = idGenerator,
        _clock = clock,
        _deviceId = deviceId;

  final AttemptRepository _attempts;
  final AuditLogRepository _auditLog;
  final GradeAttemptUseCase _grade;
  final IdGenerator _ids;
  final Clock _clock;
  final String _deviceId;

  static const _machine = AttemptStateMachine();

  /// Returns how many attempts were auto-submitted this pass.
  Future<int> call() async {
    final now = _clock.now();
    final expired = await _attempts.listExpiredInProgress(now);
    var count = 0;
    for (final attempt in expired) {
      if (!_machine.canFire(attempt.status, AttemptEvent.deadlineReached)) {
        continue;
      }
      final submitted = attempt.copyWith(
        status: _machine.next(attempt.status, AttemptEvent.deadlineReached)!,
        submittedAt: attempt.deadlineAt,
        submitType: SubmitType.auto,
      );
      await _attempts.save(submitted);

      if (!attempt.isPreview) {
        await _auditLog.append(AuditLogEntry(
          id: _ids.generate(),
          actorId: attempt.studentId,
          action: 'attempt.auto_submit',
          entity: 'attempt',
          entityId: attempt.id,
          at: now,
          deviceId: _deviceId,
        ));
      }

      await _grade(attemptId: attempt.id);
      count++;
    }
    return count;
  }
}
