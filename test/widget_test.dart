import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lumen/infrastructure/db/app_database.dart';
import 'package:lumen/presentation/app.dart';
import 'package:lumen/presentation/providers/core_providers.dart';
import 'package:lumen/presentation/router/app_router.dart';

void main() {
  testWidgets('shows the setup wizard on first launch, after the splash screen', (tester) async {
    final db = AppDatabase.memory();
    addTearDown(db.close);

    await tester.pumpWidget(ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        deviceIdProvider.overrideWithValue('test-device'),
        needsSetupProvider.overrideWithValue(true),
      ],
      child: const LumenApp(),
    ));
    // Not pumpAndSettle: the splash screen's logo glow repeats forever
    // until Continue is tapped, so settling would never return.
    await tester.pump(const Duration(milliseconds: 1700));

    expect(find.byKey(const ValueKey('continue')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('continue')));
    await tester.pumpAndSettle();

    expect(find.text('Set up Lumen'), findsOneWidget);
  });

  testWidgets('shows the login screen once setup is already complete, after the splash screen', (tester) async {
    final db = AppDatabase.memory();
    addTearDown(db.close);

    await tester.pumpWidget(ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        deviceIdProvider.overrideWithValue('test-device'),
        needsSetupProvider.overrideWithValue(false),
      ],
      child: const LumenApp(),
    ));
    // Not pumpAndSettle: the splash screen's logo glow repeats forever
    // until Continue is tapped, so settling would never return.
    await tester.pump(const Duration(milliseconds: 1700));

    await tester.tap(find.byKey(const ValueKey('continue')));
    await tester.pumpAndSettle();

    expect(find.text('Enter your exam number to begin'), findsOneWidget);
  });
}
