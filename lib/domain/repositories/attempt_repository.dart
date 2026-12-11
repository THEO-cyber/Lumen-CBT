import 'package:lumen/domain/entities/attempt.dart';

abstract class AttemptRepository {
  Future<Attempt?> findActiveForExamAndStudent(String examId, String studentId);

  /// Most recent attempt regardless of status, used to decide whether a
  /// student who logs in again should see the exam or the result
  /// (FR-TK-08, section 7.1 step 11).
  Future<Attempt?> findLatestForExamAndStudent(String examId, String studentId);

  Future<Attempt?> findById(String id);

  /// Inserts [attempt] inside a transaction that first re-checks no other
  /// in-progress attempt exists for (examId, studentId), since that
  /// invariant is enforced here rather than by a DB constraint. Throws
  /// [ConflictFailureException] if one already exists; callers translate
  /// that into a [ConflictFailure] at the use-case boundary.
  Future<Attempt> create(Attempt attempt);

  Future<void> save(Attempt attempt);

  /// In-progress attempts whose deadline is at or before [now]; polled by
  /// the background expiry worker (FR-TK-06).
  Future<List<Attempt>> listExpiredInProgress(DateTime now);

  Future<void> upsertAnswer(Answer answer);
  Future<List<Answer>> listAnswers(String attemptId);
  Future<Answer?> findAnswer(String attemptId, String questionId);
}

/// Thrown by [AttemptRepository.create] when the one-active-attempt
/// invariant would be violated.
class ConflictFailureException implements Exception {
  const ConflictFailureException(this.message);
  final String message;

  @override
  String toString() => message;
}
