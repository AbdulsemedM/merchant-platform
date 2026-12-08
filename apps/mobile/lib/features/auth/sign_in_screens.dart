import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/localization/app_settings.dart';
import '../../app/router/routes.dart';
import '../../app/session/session_providers.dart';
import '../../core/api/error_text.dart';
import '../../core/api/models.dart';
import '../../l10n/app_localizations.dart';

/// A sign-in in progress: what the person typed and the challenge it started.
class SignInFlow {
  const SignInFlow({required this.identifier, required this.challenge, required this.sentAt});

  final String identifier;
  final Challenge challenge;
  final DateTime sentAt;
}

final signInFlowProvider = NotifierProvider<SignInFlowController, SignInFlow?>(SignInFlowController.new);

class SignInFlowController extends Notifier<SignInFlow?> {
  @override
  SignInFlow? build() => null;

  Future<void> start(String identifier) async {
    final language = ref.read(appSettingsProvider).locale.languageCode;
    final challenge = await ref.read(apiClientProvider).startSignIn(identifier, language);
    state = SignInFlow(identifier: identifier, challenge: challenge, sentAt: DateTime.now());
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
    await ref.read(accountsProvider.notifier).signedIn(result);
    state = null;
  }
}

/// Step 1: email or phone number (slice 1 spec §3.1).
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _identifier = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _identifier.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final value = _identifier.text.trim();
    if (value.isEmpty) return setState(() => _error = l10n.errorRequired);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(signInFlowProvider.notifier).start(value);
      if (mounted) context.push(Routes.signInCode);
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
    return Scaffold(
      appBar: AppBar(title: Text(l10n.signInTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(l10n.signInPrompt, style: theme.textTheme.titleLarge),
            const SizedBox(height: 16),
            TextField(
              key: const ValueKey('sign-in-identifier'),
              controller: _identifier,
              autofocus: true,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              style: const TextStyle(fontSize: 20),
              decoration: InputDecoration(
                hintText: l10n.signInHint,
                errorText: _error,
                errorMaxLines: 3,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            Text(l10n.signInExplain, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 24),
            FilledButton(
              key: const ValueKey('sign-in-continue'),
              onPressed: _busy ? null : _submit,
              child: _busy ? const _Spinner() : Text(l10n.continueAction),
            ),
          ],
        ),
      ),
    );
  }
}

/// Step 2: the 6-digit code from the email. Submits on the sixth digit.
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
      // The router moves on once the session is set.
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
      await ref.read(signInFlowProvider.notifier).start(flow.identifier);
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
              inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 32, letterSpacing: 12, fontWeight: FontWeight.w600),
              onChanged: (value) => value.length == 6 ? _verify() : null,
              decoration: InputDecoration(errorText: _error, errorMaxLines: 3, border: const OutlineInputBorder(), counterText: ''),
            ),
            if (_busy) const Padding(padding: EdgeInsets.all(16), child: Center(child: _Spinner())),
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

/// Name and phone, asked once after sign-up (slice 1 spec §3.1 step 4).
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  late final _name = TextEditingController(text: ref.read(sessionProvider)?.user.name);
  late final _phone = TextEditingController(text: ref.read(sessionProvider)?.user.phone);
  bool _busy = false;
  String? _nameError;
  String? _phoneError;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    if (_name.text.trim().isEmpty) return setState(() => _nameError = l10n.errorRequired);
    setState(() {
      _busy = true;
      _nameError = null;
      _phoneError = null;
    });
    try {
      await ref.read(accountsProvider.notifier).updateProfile(name: _name.text.trim(), phone: _phone.text.trim());
    } on Exception catch (e) {
      setState(() => _phoneError = errorText(e, l10n));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileTitle), automaticallyImplyLeading: false),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            TextField(
              key: const ValueKey('profile-name'),
              controller: _name,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: l10n.nameLabel, errorText: _nameError, border: const OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              key: const ValueKey('profile-phone'),
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: l10n.phoneLabel,
                hintText: '09…',
                helperText: l10n.phoneHelper,
                errorText: _phoneError,
                errorMaxLines: 3,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              key: const ValueKey('profile-save'),
              onPressed: _busy ? null : _save,
              child: _busy ? const _Spinner() : Text(l10n.continueAction),
            ),
          ],
        ),
      ),
    );
  }
}

class _Spinner extends StatelessWidget {
  const _Spinner();

  @override
  Widget build(BuildContext context) => const SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 3));
}
