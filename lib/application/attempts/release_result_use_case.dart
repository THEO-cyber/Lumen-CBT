import 'package:lumen/core/clock.dart';
import 'package:lumen/core/failures.dart';
import 'package:lumen/core/id_generator.dart';
import 'package:lumen/core/result.dart';
import 'package:lumen/domain/attempt_state_machine.dart';
import 'package:lumen/domain/entities/audit_log_entry.dart';
import 'package:lumen/domain/entities/exam_result.dart';
import 'package:lumen/domain/repositories/attempt_repository.dart';
import 'package:lumen/domain/repositories/audit_log_repository.dart';
import 'package:lumen/domain/repositories/result_repository.dart';

/// FR-EX-09: when a exam's release policy is `teacherReleases`, grading
/// stops at `graded` and waits here for a teacher to explicitly publish
/// the score to the student. (The `immediateWithCorrections`/`scoreOnly`
/// policies release automatically inside [GradeAttemptUseCase] instead.)
class ReleaseResultUseCase {
  ReleaseResultUseCase({
    required AttemptRepository attemptRepository,
    required ResultRepository resultRepository,
    required AuditLogRepository auditLogRepository,
    required IdGenerator idGenerator,
    required Clock clock,
    required String deviceId,
  })  : _attempts = attemptRepository,
        _results = resultRepository,
        _auditLog = auditLogRepository,
        _ids = idGenerator,
        _clock = clock,
        _deviceId = deviceId;

  final AttemptRepository _attempts;
  final ResultRepository _results;
  final AuditLogRepository _auditLog;
  final IdGenerator _ids;
  final Clock _clock;
  final String _deviceId;

  static const _machine = AttemptStateMachine();

  Future<Result<ExamResult>> call({required String attemptId, required String actorId}) async {
    final attempt = await _attempts.findById(attemptId);
    if (attempt == null) {
      return const Result.err(NotFoundFailure('Attempt not found'));
    }
    if (!_machine.canFire(attempt.status, AttemptEvent.releasePolicyMet)) {
      return Result.err(InvalidStateFailure(
        'Cannot release an attempt that is ${attempt.status.name}; it must be fully graded first',
      ));
    }
    final result = await _results.findByAttemptId(attemptId);
    if (result == null) {
      return const Result.err(UnexpectedFailure('Attempt is graded but has no result to release'));
    }

    final now = _clock.now();
    await _attempts.save(attempt.copyWith(
      status: _machine.next(attempt.status, AttemptEvent.releasePolicyMet)!,
    ));
    final released = ExamResult(
      id: result.id,
      studentId: result.studentId,
      examId: result.examId,
      attemptId: result.attemptId,
      score: result.score,
      maxScore: result.maxScore,
      grade: result.grade,
      isPass: result.isPass,
      source: result.source,
      releasedAt: now,
      remark: result.remark,
      timeUsedSec: result.timeUsedSec,
      createdAt: result.createdAt,
    );
    await _results.update(released);

    await _auditLog.append(AuditLogEntry(
      id: _ids.generate(),
      actorId: actorId,
      action: 'attempt.release_result',
      entity: 'exam_result',
      entityId: released.id,
      at: now,
      deviceId: _deviceId,
    ));

    return Result.ok(released);
  }
}
