import 'dart:math';

import 'package:lumen/core/clock.dart';
import 'package:lumen/core/failures.dart';
import 'package:lumen/core/id_generator.dart';
import 'package:lumen/core/result.dart';
import 'package:lumen/domain/attempt_state_machine.dart';
import 'package:lumen/domain/entities/attempt.dart';
import 'package:lumen/domain/entities/audit_log_entry.dart';
import 'package:lumen/domain/entities/exam.dart';
import 'package:lumen/domain/enums.dart';
import 'package:lumen/domain/repositories/attempt_repository.dart';
import 'package:lumen/domain/repositories/audit_log_repository.dart';
import 'package:lumen/domain/repositories/exam_repository.dart';

/// Section 7.1 steps 2-6: having already authenticated the student, this
/// decides whether they resume an in-progress sitting, are blocked because
/// they already finished one, or start a brand-new one.
class StartAttemptUseCase {
  StartAttemptUseCase({
    required ExamRepository examRepository,
    required AttemptRepository attemptRepository,
    required AuditLogRepository auditLogRepository,
    required IdGenerator idGenerator,
    required Clock clock,
    required String deviceId,
    Random? random,
  })  : _exams = examRepository,
        _attempts = attemptRepository,
        _auditLog = auditLogRepository,
        _ids = idGenerator,
        _clock = clock,
        _deviceId = deviceId,
        _random = random ?? Random.secure();

  final ExamRepository _exams;
  final AttemptRepository _attempts;
  final AuditLogRepository _auditLog;
  final IdGenerator _ids;
  final Clock _clock;
  final String _deviceId;
  final Random _random;

  /// [isPreview] lets a teacher/SuperAdmin sit the exam without the
  /// assignment/window checks and without counting toward results
  /// (FR-EX-10); it is never set from student-facing code.
  Future<Result<Attempt>> call({
    required String examId,
    required String studentId,
    bool isPreview = false,
  }) async {
    final exam = await _exams.findById(examId);
    if (exam == null) {
      return const Result.err(NotFoundFailure('Exam not found'));
    }

    final now = _clock.now();

    if (!isPreview) {
      final assigned = await _exams.isStudentAssigned(examId, studentId);
      if (!assigned) {
        return const Result.err(
          PermissionFailure('This student is not assigned to this exam'),
        );
      }
      if (!exam.isOpenAt(now)) {
        return const Result.err(
          TimingFailure('This exam is not open right now'),
        );
      }

      final active = await _attempts.findActiveForExamAndStudent(examId, studentId);
      if (active != null) {
        return Result.ok(active);
      }

      final latest = await _attempts.findLatestForExamAndStudent(examId, studentId);
      if (latest != null && AttemptStateMachine.isFinished(latest.status)) {
        return const Result.err(InvalidStateFailure(
          'This exam has already been submitted and cannot be started again',
        ));
      }
    }

    final examQuestions = await _exams.listExamQuestions(examId);
    if (examQuestions.isEmpty) {
      return const Result.err(UnexpectedFailure('Exam has no questions to attempt'));
    }
    final ordered = [...examQuestions]..sort((a, b) => a.order.compareTo(b.order));
    var questionOrder = ordered.map((eq) => eq.id).toList();
    if (exam.shuffleQuestions) {
      questionOrder = [...questionOrder]..shuffle(_random);
    }

    final deadline = _deadlineFor(exam: exam, startedAt: now, extraTimeSec: 0);
    final attempt = Attempt(
      id: _ids.generate(),
      examId: examId,
      studentId: studentId,
      status: AttemptStatus.inProgress,
      startedAt: now,
      deadlineAt: deadline,
      extraTimeSec: 0,
      questionOrder: questionOrder,
      focusLossCount: 0,
      isPreview: isPreview,
      reopenCount: 0,
    );

    Attempt created;
    try {
      created = await _attempts.create(attempt);
    } on ConflictFailureException catch (e) {
      return Result.err(ConflictFailure(e.message));
    }

    if (!isPreview) {
      await _auditLog.append(AuditLogEntry(
        id: _ids.generate(),
        actorId: studentId,
        action: 'attempt.start',
        entity: 'attempt',
        entityId: created.id,
        after: {'examId': examId},
        at: now,
        deviceId: _deviceId,
      ));
    }

    return Result.ok(created);
  }

  /// section 7: `min(startedAt + duration + extraTime, exam.windowClose)`.
  DateTime _deadlineFor({
    required Exam exam,
    required DateTime startedAt,
    required int extraTimeSec,
  }) {
    final byDuration = startedAt.add(Duration(minutes: exam.durationMin, seconds: extraTimeSec));
    return byDuration.isBefore(exam.windowClose) ? byDuration : exam.windowClose;
  }
}
