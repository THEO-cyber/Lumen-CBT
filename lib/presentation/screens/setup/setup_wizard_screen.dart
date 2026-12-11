import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lumen/l10n/app_localizations.dart';
import 'package:lumen/presentation/providers/locale_provider.dart';
import 'package:lumen/presentation/providers/session_controller.dart';
import 'package:lumen/presentation/providers/use_case_providers.dart';
import 'package:lumen/presentation/theme/lumen_theme.dart';
import 'package:lumen/presentation/widgets/lumen_background.dart';

/// FR-AUTH-01: runs once, on first launch, to create the school profile
/// and the first SuperAdmin account together.
class SetupWizardScreen extends ConsumerStatefulWidget {
  const SetupWizardScreen({super.key});

  @override
  ConsumerState<SetupWizardScreen> createState() => _SetupWizardScreenState();
}

class _SetupWizardScreenState extends ConsumerState<SetupWizardScreen> {
  final _formKey = GlobalKey<FormState>();
  final _schoolNameController = TextEditingController();
  final _mottoController = TextEditingController();
  final _adminNameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  String _gradeScaleId = 'gce-a-u';
  Locale _locale = const Locale('en');
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _schoolNameController.dispose();
    _mottoController.dispose();
    _adminNameController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _submitting = true;
      _error = null;
    });

    final motto = _mottoController.text.trim();
    final result = await ref.read(setupSuperAdminUseCaseProvider).call(
          schoolName: _schoolNameController.text.trim(),
          adminFullName: _adminNameController.text.trim(),
          adminUsername: _usernameController.text.trim(),
          adminPassword: _passwordController.text,
          locale: _locale.languageCode,
          gradeScaleId: _gradeScaleId,
          motto: motto.isEmpty ? null : motto,
        );

    if (!mounted) return;
    setState(() => _submitting = false);
    result.when(
      ok: (admin) {
        ref.read(localeProvider.notifier).state = _locale;
        ref.read(sessionProvider.notifier).loginStaff(admin);
        context.go('/admin');
      },
      err: (failure) => setState(() => _error = failure.message),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: LumenBackground(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(LumenSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(LumenSpacing.lg),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset('assets/images/lumen_logo.png', width: 56, height: 56),
                        const SizedBox(height: LumenSpacing.xs),
                        Text(l10n.setupTitle, style: textTheme.headlineMedium),
                        const SizedBox(height: LumenSpacing.xs),
                        Text(l10n.setupSubtitle, style: textTheme.bodyMedium),
                        const SizedBox(height: LumenSpacing.md),
                        Text(l10n.setupSchoolSectionTitle, style: textTheme.titleMedium),
                        const SizedBox(height: LumenSpacing.xs),
                        TextFormField(
                          controller: _schoolNameController,
                          decoration: InputDecoration(labelText: l10n.setupSchoolNameLabel),
                          validator: (value) => _requiredValidator(value, l10n),
                        ),
                        const SizedBox(height: LumenSpacing.xs),
                        TextFormField(
                          controller: _mottoController,
                          decoration: InputDecoration(labelText: l10n.setupMottoLabel),
                        ),
                        const SizedBox(height: LumenSpacing.xs),
                        DropdownButtonFormField<String>(
                          initialValue: _gradeScaleId,
                          decoration: InputDecoration(labelText: l10n.setupGradingScaleLabel),
                          items: [
                            DropdownMenuItem(value: 'gce-a-u', child: Text(l10n.setupGradeScaleGce)),
                            DropdownMenuItem(value: 'fr-0-20', child: Text(l10n.setupGradeScaleFr)),
                          ],
                          onChanged: (value) => setState(() => _gradeScaleId = value ?? _gradeScaleId),
                        ),
                        const SizedBox(height: LumenSpacing.xs),
                        DropdownButtonFormField<Locale>(
                          initialValue: _locale,
                          decoration: InputDecoration(labelText: l10n.setupLanguageLabel),
                          items: const [
                            DropdownMenuItem(value: Locale('en'), child: Text('English')),
                            DropdownMenuItem(value: Locale('fr'), child: Text('Français')),
                          ],
                          onChanged: (value) {
                            if (value == null) return;
                            setState(() => _locale = value);
                            ref.read(localeProvider.notifier).state = value;
                          },
                        ),
                        const SizedBox(height: LumenSpacing.md),
                        Text(l10n.setupAdminSectionTitle, style: textTheme.titleMedium),
                        const SizedBox(height: LumenSpacing.xs),
                        TextFormField(
                          controller: _adminNameController,
                          decoration: InputDecoration(labelText: l10n.setupFullNameLabel),
                          validator: (value) => _requiredValidator(value, l10n),
                        ),
                        const SizedBox(height: LumenSpacing.xs),
                        TextFormField(
                          controller: _usernameController,
                          decoration: InputDecoration(labelText: l10n.setupUsernameLabel),
                          validator: (value) => _requiredValidator(value, l10n),
                        ),
                        const SizedBox(height: LumenSpacing.xs),
                        TextFormField(
                          controller: _passwordController,
                          decoration: InputDecoration(labelText: l10n.setupPasswordLabel),
                          obscureText: true,
                          validator: (value) =>
                              (value == null || value.length < 8) ? l10n.setupPasswordTooShort : null,
                        ),
                        const SizedBox(height: LumenSpacing.xs),
                        TextFormField(
                          controller: _confirmController,
                          decoration: InputDecoration(labelText: l10n.setupConfirmPasswordLabel),
                          obscureText: true,
                          validator: (value) =>
                              value != _passwordController.text ? l10n.setupPasswordMismatch : null,
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: LumenSpacing.sm),
                          Text(_error!, style: const TextStyle(color: LumenColors.danger)),
                        ],
                        const SizedBox(height: LumenSpacing.md),
                        ElevatedButton(
                          onPressed: _submitting ? null : _submit,
                          child: _submitting
                              ? const SizedBox(
                                  height: 18,
                                  width: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                )
                              : Text(l10n.setupSubmitButton),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String? _requiredValidator(String? value, AppLocalizations l10n) =>
      (value == null || value.trim().isEmpty) ? l10n.commonRequired : null;
}
