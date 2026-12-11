import 'package:equatable/equatable.dart';

import 'package:lumen/core/clock.dart';
import 'package:lumen/domain/attempt_state_machine.dart';
import 'package:lumen/domain/entities/attempt.dart';
import 'package:lumen/domain/entities/exam.dart';
import 'package:lumen/domain/entities/exam_result.dart';
import 'package:lumen/domain/enums.dart';
import 'package:lumen/domain/repositories/attempt_repository.dart';
import 'package:lumen/domain/repositories/exam_repository.dart';
import 'package:lumen/domain/repositories/result_repository.dart';

/// Where a freshly logged-in student should land (section 7.1 step 11,
/// FR-AUTH-06). Exactly one of these is returned, chosen by priority:
/// resume anything in progress, else start anything open, else show a
/// pending-result notice, else show the most recent released result,
/// else say there is nothing to do.
sealed class StudentDestination extends Equatable {
  const StudentDestination();
}

class EnterExam extends StudentDestination {
  const EnterExam(this.exam, {this.resumingAttempt});
  final Exam exam;

  /// Non-null when the student has an in-progress attempt to resume
  /// (FR-TK-07) rather than a fresh one about to be created.
  final Attempt? resumingAttempt;

  @override
  List<Object?> get props => [exam, resumingAttempt];
}

/// The attempt is finished and scored but the release policy has not yet
/// made it visible (`graded`/`partiallyGraded` without a released result).
class ResultPending extends StudentDestination {
  const ResultPending(this.exam);
  final Exam exam;

  @override
  List<Object?> get props => [exam];
}

class ViewResult extends StudentDestination {
  const ViewResult(this.result);
  final ExamResult result;

  @override
  List<Object?> get props => [result];
}

class NoExamAvailable extends StudentDestination {
  const NoExamAvailable();

  @override
  List<Object?> get props => [];
}

class DetermineStudentDestinationUseCase {
  DetermineStudentDestinationUseCase({
    required ExamRepository examRepository,
    required AttemptRepository attemptRepository,
    required ResultRepository resultRepository,
    required Clock clock,
  })  : _exams = examRepository,
        _attempts = attemptRepository,
        _results = resultRepository,
        _clock = clock;

  final ExamRepository _exams;
  final AttemptRepository _attempts;
  final ResultRepository _results;
  final Clock _clock;

  Future<StudentDestination> call({required String studentId}) async {
    final examIds = await _exams.listAssignedExamIds(studentId);
    final now = _clock.now();

    final exams = <String, Exam>{};
    for (final id in examIds) {
      final exam = await _exams.findById(id);
      if (exam != null) exams[id] = exam;
    }

    Attempt? bestResume;
    Exam? bestResumeExam;
    Exam? bestOpenToStart;
    Exam? bestPending;

    for (final exam in exams.values) {
      final latest = await _attempts.findLatestForExamAndStudent(exam.id, studentId);

      if (latest != null && latest.isActive) {
        if (bestResume == null || latest.deadlineAt.isBefore(bestResume.deadlineAt)) {
          bestResume = latest;
          bestResumeExam = exam;
        }
        continue;
      }

      if (latest == null) {
        if (exam.isOpenAt(now) &&
            (bestOpenToStart == null || exam.windowClose.isBefore(bestOpenToStart.windowClose))) {
          bestOpenToStart = exam;
        }
        continue;
      }

      if (AttemptStateMachine.isFinished(latest.status) && latest.status != AttemptStatus.released) {
        bestPending ??= exam;
      }
    }

    if (bestResume != null) {
      return EnterExam(bestResumeExam!, resumingAttempt: bestResume);
    }
    if (bestOpenToStart != null) {
      return EnterExam(bestOpenToStart);
    }
    if (bestPending != null) {
      return ResultPending(bestPending);
    }

    final releasedResults = (await _results.listForStudent(studentId))
        .where((r) => r.isReleased)
        .toList()
      ..sort((a, b) => b.releasedAt!.compareTo(a.releasedAt!));
    if (releasedResults.isNotEmpty) {
      return ViewResult(releasedResults.first);
    }

    return const NoExamAvailable();
  }
}
