import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/localization/app_settings.dart';
import '../../app/router/routes.dart';
import '../../app/session/session_providers.dart';
import '../../app/theme/vexon_brand.dart';
import '../../core/api/api_error.dart';
import '../../core/api/error_text.dart';
import '../../core/api/models.dart';
import '../../l10n/app_localizations.dart';
import 'password_widgets.dart';

/// Why a code is sent: the only two times email is needed (slice 1b §1).
enum CodePurpose { createAccount, forgotPassword }

/// A code request in progress: what the person typed and the challenge it started.
class SignInFlow {
  const SignInFlow({required this.identifier, required this.purpose, required this.challenge, required this.sentAt});

  final String identifier;
  final CodePurpose purpose;
  final Challenge challenge;
  final DateTime sentAt;
}

/// A password the signed-in person must choose before going on (slice 1b
/// §3.2–3.4), with the one-time token their code gave. Kept in memory only:
/// if the app is closed first, they set it later through Forgot password.
class PasswordStep {
  const PasswordStep({required this.userId, required this.email, required this.token});

  final String userId;
  final String email;
  final String token;
}

final passwordStepProvider = NotifierProvider<PasswordStepController, PasswordStep?>(PasswordStepController.new);

class PasswordStepController extends Notifier<PasswordStep?> {
  @override
  PasswordStep? build() => null;

  void set(PasswordStep step) => state = step;

  /// Sets the password with the step's token; the step is done.
  Future<void> complete(String password) async {
    final step = state!;
    await ref.read(apiClientProvider).setPassword(password: password, passwordToken: step.token);
    state = null;
  }
}

final signInFlowProvider = NotifierProvider<SignInFlowController, SignInFlow?>(SignInFlowController.new);

class SignInFlowController extends Notifier<SignInFlow?> {
  @override
  SignInFlow? build() => null;

  Future<void> start(String identifier, CodePurpose purpose) async {
    final language = ref.read(appSettingsProvider).locale.languageCode;
    final challenge = await ref.read(apiClientProvider).startSignIn(identifier, language);
    state = SignInFlow(identifier: identifier, purpose: purpose, challenge: challenge, sentAt: DateTime.now());
  }

  Future<void> verify(String code) async {
    final flow = state!;
    final result = await ref
        .read(apiClientProvider)
        .verifyCode(
          challengeId: flow.challenge.challengeId,
          code: code,
          deviceId: ref.read(deviceIdProvider),
          language: ref.read(appSettingsProvider).locale.languageCode,
        );
    // Set before the session, so the router sees both at once.
    final token = result.passwordToken;
    if (token != null && (flow.purpose == CodePurpose.forgotPassword || !result.hasPassword)) {
      ref
          .read(passwordStepProvider.notifier)
          .set(PasswordStep(userId: result.user.id, email: result.user.email, token: token));
    }
    await ref.read(accountsProvider.notifier).signedIn(result);
    state = null;
  }

  /// Email or phone and password: no email is sent (slice 1b §3.1).
  Future<void> signInWithPassword(String identifier, String password) async {
    final result = await ref
        .read(apiClientProvider)
        .signInWithPassword(identifier: identifier, password: password, deviceId: ref.read(deviceIdProvider));
    await ref.read(accountsProvider.notifier).signedIn(result);
  }
}

/// Email or phone number, and password (slice 1b §3.1).
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _identifier = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _identifierError;
  String? _error;

  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final identifier = _identifier.text.trim();
    setState(() {
      _identifierError = identifier.isEmpty ? l10n.errorRequired : null;
      _error = _password.text.isEmpty ? l10n.errorRequired : null;
    });
    if (_identifierError != null || _error != null) return;
    setState(() => _busy = true);
    try {
      await ref.read(signInFlowProvider.notifier).signInWithPassword(identifier, _password.text);
      // The router moves on once the session is set.
    } on Exception catch (e) {
      _password.clear();
      if (!mounted) return;
      if (e is ApiException && e.code == 'invalid_identifier') {
        setState(() => _identifierError = errorText(e, l10n));
      } else {
        setState(() => _error = passwordErrorText(e, l10n));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.signInTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            VexonBrandHeader(tagline: l10n.appTagline),
            const SizedBox(height: 32),
            Text(l10n.signInPrompt, style: theme.textTheme.titleLarge),
            const SizedBox(height: 16),
            TextField(
              key: const ValueKey('sign-in-identifier'),
              controller: _identifier,
              autofocus: true,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.username],
              style: const TextStyle(fontSize: 20),
              decoration: InputDecoration(hintText: l10n.signInHint, errorText: _identifierError, errorMaxLines: 3),
            ),
            const SizedBox(height: 16),
            PasswordField(
              fieldKey: const ValueKey('sign-in-password'),
              controller: _password,
              label: l10n.passwordLabel,
              error: _error,
              autofillHints: const [AutofillHints.password],
              onSubmitted: _submit,
            ),
            const SizedBox(height: 24),
            FilledButton(
              key: const ValueKey('sign-in-submit'),
              onPressed: _busy ? null : _submit,
              child: _busy ? const Spinner() : Text(l10n.signInAction),
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                key: const ValueKey('sign-in-forgot'),
                onPressed: _busy ? null : () => context.push(Routes.forgotPassword, extra: _identifier.text.trim()),
                child: Text(l10n.forgotPasswordAction),
              ),
            ),
            const Divider(height: 40),
            Text(l10n.noAccountYet, textAlign: TextAlign.center, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 8),
            OutlinedButton(
              key: const ValueKey('sign-in-create'),
              onPressed: _busy ? null : () => context.push(Routes.createAccount),
              child: Text(l10n.createAccountAction),
            ),
          ],
        ),
      ),
    );
  }
}

/// Create account (email) or Forgot password (email or phone): sends the code
/// (slice 1b §3.2, §3.3).
class CodeRequestScreen extends ConsumerStatefulWidget {
  const CodeRequestScreen({super.key, required this.purpose, this.initial});

  final CodePurpose purpose;
  final String? initial;

  @override
  ConsumerState<CodeRequestScreen> createState() => _CodeRequestScreenState();
}

class _CodeRequestScreenState extends ConsumerState<CodeRequestScreen> {
  late final _identifier = TextEditingController(text: widget.initial);
  bool _busy = false;
  String? _error;

  bool get _create => widget.purpose == CodePurpose.createAccount;

  @override
  void dispose() {
    _identifier.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final value = _identifier.text.trim();
    if (value.isEmpty) return setState(() => _error = l10n.errorRequired);
    // An account is created with an email; the phone comes after (§3.2).
    if (_create && !value.contains('@')) return setState(() => _error = l10n.errorInvalidEmail);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(signInFlowProvider.notifier).start(value, widget.purpose);
      if (mounted) unawaited(context.push(Routes.signInCode));
    } on Exception catch (e) {
      if (mounted) setState(() => _error = errorText(e, l10n));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(_create ? l10n.createAccountAction : l10n.forgotPasswordTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(_create ? l10n.createAccountPrompt : l10n.signInPrompt, style: theme.textTheme.titleLarge),
            const SizedBox(height: 16),
            TextField(
              key: const ValueKey('code-request-identifier'),
              controller: _identifier,
              autofocus: true,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              style: const TextStyle(fontSize: 20),
              decoration: InputDecoration(
                hintText: _create ? l10n.createAccountHint : l10n.signInHint,
                errorText: _error,
                errorMaxLines: 3,
              ),
            ),
            const SizedBox(height: 8),
            Text(_create ? l10n.createAccountExplain : l10n.forgotPasswordExplain, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 24),
            FilledButton(
              key: const ValueKey('code-request-continue'),
              onPressed: _busy ? null : _submit,
              child: _busy ? const Spinner() : Text(l10n.continueAction),
            ),
          ],
        ),
      ),
    );
  }
}

/// The 6-digit code from the email. Submits on the sixth digit.
class CodeScreen extends ConsumerStatefulWidget {
  const CodeScreen({super.key});

  @override
  ConsumerState<CodeScreen> createState() => _CodeScreenState();
}

class _CodeScreenState extends ConsumerState<CodeScreen> {
  final _code = TextEditingController();
  Timer? _ticker;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _code.dispose();
    super.dispose();
  }

  int _secondsUntilResend(SignInFlow flow) {
    final elapsed = DateTime.now().difference(flow.sentAt).inSeconds;
    return (flow.challenge.resendAfter - elapsed).clamp(0, flow.challenge.resendAfter);
  }

  Future<void> _verify() async {
    if (_busy || _code.text.length != 6) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(signInFlowProvider.notifier).verify(_code.text);
      // Signed out, the router moves on by itself. Signed in already (a new
      // code for an expired password step), home sends them where they belong.
      if (mounted) context.go(Routes.home);
    } on Exception catch (e) {
      _code.clear();
      if (mounted) setState(() => _error = errorText(e, l10n));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resend(SignInFlow flow) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(signInFlowProvider.notifier).start(flow.identifier, flow.purpose);
      _code.clear();
    } on Exception catch (e) {
      setState(() => _error = errorText(e, l10n));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final flow = ref.watch(signInFlowProvider);
    if (flow == null) return const Scaffold(body: SizedBox.shrink());
    final wait = _secondsUntilResend(flow);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.codeTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(l10n.codeSentTo(flow.identifier), style: theme.textTheme.titleMedium),
            const SizedBox(height: 24),
            TextField(
              key: const ValueKey('sign-in-code'),
              controller: _code,
              autofocus: true,
              enabled: !_busy,
              keyboardType: TextInputType.number,
              autofillHints: const [AutofillHints.oneTimeCode],
              inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 32, letterSpacing: 12, fontWeight: FontWeight.w600),
              onChanged: (value) => value.length == 6 ? _verify() : null,
              decoration: InputDecoration(errorText: _error, errorMaxLines: 3, counterText: ''),
            ),
            if (_busy)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: Spinner()),
              ),
            const SizedBox(height: 16),
            TextButton(
              key: const ValueKey('sign-in-resend'),
              onPressed: wait > 0 || _busy ? null : () => _resend(flow),
              child: Text(wait > 0 ? l10n.codeResendIn(wait) : l10n.codeResend),
            ),
            if (wait == 0) Text(l10n.codeCheckSpam, textAlign: TextAlign.center, style: theme.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

/// Name, phone and, for a new account, the password: asked once after the
/// code (slice 1b §3.2 step 3). The phone is required (§4.7).
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  late final _name = TextEditingController(text: ref.read(sessionProvider)?.user.name);
  late final _phone = TextEditingController(text: ref.read(sessionProvider)?.user.phone);
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  /// Whether this screen asks for the password too. Fixed when it opens, so
  /// the fields stay while the profile is saved after the password.
  late final bool _askPassword = ref.read(passwordStepProvider) != null;
  bool _passwordSet = false;
  bool _busy = false;
  String? _nameError;
  String? _phoneError;
  String? _passwordError;
  String? _confirmError;
  bool _tokenExpired = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final needsPassword = _askPassword && !_passwordSet;
    setState(() {
      _nameError = _name.text.trim().isEmpty ? l10n.errorRequired : null;
      _phoneError = _phone.text.trim().isEmpty ? l10n.errorRequired : null;
      _passwordError = needsPassword ? newPasswordProblem(_password.text, l10n) : null;
      _confirmError = needsPassword && _passwordError == null && _confirm.text != _password.text
          ? l10n.errorPasswordsDiffer
          : null;
      _tokenExpired = false;
    });
    if (_nameError != null || _phoneError != null || _passwordError != null || _confirmError != null) return;
    setState(() => _busy = true);
    try {
      if (needsPassword) {
        try {
          await ref.read(passwordStepProvider.notifier).complete(_password.text);
          _passwordSet = true;
        } on Exception catch (e) {
          if (!mounted) return;
          return setState(() {
            _passwordError = passwordErrorText(e, l10n);
            _tokenExpired = e is ApiException && e.code == 'password_token_invalid';
          });
        }
      }
      await ref.read(accountsProvider.notifier).updateProfile(name: _name.text.trim(), phone: _phone.text.trim());
    } on Exception catch (e) {
      if (mounted) setState(() => _phoneError = errorText(e, l10n));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final showPassword = _askPassword && !_passwordSet;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileTitle), automaticallyImplyLeading: false),
      body: SafeArea(
        child: AutofillGroup(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              TextField(
                key: const ValueKey('profile-name'),
                controller: _name,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                autofillHints: const [AutofillHints.name],
                decoration: InputDecoration(labelText: l10n.nameLabel, errorText: _nameError),
              ),
              const SizedBox(height: 16),
              TextField(
                key: const ValueKey('profile-phone'),
                controller: _phone,
                keyboardType: TextInputType.phone,
                autofillHints: const [AutofillHints.telephoneNumber],
                decoration: InputDecoration(
                  labelText: l10n.phoneLabel,
                  hintText: '09…',
                  helperText: l10n.phoneHelper,
                  errorText: _phoneError,
                  errorMaxLines: 3,
                ),
              ),
              if (showPassword) ...[
                const SizedBox(height: 16),
                NewPasswordFields(
                  password: _password,
                  confirm: _confirm,
                  passwordError: _passwordError,
                  confirmError: _confirmError,
                  keyPrefix: 'profile',
                ),
                if (_tokenExpired) const NewCodeButton(),
              ],
              const SizedBox(height: 24),
              FilledButton(
                key: const ValueKey('profile-save'),
                onPressed: _busy ? null : _save,
                child: _busy ? const Spinner() : Text(l10n.continueAction),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A password, after a code: Forgot password, or an account that never had
/// one (slice 1b §3.3, §3.4). It can't be skipped.
class SetPasswordScreen extends ConsumerStatefulWidget {
  const SetPasswordScreen({super.key});

  @override
  ConsumerState<SetPasswordScreen> createState() => _SetPasswordScreenState();
}

class _SetPasswordScreenState extends ConsumerState<SetPasswordScreen> {
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  String? _passwordError;
  String? _confirmError;
  bool _tokenExpired = false;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _passwordError = newPasswordProblem(_password.text, l10n);
      _confirmError = _passwordError == null && _confirm.text != _password.text ? l10n.errorPasswordsDiffer : null;
      _tokenExpired = false;
    });
    if (_passwordError != null || _confirmError != null) return;
    setState(() => _busy = true);
    try {
      await ref.read(passwordStepProvider.notifier).complete(_password.text);
      // The router moves on once the step is done.
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() {
        _passwordError = passwordErrorText(e, l10n);
        _tokenExpired = e is ApiException && e.code == 'password_token_invalid';
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.setPasswordTitle), automaticallyImplyLeading: false),
      body: SafeArea(
        child: AutofillGroup(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(l10n.setPasswordExplain, style: theme.textTheme.bodyLarge),
              const SizedBox(height: 16),
              NewPasswordFields(
                password: _password,
                confirm: _confirm,
                passwordError: _passwordError,
                confirmError: _confirmError,
                keyPrefix: 'set-password',
                autofocus: true,
                onSubmitted: _save,
              ),
              if (_tokenExpired) const NewCodeButton(),
              const SizedBox(height: 24),
              FilledButton(
                key: const ValueKey('set-password-save'),
                onPressed: _busy ? null : _save,
                child: _busy ? const Spinner() : Text(l10n.saveAction),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// After an expired password step: a new code to the person's email, then the step again.
class NewCodeButton extends ConsumerStatefulWidget {
  const NewCodeButton({super.key});

  @override
  ConsumerState<NewCodeButton> createState() => _NewCodeButtonState();
}

class _NewCodeButtonState extends ConsumerState<NewCodeButton> {
  bool _busy = false;
  String? _error;

  Future<void> _send() async {
    final l10n = AppLocalizations.of(context);
    final email = ref.read(passwordStepProvider)?.email ?? ref.read(sessionProvider)?.user.email;
    if (email == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(signInFlowProvider.notifier).start(email, CodePurpose.forgotPassword);
      if (mounted) unawaited(context.push(Routes.signInCode));
    } on Exception catch (e) {
      if (mounted) setState(() => _error = errorText(e, l10n));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextButton(
          key: const ValueKey('password-new-code'),
          onPressed: _busy ? null : _send,
          child: Text(l10n.codeResend),
        ),
        if (_error != null) Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
      ],
    );
  }
}

/// Settings → Change password: the current one and a new one (slice 1b §3.5).
class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _current = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  String? _currentError;
  String? _passwordError;
  String? _confirmError;

  @override
  void dispose() {
    _current.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _currentError = _current.text.isEmpty ? l10n.errorRequired : null;
      _passwordError = newPasswordProblem(_password.text, l10n);
      _confirmError = _passwordError == null && _confirm.text != _password.text ? l10n.errorPasswordsDiffer : null;
    });
    if (_currentError != null || _passwordError != null || _confirmError != null) return;
    setState(() => _busy = true);
    try {
      await ref.read(apiClientProvider).setPassword(password: _password.text, currentPassword: _current.text);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.passwordChanged)));
      context.pop();
    } on Exception catch (e) {
      if (!mounted) return;
      final code = e is ApiException ? e.code : null;
      setState(() {
        if (code == 'invalid_credentials') {
          _current.clear();
          _currentError = l10n.errorCurrentPasswordWrong;
        } else if (code != null && code.startsWith('password_')) {
          _passwordError = passwordErrorText(e, l10n);
        } else {
          _currentError = passwordErrorText(e, l10n);
        }
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.changePasswordAction)),
      body: SafeArea(
        child: AutofillGroup(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              PasswordField(
                fieldKey: const ValueKey('change-password-current'),
                controller: _current,
                label: l10n.currentPasswordLabel,
                error: _currentError,
                autofocus: true,
                autofillHints: const [AutofillHints.password],
              ),
              const SizedBox(height: 16),
              NewPasswordFields(
                password: _password,
                confirm: _confirm,
                passwordError: _passwordError,
                confirmError: _confirmError,
                keyPrefix: 'change-password',
                label: l10n.newPasswordLabel,
                onSubmitted: _save,
              ),
              const SizedBox(height: 24),
              FilledButton(
                key: const ValueKey('change-password-save'),
                onPressed: _busy ? null : _save,
                child: _busy ? const Spinner() : Text(l10n.saveAction),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
