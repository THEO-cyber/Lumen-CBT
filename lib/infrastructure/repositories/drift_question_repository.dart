import 'dart:convert';

import 'package:drift/drift.dart';

import 'package:lumen/domain/entities/answer_key.dart';
import 'package:lumen/domain/entities/question.dart';
import 'package:lumen/domain/enums.dart';
import 'package:lumen/domain/repositories/question_repository.dart';
import 'package:lumen/infrastructure/db/app_database.dart';

class DriftQuestionRepository implements QuestionRepository {
  DriftQuestionRepository(this._db, {required String deviceId}) : _deviceId = deviceId;

  final AppDatabase _db;
  final String _deviceId;

  @override
  Future<void> create(Question question) async {
    await _db.transaction(() async {
      await _db.into(_db.questions).insert(_toQuestionCompanion(question));
      for (final option in question.options) {
        await _db.into(_db.questionOptions).insert(_toOptionCompanion(option));
      }
    });
  }

  @override
  Future<void> createMany(List<Question> questions) async {
    await _db.transaction(() async {
      for (final question in questions) {
        await _db.into(_db.questions).insert(_toQuestionCompanion(question));
        for (final option in question.options) {
          await _db.into(_db.questionOptions).insert(_toOptionCompanion(option));
        }
      }
    });
  }

  @override
  Future<void> update(Question question) async {
    await _db.transaction(() async {
      await (_db.update(_db.questions)..where((t) => t.id.equals(question.id)))
          .write(_toQuestionCompanion(question));
      await (_db.delete(_db.questionOptions)
            ..where((t) => t.questionId.equals(question.id)))
          .go();
      for (final option in question.options) {
        await _db.into(_db.questionOptions).insert(_toOptionCompanion(option));
      }
    });
  }

  @override
  Future<Question?> findById(String id) async {
    final row = await (_db.select(_db.questions)
          ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
        .getSingleOrNull();
    if (row == null) return null;
    final options = await _optionsFor(id);
    return toEntity(row, options);
  }

  @override
  Future<List<Question>> findByIds(List<String> ids) async {
    if (ids.isEmpty) return [];
    final rows = await (_db.select(_db.questions)
          ..where((t) => t.id.isIn(ids) & t.deletedAt.isNull()))
        .get();
    final result = <Question>[];
    for (final row in rows) {
      result.add(toEntity(row, await _optionsFor(row.id)));
    }
    return result;
  }

  @override
  Future<List<Question>> listBySubject(
    String subjectId, {
    String? topicId,
    Difficulty? difficulty,
    QuestionType? type,
  }) async {
    final query = _db.select(_db.questions)
      ..where((t) => t.subjectId.equals(subjectId) & t.deletedAt.isNull());
    if (topicId != null) query.where((t) => t.topicId.equals(topicId));
    if (difficulty != null) query.where((t) => t.difficulty.equals(difficulty.name));
    if (type != null) query.where((t) => t.type.equals(type.name));

    final rows = await query.get();
    final result = <Question>[];
    for (final row in rows) {
      result.add(toEntity(row, await _optionsFor(row.id)));
    }
    return result;
  }

  Future<List<QuestionOptionRow>> _optionsFor(String questionId) => (_db.select(
        _db.questionOptions,
      )
        ..where((t) => t.questionId.equals(questionId))
        ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
      .get();

  QuestionsCompanion _toQuestionCompanion(Question question) =>
      QuestionsCompanion.insert(
        id: question.id,
        subjectId: question.subjectId,
        type: question.type.name,
        stem: question.stem,
        mediaPath: Value(question.mediaPath),
        marks: question.marks,
        difficulty: question.difficulty.name,
        topicId: Value(question.topicId),
        explanation: Value(question.explanation),
        answerKey: Value(
          question.answerKey == null ? null : jsonEncode(question.answerKey!.toJson()),
        ),
        createdAt: question.createdAt,
        updatedAt: question.updatedAt,
        deletedAt: Value(question.deletedAt),
        originDeviceId: _deviceId,
      );

  QuestionOptionsCompanion _toOptionCompanion(QuestionOption option) =>
      QuestionOptionsCompanion.insert(
        id: option.id,
        questionId: option.questionId,
        label: option.label,
        text_: option.text,
        isCorrect: Value(option.isCorrect),
        sortOrder: option.order,
        matchGroup: Value(option.matchGroup),
        createdAt: DateTime.now().toUtc(),
        updatedAt: DateTime.now().toUtc(),
        originDeviceId: _deviceId,
      );
}

Question toEntity(QuestionRow row, List<QuestionOptionRow> optionRows) {
  final type = QuestionType.values.byName(row.type);
  return Question(
    id: row.id,
    subjectId: row.subjectId,
    type: type,
    stem: row.stem,
    mediaPath: row.mediaPath,
    marks: row.marks,
    difficulty: Difficulty.values.byName(row.difficulty),
    topicId: row.topicId,
    explanation: row.explanation,
    answerKey: AnswerKey.fromJson(
      type,
      row.answerKey == null ? null : jsonDecode(row.answerKey!) as Map<String, dynamic>,
    ),
    options: optionRows.map(toOptionEntity).toList(),
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
    deletedAt: row.deletedAt,
  );
}

QuestionOption toOptionEntity(QuestionOptionRow row) => QuestionOption(
      id: row.id,
      questionId: row.questionId,
      label: row.label,
      text: row.text_,
      isCorrect: row.isCorrect,
      order: row.sortOrder,
      matchGroup: row.matchGroup,
    );
