import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lumen/domain/enums.dart';
import 'package:lumen/l10n/app_localizations.dart';
import 'package:lumen/presentation/providers/session_controller.dart';
import 'package:lumen/presentation/providers/use_case_providers.dart';
import 'package:lumen/presentation/screens/shared/language_switcher_action.dart';
import 'package:lumen/presentation/theme/lumen_theme.dart';
import 'package:lumen/presentation/widgets/lumen_background.dart';

/// FR-AUTH-02: the default view asks only for an exam number, since that
/// is the only credential a student ever has. Staff sign in is reached
/// through a secondary "Login as admin" reveal rather than a mode
/// toggle, so the common path (a student, on one of 50+ lab machines)
/// never has to look past a single field.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  bool _staffFormVisible = false;
  final _formKey = GlobalKey<FormState>();
  final _examNumberController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _examNumberController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _toggleStaffForm(bool visible) {
    setState(() {
      _staffFormVisible = visible;
      _error = null;
      _examNumberController.clear();
      _usernameController.clear();
      _passwordController.clear();
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _submitting = true;
      _error = null;
    });

    if (!_staffFormVisible) {
      final result = await ref
          .read(studentLoginUseCaseProvider)
          .call(examNumber: _examNumberController.text.trim());
      if (!mounted) return;
      setState(() => _submitting = false);
      result.when(
        ok: (account) {
          ref.read(sessionProvider.notifier).loginStudent(account);
          context.go('/student');
        },
        err: (failure) => setState(() => _error = failure.message),
      );
    } else {
      final result = await ref.read(staffLoginUseCaseProvider).call(
            username: _usernameController.text.trim(),
            password: _passwordController.text,
          );
      if (!mounted) return;
      setState(() => _submitting = false);
      result.when(
        ok: (user) {
          ref.read(sessionProvider.notifier).loginStaff(user);
          if (user.mustChangePassword) {
            context.go('/change-password', extra: true);
          } else {
            context.go(user.role == UserRole.superAdmin ? '/admin' : '/teacher');
          }
        },
        err: (failure) => setState(() => _error = failure.message),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: const [LanguageSwitcherAction()],
      ),
      body: LumenBackground(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(LumenSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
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
                        Text('Lumen', style: textTheme.displaySmall),
                        const SizedBox(height: LumenSpacing.xs),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          child: Text(
                            _staffFormVisible ? l10n.loginStaffSubtitle : l10n.loginStudentSubtitle,
                            key: ValueKey(_staffFormVisible),
                            style: textTheme.bodyMedium,
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: LumenSpacing.md),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          child: _staffFormVisible ? _staffFields(l10n) : _studentFields(l10n),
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
                              : Text(l10n.loginSubmitButton),
                        ),
                        const SizedBox(height: LumenSpacing.sm),
                        TextButton(
                          onPressed: _submitting ? null : () => _toggleStaffForm(!_staffFormVisible),
                          child: Text(_staffFormVisible ? l10n.loginBackButton : l10n.loginAdminButton),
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

  Widget _studentFields(AppLocalizations l10n) => Column(
        key: const ValueKey('student-fields'),
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
            key: const ValueKey('examNumber'),
            controller: _examNumberController,
            decoration: InputDecoration(labelText: l10n.loginExamNumberLabel),
            validator: (value) => _requiredValidator(value, l10n),
            textInputAction: TextInputAction.done,
            autofocus: true,
            onFieldSubmitted: (_) => _submit(),
          ),
        ],
      );

  Widget _staffFields(AppLocalizations l10n) => Column(
        key: const ValueKey('staff-fields'),
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
            key: const ValueKey('username'),
            controller: _usernameController,
            decoration: InputDecoration(labelText: l10n.setupUsernameLabel),
            validator: (value) => _requiredValidator(value, l10n),
            textInputAction: TextInputAction.next,
            autofocus: true,
          ),
          const SizedBox(height: LumenSpacing.xs),
          TextFormField(
            key: const ValueKey('password'),
            controller: _passwordController,
            decoration: InputDecoration(labelText: l10n.setupPasswordLabel),
            obscureText: true,
            validator: (value) => _requiredValidator(value, l10n),
            onFieldSubmitted: (_) => _submit(),
          ),
        ],
      );

  String? _requiredValidator(String? value, AppLocalizations l10n) =>
      (value == null || value.trim().isEmpty) ? l10n.commonRequired : null;
}
