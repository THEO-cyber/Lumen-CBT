import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lumen/core/clock.dart';
import 'package:lumen/core/id_generator.dart';
import 'package:lumen/core/security/password_hasher.dart';
import 'package:lumen/infrastructure/db/app_database.dart';
import 'package:lumen/presentation/services/exam_lockdown_controller.dart';

/// Overridden in `main()` once the real, encrypted [AppDatabase] has been
/// opened (opening it needs the encryption key from the OS keychain
/// first, which is async - see [EncryptionKeyStore]).
final appDatabaseProvider = Provider<AppDatabase>(
  (ref) => throw UnimplementedError('appDatabaseProvider must be overridden in main()'),
);

/// Overridden in `main()` with this installation's stable device id
/// (see [DeviceIdProvider]); stamped onto every row this session writes.
final deviceIdProvider = Provider<String>(
  (ref) => throw UnimplementedError('deviceIdProvider must be overridden in main()'),
);

final clockProvider = Provider<Clock>((ref) => const SystemClock());

final idGeneratorProvider = Provider<IdGenerator>((ref) => const UuidV7Generator());

final passwordHasherProvider = Provider<PasswordHasher>((ref) => PasswordHasher());

/// In-app exam-session lockdown (fullscreen + close-intercept); overridden
/// with a fake in widget tests, since the real implementation drives a
/// native window_manager plugin channel that no test harness registers.
final examLockdownControllerProvider = Provider<ExamLockdownController>(
  (ref) => const ExamLockdownController(),
);
