import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lumen/l10n/app_localizations.dart';
import 'package:lumen/presentation/providers/session_controller.dart';

/// A consistent "log out" action for every authenticated screen's AppBar.
class LogoutAppBarAction extends ConsumerWidget {
  const LogoutAppBarAction({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return IconButton(
      icon: const Icon(Icons.logout),
      tooltip: AppLocalizations.of(context)!.commonLogOut,
      onPressed: () {
        ref.read(sessionProvider.notifier).logout();
        context.go('/login');
      },
    );
  }
}
