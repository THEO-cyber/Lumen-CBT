import 'package:lumen/core/clock.dart';
import 'package:lumen/domain/enums.dart';
import 'package:lumen/domain/repositories/exam_repository.dart';

/// Sweeps `scheduled -> open -> closed` purely for display (dashboards,
/// badges); access control never depends on this running promptly, since
/// `Exam.isOpenAt` already checks the window timestamps directly (see its
/// doc comment). Run this periodically alongside the attempt-expiry
/// worker (FR-TK-06's background job).
class RefreshExamWindowStatusesUseCase {
  RefreshExamWindowStatusesUseCase({
    required ExamRepository examRepository,
    required Clock clock,
  })  : _exams = examRepository,
        _clock = clock;

  final ExamRepository _exams;
  final Clock _clock;

  Future<int> call() async {
    final now = _clock.now();
    var transitioned = 0;

    for (final exam in await _exams.listByStatus(ExamStatus.scheduled)) {
      if (!now.isBefore(exam.windowOpen)) {
        await _exams.update(exam.copyWith(status: ExamStatus.open, updatedAt: now));
        transitioned++;
      }
    }
    for (final exam in await _exams.listByStatus(ExamStatus.open)) {
      if (!now.isBefore(exam.windowClose)) {
        await _exams.update(exam.copyWith(status: ExamStatus.closed, updatedAt: now));
        transitioned++;
      }
    }
    return transitioned;
  }
}
