import 'package:drift/drift.dart';

import 'package:lumen/domain/entities/school.dart';
import 'package:lumen/domain/repositories/school_repository.dart';
import 'package:lumen/infrastructure/db/app_database.dart';

class DriftSchoolRepository implements SchoolRepository {
  DriftSchoolRepository(this._db, {required String deviceId}) : _deviceId = deviceId;

  final AppDatabase _db;
  final String _deviceId;

  @override
  Future<School?> getSchool() async {
    final row = await (_db.select(_db.schools)
          ..where((t) => t.deletedAt.isNull())
          ..limit(1))
        .getSingleOrNull();
    return row == null ? null : _toEntity(row);
  }

  @override
  Future<void> saveSchool(School school) async {
    await _db.into(_db.schools).insertOnConflictUpdate(_toCompanion(school));
  }

  @override
  Future<AcademicSession?> getActiveSession() async {
    final row = await (_db.select(_db.academicSessions)
          ..where((t) => t.isActive.equals(true) & t.deletedAt.isNull())
          ..limit(1))
        .getSingleOrNull();
    return row == null
        ? null
        : AcademicSession(
            id: row.id,
            name: row.name,
            isActive: row.isActive,
            createdAt: row.createdAt,
          );
  }

  @override
  Future<void> createSession(AcademicSession session) async {
    await _db.transaction(() async {
      if (session.isActive) {
        await (_db.update(_db.academicSessions)
              ..where((t) => t.isActive.equals(true)))
            .write(const AcademicSessionsCompanion(isActive: Value(false)));
      }
      await _db.into(_db.academicSessions).insert(
            AcademicSessionsCompanion.insert(
              id: session.id,
              name: session.name,
              isActive: Value(session.isActive),
              createdAt: session.createdAt,
              updatedAt: session.createdAt,
              originDeviceId: _deviceId,
            ),
          );
    });
  }

  @override
  Future<List<AcademicSession>> listSessions() async {
    final rows = await (_db.select(_db.academicSessions)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
    return rows
        .map((row) => AcademicSession(
              id: row.id,
              name: row.name,
              isActive: row.isActive,
              createdAt: row.createdAt,
            ))
        .toList();
  }

  School _toEntity(SchoolRow row) => School(
        id: row.id,
        name: row.name,
        gradeScaleId: row.gradeScaleId,
        locale: row.locale,
        logoPath: row.logoPath,
        motto: row.motto,
        createdAt: row.createdAt,
        updatedAt: row.updatedAt,
      );

  SchoolsCompanion _toCompanion(School school) => SchoolsCompanion.insert(
        id: school.id,
        name: school.name,
        gradeScaleId: school.gradeScaleId,
        locale: Value(school.locale),
        logoPath: Value(school.logoPath),
        motto: Value(school.motto),
        createdAt: school.createdAt,
        updatedAt: school.updatedAt,
        originDeviceId: _deviceId,
      );
}
