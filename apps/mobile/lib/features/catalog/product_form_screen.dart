import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../app/session/session_providers.dart';
import '../../app/session/sync_providers.dart';
import '../../core/api/error_text.dart';
import '../../core/catalog/catalog.dart';
import '../../core/catalog/name_search.dart';
import '../../core/catalog/price_id.dart';
import '../../core/utils/money.dart';
import '../../core/utils/quantity.dart';
import '../../l10n/app_localizations.dart';
import '../admin/admin_common.dart';
import 'catalog_providers.dart';

/// What "Save and add another" carries to the next product: its category and units.
typedef ProductTemplate = ({String? categoryId, List<ProductUnit> units});

/// Adds a product, or shows and changes one (slice 3 spec §3.1): its name,
/// category, code, units with their sizes, and a price for each unit at each
/// price level. Saved on the phone and queued, online or not.
class ProductFormScreen extends ConsumerStatefulWidget {
  const ProductFormScreen({super.key, this.product, this.template});

  final Product? product;
  final ProductTemplate? template;

  @override
  ConsumerState<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _UnitDraft {
  _UnitDraft({required this.id, required this.key, String? name, String factor = '', required this.isBase, this.archived = false, this.saved = false})
    : name = TextEditingController(text: name),
      factor = TextEditingController(text: factor);

  final String id;

  /// A unit from the list, or null for one the merchant types ("Other").
  String? key;
  final TextEditingController name;
  final TextEditingController factor;
  final bool isBase;
  bool archived;

  /// Already part of the product: archived, never removed (§4.2).
  final bool saved;
  String? nameError;
  String? factorError;

  void dispose() {
    name.dispose();
    factor.dispose();
  }
}

class _ProductFormScreenState extends ConsumerState<ProductFormScreen> {
  static const _uuid = Uuid();

  // Made once: the product and its units keep these ids on the phone and on the server.
  late final String _id = widget.product?.id ?? _uuid.v7();
  late final _name = TextEditingController(text: widget.product?.name);
  late final _code = TextEditingController(text: widget.product?.code);

  /// Low stock at or below this, in the base unit (slice 4 spec §3.4).
  late final _lowStock = TextEditingController(
    text: widget.product?.lowStockMilli == null ? '' : Quantity.format(widget.product!.lowStockMilli!),
  );
  String? _lowStockError;
  late String? _categoryId = widget.product?.categoryId ?? widget.template?.categoryId;
  late bool _taxExempt = widget.product?.taxExempt ?? false;
  late final List<_UnitDraft> _units = _initialUnits();

  /// Business prices, by `unitId/levelId`, as typed.
  final Map<String, TextEditingController> _prices = {};
  final Map<String, String?> _priceErrors = {};
  Map<String, Price> _savedPrices = const {};

  bool _busy = false;
  String? _nameError;
  String? _codeError;
  String? _error;

  /// The name the person chose to keep although another product has it.
  String? _nameConfirmed;
  bool _sameName = false;

  bool get _isNew => widget.product == null;
  String get _businessId => ref.read(selectedBusinessProvider)!.id;

  List<_UnitDraft> _initialUnits() {
    final source = widget.product?.units ?? widget.template?.units;
    if (source == null || source.isEmpty) return [_UnitDraft(id: _uuid.v7(), key: 'piece', isBase: true)];
    final fromTemplate = widget.product == null;
    return [
      for (final u in sortUnits(source))
        if (!(fromTemplate && u.archived))
          _UnitDraft(
            id: fromTemplate ? _uuid.v7() : u.id,
            key: u.key,
            name: u.name,
            factor: u.isBase ? '' : Quantity.format(u.factorMilli),
            isBase: u.isBase,
            archived: u.archived,
            saved: !fromTemplate,
          ),
    ];
  }

  bool _pricesLoaded = false;

  @override
  void initState() {
    super.initState();
    // The saved business prices fill the fields once, when they are first read.
    if (!_isNew) {
      ref.listenManual(priceBookProvider, (_, next) {
        if (_pricesLoaded || !next.hasValue) return;
        _pricesLoaded = true;
        _savedPrices = next.value!.byId;
        for (final u in _units) {
          for (final p in _savedPrices.values.where((p) => p.productUnitId == u.id && p.locationId == null)) {
            _priceField(u.id, p.priceLevelId).text = p.priceSantim == null ? '' : Money.format(p.priceSantim!);
          }
        }
      }, fireImmediately: true);
    }
  }

  TextEditingController _priceField(String unitId, String levelId) =>
      _prices.putIfAbsent('$unitId/$levelId', TextEditingController.new);

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    _lowStock.dispose();
    for (final u in _units) {
      u.dispose();
    }
    for (final c in _prices.values) {
      c.dispose();
    }
    super.dispose();
  }

  bool _validate(AppLocalizations l10n, List<PriceLevel> levels) {
    var ok = true;
    final name = _name.text.trim();
    final code = _code.text.trim().toUpperCase();
    _nameError = name.isEmpty ? l10n.errorRequired : null;
    _codeError = code.isEmpty || RegExp(r'^[A-Z0-9-]{1,20}$').hasMatch(code) ? null : l10n.productCodeInvalid;
    final low = _lowStock.text.trim();
    _lowStockError = low.isEmpty || Quantity.parse(low) != null ? null : l10n.productLowStockInvalid;
    ok &= _nameError == null && _codeError == null && _lowStockError == null;

    final seen = <String>{};
    for (final u in _units) {
      u.nameError = null;
      u.factorError = null;
      if (u.key == null && u.name.text.trim().isEmpty) u.nameError = l10n.errorRequired;
      if (!u.isBase) {
        final factor = Quantity.parse(u.factor.text);
        if (factor == null || factor < 1) u.factorError = l10n.unitFactorInvalid;
      }
      if (!u.archived && u.nameError == null) {
        final label = u.key != null ? 'key:${u.key}' : 'name:${normalizeName(u.name.text)}';
        if (!seen.add(label)) u.nameError = l10n.unitDuplicate;
      }
      ok &= u.nameError == null && u.factorError == null;
    }

    for (final u in _units.where((u) => !u.archived)) {
      for (final level in levels) {
        final key = '${u.id}/${level.id}';
        final text = _prices[key]?.text.trim() ?? '';
        final value = text.isEmpty ? null : Money.parse(text);
        _priceErrors[key] = text.isNotEmpty && (value == null || value < 0) ? l10n.priceInvalid : null;
        ok &= _priceErrors[key] == null;
      }
    }
    return ok;
  }

  List<ProductUnit> _unitsToSave() => [
    for (final (i, u) in _units.indexed)
      ProductUnit(
        id: u.id,
        key: u.key,
        name: u.key == null ? u.name.text.trim() : null,
        factorMilli: u.isBase ? baseFactor : Quantity.parse(u.factor.text)!,
        isBase: u.isBase,
        sort: i,
        archived: u.archived,
      ),
  ];

  Future<void> _save({required bool addAnother}) async {
    final l10n = AppLocalizations.of(context);
    final levels = _activeLevels();
    final access = ref.read(accessProvider).value;
    final canManage = access?.canManageProducts ?? false;
    final canPrice = access?.canChangePrice(null) ?? false;
    setState(() {
      _error = null;
      _validate(l10n, levels);
    });
    if (!_validate(l10n, levels)) return;

    final name = _name.text.trim();
    final code = _code.text.trim().toUpperCase();
    final store = ref.read(catalogStoreProvider);
    final businessId = _businessId;

    if (canManage) {
      // A clash with another product's code is known here; the server checks again (§4.6).
      if (code.isNotEmpty && await store.codeTaken(businessId, code, exceptId: _id)) {
        setState(() => _codeError = l10n.productCodeInUse);
        return;
      }
      // The same name is allowed, after a warning (§4.6).
      if (_nameConfirmed != name && (await store.sameName(businessId, name, exceptId: _id)).isNotEmpty) {
        setState(() => _sameName = true);
        return;
      }
    }

    setState(() => _busy = true);
    final sync = ref.read(syncServiceProvider);
    final actorId = ref.read(accountsProvider).activeUserId!;
    final units = _unitsToSave();
    final lowText = _lowStock.text.trim();
    final lowStock = lowText.isEmpty ? null : Quantity.parse(lowText);
    try {
      await sync.ready;
      if (canManage) {
        if (_isNew) {
          await sync.catalog.createProduct(
            businessId,
            actorId: actorId,
            id: _id,
            name: name,
            categoryId: _categoryId,
            code: code.isEmpty ? null : code,
            taxExempt: _taxExempt,
            lowStockMilli: lowStock,
            units: units,
          );
        } else {
          await sync.catalog.updateProduct(
            businessId,
            _id,
            actorId: actorId,
            name: name,
            category: (to: _categoryId),
            code: (to: code.isEmpty ? null : code),
            taxExempt: _taxExempt,
            lowStock: (to: lowStock),
            units: units,
          );
        }
      }
      if (canPrice) {
        for (final u in units.where((u) => !u.archived)) {
          for (final level in levels) {
            final text = _prices['${u.id}/${level.id}']?.text.trim() ?? '';
            final value = text.isEmpty ? null : Money.parse(text);
            final saved = _savedPrices[priceId(u.id, level.id, null)]?.priceSantim;
            if (value == saved) continue;
            await sync.catalog.setPrice(
              businessId,
              actorId: actorId,
              productId: _id,
              unitId: u.id,
              levelId: level.id,
              priceSantim: value,
            );
          }
        }
      }
      unawaited(sync.syncNow());
      if (!mounted) return;
      if (addAnother) {
        await Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(builder: (_) => ProductFormScreen(template: (categoryId: _categoryId, units: units))),
        );
      } else {
        Navigator.of(context).pop();
      }
    } on Exception catch (e) {
      setState(() => _error = errorText(e, l10n));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _setArchived(bool archived) async {
    final sync = ref.read(syncServiceProvider);
    await sync.ready;
    await sync.catalog.updateProduct(_businessId, _id, actorId: ref.read(accountsProvider).activeUserId!, archived: archived);
    unawaited(sync.syncNow());
    if (mounted) Navigator.of(context).pop();
  }

  List<PriceLevel> _activeLevels() => [for (final l in ref.read(priceLevelsProvider).value ?? const <PriceLevel>[]) if (!l.archived) l];

  void _addUnit() => setState(() => _units.add(_UnitDraft(id: _uuid.v7(), key: 'carton', isBase: false)));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final access = ref.watch(accessProvider).value;
    final canManage = access?.canManageProducts ?? false;
    final canPrice = access?.canChangePrice(null) ?? false;
    final categories = [
      for (final c in ref.watch(categoriesProvider).value ?? const <Category>[])
        if (!c.archived || c.id == _categoryId) c,
    ];
    final levels = [for (final l in ref.watch(priceLevelsProvider).value ?? const <PriceLevel>[]) if (!l.archived) l];
    final tax = ref.watch(catalogSettingsProvider).value?.tax;
    final base = _units.firstWhere((u) => u.isBase);
    final baseLabel = base.key == null ? base.name.text : unitLabel(ProductUnit(id: '', key: base.key, factorMilli: 1000, isBase: true), l10n);

    String unitName(_UnitDraft u) =>
        u.key == null ? u.name.text : unitLabel(ProductUnit(id: u.id, key: u.key, factorMilli: 1000, isBase: u.isBase), l10n);

    Widget unitPicker(_UnitDraft u, {required bool enabled}) => DropdownButtonFormField<String>(
      key: ValueKey('unit-key-${_units.indexOf(u)}'),
      initialValue: u.key ?? '',
      isExpanded: true,
      decoration: InputDecoration(labelText: u.isBase ? l10n.baseUnitLabel : null),
      items: [
        for (final key in unitKeys)
          DropdownMenuItem(value: key, child: Text(unitLabel(ProductUnit(id: '', key: key, factorMilli: 1000, isBase: false), l10n))),
        DropdownMenuItem(value: '', child: Text(l10n.unitOther)),
      ],
      onChanged: enabled ? (v) => setState(() => u.key = v == '' ? null : v) : null,
    );

    final taxHint = switch (tax) {
      _ when _taxExempt => null,
      final t? => t.included ? l10n.priceTaxIncluded(t.name) : l10n.priceTaxAdded(t.name),
      null => null,
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(_isNew ? l10n.newProductTitle : l10n.editProductTitle),
        actions: [
          if (!_isNew && canManage)
            TextButton(
              key: const ValueKey('product-archive'),
              onPressed: () => _setArchived(!widget.product!.archived),
              child: Text(widget.product!.archived ? l10n.restoreAction : l10n.archiveAction),
            ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            if (widget.product?.archived ?? false) ...[
              Text(l10n.archivedLabel, style: TextStyle(color: theme.colorScheme.error)),
              const SizedBox(height: 8),
            ],
            TextField(
              key: const ValueKey('product-name'),
              controller: _name,
              enabled: canManage,
              autofocus: _isNew,
              maxLength: 120,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) => setState(() => _sameName = false),
              decoration: InputDecoration(labelText: l10n.productNameLabel, errorText: _nameError),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              key: const ValueKey('product-category'),
              initialValue: _categoryId ?? '',
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.productCategoryLabel),
              items: [
                DropdownMenuItem(value: '', child: Text(l10n.productNoCategory)),
                for (final c in categories) DropdownMenuItem(value: c.id, child: Text(c.name)),
              ],
              onChanged: canManage ? (v) => setState(() => _categoryId = v == '' ? null : v) : null,
            ),
            const SizedBox(height: 16),
            TextField(
              key: const ValueKey('product-code'),
              controller: _code,
              enabled: canManage,
              textCapitalization: TextCapitalization.characters,
              maxLength: 20,
              decoration: InputDecoration(labelText: l10n.productCodeLabel, errorText: _codeError),
            ),
            if (tax != null)
              SwitchListTile(
                key: const ValueKey('product-tax-exempt'),
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.productTaxExempt),
                value: _taxExempt,
                onChanged: canManage ? (v) => setState(() => _taxExempt = v) : null,
              ),
            TextField(
              key: const ValueKey('product-low-stock'),
              controller: _lowStock,
              enabled: canManage,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: l10n.productLowStockLabel(baseLabel),
                helperText: l10n.productLowStockHint,
                errorText: _lowStockError,
              ),
            ),
            const Divider(height: 32),
            Text(l10n.unitsLabel, style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            // The base unit is chosen once: stock is counted in it (§4.2).
            unitPicker(base, enabled: _isNew && canManage),
            if (base.key == null) ...[
              const SizedBox(height: 8),
              TextField(
                key: const ValueKey('unit-name-0'),
                controller: base.name,
                maxLength: 40,
                enabled: _isNew && canManage,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(labelText: l10n.unitNameLabel, errorText: base.nameError),
              ),
            ],
            Padding(
              padding: const EdgeInsets.only(top: 4, left: 12),
              child: Text(l10n.baseUnitHelper, style: theme.textTheme.bodySmall),
            ),
            for (final (i, u) in _units.indexed)
              if (!u.isBase && !u.archived)
                Card(
                  margin: const EdgeInsets.only(top: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(child: unitPicker(u, enabled: canManage)),
                            if (canManage)
                              IconButton(
                                key: ValueKey('unit-remove-$i'),
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () => setState(() {
                                  if (u.saved) {
                                    u.archived = true;
                                  } else {
                                    _units.remove(u);
                                    u.dispose();
                                  }
                                }),
                              ),
                          ],
                        ),
                        if (u.key == null) ...[
                          const SizedBox(height: 8),
                          TextField(
                            key: ValueKey('unit-name-$i'),
                            controller: u.name,
                            maxLength: 40,
                            enabled: canManage,
                            onChanged: (_) => setState(() {}),
                            decoration: InputDecoration(labelText: l10n.unitNameLabel, errorText: u.nameError),
                          ),
                        ],
                        const SizedBox(height: 8),
                        TextField(
                          key: ValueKey('unit-factor-$i'),
                          controller: u.factor,
                          enabled: canManage,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            labelText: l10n.unitFactorLabel(baseLabel),
                            errorText: u.factorError ?? (u.key != null ? u.nameError : null),
                            helperText: switch (Quantity.parse(u.factor.text)) {
                              final f? when f >= 1 => l10n.unitEquation(unitName(u), Quantity.format(f), baseLabel),
                              _ => null,
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            if (canManage)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  key: const ValueKey('unit-add'),
                  icon: const Icon(Icons.add),
                  label: Text(l10n.addUnitAction),
                  onPressed: _addUnit,
                ),
              ),
            if (levels.isNotEmpty) ...[
              const Divider(height: 32),
              Text(l10n.pricesTitle, style: theme.textTheme.titleMedium),
              if (taxHint != null) Text(taxHint, key: const ValueKey('product-tax-note'), style: theme.textTheme.bodySmall),
              for (final (i, u) in _units.indexed)
                if (!u.archived) ...[
                  const SizedBox(height: 12),
                  Text(unitName(u), style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  for (final (j, level) in levels.indexed)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: TextField(
                        key: ValueKey('price-u$i-l$j'),
                        controller: _priceField(u.id, level.id),
                        enabled: canPrice,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(
                          labelText: levelLabel(level, l10n),
                          hintText: l10n.priceNone,
                          errorText: _priceErrors['${u.id}/${level.id}'],
                        ),
                      ),
                    ),
                ],
            ],
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(_error!, key: const ValueKey('form-error'), style: TextStyle(color: theme.colorScheme.error)),
            ],
            // Next to the button just pressed, so it can't be missed.
            if (_sameName) ...[
              const SizedBox(height: 16),
              Card(
                color: theme.colorScheme.tertiaryContainer,
                child: ListTile(
                  key: const ValueKey('product-same-name'),
                  title: Text(l10n.productSameName(_name.text.trim())),
                  trailing: TextButton(
                    key: const ValueKey('product-save-anyway'),
                    onPressed: () {
                      setState(() {
                        _nameConfirmed = _name.text.trim();
                        _sameName = false;
                      });
                      _save(addAnother: false);
                    },
                    child: Text(l10n.saveAnywayAction),
                  ),
                ),
              ),
            ],
            if (canManage || canPrice) ...[
              const SizedBox(height: 24),
              SaveButton(
                key: const ValueKey('product-save'),
                busy: _busy,
                onPressed: () => _save(addAnother: false),
                label: l10n.saveAction,
              ),
              if (_isNew && canManage) ...[
                const SizedBox(height: 8),
                OutlinedButton(
                  key: const ValueKey('product-save-add'),
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                  onPressed: _busy ? null : () => _save(addAnother: true),
                  child: Text(l10n.saveAndAddAction),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
