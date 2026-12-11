import 'package:lumen/domain/entities/audit_log_entry.dart';

abstract class AuditLogRepository {
  Future<void> append(AuditLogEntry entry);
  Future<List<AuditLogEntry>> listRecent({int limit = 100});
  Future<List<AuditLogEntry>> listForEntity(String entity, String entityId);
}
