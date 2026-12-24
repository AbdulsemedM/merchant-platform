import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../app/session/session_providers.dart';
import '../../app/session/sync_providers.dart';
import '../../core/customers/customers.dart';
import '../../core/utils/money.dart';
import '../../l10n/app_localizations.dart';
import '../admin/admin_common.dart';
import '../sales/sale_dialogs.dart';
import 'customer_providers.dart';

/// Adds a customer, or edits [customer] (slice 6 spec §3.2, §3.5). Closes
/// with the id of the customer added, or of the one already here that the
/// person chose instead.
class CustomerFormScreen extends ConsumerStatefulWidget {
  const CustomerFormScreen({super.key, this.customer, this.suggestion = ''});

  final Customer? customer;

  /// What was searched for and not found: a name or a phone number.
  final String suggestion;

  @override
  ConsumerState<CustomerFormScreen> createState() => _CustomerFormScreenState();
}

class _CustomerFormScreenState extends ConsumerState<CustomerFormScreen> {
  // Made once: a second tap on Save is the same customer.
  late final String _id = widget.customer?.id ?? const Uuid().v7();
  late final _name = TextEditingController(text: widget.customer?.name ?? (_suggestsPhone ? '' : widget.suggestion.trim()));
  late final _phone = TextEditingController(text: widget.customer?.phone ?? (_suggestsPhone ? widget.suggestion.trim() : ''));
  late final _note = TextEditingController(text: widget.customer?.note);
  late final _limit = TextEditingController(
    text: switch (widget.customer?.creditLimitSantim) {
      final santim? => Money.format(santim).replaceAll(',', ''),
      null => '',
    },
  );
  String? _nameError;
  String? _limitError;
  String? _error;
  bool _busy = false;

  /// Someone here already with the same number or name, and what was typed when they were found.
  ({Customer customer, bool samePhone})? _alike;
  (String, String)? _alikeFor;

  bool get _isNew => widget.customer == null;
  bool get _suggestsPhone => RegExp(r'^[+\d][\d\s\-().]*$').hasMatch(widget.suggestion.trim());

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _note.dispose();
    _limit.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final name = _name.text.trim();
    final phone = _orNull(_phone);
    final note = _orNull(_note);
    final limitText = _limit.text.trim();
    final limit = limitText.isEmpty ? null : parseAmount(limitText);
    setState(() {
      _error = null;
      _nameError = name.isEmpty ? l10n.errorRequired : null;
      _limitError = limitText.isNotEmpty && limit == null ? l10n.priceInvalid : null;
    });
    if (_busy || _nameError != null || _limitError != null) return;
    setState(() => _busy = true);

    final businessId = ref.read(selectedBusinessProvider)!.id;
    final actorId = ref.read(accountsProvider).activeUserId!;
    final sync = ref.read(syncServiceProvider);
    try {
      // Two people can share a name or a phone, so it's only a warning (§3.2).
      final typed = (name, phone ?? '');
      final changed = _isNew || name != widget.customer!.name || phone != widget.customer!.phone;
      if (changed && _alikeFor != typed) {
        final found = await ref.read(customerStoreProvider).alike(businessId, name: name, phone: phone, exceptId: _id);
        if (!mounted) return;
        setState(() {
          _alike = found;
          _alikeFor = typed;
          if (found != null) _busy = false;
        });
        if (found != null) return;
      }
      await sync.ready;
      if (_isNew) {
        await sync.customers.create(businessId, actorId: actorId, id: _id, name: name, phone: phone, note: note);
      } else {
        await sync.customers.update(
          businessId,
          _id,
          actorId: actorId,
          name: name,
          phone: (to: phone),
          note: (to: note),
          creditLimit: (to: limit),
        );
      }
    } on Object catch (e, stack) {
      FlutterError.reportError(FlutterErrorDetails(exception: e, stack: stack, library: 'customers'));
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = l10n.customerNotSaved;
      });
      return;
    }
    unawaited(sync.syncNow());
    if (mounted) Navigator.of(context).pop(_id);
  }

  Future<void> _setArchived(bool archived) async {
    final sync = ref.read(syncServiceProvider);
    await sync.ready;
    await sync.customers.update(
      ref.read(selectedBusinessProvider)!.id,
      _id,
      actorId: ref.read(accountsProvider).activeUserId!,
      archived: archived,
    );
    unawaited(sync.syncNow());
    if (mounted) Navigator.of(context).pop();
  }

  String? _orNull(TextEditingController field) => field.text.trim().isEmpty ? null : field.text.trim();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final alike = _alikeFor == (_name.text.trim(), _phone.text.trim()) ? _alike : null;
    return Scaffold(
      appBar: AppBar(title: Text(_isNew ? l10n.customerAdd : l10n.customerEdit)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            key: const ValueKey('customer-name'),
            controller: _name,
            autofocus: _isNew,
            maxLength: 120,
            textCapitalization: TextCapitalization.words,
            onChanged: (_) => setState(() => _nameError = null),
            decoration: InputDecoration(labelText: l10n.customerNameLabel, errorText: _nameError, counterText: ''),
          ),
          const SizedBox(height: 16),
          TextField(
            key: const ValueKey('customer-phone'),
            controller: _phone,
            maxLength: 30,
            keyboardType: TextInputType.phone,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(labelText: l10n.customerPhoneLabel, counterText: ''),
          ),
          const SizedBox(height: 16),
          TextField(
            key: const ValueKey('customer-note'),
            controller: _note,
            maxLength: 500,
            maxLines: null,
            decoration: InputDecoration(labelText: l10n.stockNoteLabel, counterText: ''),
          ),
          if (!_isNew) ...[
            const SizedBox(height: 16),
            TextField(
              key: const ValueKey('customer-limit'),
              controller: _limit,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: moneyInput,
              decoration: InputDecoration(labelText: l10n.customerLimitLabel, helperText: l10n.customerLimitHelp, helperMaxLines: 3, errorText: _limitError),
            ),
          ],
          if (alike != null) ...[
            const SizedBox(height: 16),
            Card(
              key: const ValueKey('customer-alike'),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      alike.samePhone ? l10n.customerSamePhone(alike.customer.name) : l10n.customerSameName(alike.customer.name),
                      style: theme.textTheme.titleMedium,
                    ),
                    Text([?alike.customer.phone, owedText(alike.customer.owedSantim, l10n)].join(' · ')),
                    if (_isNew) ...[
                      const SizedBox(height: 8),
                      FilledButton.tonal(
                        key: const ValueKey('customer-open-existing'),
                        onPressed: () => Navigator.of(context).pop(alike.customer.id),
                        child: Text(l10n.customerOpenExisting(alike.customer.name)),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 16),
            Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
          ],
          const SizedBox(height: 24),
          SaveButton(
            key: const ValueKey('customer-save'),
            busy: _busy,
            onPressed: _save,
            label: alike == null ? l10n.saveAction : l10n.customerSaveAnyway,
          ),
          if (!_isNew) ...[
            const SizedBox(height: 16),
            TextButton.icon(
              key: const ValueKey('customer-archive'),
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              icon: Icon(widget.customer!.archived ? Icons.unarchive_outlined : Icons.archive_outlined),
              label: Text(widget.customer!.archived ? l10n.restoreAction : l10n.customerArchive),
              onPressed: _busy ? null : () => _setArchived(!widget.customer!.archived),
            ),
          ],
        ],
      ),
    );
  }
}
