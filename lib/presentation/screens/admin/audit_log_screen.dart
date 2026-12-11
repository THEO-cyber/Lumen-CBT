import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lumen/domain/entities/audit_log_entry.dart';
import 'package:lumen/l10n/app_localizations.dart';
import 'package:lumen/presentation/providers/repository_providers.dart';
import 'package:lumen/presentation/screens/shared/empty_state.dart';
import 'package:lumen/presentation/theme/lumen_theme.dart';

/// FR-SA-10/NFR-13: a read-only view of every sensitive action taken on
/// this installation (force-submits, extra time, reopens, essay marks,
/// result releases), newest first.
class AuditLogScreen extends ConsumerStatefulWidget {
  const AuditLogScreen({super.key});

  @override
  ConsumerState<AuditLogScreen> createState() => _AuditLogScreenState();
}

class _AuditLogScreenState extends ConsumerState<AuditLogScreen> {
  List<AuditLogEntry> _entries = [];
  Map<String, String> _actorNamesById = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    setState(() => _loading = true);
    final entries = await ref.read(auditLogRepositoryProvider).listRecent(limit: 200);
    final actorIds = entries.map((e) => e.actorId).toSet();
    final names = <String, String>{};
    for (final id in actorIds) {
      final user = await ref.read(userRepositoryProvider).findById(id);
      names[id] = user?.fullName ?? id;
    }
    if (!mounted) return;
    setState(() {
      _entries = entries;
      _actorNamesById = names;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return _loading
        ? const Center(child: CircularProgressIndicator())
        : _entries.isEmpty
            ? EmptyState(icon: Icons.history_rounded, message: l10n.auditLogEmpty)
            : ListView.separated(
                padding: const EdgeInsets.all(LumenSpacing.lg),
                itemCount: _entries.length,
                separatorBuilder: (_, _) => const Divider(),
                itemBuilder: (context, index) {
                  final entry = _entries[index];
                  final actorName = _actorNamesById[entry.actorId] ?? entry.actorId;
                  return ListTile(
                    leading: const Icon(Icons.history),
                    title: Text(entry.action),
                    subtitle: Text(
                      [
                        l10n.auditLogActorLine(actorName, entry.entity, entry.entityId),
                        if (entry.reason != null) l10n.auditLogReasonLine(entry.reason!),
                      ].join('\n'),
                    ),
                    trailing: Text(entry.at.toLocal().toString(), style: const TextStyle(fontSize: 12)),
                    isThreeLine: entry.reason != null,
                  );
                },
              );
  }
}
