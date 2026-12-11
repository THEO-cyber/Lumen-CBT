import 'package:equatable/equatable.dart';

/// An append-only record of a sensitive action (FR-SA-10, NFR-13).
/// [before]/[after] are JSON snapshots of the changed fields, not whole rows.
class AuditLogEntry extends Equatable {
  const AuditLogEntry({
    required this.id,
    required this.actorId,
    required this.action,
    required this.entity,
    required this.entityId,
    this.before,
    this.after,
    this.reason,
    required this.at,
    required this.deviceId,
  });

  final String id;
  final String actorId;

  /// Short machine-readable verb, e.g. "attempt.force_submit".
  final String action;
  final String entity;
  final String entityId;
  final Map<String, dynamic>? before;
  final Map<String, dynamic>? after;

  /// Required for sensitive actions such as granting extra time or
  /// force-submitting (FR-SA-05, FR-SA-06).
  final String? reason;
  final DateTime at;
  final String deviceId;

  @override
  List<Object?> get props =>
      [id, actorId, action, entity, entityId, before, after, reason, at, deviceId];
}
