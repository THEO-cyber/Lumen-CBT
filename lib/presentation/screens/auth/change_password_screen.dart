import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lumen/domain/enums.dart';
import 'package:lumen/l10n/app_localizations.dart';
import 'package:lumen/presentation/providers/session_controller.dart';
import 'package:lumen/presentation/providers/use_case_providers.dart';
import 'package:lumen/presentation/theme/lumen_theme.dart';
import 'package:lumen/presentation/widgets/lumen_background.dart';

/// FR-AUTH-09: lets a SuperAdmin or Teacher change their own password.
///
/// Reached two ways: [forced] (right after a login where
/// `UserAccount.mustChangePassword` was true - no way back to the app
/// until it's done), or voluntarily from the account menu on either
/// dashboard (a normal, cancellable screen).
class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({this.forced = false, super.key});

  final bool forced;

  @override
  ConsumerState<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    if (!_formKey.currentState!.validate()) return;
    final session = ref.read(sessionProvider);
    if (session is! StaffSession) return;

    setState(() {
      _submitting = true;
      _error = null;
    });
    final result = await ref.read(changePasswordUseCaseProvider).call(
          userId: session.user.id,
          currentPassword: _currentController.text,
          newPassword: _newController.text,
        );
    if (!mounted) return;
    result.when(
      ok: (updated) {
        ref.read(sessionProvider.notifier).updateStaffUser(updated);
        if (widget.forced) {
          context.go(updated.role == UserRole.superAdmin ? '/admin' : '/teacher');
        } else {
          setState(() => _submitting = false);
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(l10n.changePasswordSuccessSnackbar)));
          context.pop();
        }
      },
      err: (failure) => setState(() {
        _submitting = false;
        _error = failure.message;
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !widget.forced,
        title: Text(widget.forced ? l10n.changePasswordForcedTitle : l10n.changePasswordTitle),
      ),
      body: LumenBackground(
        variant: LumenBackgroundVariant.hero,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(LumenSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(LumenSpacing.lg),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.lock_reset, size: 40, color: LumenColors.primary),
                        const SizedBox(height: LumenSpacing.sm),
                        if (widget.forced) ...[
                          Text(
                            l10n.changePasswordForcedSubtitle,
                            style: const TextStyle(color: LumenColors.textSecondary),
                          ),
                          const SizedBox(height: LumenSpacing.md),
                        ],
                        TextFormField(
                          controller: _currentController,
                          obscureText: true,
                          decoration: InputDecoration(labelText: l10n.changePasswordCurrentLabel),
                          validator: (value) =>
                              (value == null || value.isEmpty) ? l10n.commonRequired : null,
                          textInputAction: TextInputAction.next,
                        ),
                        const SizedBox(height: LumenSpacing.sm),
                        TextFormField(
                          controller: _newController,
                          obscureText: true,
                          decoration: InputDecoration(
                            labelText: l10n.changePasswordNewLabel,
                            helperText: l10n.changePasswordHint,
                          ),
                          validator: (value) =>
                              (value == null || value.isEmpty) ? l10n.commonRequired : null,
                          textInputAction: TextInputAction.next,
                        ),
                        const SizedBox(height: LumenSpacing.sm),
                        TextFormField(
                          controller: _confirmController,
                          obscureText: true,
                          decoration: InputDecoration(labelText: l10n.changePasswordConfirmLabel),
                          validator: (value) {
                            if (value == null || value.isEmpty) return l10n.commonRequired;
                            if (value != _newController.text) return l10n.changePasswordMismatchError;
                            return null;
                          },
                          onFieldSubmitted: (_) => _submit(),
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
                              : Text(l10n.changePasswordSubmitButton),
                        ),
                        if (!widget.forced) ...[
                          const SizedBox(height: LumenSpacing.xs),
                          TextButton(
                            onPressed: _submitting ? null : () => context.pop(),
                            child: Text(l10n.commonCancel),
                          ),
                        ],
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
}
