import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router/routes.dart';
import '../../app/session/session_providers.dart';
import '../../core/auth/pin_vault.dart';
import '../../core/auth/session_store.dart';
import '../../l10n/app_localizations.dart';
import '../sync/sync_widgets.dart';

/// Dots for the digits typed, and a big 3×4 keypad.
class PinPad extends StatelessWidget {
  const PinPad({super.key, required this.value, required this.onChanged, required this.onSubmit, this.enabled = true});

  final String value;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmit;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    Widget key(String label, {VoidCallback? onTap, Widget? child, Key? k}) => Expanded(
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: SizedBox(
          height: 64,
          child: FilledButton.tonal(
            key: k,
            onPressed: enabled ? onTap : null,
            style: FilledButton.styleFrom(padding: EdgeInsets.zero),
            child: child ?? Text(label, style: const TextStyle(fontSize: 28)),
          ),
        ),
      ),
    );
    Widget digit(String d) => key(d, k: ValueKey('pin-$d'), onTap: value.length < 6 ? () => onChanged(value + d) : null);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < (value.length < 4 ? 4 : value.length); i++)
              Padding(
                padding: const EdgeInsets.all(8),
                child: Icon(
                  i < value.length ? Icons.circle : Icons.circle_outlined,
                  size: 18,
                  color: theme.colorScheme.primary,
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        for (final row in const [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
        ])
          Row(children: [for (final d in row) digit(d)]),
        Row(
          children: [
            key(
              '',
              k: const ValueKey('pin-back'),
              onTap: value.isEmpty ? null : () => onChanged(value.substring(0, value.length - 1)),
              child: Icon(Icons.backspace_outlined, semanticLabel: l10n.pinDeleteDigit),
            ),
            digit('0'),
            key(
              '',
              k: const ValueKey('pin-ok'),
              onTap: isValidPin(value) ? onSubmit : null,
              child: Icon(Icons.check, size: 32, semanticLabel: l10n.pinConfirmAction),
            ),
          ],
        ),
      ],
    );
  }
}

/// Choose a PIN, then type it again (slice 1 spec §3.1 step 6).
class SetPinScreen extends ConsumerStatefulWidget {
  const SetPinScreen({super.key});

  @override
  ConsumerState<SetPinScreen> createState() => _SetPinScreenState();
}

class _SetPinScreenState extends ConsumerState<SetPinScreen> {
  String _pin = '';
  String? _first;
  String? _error;
  bool _busy = false;

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    if (_first == null) {
      setState(() {
        _first = _pin;
        _pin = '';
        _error = null;
      });
      return;
    }
    if (_pin != _first) {
      setState(() {
        _first = null;
        _pin = '';
        _error = l10n.pinMismatch;
      });
      return;
    }
    setState(() => _busy = true);
    final userId = ref.read(accountsProvider).activeUserId!;
    await ref.read(accountsProvider.notifier).pinSet(userId, _pin);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(_first == null ? l10n.pinSetTitle : l10n.pinConfirmTitle), automaticallyImplyLeading: false),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(l10n.pinSetExplain, style: theme.textTheme.bodyLarge),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
            ],
            const SizedBox(height: 24),
            PinPad(value: _pin, enabled: !_busy, onChanged: (v) => setState(() => _pin = v), onSubmit: _submit),
          ],
        ),
      ),
    );
  }
}

/// "Who is using the app?" A tile per person signed in on this phone; their
/// PIN opens the app as them, offline too (slice 1 spec §3.3).
class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({super.key});

  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen> {
  Session? _chosen;
  String _pin = '';
  String? _error;
  DateTime? _lockedUntil;
  bool _busy = false;
  Timer? _ticker;

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  /// The chosen person turned on biometric unlock.
  bool _canUseBiometric = false;

  Future<void> _choose(Session? session) async {
    setState(() {
      _chosen = session;
      _pin = '';
      _error = null;
      _lockedUntil = null;
      _canUseBiometric = false;
    });
    if (session == null) return;
    final vault = ref.read(pinVaultProvider);
    final userId = session.user.id;
    var on = await vault.biometricEnabled(userId);
    // Owners only. Someone who stopped being an owner loses it, and would have to turn it on again.
    if (on && !await ref.read(identityCacheProvider).isOwnerAnywhere(userId)) {
      await vault.setBiometric(userId, enabled: false);
      on = false;
    }
    if (!mounted || _chosen != session) return;
    setState(() => _canUseBiometric = on);
    // Ask for the fingerprint straight away; the PIN pad stays for when it fails.
    if (on) await _useBiometric();
  }

  Future<void> _useBiometric() async {
    final chosen = _chosen;
    if (chosen == null) return;
    final reason = AppLocalizations.of(context).biometricReason(chosen.user.name ?? chosen.user.email);
    final ok = await ref.read(biometricsProvider).authenticate(reason);
    if (!ok || !mounted || _chosen != chosen) return;
    await ref.read(pinVaultProvider).biometricPassed(chosen.user.id);
    ref.read(accountsProvider.notifier).unlock(chosen.user.id);
  }

  void _pauseUntil(DateTime until) {
    _lockedUntil = until;
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      if (DateTime.now().isAfter(until)) {
        t.cancel();
        _lockedUntil = null;
      }
      setState(() {});
    });
  }

  Future<void> _submit() async {
    final chosen = _chosen!;
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    final result = await ref.read(pinVaultProvider).check(chosen.user.id, _pin);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _pin = '';
    });
    switch (result) {
      case PinOk():
        ref.read(accountsProvider.notifier).unlock(chosen.user.id);
      case PinWrong(:final lockedUntil):
        setState(() => _error = l10n.pinWrong);
        if (lockedUntil != null) _pauseUntil(lockedUntil);
      case PinLocked(:final until):
        _pauseUntil(until);
      case PinDisabled():
        await ref.read(accountsProvider.notifier).forget(chosen.user.id);
        if (!mounted) return;
        _choose(null);
        setState(() => _error = l10n.pinDisabled);
    }
  }

  Future<void> _forgot() async {
    final userId = _chosen!.user.id;
    if (!await confirmUnsentWork(context, ref, userId)) return;
    await ref.read(accountsProvider.notifier).forget(userId);
    if (mounted) context.go(Routes.signIn);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final people = ref.watch(accountsProvider).lockable;
    final chosen = _chosen;
    final wait = _lockedUntil?.difference(DateTime.now()).inSeconds;

    return Scaffold(
      appBar: AppBar(
        title: Text(chosen == null ? l10n.lockTitle : l10n.pinEnterTitle),
        automaticallyImplyLeading: false,
        leading: chosen == null ? null : IconButton(
                icon: const Icon(Icons.arrow_back),
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () => _choose(null),
              ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            if (_error != null) ...[
              Text(_error!, key: const ValueKey('lock-error'), style: TextStyle(color: theme.colorScheme.error)),
              const SizedBox(height: 12),
            ],
            if (chosen == null) ...[
              for (final s in people)
                Card(
                  child: ListTile(
                    key: ValueKey('lock-user-${s.user.id}'),
                    minVerticalPadding: 18,
                    leading: CircleAvatar(child: Text(_initials(s.user.name ?? s.user.email))),
                    title: Text(s.user.name ?? s.user.email, style: theme.textTheme.titleMedium),
                    onTap: () => _choose(s),
                  ),
                ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                key: const ValueKey('lock-another-account'),
                icon: const Icon(Icons.person_add_alt),
                label: Text(l10n.useAnotherAccount),
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                onPressed: () => context.push(Routes.signIn),
              ),
            ] else ...[
              Center(child: Text(chosen.user.name ?? chosen.user.email, style: theme.textTheme.titleLarge)),
              const SizedBox(height: 8),
              if (wait != null && wait > 0)
                Text(l10n.pinLocked(wait), key: const ValueKey('lock-wait'), textAlign: TextAlign.center),
              const SizedBox(height: 16),
              PinPad(
                value: _pin,
                enabled: !_busy && (wait == null || wait <= 0),
                onChanged: (v) => setState(() => _pin = v),
                onSubmit: _submit,
              ),
              if (_canUseBiometric)
                OutlinedButton.icon(
                  key: const ValueKey('lock-biometric'),
                  icon: const Icon(Icons.fingerprint),
                  label: Text(l10n.useFingerprintAction),
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                  onPressed: _busy ? null : _useBiometric,
                ),
              TextButton(key: const ValueKey('lock-forgot'), onPressed: _forgot, child: Text(l10n.forgotPin)),
            ],
          ],
        ),
      ),
    );
  }

  static String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    return parts.take(2).map((p) => p.characters.first.toUpperCase()).join();
  }
}
