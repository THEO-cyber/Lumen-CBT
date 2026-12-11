import 'package:drift/drift.dart';

import 'package:lumen/domain/entities/academic.dart';
import 'package:lumen/domain/repositories/academic_repository.dart';
import 'package:lumen/infrastructure/db/app_database.dart';

class DriftAcademicRepository implements AcademicRepository {
  DriftAcademicRepository(this._db, {required String deviceId}) : _deviceId = deviceId;

  final AppDatabase _db;
  final String _deviceId;

  @override
  Future<void> createClass(SchoolClass schoolClass) async {
    await _db.into(_db.schoolClasses).insert(SchoolClassesCompanion.insert(
          id: schoolClass.id,
          name: schoolClass.name,
          level: schoolClass.level,
          sessionId: schoolClass.sessionId,
          createdAt: schoolClass.createdAt,
          updatedAt: schoolClass.createdAt,
          originDeviceId: _deviceId,
        ));
  }

  @override
  Future<SchoolClass?> findClassById(String id) async {
    final row = await (_db.select(_db.schoolClasses)
          ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
        .getSingleOrNull();
    return row == null ? null : _classEntity(row);
  }

  @override
  Future<List<SchoolClass>> listClasses({String? sessionId}) async {
    final query = _db.select(_db.schoolClasses)
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([(t) => OrderingTerm.asc(t.name)]);
    if (sessionId != null) {
      query.where((t) => t.sessionId.equals(sessionId));
    }
    final rows = await query.get();
    return rows.map(_classEntity).toList();
  }

  @override
  Future<void> createSubject(Subject subject) async {
    await _db.into(_db.subjects).insert(SubjectsCompanion.insert(
          id: subject.id,
          name: subject.name,
          code: subject.code,
          createdAt: subject.createdAt,
          updatedAt: subject.createdAt,
          originDeviceId: _deviceId,
        ));
  }

  @override
  Future<Subject?> findSubjectById(String id) async {
    final row = await (_db.select(_db.subjects)
          ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
        .getSingleOrNull();
    return row == null ? null : _subjectEntity(row);
  }

  @override
  Future<List<Subject>> listSubjects() async {
    final rows = await (_db.select(_db.subjects)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get();
    return rows.map(_subjectEntity).toList();
  }

  @override
  Future<void> assignTeacherSubject(TeacherSubject link) async {
    await _db.into(_db.teacherSubjects).insertOnConflictUpdate(
          TeacherSubjectsCompanion.insert(
            id: link.id,
            teacherId: link.teacherId,
            subjectId: link.subjectId,
            classId: link.classId,
            createdAt: DateTime.now().toUtc(),
            updatedAt: DateTime.now().toUtc(),
            originDeviceId: _deviceId,
          ),
        );
  }

  @override
  Future<List<TeacherSubject>> listTeacherSubjects(String teacherId) async {
    final rows = await (_db.select(_db.teacherSubjects)
          ..where((t) => t.teacherId.equals(teacherId) & t.deletedAt.isNull()))
        .get();
    return rows
        .map((row) => TeacherSubject(
              id: row.id,
              teacherId: row.teacherId,
              subjectId: row.subjectId,
              classId: row.classId,
            ))
        .toList();
  }

  @override
  Future<Set<String>> subjectIdsForTeacher(String teacherId) async {
    final links = await listTeacherSubjects(teacherId);
    return links.map((l) => l.subjectId).toSet();
  }

  @override
  Future<void> createTopic(Topic topic) async {
    await _db.into(_db.topics).insert(TopicsCompanion.insert(
          id: topic.id,
          subjectId: topic.subjectId,
          name: topic.name,
          studyTip: Value(topic.studyTip),
          createdAt: DateTime.now().toUtc(),
          updatedAt: DateTime.now().toUtc(),
          originDeviceId: _deviceId,
        ));
  }

  @override
  Future<List<Topic>> listTopics(String subjectId) async {
    final rows = await (_db.select(_db.topics)
          ..where((t) => t.subjectId.equals(subjectId) & t.deletedAt.isNull()))
        .get();
    return rows
        .map((row) => Topic(
              id: row.id,
              subjectId: row.subjectId,
              name: row.name,
              studyTip: row.studyTip,
            ))
        .toList();
  }

  SchoolClass _classEntity(SchoolClassRow row) => SchoolClass(
        id: row.id,
        name: row.name,
        level: row.level,
        sessionId: row.sessionId,
        createdAt: row.createdAt,
      );

  Subject _subjectEntity(SubjectRow row) => Subject(
        id: row.id,
        name: row.name,
        code: row.code,
        createdAt: row.createdAt,
      );
}
