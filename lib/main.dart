import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';

import 'package:lumen/infrastructure/db/app_database.dart';
import 'package:lumen/infrastructure/db/device_id_provider.dart';
import 'package:lumen/infrastructure/db/encryption_key_store.dart';
import 'package:lumen/infrastructure/repositories/drift_school_repository.dart';
import 'package:lumen/infrastructure/repositories/drift_user_repository.dart';
import 'package:lumen/presentation/app.dart';
import 'package:lumen/presentation/providers/core_providers.dart';
import 'package:lumen/presentation/providers/locale_provider.dart';
import 'package:lumen/presentation/providers/pdf_fonts_provider.dart';
import 'package:lumen/presentation/router/app_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await windowManager.ensureInitialized();
  // Below this, the sidebar shells and fixed-width dialogs (up to 640px)
  // no longer have room to lay out without overflowing, so shrinking the
  // window further is simply disallowed rather than left to degrade.
  await windowManager.setMinimumSize(const Size(1100, 720));

  // The encryption key and device id live in the OS keychain (NFR-07),
  // so fetching them - and opening the encrypted database - is async and
  // must happen before anything in the widget tree can touch the DB.
  final encryptionKey = await EncryptionKeyStore().getOrCreateKey();
  final deviceId = await DeviceIdProvider().getOrCreateDeviceId();
  final database = AppDatabase.open(encryptionKey: encryptionKey);
  final needsSetup = !await DriftUserRepository(database, deviceId: deviceId).anyUserExists();
  final pdfFonts = await loadPdfFonts();
  final school = await DriftSchoolRepository(database, deviceId: deviceId).getSchool();

  runApp(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        deviceIdProvider.overrideWithValue(deviceId),
        needsSetupProvider.overrideWithValue(needsSetup),
        pdfFontsProvider.overrideWithValue(pdfFonts),
        localeProvider.overrideWith((ref) => localeFromTag(school?.locale ?? 'en')),
      ],
      child: const LumenApp(),
    ),
  );
}
