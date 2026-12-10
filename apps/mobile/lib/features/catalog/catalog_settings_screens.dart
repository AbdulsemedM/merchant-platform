import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../app/session/session_providers.dart';
import '../../app/session/sync_providers.dart';
import '../../core/api/error_text.dart';
import '../../core/catalog/catalog.dart';
import '../../l10n/app_localizations.dart';
import '../admin/admin_common.dart';
import 'catalog_providers.dart';

/// Asks for a name; returns it trimmed, or null when cancelled.
Future<String?> _askName(BuildContext context, {required String title, required String label, required int maxLength, String? initial}) =>
    showDialog<String>(context: context, builder: (_) => _NameDialog(title: title, label: label, maxLength: maxLength, initial: initial));

class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.title, required this.label, required this.maxLength, this.initial});

  final String title;
  final String label;
  final int maxLength;
  final String? initial;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final _name = TextEditingController(text: widget.initial);
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = AppLocalizations.of(context).errorRequired);
      return;
    }
    Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        key: const ValueKey('name-input'),
        controller: _name,
        autofocus: true,
        maxLength: widget.maxLength,
        textCapitalization: TextCapitalization.sentences,
        onSubmitted: (_) => _save(),
        decoration: InputDecoration(labelText: widget.label, errorText: _error, border: const OutlineInputBorder()),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.cancelAction)),
        FilledButton(key: const ValueKey('name-save'), onPressed: _save, child: Text(l10n.saveAction)),
      ],
    );
  }
}

/// Runs a catalog write as the person using the app, then syncs.
Future<void> _write(BuildContext context, WidgetRef ref, Future<void> Function(String businessId, String actorId) write) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final sync = ref.read(syncServiceProvider);
  try {
    await sync.ready;
    await write(ref.read(selectedBusinessProvider)!.id, ref.read(accountsProvider).activeUserId!);
    unawaited(sync.syncNow());
  } on Exception catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(errorText(e, l10n))));
  }
}

/// A row that can be renamed, archived and restored.
class _ListRow extends StatelessWidget {
  const _ListRow({super.key, required this.title, required this.archived, required this.onRename, required this.onArchive});

  final String title;
  final bool archived;
  final VoidCallback onRename;

  /// Null when archiving isn't offered (the last price level, §9).
  final VoidCallback? onArchive;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      child: ListTile(
        title: Text(title, style: archived ? TextStyle(color: theme.disabledColor) : null),
        subtitle: archived ? Text(l10n.archivedLabel) : null,
        onTap: archived ? null : onRename,
        trailing: onArchive == null
            ? null
            : TextButton(onPressed: onArchive, child: Text(archived ? l10n.restoreAction : l10n.archiveAction)),
      ),
    );
  }
}

/// Settings → Categories, for people with `products.manage` (slice 3 spec §5).
class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    Future<void> add(int sort) async {
      final name = await _askName(context, title: l10n.addCategoryAction, label: l10n.categoryNameLabel, maxLength: 60);
      if (name == null || !context.mounted) return;
      await _write(
        context,
        ref,
        (b, actor) => ref.read(syncServiceProvider).catalog.createCategory(b, actorId: actor, id: const Uuid().v7(), name: name, sort: sort),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.categoriesTitle)),
      body: AsyncBody(
        value: ref.watch(categoriesProvider),
        onRetry: () => ref.invalidate(categoriesProvider),
        data: (categories) => Scaffold(
          floatingActionButton: FloatingActionButton.extended(
            key: const ValueKey('category-add'),
            icon: const Icon(Icons.add),
            label: Text(l10n.addCategoryAction),
            onPressed: () => add(categories.length),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: [
              for (final c in [...categories.where((c) => !c.archived), ...categories.where((c) => c.archived)])
                _ListRow(
                  key: ValueKey('category-${c.id}'),
                  title: c.name,
                  archived: c.archived,
                  onRename: () async {
                    final name = await _askName(context, title: l10n.categoryNameLabel, label: l10n.categoryNameLabel, maxLength: 60, initial: c.name);
                    if (name == null || name == c.name || !context.mounted) return;
                    await _write(context, ref, (b, actor) => ref.read(syncServiceProvider).catalog.updateCategory(b, c.id, actorId: actor, name: name));
                  },
                  onArchive: () => _write(
                    context,
                    ref,
                    (b, actor) => ref.read(syncServiceProvider).catalog.updateCategory(b, c.id, actorId: actor, archived: !c.archived),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Settings → Price levels, for owners: at most [maxActivePriceLevels] in
/// use, and never fewer than one (slice 3 spec §4.4).
class PriceLevelsScreen extends ConsumerWidget {
  const PriceLevelsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.priceLevelsTitle)),
      body: AsyncBody(
        value: ref.watch(priceLevelsProvider),
        onRetry: () => ref.invalidate(priceLevelsProvider),
        data: (levels) {
          final active = levels.where((l) => !l.archived).length;
          final full = active >= maxActivePriceLevels;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final level in [...levels.where((l) => !l.archived), ...levels.where((l) => l.archived)])
                _ListRow(
                  key: ValueKey('level-${level.id}'),
                  title: levelLabel(level, l10n),
                  archived: level.archived,
                  onRename: () async {
                    final name = await _askName(
                      context,
                      title: l10n.priceLevelNameLabel,
                      label: l10n.priceLevelNameLabel,
                      maxLength: 40,
                      initial: levelLabel(level, l10n),
                    );
                    if (name == null || name == levelLabel(level, l10n) || !context.mounted) return;
                    await _write(
                      context,
                      ref,
                      (b, actor) => ref.read(syncServiceProvider).catalog.updatePriceLevel(b, level.id, actorId: actor, name: name),
                    );
                  },
                  // Archiving the last level, or restoring past the limit, isn't offered.
                  onArchive: (level.archived ? full : active <= 1)
                      ? null
                      : () => _write(
                          context,
                          ref,
                          (b, actor) =>
                              ref.read(syncServiceProvider).catalog.updatePriceLevel(b, level.id, actorId: actor, archived: !level.archived),
                        ),
                ),
              const SizedBox(height: 8),
              if (full)
                Text(l10n.priceLevelLimit(maxActivePriceLevels), key: const ValueKey('level-limit'), style: theme.textTheme.bodySmall)
              else
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    key: const ValueKey('level-add'),
                    icon: const Icon(Icons.add),
                    label: Text(l10n.addPriceLevelAction),
                    onPressed: () async {
                      final name = await _askName(context, title: l10n.addPriceLevelAction, label: l10n.priceLevelNameLabel, maxLength: 40);
                      if (name == null || !context.mounted) return;
                      await _write(
                        context,
                        ref,
                        (b, actor) => ref
                            .read(syncServiceProvider)
                            .catalog
                            .createPriceLevel(b, actorId: actor, id: const Uuid().v7(), name: name, sort: levels.length),
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Settings → Prices and tax, for owners (slice 3 spec §4.5, §4.7). Like
/// the lock time, it needs a connection: every phone gets it from the pull.
class PricesTaxScreen extends ConsumerStatefulWidget {
  const PricesTaxScreen({super.key});

  @override
  ConsumerState<PricesTaxScreen> createState() => _PricesTaxScreenState();
}

class _PricesTaxScreenState extends ConsumerState<PricesTaxScreen> {
  final _taxName = TextEditingController();
  final _taxRate = TextEditingController();
  bool _loaded = false;
  bool _perLocation = false;
  bool _taxOn = false;
  bool _included = true;
  bool _busy = false;
  String? _nameError;
  String? _rateError;
  String? _error;

  @override
  void dispose() {
    _taxName.dispose();
    _taxRate.dispose();
    super.dispose();
  }

  void _load(CatalogSettings settings) {
    _loaded = true;
    _perLocation = settings.pricesPerLocation;
    final tax = settings.tax;
    _taxOn = tax != null;
    _included = tax?.included ?? true;
    _taxName.text = tax?.name ?? '';
    _taxRate.text = tax == null ? '' : formatRate(tax.rateBp);
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final name = _taxName.text.trim();
    final rate = parseRate(_taxRate.text);
    setState(() {
      _error = null;
      _nameError = _taxOn && name.isEmpty ? l10n.errorRequired : null;
      _rateError = _taxOn && rate == null ? l10n.taxRateInvalid : null;
    });
    if (_nameError != null || _rateError != null) return;

    setState(() => _busy = true);
    final businessId = ref.read(selectedBusinessProvider)!.id;
    final tax = _taxOn ? (name: name, rateBp: rate!, included: _included) : null;
    try {
      await ref.read(apiClientProvider).setPricing(businessId, pricesPerLocation: _perLocation, tax: tax);
      // This phone shows it at once; the others get it from their next pull.
      await ref.read(catalogStoreProvider).saveSettings(
        businessId,
        CatalogSettings(
          pricesPerLocation: _perLocation,
          tax: tax == null ? null : Tax(name: tax.name, rateBp: tax.rateBp, included: tax.included),
        ),
      );
      if (mounted) Navigator.of(context).pop();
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
    final settings = ref.watch(catalogSettingsProvider);
    if (!_loaded && settings.hasValue) _load(settings.value!);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.pricesTaxTitle)),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  SwitchListTile(
                    key: const ValueKey('prices-per-location'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.pricesPerLocationLabel),
                    subtitle: Text(l10n.pricesPerLocationHelper),
                    value: _perLocation,
                    onChanged: (v) => setState(() => _perLocation = v),
                  ),
                  const Divider(height: 32),
                  Text(l10n.taxLabel, style: theme.textTheme.titleMedium),
                  SwitchListTile(
                    key: const ValueKey('tax-on'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(_taxOn ? l10n.taxLabel : l10n.taxOff),
                    value: _taxOn,
                    onChanged: (v) => setState(() => _taxOn = v),
                  ),
                  if (_taxOn) ...[
                    const SizedBox(height: 8),
                    TextField(
                      key: const ValueKey('tax-name'),
                      controller: _taxName,
                      maxLength: 20,
                      decoration: InputDecoration(labelText: l10n.taxNameLabel, errorText: _nameError, border: const OutlineInputBorder()),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      key: const ValueKey('tax-rate'),
                      controller: _taxRate,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(labelText: l10n.taxRateLabel, errorText: _rateError, border: const OutlineInputBorder()),
                    ),
                    SwitchListTile(
                      key: const ValueKey('tax-included'),
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.taxIncludedLabel),
                      subtitle: Text(l10n.taxIncludedHelper),
                      value: _included,
                      onChanged: (v) => setState(() => _included = v),
                    ),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: 16),
                    Text(_error!, key: const ValueKey('form-error'), style: TextStyle(color: theme.colorScheme.error)),
                  ],
                  const SizedBox(height: 24),
                  SaveButton(key: const ValueKey('pricing-save'), busy: _busy, onPressed: _save, label: l10n.saveAction),
                ],
              ),
            ),
    );
  }
}
