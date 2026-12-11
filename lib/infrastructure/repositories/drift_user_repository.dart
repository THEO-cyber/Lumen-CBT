import 'package:drift/drift.dart';

import 'package:lumen/domain/entities/user_account.dart';
import 'package:lumen/domain/enums.dart';
import 'package:lumen/domain/repositories/user_repository.dart';
import 'package:lumen/infrastructure/db/app_database.dart';

class DriftUserRepository implements UserRepository {
  DriftUserRepository(this._db, {required String deviceId}) : _deviceId = deviceId;

  final AppDatabase _db;
  final String _deviceId;

  @override
  Future<UserAccount?> findByUsername(String username) async {
    final row = await (_db.select(_db.users)
          ..where((t) => t.username.equals(username) & t.deletedAt.isNull()))
        .getSingleOrNull();
    return row == null ? null : toEntity(row);
  }

  @override
  Future<UserAccount?> findById(String id) async {
    final row = await (_db.select(_db.users)
          ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
        .getSingleOrNull();
    return row == null ? null : toEntity(row);
  }

  @override
  Future<void> insert(UserAccount user) async {
    await _db.into(_db.users).insert(toCompanion(user, deviceId: _deviceId));
  }

  @override
  Future<void> update(UserAccount user) async {
    await (_db.update(_db.users)..where((t) => t.id.equals(user.id)))
        .write(toCompanion(user, deviceId: _deviceId));
  }

  @override
  Future<bool> anyUserExists() async {
    final row = await (_db.select(_db.users)..limit(1)).getSingleOrNull();
    return row != null;
  }

  @override
  Future<List<UserAccount>> listByRole(UserRole role) async {
    final rows = await (_db.select(_db.users)
          ..where((t) => t.role.equals(role.name) & t.deletedAt.isNull()))
        .get();
    return rows.map(toEntity).toList();
  }
}

UserAccount toEntity(UserRow row) => UserAccount(
      id: row.id,
      role: UserRole.values.byName(row.role),
      username: row.username,
      passwordHash: row.passwordHash,
      fullName: row.fullName,
      status: AccountStatus.values.byName(row.status),
      failedLogins: row.failedLogins,
      lockedUntil: row.lockedUntil,
      mustChangePassword: row.mustChangePassword,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
      deletedAt: row.deletedAt,
    );

UsersCompanion toCompanion(UserAccount user, {required String deviceId}) =>
    UsersCompanion.insert(
      id: user.id,
      role: user.role.name,
      username: user.username,
      passwordHash: user.passwordHash,
      fullName: user.fullName,
      status: Value(user.status.name),
      failedLogins: Value(user.failedLogins),
      lockedUntil: Value(user.lockedUntil),
      mustChangePassword: Value(user.mustChangePassword),
      createdAt: user.createdAt,
      updatedAt: user.updatedAt,
      deletedAt: Value(user.deletedAt),
      originDeviceId: deviceId,
    );
