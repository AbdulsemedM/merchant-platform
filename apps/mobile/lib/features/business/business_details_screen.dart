import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/session/session_providers.dart';
import '../../core/api/error_text.dart';
import '../../l10n/app_localizations.dart';
import '../admin/admin_common.dart';

/// What receipts say about the business (slice 5 spec §3.4). Owners only,
/// and changing it needs a connection.
class BusinessDetailsScreen extends ConsumerStatefulWidget {
  const BusinessDetailsScreen({super.key});

  @override
  ConsumerState<BusinessDetailsScreen> createState() => _BusinessDetailsScreenState();
}

class _BusinessDetailsScreenState extends ConsumerState<BusinessDetailsScreen> {
  /// As the screen opened: only what the person changed is sent, so this
  /// phone never puts back an older value of the rest.
  late final _before = ref.read(selectedBusinessProvider)!;
  late final _name = TextEditingController(text: _before.name);
  late final _phone = TextEditingController(text: _before.phone);
  late final _city = TextEditingController(text: _before.city);
  late final _address = TextEditingController(text: _before.address);
  late final _tin = TextEditingController(text: _before.tin);
  bool _busy = false;
  String? _nameError;
  String? _phoneError;
  String? _error;

  @override
  void dispose() {
    for (final c in [_name, _phone, _city, _address, _tin]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    String? changed(TextEditingController field, String? before) {
      final value = field.text.trim();
      return value == (before ?? '') ? null : value;
    }

    setState(() {
      _error = null;
      _nameError = _name.text.trim().isEmpty ? l10n.errorRequired : null;
      _phoneError = _phone.text.trim().isEmpty ? l10n.errorRequired : null;
    });
    if (_nameError != null || _phoneError != null) return;

    final (name, phone, city) = (changed(_name, _before.name), changed(_phone, _before.phone), changed(_city, _before.city));
    final (address, tin) = (changed(_address, _before.address), changed(_tin, _before.tin));
    if ([name, phone, city, address, tin].every((v) => v == null)) {
      Navigator.of(context).pop();
      return;
    }

    setState(() => _busy = true);
    try {
      final after = await ref
          .read(apiClientProvider)
          .updateBusiness(_before.id, name: name, phone: phone, city: city, address: address, tin: tin);
      await ref.read(identityCacheProvider).saveBusiness(after);
      await ref.read(selectedBusinessProvider.notifier).select(after);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.businessDetailsSaved)));
      Navigator.of(context).pop();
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

    Widget field(String key, TextEditingController controller, String label, int max, {String? error, TextInputType? keyboard, String? hint}) => Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        key: ValueKey(key),
        controller: controller,
        keyboardType: keyboard,
        textCapitalization: keyboard == null ? TextCapitalization.words : TextCapitalization.none,
        // The most the server takes.
        inputFormatters: [LengthLimitingTextInputFormatter(max)],
        decoration: InputDecoration(labelText: label, errorText: error, hintText: hint),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.businessDetailsTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(l10n.businessDetailsHelp, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 16),
            field('details-name', _name, l10n.businessNameLabel, 120, error: _nameError),
            field('details-phone', _phone, l10n.businessPhoneLabel, 20, error: _phoneError, keyboard: TextInputType.phone, hint: '09…'),
            field('details-city', _city, l10n.businessCityLabel, 80),
            field('details-address', _address, l10n.businessAddressLabel, 200),
            field('details-tin', _tin, l10n.businessTinField, 20, keyboard: TextInputType.number),
            if (_error case final e?)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text(
                  e,
                  key: const ValueKey('details-error'),
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
            SaveButton(key: const ValueKey('details-save'), busy: _busy, onPressed: _save, label: l10n.saveAction),
          ],
        ),
      ),
    );
  }
}
