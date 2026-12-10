import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../app/session/session_providers.dart';
import '../../core/api/api_error.dart';
import '../../core/api/error_text.dart';
import '../../core/api/models.dart';
import '../../l10n/app_localizations.dart';
import 'admin_common.dart';

/// Shops and warehouses: add, rename, change code, toggle "can sell",
/// stop using (slice 1 spec §3.5, §4.6).
class LocationsScreen extends ConsumerWidget {
  const LocationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    void open([Location? location]) =>
        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => LocationFormScreen(location: location)));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.locationsTitle)),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('location-add'),
        icon: const Icon(Icons.add),
        label: Text(l10n.addLocationAction),
        onPressed: open,
      ),
      body: AsyncBody(
        value: ref.watch(locationsProvider),
        onRetry: () => ref.invalidate(locationsProvider),
        data: (locations) => RefreshIndicator(
          onRefresh: () => ref.refresh(locationsProvider.future),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: [
              for (final l in locations)
                Card(
                  child: ListTile(
                    key: ValueKey('location-${l.id}'),
                    leading: Icon(
                      l.kind == LocationKind.shop ? Icons.storefront : Icons.warehouse,
                      color: l.active ? theme.colorScheme.primary : theme.disabledColor,
                    ),
                    title: Text(l.name, style: theme.textTheme.titleMedium),
                    subtitle: Text(
                      [
                        l.code,
                        l.kind == LocationKind.shop ? l10n.locationKindShop : l10n.locationKindWarehouse,
                        if (l.canSell) l10n.locationCanSellShort,
                        if (!l.active) l10n.locationInactive,
                      ].join(' · '),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => open(l),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Add a location, or edit one when [location] is given.
class LocationFormScreen extends ConsumerStatefulWidget {
  const LocationFormScreen({super.key, this.location});

  final Location? location;

  @override
  ConsumerState<LocationFormScreen> createState() => _LocationFormScreenState();
}

class _LocationFormScreenState extends ConsumerState<LocationFormScreen> {
  // Made once, so retrying after a dropped connection doesn't add a second location.
  final _id = const Uuid().v7();
  late final _name = TextEditingController(text: widget.location?.name);
  late final _code = TextEditingController(text: widget.location?.code);
  late LocationKind _kind = widget.location?.kind ?? LocationKind.shop;
  late bool _canSell = widget.location?.canSell ?? true;
  late bool _active = widget.location?.active ?? true;
  bool _canSellTouched = false;
  bool _busy = false;
  String? _nameError;
  String? _codeError;
  String? _error;

  bool get _isNew => widget.location == null;

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final name = _name.text.trim();
    final code = _code.text.trim().toUpperCase();
    setState(() {
      _nameError = name.isEmpty ? l10n.errorRequired : null;
      _codeError = (code.isEmpty && _isNew) || RegExp(r'^[A-Z0-9]{2,4}$').hasMatch(code) ? null : l10n.locationCodeInvalid;
      _error = null;
    });
    if (_nameError != null || _codeError != null) return;

    setState(() => _busy = true);
    final api = ref.read(apiClientProvider);
    final businessId = ref.read(selectedBusinessProvider)!.id;
    final before = widget.location;
    try {
      if (before == null) {
        await api.createLocation(businessId, id: _id, kind: _kind, name: name, code: code, canSell: _canSell);
      } else {
        await api.updateLocation(
          businessId,
          before.id,
          version: before.version,
          name: name == before.name ? null : name,
          code: code == before.code ? null : code,
          canSell: _canSell == before.canSell ? null : _canSell,
          active: _active == before.active ? null : _active,
        );
      }
      ref.invalidate(locationsProvider);
      // Selling rights and the location list feed the person's own access.
      ref.invalidate(accessProvider);
      if (mounted) Navigator.of(context).pop();
    } on ApiException catch (e) {
      setState(() {
        if (e.code == 'location_code_taken') {
          _codeError = errorText(e, l10n);
        } else {
          _error = errorText(e, l10n);
        }
      });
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
      appBar: AppBar(title: Text(_isNew ? l10n.newLocationTitle : l10n.editLocationTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            if (_isNew) ...[
              SegmentedButton<LocationKind>(
                segments: [
                  ButtonSegment(
                    value: LocationKind.shop,
                    icon: const Icon(Icons.storefront),
                    label: Text(l10n.locationKindShop, key: const ValueKey('location-kind-shop')),
                  ),
                  ButtonSegment(
                    value: LocationKind.warehouse,
                    icon: const Icon(Icons.warehouse),
                    label: Text(l10n.locationKindWarehouse, key: const ValueKey('location-kind-warehouse')),
                  ),
                ],
                selected: {_kind},
                onSelectionChanged: (s) => setState(() {
                  _kind = s.single;
                  // Shops sell by default and warehouses don't (D-029), until the person chooses.
                  if (!_canSellTouched) _canSell = _kind == LocationKind.shop;
                }),
              ),
              const SizedBox(height: 16),
            ],
            TextField(
              key: const ValueKey('location-name'),
              controller: _name,
              autofocus: _isNew,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: l10n.locationNameLabel, errorText: _nameError, border: const OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              key: const ValueKey('location-code'),
              controller: _code,
              textCapitalization: TextCapitalization.characters,
              maxLength: 4,
              decoration: InputDecoration(
                labelText: l10n.locationCodeLabel,
                helperText: _isNew ? l10n.locationCodeHelperNew : l10n.locationCodeHelper,
                helperMaxLines: 3,
                errorText: _codeError,
                errorMaxLines: 3,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              key: const ValueKey('location-can-sell'),
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.locationCanSell),
              value: _canSell,
              onChanged: (v) => setState(() {
                _canSell = v;
                _canSellTouched = true;
              }),
            ),
            if (!_isNew)
              SwitchListTile(
                key: const ValueKey('location-active'),
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.locationActive),
                subtitle: Text(l10n.locationActiveHelper),
                value: _active,
                onChanged: (v) => setState(() => _active = v),
              ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(_error!, key: const ValueKey('form-error'), style: TextStyle(color: theme.colorScheme.error)),
            ],
            const SizedBox(height: 24),
            SaveButton(key: const ValueKey('location-save'), busy: _busy, onPressed: _save, label: l10n.saveAction),
          ],
        ),
      ),
    );
  }
}
