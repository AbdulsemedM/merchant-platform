import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/session/session_providers.dart';
import '../../core/auth/pin_vault.dart';
import '../../l10n/app_localizations.dart';
import 'pin_screens.dart';

enum _Step { current, choose, confirm }

/// Change the PIN: the current one first, then the new one twice. Wrong
/// tries count toward the same limits as the lock screen (spec §4.5).
class ChangePinScreen extends ConsumerStatefulWidget {
  const ChangePinScreen({super.key});

  @override
  ConsumerState<ChangePinScreen> createState() => _ChangePinScreenState();
}

class _ChangePinScreenState extends ConsumerState<ChangePinScreen> {
  _Step _step = _Step.current;
  String _pin = '';
  String? _newPin;
  String? _error;
  bool _busy = false;

  String get _userId => ref.read(accountsProvider).activeUserId!;

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final pin = _pin;
    setState(() {
      _pin = '';
      _error = null;
    });
    switch (_step) {
      case _Step.current:
        setState(() => _busy = true);
        final result = await ref.read(pinVaultProvider).check(_userId, pin);
        if (!mounted) return;
        setState(() => _busy = false);
        switch (result) {
          case PinOk():
            setState(() => _step = _Step.choose);
          case PinWrong(lockedUntil: null):
            setState(() => _error = l10n.pinWrong);
          case PinWrong(lockedUntil: final DateTime until) || PinLocked(:final until):
            setState(() => _error = l10n.pinLocked(_secondsUntil(until)));
          case PinDisabled():
            // Same as the lock screen: this person must sign in with email again.
            await ref.read(accountsProvider.notifier).forget(_userId);
        }
      case _Step.choose:
        setState(() {
          _newPin = pin;
          _step = _Step.confirm;
        });
      case _Step.confirm:
        if (pin != _newPin) {
          setState(() {
            _newPin = null;
            _step = _Step.choose;
            _error = l10n.pinMismatch;
          });
          return;
        }
        setState(() => _busy = true);
        await ref.read(accountsProvider.notifier).pinSet(_userId, pin);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.pinChanged)));
        Navigator.of(context).pop();
    }
  }

  static int _secondsUntil(DateTime until) {
    final seconds = until.difference(DateTime.now()).inSeconds;
    return seconds < 1 ? 1 : seconds;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final title = switch (_step) {
      _Step.current => l10n.pinCurrentTitle,
      _Step.choose => l10n.pinSetTitle,
      _Step.confirm => l10n.pinConfirmTitle,
    };
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            if (_step == _Step.choose) Text(l10n.pinSetExplain, style: theme.textTheme.bodyLarge),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, key: const ValueKey('pin-error'), style: TextStyle(color: theme.colorScheme.error)),
            ],
            const SizedBox(height: 24),
            PinPad(value: _pin, enabled: !_busy, onChanged: (v) => setState(() => _pin = v), onSubmit: _submit),
          ],
        ),
      ),
    );
  }
}
