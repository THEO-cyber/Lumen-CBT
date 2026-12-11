import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lumen/presentation/providers/use_case_providers.dart';

/// FR-TK-06's crash-proof net and the scheduled/open/closed window sweep,
/// running for as long as the app is open rather than only while a
/// student happens to have the exam screen open (that screen also runs
/// its own client-side auto-submit for a tight countdown, but a machine
/// that crashes, or simply never opens the exam screen again, still
/// needs this to cut attempts off and flip exam statuses on schedule).
///
/// Reading this provider once (e.g. from the app root widget) starts the
/// sweep and keeps it alive for the provider's lifetime; disposing the
/// [ProviderScope] cancels the timer.
final backgroundSweepProvider = Provider<void>((ref) {
  final refreshWindows = ref.watch(refreshExamWindowStatusesUseCaseProvider);
  final autoSubmit = ref.watch(autoSubmitExpiredAttemptsUseCaseProvider);

  Future<void> tick() async {
    await refreshWindows();
    await autoSubmit();
  }

  tick(); // also run once immediately, so a crash is caught on relaunch.
  final timer = Timer.periodic(const Duration(seconds: 20), (_) => tick());
  ref.onDispose(timer.cancel);
});
