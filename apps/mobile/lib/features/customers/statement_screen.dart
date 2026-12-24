import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/localization/app_settings.dart';
import '../../app/session/session_providers.dart';
import '../../app/session/sync_providers.dart';
import '../../core/api/api_error.dart';
import '../../core/api/error_text.dart';
import '../../core/customers/customers.dart';
import '../../l10n/app_localizations.dart';
import '../sales/receipt_screen.dart';
import 'customer_providers.dart';
import 'statement.dart';

/// A customer's statement for a period, to share as a picture or text (slice
/// 6 spec §3.6). Read online: other phones' entries are on the server.
class StatementScreen extends ConsumerStatefulWidget {
  const StatementScreen({super.key, required this.customer});

  final Customer customer;

  @override
  ConsumerState<StatementScreen> createState() => _StatementScreenState();
}

class _StatementScreenState extends ConsumerState<StatementScreen> {
  /// More than this doesn't fit a picture that can be read: only text is shared.
  static const _mostInPicture = 150;

  final _picture = GlobalKey();
  StatementPeriod _period = StatementPeriod.thisMonth;

  /// What was read, and for when; null while it's being read.
  ({StatementEntries entries, ({DateTime? from, DateTime? to}) period, DateTime at})? _read;
  Object? _error;

  /// Raised with each reading: the answer to an earlier one is dropped.
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_load(sendFirst: true));
  }

  /// [sendFirst]: this phone's own entries belong in it too.
  Future<void> _load({bool sendFirst = false}) async {
    final generation = ++_generation;
    setState(() {
      _read = null;
      _error = null;
    });
    final business = ref.read(selectedBusinessProvider)!.id;
    final api = ref.read(apiClientProvider);
    final now = DateTime.now();
    final period = periodOf(_period, ref.read(appSettingsProvider).dateDisplay, now);
    try {
      if (sendFirst && (await ref.read(customerStoreProvider).watchWaiting(widget.customer.id).first).isNotEmpty) {
        await ref.read(syncServiceProvider).syncNow();
      }
      final entries = await readStatement(
        (before) => api.customerEntries(business, widget.customer.id, from: period.from, to: period.to, before: before, limit: 100),
      );
      if (!mounted || generation != _generation) return;
      setState(() => entries == null ? _error = StateError('The history kept changing.') : _read = (entries: entries, period: period, at: now));
    } on Object catch (e) {
      if (mounted && generation == _generation) setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final customer = ref.watch(customerProvider(widget.customer.id)).value ?? widget.customer;
    final missing = ref.watch(customerWaitingProvider(widget.customer.id)).value?.length ?? 0;
    // One of this phone's was recorded meanwhile: it belongs in the statement.
    ref.listen(customerWaitingProvider(widget.customer.id), (previous, next) {
      if (_read != null && (next.value?.length ?? 0) < (previous?.value?.length ?? 0)) unawaited(_load());
    });
    final business = ref.watch(selectedBusinessProvider);
    final read = _read;
    final statement = read == null || business == null
        ? null
        : Statement.of(
            read.entries,
            business: business.name,
            customer: customer.name,
            period: read.period,
            now: read.at,
            l10n: l10n,
            dates: ref.watch(appSettingsProvider).dateDisplay,
          );
    final long = statement != null && statement.rows.length > _mostInPicture;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.statementTitle)),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: FilledButton.icon(
            key: const ValueKey('statement-share'),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
            icon: const Icon(Icons.share_outlined),
            label: Text(l10n.shareAction),
            onPressed: statement == null ? null : () => shareReceipt(context, ref, statement.text, 'statement', long ? null : _picture),
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Wrap(
              spacing: 8,
              children: [
                for (final (period, label) in [
                  (StatementPeriod.thisMonth, l10n.statementThisMonth),
                  (StatementPeriod.lastMonth, l10n.statementLastMonth),
                  (StatementPeriod.all, l10n.statementAll),
                ])
                  ChoiceChip(
                    key: ValueKey('statement-${period.name}'),
                    label: Text(label),
                    selected: _period == period,
                    onSelected: (_) {
                      _period = period;
                      unawaited(_load());
                    },
                  ),
              ],
            ),
          ),
          if (missing > 0 && statement != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text(
                l10n.statementMissing(missing),
                key: const ValueKey('statement-missing'),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          Expanded(
            child: switch (statement) {
              null when _error == null => const Center(child: CircularProgressIndicator()),
              null => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _error is NetworkException ? l10n.statementOffline : errorText(_error!, l10n),
                        key: const ValueKey('statement-error'),
                        textAlign: TextAlign.center,
                      ),
                      TextButton(key: const ValueKey('statement-retry'), onPressed: () => _load(sendFirst: true), child: Text(l10n.retryAction)),
                    ],
                  ),
                ),
              ),
              final s when long => StatementView(s, lazy: true),
              final s => SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: RepaintBoundary(key: _picture, child: StatementView(s)),
              ),
            },
          ),
        ],
      ),
    );
  }
}
