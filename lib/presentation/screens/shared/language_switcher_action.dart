import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lumen/presentation/providers/locale_provider.dart';
import 'package:lumen/presentation/providers/repository_providers.dart';

/// A consistent "switch language" action for every top-level screen's
/// AppBar. Changes [localeProvider] immediately and persists the choice
/// onto the school record (when one exists yet - not during first-launch
/// setup, before any school has been created) so it survives a restart.
class LanguageSwitcherAction extends ConsumerWidget {
  const LanguageSwitcherAction({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    return PopupMenuButton<Locale>(
      tooltip: 'Change language / Changer de langue',
      icon: const Icon(Icons.language),
      initialValue: locale,
      onSelected: (selected) async {
        ref.read(localeProvider.notifier).state = selected;
        final schools = ref.read(schoolRepositoryProvider);
        final school = await schools.getSchool();
        if (school != null) {
          await schools.saveSchool(school.copyWith(locale: selected.languageCode));
        }
      },
      itemBuilder: (context) => const [
        PopupMenuItem(value: Locale('en'), child: Text('English')),
        PopupMenuItem(value: Locale('fr'), child: Text('Français')),
      ],
    );
  }
}
