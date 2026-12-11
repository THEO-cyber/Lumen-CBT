import 'package:lumen/domain/repositories/attempt_repository.dart';

/// FR-TK-13's companion signal: each time the exam window loses OS focus
/// (alt-tab, minimise) while an attempt is active, the count goes up one.
/// It is a soft, visible-to-teacher-only signal, not an enforcement
/// mechanism (nothing here submits or blocks the attempt), so failures are
/// swallowed rather than surfaced: a dropped count must never crash or
/// interrupt a student mid-exam.
class RecordFocusLossUseCase {
  RecordFocusLossUseCase({required AttemptRepository attemptRepository})
      : _attempts = attemptRepository;

  final AttemptRepository _attempts;

  Future<void> call({required String attemptId}) async {
    final attempt = await _attempts.findById(attemptId);
    if (attempt == null || !attempt.isActive) return;
    await _attempts.save(attempt.copyWith(focusLossCount: attempt.focusLossCount + 1));
  }
}
