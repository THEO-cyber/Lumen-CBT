import 'package:drift/drift.dart';

import 'package:lumen/domain/entities/student_account.dart';
import 'package:lumen/domain/entities/user_account.dart';
import 'package:lumen/domain/repositories/student_repository.dart';
import 'package:lumen/infrastructure/db/app_database.dart';
import 'package:lumen/infrastructure/repositories/drift_user_repository.dart' as user_mapper;

class DriftStudentRepository implements StudentRepository {
  DriftStudentRepository(this._db, {required String deviceId}) : _deviceId = deviceId;

  final AppDatabase _db;
  final String _deviceId;

  @override
  Future<StudentAccount?> findByExamNumber(String examNumber) async {
    final profileRow = await (_db.select(_db.studentProfiles)
          ..where((t) => t.examNumber.equals(examNumber) & t.deletedAt.isNull()))
        .getSingleOrNull();
    if (profileRow == null) return null;
    return _loadAccount(profileRow);
  }

  @override
  Future<StudentAccount?> findByUserId(String userId) async {
    final profileRow = await (_db.select(_db.studentProfiles)
          ..where((t) => t.userId.equals(userId) & t.deletedAt.isNull()))
        .getSingleOrNull();
    if (profileRow == null) return null;
    return _loadAccount(profileRow);
  }

  @override
  Future<bool> examNumberExists(String examNumber) async {
    final row = await (_db.select(_db.studentProfiles)
          ..where((t) => t.examNumber.equals(examNumber))
          ..limit(1))
        .getSingleOrNull();
    return row != null;
  }

  @override
  Future<void> create(StudentAccount account) async {
    await _db.transaction(() async {
      await _db
          .into(_db.users)
          .insert(user_mapper.toCompanion(account.user, deviceId: _deviceId));
      await _db.into(_db.studentProfiles).insert(_toProfileCompanion(account.profile));
    });
  }

  @override
  Future<void> updateProfile(StudentProfile profile) async {
    await (_db.update(_db.studentProfiles)..where((t) => t.userId.equals(profile.userId)))
        .write(_toProfileCompanion(profile));
  }

  @override
  Future<List<StudentAccount>> listByClass(String classId) async {
    final profileRows = await (_db.select(_db.studentProfiles)
          ..where((t) => t.classId.equals(classId) & t.deletedAt.isNull()))
        .get();
    final accounts = <StudentAccount>[];
    for (final profileRow in profileRows) {
      final account = await _loadAccount(profileRow);
      if (account != null) accounts.add(account);
    }
    return accounts;
  }

  @override
  Future<List<StudentAccount>> listAll() async {
    final profileRows = await (_db.select(_db.studentProfiles)..where((t) => t.deletedAt.isNull())).get();
    final accounts = <StudentAccount>[];
    for (final profileRow in profileRows) {
      final account = await _loadAccount(profileRow);
      if (account != null) accounts.add(account);
    }
    return accounts;
  }

  Future<StudentAccount?> _loadAccount(StudentProfileRow profileRow) async {
    final userRow = await (_db.select(_db.users)
          ..where((t) => t.id.equals(profileRow.userId)))
        .getSingleOrNull();
    if (userRow == null) return null;
    return StudentAccount(
      user: user_mapper.toEntity(userRow),
      profile: _toProfileEntity(profileRow),
    );
  }

  StudentProfile _toProfileEntity(StudentProfileRow row) => StudentProfile(
        userId: row.userId,
        examNumber: row.examNumber,
        pinHash: row.pinHash,
        classId: row.classId,
        gender: row.gender,
        matricule: row.matricule,
        createdAt: row.createdAt,
        updatedAt: row.updatedAt,
      );

  StudentProfilesCompanion _toProfileCompanion(StudentProfile profile) =>
      StudentProfilesCompanion.insert(
        id: profile.userId,
        userId: profile.userId,
        examNumber: profile.examNumber,
        pinHash: profile.pinHash,
        classId: profile.classId,
        gender: Value(profile.gender),
        matricule: Value(profile.matricule),
        createdAt: profile.createdAt,
        updatedAt: profile.updatedAt,
        originDeviceId: _deviceId,
      );
}
