import 'dart:convert';

import 'package:drift/drift.dart';

import 'package:lumen/domain/entities/attempt.dart';
import 'package:lumen/domain/entities/question_response.dart';
import 'package:lumen/domain/enums.dart';
import 'package:lumen/domain/repositories/attempt_repository.dart';
import 'package:lumen/infrastructure/db/app_database.dart';

class DriftAttemptRepository implements AttemptRepository {
  DriftAttemptRepository(this._db, {required String deviceId}) : _deviceId = deviceId;

  final AppDatabase _db;
  final String _deviceId;

  @override
  Future<Attempt?> findActiveForExamAndStudent(String examId, String studentId) async {
    final row = await (_db.select(_db.attempts)
          ..where((t) =>
              t.examId.equals(examId) &
              t.studentId.equals(studentId) &
              t.status.equals(AttemptStatus.inProgress.name) &
              t.deletedAt.isNull()))
        .getSingleOrNull();
    return row == null ? null : toEntity(row);
  }

  @override
  Future<Attempt?> findLatestForExamAndStudent(String examId, String studentId) async {
    final row = await (_db.select(_db.attempts)
          ..where((t) =>
              t.examId.equals(examId) &
              t.studentId.equals(studentId) &
              t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.startedAt)])
          ..limit(1))
        .getSingleOrNull();
    return row == null ? null : toEntity(row);
  }

  @override
  Future<Attempt?> findById(String id) async {
    final row =
        await (_db.select(_db.attempts)..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : toEntity(row);
  }

  @override
  Future<Attempt> create(Attempt attempt) async {
    return _db.transaction(() async {
      final existing = await (_db.select(_db.attempts)
            ..where((t) =>
                t.examId.equals(attempt.examId) &
                t.studentId.equals(attempt.studentId) &
                t.status.equals(AttemptStatus.inProgress.name) &
                t.deletedAt.isNull()))
          .getSingleOrNull();
      if (existing != null) {
        // Re-checked inside the transaction: section 6.2's "one active
        // attempt per (exam, student)" invariant, enforced here because
        // SQLite has no portable partial-unique-index through drift.
        throw const ConflictFailureException(
          'An in-progress attempt already exists for this exam and student',
        );
      }
      await _db.into(_db.attempts).insert(_toCompanion(attempt));
      return attempt;
    });
  }

  @override
  Future<void> save(Attempt attempt) async {
    await (_db.update(_db.attempts)..where((t) => t.id.equals(attempt.id)))
        .write(_toCompanion(attempt));
  }

  @override
  Future<List<Attempt>> listExpiredInProgress(DateTime now) async {
    final rows = await (_db.select(_db.attempts)
          ..where((t) =>
              t.status.equals(AttemptStatus.inProgress.name) &
              t.deadlineAt.isSmallerOrEqualValue(now) &
              t.deletedAt.isNull()))
        .get();
    return rows.map(toEntity).toList();
  }

  @override
  Future<void> upsertAnswer(Answer answer) async {
    await _db.into(_db.answers).insertOnConflictUpdate(_toAnswerCompanion(answer));
  }

  @override
  Future<List<Answer>> listAnswers(String attemptId) async {
    final rows =
        await (_db.select(_db.answers)..where((t) => t.attemptId.equals(attemptId))).get();
    return rows.map(_answerEntity).toList();
  }

  @override
  Future<Answer?> findAnswer(String attemptId, String questionId) async {
    final row = await (_db.select(_db.answers)
          ..where((t) => t.attemptId.equals(attemptId) & t.questionId.equals(questionId)))
        .getSingleOrNull();
    return row == null ? null : _answerEntity(row);
  }

  AttemptsCompanion _toCompanion(Attempt attempt) => AttemptsCompanion.insert(
        id: attempt.id,
        examId: attempt.examId,
        studentId: attempt.studentId,
        status: attempt.status.name,
        startedAt: attempt.startedAt,
        deadlineAt: attempt.deadlineAt,
        submittedAt: Value(attempt.submittedAt),
        submitType: Value(attempt.submitType?.name),
        extraTimeSec: Value(attempt.extraTimeSec),
        questionOrder: jsonEncode(attempt.questionOrder),
        focusLossCount: Value(attempt.focusLossCount),
        isPreview: Value(attempt.isPreview),
        reopenCount: Value(attempt.reopenCount),
        createdAt: attempt.startedAt,
        updatedAt: DateTime.now().toUtc(),
        originDeviceId: _deviceId,
      );

  AnswersCompanion _toAnswerCompanion(Answer answer) => AnswersCompanion.insert(
        id: answer.id,
        attemptId: answer.attemptId,
        questionId: answer.questionId,
        questionType: answer.questionType.name,
        response: jsonEncode(answer.response.toJson()),
        isFlagged: Value(answer.isFlagged),
        savedAt: answer.savedAt,
        marksAwarded: Value(answer.marksAwarded),
        createdAt: answer.savedAt,
        updatedAt: answer.savedAt,
        originDeviceId: _deviceId,
      );

  Answer _answerEntity(AnswerRow row) {
    final type = QuestionType.values.byName(row.questionType);
    final json = jsonDecode(row.response) as Map<String, dynamic>;
    return Answer(
      id: row.id,
      attemptId: row.attemptId,
      questionId: row.questionId,
      questionType: type,
      response: QuestionResponse.fromJson(type, json),
      isFlagged: row.isFlagged,
      savedAt: row.savedAt,
      marksAwarded: row.marksAwarded,
    );
  }
}

Attempt toEntity(AttemptRow row) => Attempt(
      id: row.id,
      examId: row.examId,
      studentId: row.studentId,
      status: AttemptStatus.values.byName(row.status),
      startedAt: row.startedAt,
      deadlineAt: row.deadlineAt,
      submittedAt: row.submittedAt,
      submitType: row.submitType == null ? null : SubmitType.values.byName(row.submitType!),
      extraTimeSec: row.extraTimeSec,
      questionOrder: (jsonDecode(row.questionOrder) as List).map((e) => e.toString()).toList(),
      focusLossCount: row.focusLossCount,
      isPreview: row.isPreview,
      reopenCount: row.reopenCount,
    );
