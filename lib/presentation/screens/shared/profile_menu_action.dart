import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lumen/l10n/app_localizations.dart';
import 'package:lumen/presentation/providers/session_controller.dart';
import 'package:lumen/presentation/theme/lumen_theme.dart';

enum _ProfileMenuItem { changePassword, logout }

/// Replaces a bare logout icon with a clickable identity chip (avatar +
/// name) that opens a small menu - "change password" (staff only) and
/// "logout" - rather than exposing logout itself as a single stray icon.
class ProfileMenuAction extends ConsumerWidget {
  const ProfileMenuAction({this.showChangePassword = true, super.key});

  final bool showChangePassword;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final session = ref.watch(sessionProvider);
    final name = switch (session) {
      StaffSession(user: final u) => u.fullName,
      StudentSession(account: final a) => a.user.fullName,
      _ => '',
    };
    final initial = name.isEmpty ? '?' : name.trim()[0].toUpperCase();

    return PopupMenuButton<_ProfileMenuItem>(
      tooltip: name,
      offset: const Offset(0, 44),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(LumenRadius.sm)),
      itemBuilder: (context) => [
        if (showChangePassword)
          PopupMenuItem(
            value: _ProfileMenuItem.changePassword,
            child: Row(
              children: [
                const Icon(Icons.lock_reset, size: 18, color: LumenColors.textSecondary),
                const SizedBox(width: LumenSpacing.sm),
                Text(l10n.commonChangePassword),
              ],
            ),
          ),
        PopupMenuItem(
          value: _ProfileMenuItem.logout,
          child: Row(
            children: [
              const Icon(Icons.logout, size: 18, color: LumenColors.danger),
              const SizedBox(width: LumenSpacing.sm),
              Text(l10n.commonLogOut),
            ],
          ),
        ),
      ],
      onSelected: (item) {
        switch (item) {
          case _ProfileMenuItem.changePassword:
            context.push('/change-password', extra: false);
          case _ProfileMenuItem.logout:
            ref.read(sessionProvider.notifier).logout();
            context.go('/login');
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: LumenSpacing.sm, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 15,
              backgroundColor: LumenColors.primary.withValues(alpha: 0.12),
              foregroundColor: LumenColors.primary,
              child: Text(initial, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
            ),
            const SizedBox(width: LumenSpacing.xs),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 120),
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: LumenColors.textPrimary),
              ),
            ),
            const Icon(Icons.expand_more, size: 18, color: LumenColors.textSecondary),
          ],
        ),
      ),
    );
  }
}
