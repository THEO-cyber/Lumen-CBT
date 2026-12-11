import 'package:drift/drift.dart';

import 'package:lumen/domain/entities/exam_result.dart';
import 'package:lumen/domain/enums.dart';
import 'package:lumen/domain/repositories/result_repository.dart';
import 'package:lumen/infrastructure/db/app_database.dart';

class DriftResultRepository implements ResultRepository {
  DriftResultRepository(this._db, {required String deviceId}) : _deviceId = deviceId;

  final AppDatabase _db;
  final String _deviceId;

  @override
  Future<void> create(ExamResult result) async {
    await _db.into(_db.examResults).insert(_toCompanion(result));
  }

  @override
  Future<void> update(ExamResult result) async {
    await (_db.update(_db.examResults)..where((t) => t.id.equals(result.id)))
        .write(_toCompanion(result));
  }

  @override
  Future<ExamResult?> findByAttemptId(String attemptId) async {
    final row = await (_db.select(_db.examResults)
          ..where((t) => t.attemptId.equals(attemptId) & t.deletedAt.isNull()))
        .getSingleOrNull();
    return row == null ? null : _toEntity(row);
  }

  @override
  Future<ExamResult?> findByStudentAndExam(String studentId, String examId) async {
    final row = await (_db.select(_db.examResults)
          ..where((t) =>
              t.studentId.equals(studentId) &
              t.examId.equals(examId) &
              t.deletedAt.isNull()))
        .getSingleOrNull();
    return row == null ? null : _toEntity(row);
  }

  @override
  Future<List<ExamResult>> listForStudent(String studentId) async {
    final rows = await (_db.select(_db.examResults)
          ..where((t) => t.studentId.equals(studentId) & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
    return rows.map(_toEntity).toList();
  }

  @override
  Future<List<ExamResult>> listAll() async {
    final rows = await (_db.select(_db.examResults)..where((t) => t.deletedAt.isNull())).get();
    return rows.map(_toEntity).toList();
  }

  ExamResultsCompanion _toCompanion(ExamResult result) => ExamResultsCompanion.insert(
        id: result.id,
        studentId: result.studentId,
        examId: Value(result.examId),
        attemptId: Value(result.attemptId),
        score: result.score,
        maxScore: result.maxScore,
        grade: result.grade,
        isPass: result.isPass,
        source: result.source.name,
        releasedAt: Value(result.releasedAt),
        remark: Value(result.remark),
        timeUsedSec: result.timeUsedSec,
        createdAt: result.createdAt,
        updatedAt: result.createdAt,
        originDeviceId: _deviceId,
      );

  ExamResult _toEntity(ExamResultRow row) => ExamResult(
        id: row.id,
        studentId: row.studentId,
        examId: row.examId,
        attemptId: row.attemptId,
        score: row.score,
        maxScore: row.maxScore,
        grade: row.grade,
        isPass: row.isPass,
        source: ResultSource.values.byName(row.source),
        releasedAt: row.releasedAt,
        remark: row.remark,
        timeUsedSec: row.timeUsedSec,
        createdAt: row.createdAt,
      );
}
