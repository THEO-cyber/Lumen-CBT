import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lumen/l10n/app_localizations.dart';
import 'package:lumen/presentation/providers/background_sweep_provider.dart';
import 'package:lumen/presentation/providers/locale_provider.dart';
import 'package:lumen/presentation/router/app_router.dart';
import 'package:lumen/presentation/theme/lumen_theme.dart';

class LumenApp extends ConsumerWidget {
  const LumenApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Starts the background sweep (FR-TK-06 auto-submit + window-status
    // refresh) for as long as this app instance lives; see
    // backgroundSweepProvider's doc comment.
    ref.watch(backgroundSweepProvider);
    return MaterialApp.router(
      title: 'Lumen',
      theme: buildLumenTheme(),
      routerConfig: ref.watch(routerProvider),
      debugShowCheckedModeBanner: false,
      locale: ref.watch(localeProvider),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
    );
  }
}
