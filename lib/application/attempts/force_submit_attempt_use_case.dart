import 'package:lumen/core/clock.dart';
import 'package:lumen/core/failures.dart';
import 'package:lumen/core/id_generator.dart';
import 'package:lumen/core/result.dart';
import 'package:lumen/application/attempts/grade_attempt_use_case.dart';
import 'package:lumen/domain/attempt_state_machine.dart';
import 'package:lumen/domain/entities/attempt.dart';
import 'package:lumen/domain/entities/audit_log_entry.dart';
import 'package:lumen/domain/enums.dart';
import 'package:lumen/domain/repositories/attempt_repository.dart';
import 'package:lumen/domain/repositories/audit_log_repository.dart';

/// FR-SA-06: a SuperAdmin/teacher can end a stuck or disruptive attempt
/// early. Always audit-logged with the actor's reason, since this ends a
/// student's exam before their own deadline.
class ForceSubmitAttemptUseCase {
  ForceSubmitAttemptUseCase({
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

  Future<Result<Attempt>> call({
    required String attemptId,
    required String actorId,
    required String reason,
  }) async {
    if (reason.trim().isEmpty) {
      return const Result.err(ValidationFailure('A reason is required to force-submit an attempt'));
    }
    final attempt = await _attempts.findById(attemptId);
    if (attempt == null) {
      return const Result.err(NotFoundFailure('Attempt not found'));
    }
    if (!_machine.canFire(attempt.status, AttemptEvent.adminForceSubmit)) {
      return Result.err(InvalidStateFailure(
        'Cannot force-submit an attempt that is ${attempt.status.name}',
      ));
    }

    final now = _clock.now();
    final submitted = attempt.copyWith(
      status: _machine.next(attempt.status, AttemptEvent.adminForceSubmit)!,
      submittedAt: now,
      submitType: SubmitType.admin,
    );
    await _attempts.save(submitted);

    await _auditLog.append(AuditLogEntry(
      id: _ids.generate(),
      actorId: actorId,
      action: 'attempt.force_submit',
      entity: 'attempt',
      entityId: attempt.id,
      reason: reason,
      at: now,
      deviceId: _deviceId,
    ));

    final graded = await _grade(attemptId: attemptId);
    if (graded.isErr) {
      return Result.err(graded.failureOrNull!);
    }
    final finalAttempt = await _attempts.findById(attemptId);
    return Result.ok(finalAttempt ?? submitted);
  }
}
