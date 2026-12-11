import 'dart:convert';

import 'package:drift/drift.dart';

import 'package:lumen/domain/entities/answer_key.dart';
import 'package:lumen/domain/entities/exam.dart';
import 'package:lumen/domain/entities/question.dart';
import 'package:lumen/domain/enums.dart';
import 'package:lumen/domain/repositories/exam_repository.dart';
import 'package:lumen/infrastructure/db/app_database.dart';

class DriftExamRepository implements ExamRepository {
  DriftExamRepository(this._db, {required String deviceId}) : _deviceId = deviceId;

  final AppDatabase _db;
  final String _deviceId;

  @override
  Future<void> create(Exam exam) async {
    await _db.into(_db.exams).insert(_toCompanion(exam));
  }

  @override
  Future<void> update(Exam exam) async {
    await (_db.update(_db.exams)..where((t) => t.id.equals(exam.id)))
        .write(_toCompanion(exam));
  }

  @override
  Future<Exam?> findById(String id) async {
    final row = await (_db.select(_db.exams)
          ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
        .getSingleOrNull();
    return row == null ? null : toEntity(row);
  }

  @override
  Future<List<Exam>> listForClass(String classId) async {
    final rows = await (_db.select(_db.exams)
          ..where((t) => t.classId.equals(classId) & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.windowOpen)]))
        .get();
    return rows.map(toEntity).toList();
  }

  @override
  Future<List<Exam>> listForSubjects(Set<String> subjectIds) async {
    if (subjectIds.isEmpty) return [];
    final rows = await (_db.select(_db.exams)
          ..where((t) => t.subjectId.isIn(subjectIds) & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.windowOpen)]))
        .get();
    return rows.map(toEntity).toList();
  }

  @override
  Future<List<Exam>> listAll() async {
    final rows = await (_db.select(_db.exams)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.windowOpen)]))
        .get();
    return rows.map(toEntity).toList();
  }

  @override
  Future<List<Exam>> listByStatus(ExamStatus status) async {
    final rows = await (_db.select(_db.exams)
          ..where((t) => t.status.equals(status.name) & t.deletedAt.isNull()))
        .get();
    return rows.map(toEntity).toList();
  }

  @override
  Future<void> setQuestions(String examId, List<ExamQuestion> questions) async {
    await _db.transaction(() async {
      await (_db.delete(_db.examQuestions)..where((t) => t.examId.equals(examId))).go();
      for (final eq in questions) {
        await _db.into(_db.examQuestions).insert(_toExamQuestionCompanion(eq));
      }
    });
  }

  @override
  Future<List<ExamQuestion>> listExamQuestions(String examId) async {
    final rows = await (_db.select(_db.examQuestions)
          ..where((t) => t.examId.equals(examId) & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .get();
    return rows.map(_examQuestionEntity).toList();
  }

  @override
  Future<void> publish(Exam publishedExam, Map<String, Question> snapshots) async {
    await _db.transaction(() async {
      await (_db.update(_db.exams)..where((t) => t.id.equals(publishedExam.id)))
          .write(_toCompanion(publishedExam));
      for (final entry in snapshots.entries) {
        final question = entry.value;
        final snapshotJson = jsonEncode({
          'id': question.id,
          'subjectId': question.subjectId,
          'type': question.type.name,
          'stem': question.stem,
          'mediaPath': question.mediaPath,
          'marks': question.marks,
          'difficulty': question.difficulty.name,
          'topicId': question.topicId,
          'explanation': question.explanation,
          'answerKey': question.answerKey?.toJson(),
          'options': question.options
              .map((o) => {
                    'id': o.id,
                    'questionId': o.questionId,
                    'label': o.label,
                    'text': o.text,
                    'isCorrect': o.isCorrect,
                    'order': o.order,
                    'matchGroup': o.matchGroup,
                  })
              .toList(),
        });
        await (_db.update(_db.examQuestions)..where((t) => t.id.equals(entry.key)))
            .write(ExamQuestionsCompanion(snapshot: Value(snapshotJson)));
      }
    });
  }

  @override
  Future<void> assignStudents(String examId, List<String> studentIds) async {
    final now = DateTime.now().toUtc();
    await _db.batch((batch) {
      for (final studentId in studentIds) {
        batch.insert(
          _db.examAssignments,
          ExamAssignmentsCompanion.insert(
            id: '$examId:$studentId',
            examId: examId,
            studentId: studentId,
            createdAt: now,
            updatedAt: now,
            originDeviceId: _deviceId,
          ),
          mode: InsertMode.insertOrIgnore,
        );
      }
    });
  }

  @override
  Future<List<String>> listAssignedStudentIds(String examId) async {
    final rows = await (_db.select(_db.examAssignments)
          ..where((t) => t.examId.equals(examId) & t.deletedAt.isNull()))
        .get();
    return rows.map((r) => r.studentId).toList();
  }

  @override
  Future<List<String>> listAssignedExamIds(String studentId) async {
    final rows = await (_db.select(_db.examAssignments)
          ..where((t) => t.studentId.equals(studentId) & t.deletedAt.isNull()))
        .get();
    return rows.map((r) => r.examId).toList();
  }

  @override
  Future<bool> isStudentAssigned(String examId, String studentId) async {
    final row = await (_db.select(_db.examAssignments)
          ..where((t) =>
              t.examId.equals(examId) &
              t.studentId.equals(studentId) &
              t.deletedAt.isNull())
          ..limit(1))
        .getSingleOrNull();
    return row != null;
  }

  ExamsCompanion _toCompanion(Exam exam) => ExamsCompanion.insert(
        id: exam.id,
        title: exam.title,
        subjectId: exam.subjectId,
        classId: exam.classId,
        durationMin: exam.durationMin,
        windowOpen: exam.windowOpen,
        windowClose: exam.windowClose,
        instructions: Value(exam.instructions),
        passMark: exam.passMark,
        totalMarks: Value(exam.totalMarks),
        numberOfQuestions: exam.numberOfQuestions,
        shuffleQuestions: Value(exam.shuffleQuestions),
        shuffleOptions: Value(exam.shuffleOptions),
        navigationMode: Value(exam.navigationMode.name),
        releasePolicy: Value(exam.releasePolicy.name),
        status: Value(exam.status.name),
        negativeMarkPerWrong: Value(exam.negativeMarkPerWrong),
        createdAt: exam.createdAt,
        updatedAt: exam.updatedAt,
        deletedAt: Value(exam.deletedAt),
        originDeviceId: _deviceId,
      );

  ExamQuestionsCompanion _toExamQuestionCompanion(ExamQuestion eq) =>
      ExamQuestionsCompanion.insert(
        id: eq.id,
        examId: eq.examId,
        questionId: eq.questionId,
        sortOrder: eq.order,
        marksOverride: Value(eq.marksOverride),
        snapshot: const Value(null),
        createdAt: DateTime.now().toUtc(),
        updatedAt: DateTime.now().toUtc(),
        originDeviceId: _deviceId,
      );

  ExamQuestion _examQuestionEntity(ExamQuestionRow row) => ExamQuestion(
        id: row.id,
        examId: row.examId,
        questionId: row.questionId,
        order: row.sortOrder,
        marksOverride: row.marksOverride,
        snapshot: row.snapshot == null ? null : _questionFromSnapshot(row.snapshot!),
      );

  Question _questionFromSnapshot(String snapshotJson) {
    final json = jsonDecode(snapshotJson) as Map<String, dynamic>;
    final type = QuestionType.values.byName(json['type'] as String);
    return Question(
      id: json['id'] as String,
      subjectId: json['subjectId'] as String,
      type: type,
      stem: json['stem'] as String,
      mediaPath: json['mediaPath'] as String?,
      marks: (json['marks'] as num).toDouble(),
      difficulty: Difficulty.values.byName(json['difficulty'] as String),
      topicId: json['topicId'] as String?,
      explanation: json['explanation'] as String?,
      answerKey: AnswerKey.fromJson(type, json['answerKey'] as Map<String, dynamic>?),
      options: (json['options'] as List)
          .map((o) => QuestionOption(
                id: o['id'] as String,
                questionId: o['questionId'] as String,
                label: o['label'] as String,
                text: o['text'] as String,
                isCorrect: o['isCorrect'] as bool,
                order: o['order'] as int,
                matchGroup: o['matchGroup'] as String?,
              ))
          .toList(),
      // Snapshot has no independent lifecycle timestamps; it is frozen at
      // publish time, so it reuses the exam_question row's bookkeeping.
      createdAt: DateTime.now().toUtc(),
      updatedAt: DateTime.now().toUtc(),
    );
  }
}

Exam toEntity(ExamRow row) => Exam(
      id: row.id,
      title: row.title,
      subjectId: row.subjectId,
      classId: row.classId,
      durationMin: row.durationMin,
      windowOpen: row.windowOpen,
      windowClose: row.windowClose,
      instructions: row.instructions,
      passMark: row.passMark,
      totalMarks: row.totalMarks,
      numberOfQuestions: row.numberOfQuestions,
      shuffleQuestions: row.shuffleQuestions,
      shuffleOptions: row.shuffleOptions,
      navigationMode: NavigationMode.values.byName(row.navigationMode),
      releasePolicy: ReleasePolicy.values.byName(row.releasePolicy),
      status: ExamStatus.values.byName(row.status),
      negativeMarkPerWrong: row.negativeMarkPerWrong,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
      deletedAt: row.deletedAt,
    );
