import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../app/router/routes.dart';
import '../../app/session/session_providers.dart';
import '../../core/api/api_error.dart';
import '../../core/api/error_text.dart';
import '../../core/api/models.dart';
import '../../l10n/app_localizations.dart';
import '../sync/sync_widgets.dart';

/// The active person's businesses and invitations. Offline, the businesses
/// they last saw (invitations need the server, so none are shown).
final myBusinessesProvider = FutureProvider.autoDispose<MyBusinesses>((ref) async {
  final userId = ref.watch(accountsProvider.select((a) => a.activeUserId));
  final cache = ref.read(identityCacheProvider);
  try {
    final mine = await ref.read(apiClientProvider).myBusinesses();
    if (userId != null) await cache.saveBusinesses(userId, mine.businesses);
    return mine;
  } on NetworkException {
    final cached = userId == null ? const <BusinessSummary>[] : await cache.businesses(userId);
    if (cached.isEmpty) rethrow;
    return MyBusinesses(businesses: cached, invitations: const []);
  }
});

/// Pick a business, accept an invitation, or create a business
/// (slice 1 spec §3.1 step 5, §3.2 step 5).
class BusinessesScreen extends ConsumerStatefulWidget {
  const BusinessesScreen({super.key});

  @override
  ConsumerState<BusinessesScreen> createState() => _BusinessesScreenState();
}

class _BusinessesScreenState extends ConsumerState<BusinessesScreen> {
  String? _accepting;
  String? _error;

  Future<void> _accept(Invitation invitation) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _accepting = invitation.membershipId;
      _error = null;
    });
    try {
      final business = await ref.read(apiClientProvider).acceptInvitation(invitation.membershipId);
      await ref.read(selectedBusinessProvider.notifier).select(business);
    } on Exception catch (e) {
      setState(() => _error = errorText(e, l10n));
    } finally {
      if (mounted) setState(() => _accepting = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final mine = ref.watch(myBusinessesProvider);
    final email = ref.watch(sessionProvider)?.user.email ?? '';
    final notice = ref.watch(businessNoticeProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.businessesTitle),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: l10n.signOutAction,
            onPressed: () => signOutAfterWarning(context, ref),
          ),
        ],
      ),
      body: mine.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => _Retry(message: errorText(e, l10n), onRetry: () => ref.invalidate(myBusinessesProvider)),
        data: (data) => RefreshIndicator(
          onRefresh: () => ref.refresh(myBusinessesProvider.future),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (notice != null)
                Card(
                  key: const ValueKey('business-notice'),
                  color: theme.colorScheme.errorContainer,
                  child: ListTile(
                    leading: const Icon(Icons.info_outline),
                    title: Text(
                      notice.code == 'device_revoked'
                          ? l10n.noticeDeviceRevoked(notice.business)
                          : l10n.noticeAccessRemoved(notice.business),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => ref.read(businessNoticeProvider.notifier).dismiss(),
                    ),
                  ),
                ),
              if (_error != null) Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
              if (data.invitations.isNotEmpty) ...[
                Text(l10n.invitationsTitle, style: theme.textTheme.titleMedium),
                for (final invitation in data.invitations)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.mail_outline),
                      title: Text(l10n.invitationFrom(invitation.businessName)),
                      trailing: FilledButton(
                        key: ValueKey('accept-${invitation.membershipId}'),
                        style: FilledButton.styleFrom(minimumSize: const Size(96, 44)),
                        onPressed: _accepting == null ? () => _accept(invitation) : null,
                        child: Text(l10n.acceptAction),
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
              ],
              for (final business in data.businesses)
                Card(
                  child: ListTile(
                    key: ValueKey('business-${business.id}'),
                    leading: const Icon(Icons.storefront),
                    title: Text(business.name, style: theme.textTheme.titleMedium),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      ref.read(businessNoticeProvider.notifier).dismiss();
                      ref.read(selectedBusinessProvider.notifier).select(business);
                    },
                  ),
                ),
              if (data.businesses.isEmpty && data.invitations.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text(l10n.noBusinessYet(email), style: theme.textTheme.bodyLarge),
                ),
              const SizedBox(height: 16),
              FilledButton.icon(
                key: const ValueKey('create-business'),
                icon: const Icon(Icons.add_business),
                label: Text(l10n.createBusinessAction),
                onPressed: () => context.push(Routes.createBusiness),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Business name, phone, type and the first shop (slice 1 spec §3.1 step 5).
class CreateBusinessScreen extends ConsumerStatefulWidget {
  const CreateBusinessScreen({super.key});

  @override
  ConsumerState<CreateBusinessScreen> createState() => _CreateBusinessScreenState();
}

class _CreateBusinessScreenState extends ConsumerState<CreateBusinessScreen> {
  // Ids are made once, so a retry after a dropped connection doesn't create a second business.
  final _businessId = const Uuid().v7();
  final _locationId = const Uuid().v7();
  final _name = TextEditingController();
  late final _phone = TextEditingController(text: ref.read(sessionProvider)?.user.phone);
  TextEditingController? _firstLocation;
  BusinessType? _type;
  bool _busy = false;
  String? _nameError;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _firstLocation ??= TextEditingController(text: AppLocalizations.of(context).mainShopDefault);
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _firstLocation?.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final l10n = AppLocalizations.of(context);
    if (_name.text.trim().isEmpty) return setState(() => _nameError = l10n.errorRequired);
    setState(() {
      _busy = true;
      _nameError = null;
      _error = null;
    });
    try {
      final business = await ref
          .read(apiClientProvider)
          .createBusiness(
            id: _businessId,
            name: _name.text.trim(),
            phone: _phone.text.trim(),
            type: _type,
            firstLocationId: _locationId,
            firstLocationName: _firstLocation!.text.trim().isEmpty ? l10n.mainShopDefault : _firstLocation!.text.trim(),
          );
      await ref.read(selectedBusinessProvider.notifier).select(business);
    } on Exception catch (e) {
      setState(() => _error = errorText(e, l10n));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final types = {
      BusinessType.wholesale: l10n.businessTypeWholesale,
      BusinessType.miniMarket: l10n.businessTypeMiniMarket,
      BusinessType.shop: l10n.businessTypeShop,
      BusinessType.other: l10n.businessTypeOther,
    };
    return Scaffold(
      appBar: AppBar(title: Text(l10n.createBusinessTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            TextField(
              key: const ValueKey('business-name'),
              controller: _name,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: l10n.businessNameLabel, errorText: _nameError, border: const OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              key: const ValueKey('business-phone'),
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(labelText: l10n.businessPhoneLabel, hintText: '09…', border: const OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            Text(l10n.businessTypeLabel, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final entry in types.entries)
                  ChoiceChip(
                    label: Text(entry.value),
                    selected: _type == entry.key,
                    onSelected: (on) => setState(() => _type = on ? entry.key : null),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              key: const ValueKey('business-first-location'),
              controller: _firstLocation,
              decoration: InputDecoration(labelText: l10n.firstLocationLabel, border: const OutlineInputBorder()),
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
            const SizedBox(height: 24),
            FilledButton(
              key: const ValueKey('business-create'),
              onPressed: _busy ? null : _create,
              child: _busy
                  ? const SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 3))
                  : Text(l10n.createBusinessAction),
            ),
          ],
        ),
      ),
    );
  }
}

class _Retry extends StatelessWidget {
  const _Retry({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          FilledButton.tonal(onPressed: onRetry, child: Text(AppLocalizations.of(context).retryAction)),
        ],
      ),
    ),
  );
}
