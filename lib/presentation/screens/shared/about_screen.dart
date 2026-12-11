import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lumen/domain/entities/school.dart';
import 'package:lumen/l10n/app_localizations.dart';
import 'package:lumen/presentation/providers/repository_providers.dart';
import 'package:lumen/presentation/theme/lumen_theme.dart';

/// A plain, static info page: what the app is, which school installation
/// this is, and who built it - reachable from every role's sidebar.
class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  static const _appVersion = '1.0.0';
  static const _developerName = 'Empire Tech';
  static const _contactPhone = '652961292';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(LumenSpacing.lg),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Image.asset('assets/images/lumen_logo.png', width: 56, height: 56),
                const SizedBox(width: LumenSpacing.sm),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Lumen', style: Theme.of(context).textTheme.headlineSmall),
                    Text(
                      l10n.aboutVersionLabel(_appVersion),
                      style: const TextStyle(color: LumenColors.textSecondary),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: LumenSpacing.lg),
            _section(
              context,
              title: l10n.aboutWhatIsLumenTitle,
              child: Text(l10n.aboutWhatIsLumenBody, style: const TextStyle(height: 1.5)),
            ),
            const SizedBox(height: LumenSpacing.md),
            _section(
              context,
              title: l10n.aboutInstallationTitle,
              child: FutureBuilder<School?>(
                future: ref.read(schoolRepositoryProvider).getSchool(),
                builder: (context, snapshot) {
                  final school = snapshot.data;
                  if (school == null) return Text(l10n.aboutInstallationUnavailable);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(school.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                      if (school.motto != null && school.motto!.isNotEmpty)
                        Text(school.motto!, style: const TextStyle(color: LumenColors.textSecondary)),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: LumenSpacing.md),
            _section(
              context,
              title: l10n.aboutDeveloperTitle,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.business_outlined, size: 18, color: LumenColors.primary),
                      const SizedBox(width: LumenSpacing.xs),
                      Text(_developerName, style: const TextStyle(fontWeight: FontWeight.w700)),
                    ],
                  ),
                  const SizedBox(height: LumenSpacing.xs),
                  Row(
                    children: [
                      const Icon(Icons.phone_outlined, size: 18, color: LumenColors.primary),
                      const SizedBox(width: LumenSpacing.xs),
                      SelectableText(_contactPhone),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section(BuildContext context, {required String title, required Widget child}) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(LumenSpacing.md),
        decoration: BoxDecoration(
          color: LumenColors.surface,
          borderRadius: BorderRadius.circular(LumenRadius.md),
          border: Border.all(color: LumenColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: LumenSpacing.xs),
            child,
          ],
        ),
      );
}
