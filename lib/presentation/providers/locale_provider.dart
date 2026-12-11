import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The active UI language (section 2.4's EN/FR bilingual constraint).
/// Overridden in `main()` with the school's configured locale
/// ([School.locale]); the language switcher changes this immediately and
/// also persists the new value onto the school record so it survives a
/// restart.
final localeProvider = StateProvider<Locale>((ref) => const Locale('en'));

const supportedAppLocales = [Locale('en'), Locale('fr')];

Locale localeFromTag(String tag) =>
    supportedAppLocales.firstWhere((l) => l.languageCode == tag, orElse: () => const Locale('en'));
