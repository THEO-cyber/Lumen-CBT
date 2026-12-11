import 'package:window_manager/window_manager.dart';

/// An in-app approximation of exam-session lockdown: fullscreen plus
/// intercepting the OS close button while an attempt is in progress, with
/// no registry/group-policy change to the machine (true OS-level kiosk
/// mode was deliberately out of scope for this build).
///
/// Every call is best-effort: a window-management failure (an unsupported
/// platform, a missing plugin binding in a test harness, ...) must never
/// block a student from taking their exam, so failures are swallowed
/// rather than thrown.
class ExamLockdownController {
  const ExamLockdownController();

  Future<void> enter() async {
    try {
      await windowManager.setFullScreen(true);
      await windowManager.setPreventClose(true);
    } catch (_) {
      // Best-effort only; see class doc.
    }
  }

  Future<void> exit() async {
    try {
      await windowManager.setPreventClose(false);
      await windowManager.setFullScreen(false);
    } catch (_) {
      // Best-effort only; see class doc.
    }
  }
}
