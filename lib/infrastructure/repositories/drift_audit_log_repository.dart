import 'dart:convert';

import 'package:drift/drift.dart';

import 'package:lumen/domain/entities/audit_log_entry.dart';
import 'package:lumen/domain/repositories/audit_log_repository.dart';
import 'package:lumen/infrastructure/db/app_database.dart';

class DriftAuditLogRepository implements AuditLogRepository {
  DriftAuditLogRepository(this._db);

  final AppDatabase _db;

  @override
  Future<void> append(AuditLogEntry entry) async {
    // Append-only: createdAt/originDeviceId *are* entry.at/entry.deviceId,
    // so no other repository ever updates a log row afterwards.
    await _db.into(_db.auditLogs).insert(AuditLogsCompanion.insert(
          id: entry.id,
          actorId: entry.actorId,
          action: entry.action,
          entity: entry.entity,
          entityId: entry.entityId,
          before: Value(entry.before == null ? null : jsonEncode(entry.before)),
          after: Value(entry.after == null ? null : jsonEncode(entry.after)),
          reason: Value(entry.reason),
          createdAt: entry.at,
          updatedAt: entry.at,
          originDeviceId: entry.deviceId,
        ));
  }

  @override
  Future<List<AuditLogEntry>> listRecent({int limit = 100}) async {
    final rows = await (_db.select(_db.auditLogs)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
          ..limit(limit))
        .get();
    return rows.map(_toEntity).toList();
  }

  @override
  Future<List<AuditLogEntry>> listForEntity(String entity, String entityId) async {
    final rows = await (_db.select(_db.auditLogs)
          ..where((t) => t.entity.equals(entity) & t.entityId.equals(entityId))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
    return rows.map(_toEntity).toList();
  }

  AuditLogEntry _toEntity(AuditLogRow row) => AuditLogEntry(
        id: row.id,
        actorId: row.actorId,
        action: row.action,
        entity: row.entity,
        entityId: row.entityId,
        before: row.before == null ? null : jsonDecode(row.before!) as Map<String, dynamic>,
        after: row.after == null ? null : jsonDecode(row.after!) as Map<String, dynamic>,
        reason: row.reason,
        at: row.createdAt,
        deviceId: row.originDeviceId,
      );
}
