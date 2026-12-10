import 'package:flutter/material.dart';

import '../../core/api/api_error.dart';
import '../../core/api/error_text.dart';
import '../../l10n/app_localizations.dart';

/// Why [password] can't be a new password, checked before sending (slice 1b
/// §4.1); null when it may. Very common passwords are refused by the API.
String? newPasswordProblem(String password, AppLocalizations l10n) {
  final length = password.runes.length;
  if (length == 0) return l10n.errorRequired;
  if (length < 6) return l10n.errorPasswordTooShort;
  if (length > 128) return l10n.errorPasswordTooLong;
  return null;
}

/// [errorText], with wrong-password limits in minutes and the way out (slice 1b §9).
String passwordErrorText(Object error, AppLocalizations l10n) {
  if (error is ApiException && error.code == 'too_many_requests') {
    return l10n.errorTooManyPasswordTries(((error.retryAfter ?? 900) / 60).ceil());
  }
  return errorText(error, l10n);
}

/// A password field with a show/hide button. Never filled in from storage.
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.fieldKey,
    required this.controller,
    required this.label,
    this.error,
    this.helper,
    this.autofocus = false,
    this.autofillHints,
    this.onSubmitted,
  });

  final Key fieldKey;
  final TextEditingController controller;
  final String label;
  final String? error;
  final String? helper;
  final bool autofocus;
  final Iterable<String>? autofillHints;
  final VoidCallback? onSubmitted;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _shown = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TextField(
      key: widget.fieldKey,
      controller: widget.controller,
      autofocus: widget.autofocus,
      obscureText: !_shown,
      autocorrect: false,
      enableSuggestions: false,
      keyboardType: TextInputType.visiblePassword,
      autofillHints: widget.autofillHints,
      textInputAction: widget.onSubmitted == null ? TextInputAction.next : TextInputAction.done,
      onSubmitted: widget.onSubmitted == null ? null : (_) => widget.onSubmitted!(),
      decoration: InputDecoration(
        labelText: widget.label,
        helperText: widget.helper,
        errorText: widget.error,
        errorMaxLines: 3,
        suffixIcon: IconButton(
          tooltip: _shown ? l10n.passwordHide : l10n.passwordShow,
          icon: Icon(_shown ? Icons.visibility_off_outlined : Icons.visibility_outlined),
          onPressed: () => setState(() => _shown = !_shown),
        ),
      ),
    );
  }
}

/// A new password, typed twice. Keys: `<keyPrefix>-password` and `<keyPrefix>-password-confirm`.
class NewPasswordFields extends StatelessWidget {
  const NewPasswordFields({
    super.key,
    required this.password,
    required this.confirm,
    required this.keyPrefix,
    this.passwordError,
    this.confirmError,
    this.label,
    this.autofocus = false,
    this.onSubmitted,
  });

  final TextEditingController password;
  final TextEditingController confirm;
  final String keyPrefix;
  final String? passwordError;
  final String? confirmError;
  final String? label;
  final bool autofocus;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PasswordField(
          fieldKey: ValueKey('$keyPrefix-password'),
          controller: password,
          label: label ?? l10n.passwordLabel,
          helper: l10n.passwordHelper,
          error: passwordError,
          autofocus: autofocus,
          autofillHints: const [AutofillHints.newPassword],
        ),
        const SizedBox(height: 16),
        PasswordField(
          fieldKey: ValueKey('$keyPrefix-password-confirm'),
          controller: confirm,
          label: l10n.confirmPasswordLabel,
          error: confirmError,
          autofillHints: const [AutofillHints.newPassword],
          onSubmitted: onSubmitted,
        ),
      ],
    );
  }
}

class Spinner extends StatelessWidget {
  const Spinner({super.key});

  @override
  Widget build(BuildContext context) =>
      const SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 3));
}
