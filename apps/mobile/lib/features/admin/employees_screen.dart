import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../app/session/session_providers.dart';
import '../../core/api/error_text.dart';
import '../../core/api/models.dart';
import '../../l10n/app_localizations.dart';
import 'admin_common.dart';

/// Everyone in the business and everyone invited (slice 1 spec §3.2, §3.5).
class EmployeesScreen extends ConsumerWidget {
  const EmployeesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locations = ref.watch(locationsProvider).value ?? const [];
    final names = {for (final l in locations) l.id: l.name};

    void open([Member? member]) =>
        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => MemberFormScreen(member: member)));

    String summary(Member m) {
      if (m.businessWideRole case final role?) return '${roleLabel(role, l10n)} · ${l10n.accessWholeBusiness}';
      return [for (final e in m.locations.entries) '${roleLabel(e.value, l10n)} · ${names[e.key] ?? '…'}'].join(', ');
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.employeesTitle)),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('member-invite'),
        icon: const Icon(Icons.person_add),
        label: Text(l10n.inviteEmployeeAction),
        onPressed: open,
      ),
      body: AsyncBody(
        value: ref.watch(membersProvider),
        onRetry: () => ref.invalidate(membersProvider),
        data: (members) => RefreshIndicator(
          onRefresh: () => ref.refresh(membersProvider.future),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: [
              for (final m in members)
                Card(
                  child: ListTile(
                    key: ValueKey('member-${m.id}'),
                    leading: CircleAvatar(
                      backgroundColor: m.status == MemberStatus.active ? null : theme.disabledColor.withValues(alpha: 0.2),
                      child: Icon(m.status == MemberStatus.invited ? Icons.mail_outline : Icons.person),
                    ),
                    title: Text(m.name ?? m.email, style: theme.textTheme.titleMedium),
                    subtitle: Text(
                      [
                        summary(m),
                        if (m.status == MemberStatus.invited) l10n.statusInvited,
                        if (m.status == MemberStatus.deactivated) l10n.statusDeactivated,
                      ].where((s) => s.isNotEmpty).join('\n'),
                    ),
                    isThreeLine: m.status != MemberStatus.active,
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => open(m),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Invite someone, or change what an employee can do when [member] is given.
///
/// The server has the final say on who may change whom (owners anyone;
/// managers only non-owners at their own locations, never themselves); this
/// form only offers what the server would accept.
class MemberFormScreen extends ConsumerStatefulWidget {
  const MemberFormScreen({super.key, this.member});

  final Member? member;

  @override
  ConsumerState<MemberFormScreen> createState() => _MemberFormScreenState();
}

class _MemberFormScreenState extends ConsumerState<MemberFormScreen> {
  // Made once, so retrying after a dropped connection doesn't send a second invitation.
  final _id = const Uuid().v7();
  late final _email = TextEditingController(text: widget.member?.email);
  late final _name = TextEditingController(text: widget.member?.name);
  late bool _wholeBusiness = widget.member?.businessWideRole != null;
  late Role _businessRole = widget.member?.businessWideRole ?? Role.manager;
  late final Map<String, Role> _locationRoles = {...?widget.member?.locations};
  late final Map<String, bool> _overrides = {...?widget.member?.overrides};
  bool _busy = false;
  String? _emailError;
  String? _nameError;
  String? _error;

  Member? get _member => widget.member;
  bool get _isNew => _member == null;

  @override
  void dispose() {
    _email.dispose();
    _name.dispose();
    super.dispose();
  }

  String get _businessId => ref.read(selectedBusinessProvider)!.id;

  void _done(String? message) {
    ref.invalidate(membersProvider);
    // The person may have changed their own access.
    ref.invalidate(accessProvider);
    if (!mounted) return;
    if (message != null) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    Navigator.of(context).pop();
  }

  Future<void> _run(Future<String?> Function() action) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      _done(await action());
    } on Exception catch (e) {
      if (mounted) setState(() => _error = errorText(e, l10n));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final email = _email.text.trim().toLowerCase();
    final name = _name.text.trim();
    final role = _wholeBusiness ? _businessRole : null;
    final locations = _wholeBusiness ? <String, Role>{} : _locationRoles;
    // An owner has every permission; personal changes would do nothing.
    final overrides = role == Role.owner ? <String, bool>{} : _overrides;
    setState(() {
      _emailError = _isNew && !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email) ? l10n.errorInvalidEmail : null;
      _nameError = name.isEmpty ? l10n.errorRequired : null;
      _error = role == null && locations.isEmpty ? l10n.errorNeedsAccess : null;
    });
    if (_emailError != null || _nameError != null || _error != null) return;

    final api = ref.read(apiClientProvider);
    final member = _member;
    await _run(() async {
      if (member == null) {
        await api.inviteMember(
          _businessId,
          id: _id,
          email: email,
          name: name,
          businessWideRole: role,
          locations: locations,
          overrides: overrides,
        );
        return l10n.inviteSentTo(email);
      }
      await api.updateMember(
        _businessId,
        member.id,
        version: member.version,
        name: name == member.name ? null : name,
        businessWideRole: role == member.businessWideRole ? null : () => role,
        locations: locations,
        overrides: overrides,
      );
      return null;
    });
  }

  Future<void> _setStatus(MemberStatus status) async {
    final l10n = AppLocalizations.of(context);
    final member = _member!;
    if (status == MemberStatus.deactivated) {
      final business = ref.read(selectedBusinessProvider)!.name;
      final who = member.name ?? member.email;
      final invited = member.status == MemberStatus.invited;
      final ok = await confirm(
        context,
        title: invited ? l10n.cancelInvitationAction : l10n.deactivateAction,
        message: invited ? l10n.cancelInvitationConfirm(who) : l10n.deactivateConfirm(who, business),
        action: invited ? l10n.cancelInvitationAction : l10n.deactivateAction,
      );
      if (!ok) return;
    }
    await _run(() async {
      await ref.read(apiClientProvider).updateMember(_businessId, member.id, version: member.version, status: status);
      return null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final access = ref.watch(accessProvider).value;
    final isOwner = access?.isOwner ?? false;
    final allLocations = ref.watch(locationsProvider).value ?? const <Location>[];
    final member = _member;
    final isSelf = member?.userId != null && member?.userId == ref.watch(sessionProvider)?.user.id;

    bool canManageAt(String locationId) => isOwner || (access?.can('employees.manage', locationId) ?? false);

    // Inactive locations are offered only if the person already works there.
    final locations = [
      for (final l in allLocations)
        if ((l.active || _locationRoles.containsKey(l.id)) && canManageAt(l.id)) l,
    ];

    // Why this person can't be changed here, if they can't.
    final readOnlyReason = switch (member) {
      _ when isOwner => null,
      _ when isSelf => l10n.employeeReadOnlySelf,
      final m? when m.businessWideRole != null || m.locations.keys.any((id) => !canManageAt(id)) => l10n.employeeReadOnly,
      _ => null,
    };
    final editable = readOnlyReason == null && !_busy;

    // A non-owner may only give permissions they hold everywhere the person works.
    final targetLocations = _wholeBusiness ? const <String>[] : _locationRoles.keys.toList();
    bool canGrant(String permission) =>
        isOwner || targetLocations.every((id) => access?.can(permission, id) ?? false);

    return Scaffold(
      appBar: AppBar(title: Text(_isNew ? l10n.inviteEmployeeTitle : l10n.editEmployeeTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            if (readOnlyReason != null) ...[
              Card(
                color: theme.colorScheme.secondaryContainer,
                child: ListTile(
                  key: const ValueKey('member-read-only'),
                  leading: const Icon(Icons.info_outline),
                  title: Text(readOnlyReason),
                ),
              ),
              const SizedBox(height: 16),
            ],
            TextField(
              key: const ValueKey('member-email'),
              controller: _email,
              enabled: _isNew && editable,
              keyboardType: TextInputType.emailAddress,
              autofocus: _isNew,
              decoration: InputDecoration(
                labelText: l10n.employeeEmailLabel,
                helperText: _isNew ? l10n.employeeEmailHelper : null,
                errorText: _emailError,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              key: const ValueKey('member-name'),
              controller: _name,
              enabled: editable,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: l10n.employeeNameLabel, errorText: _nameError, border: const OutlineInputBorder()),
            ),
            const SizedBox(height: 24),
            Text(l10n.accessLabel, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            // Only an owner gives business-wide roles.
            if (isOwner)
              SegmentedButton<bool>(
                segments: [
                  ButtonSegment(value: false, label: Text(l10n.accessChosenLocations, key: const ValueKey('access-locations'))),
                  ButtonSegment(value: true, label: Text(l10n.accessWholeBusiness, key: const ValueKey('access-whole'))),
                ],
                selected: {_wholeBusiness},
                onSelectionChanged: editable ? (s) => setState(() => _wholeBusiness = s.single) : null,
              ),
            const SizedBox(height: 8),
            if (_wholeBusiness)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final role in Role.values)
                    ChoiceChip(
                      key: ValueKey('business-role-${role.name}'),
                      label: Text(roleLabel(role, l10n)),
                      selected: _businessRole == role,
                      onSelected: editable ? (_) => setState(() => _businessRole = role) : null,
                    ),
                ],
              )
            else
              for (final l in locations)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(l.kind == LocationKind.shop ? Icons.storefront : Icons.warehouse),
                  title: Text(l.name),
                  trailing: DropdownButton<Role?>(
                    key: ValueKey('location-role-${l.id}'),
                    value: _locationRoles[l.id],
                    onChanged: editable
                        ? (role) => setState(() => role == null ? _locationRoles.remove(l.id) : _locationRoles[l.id] = role)
                        : null,
                    items: [
                      DropdownMenuItem(value: null, child: Text(l10n.roleNone)),
                      for (final role in Role.values.where((r) => r != Role.owner))
                        DropdownMenuItem(value: role, child: Text(roleLabel(role, l10n))),
                    ],
                  ),
                ),
            if (!(_wholeBusiness && _businessRole == Role.owner))
              ExpansionTile(
                key: const ValueKey('member-permissions'),
                tilePadding: EdgeInsets.zero,
                initiallyExpanded: _overrides.isNotEmpty,
                title: Text(l10n.permissionsLabel),
                subtitle: Text(l10n.permissionsExplain),
                children: [
                  for (final p in overridablePermissions)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(permissionLabel(p, l10n)),
                      trailing: DropdownButton<bool?>(
                        key: ValueKey('override-$p'),
                        value: _overrides[p],
                        onChanged: editable
                            ? (granted) => setState(() => granted == null ? _overrides.remove(p) : _overrides[p] = granted)
                            : null,
                        items: [
                          DropdownMenuItem(value: null, child: Text(l10n.permissionDefault)),
                          if (canGrant(p) || _overrides[p] == true)
                            DropdownMenuItem(value: true, child: Text(l10n.permissionAllowed)),
                          DropdownMenuItem(value: false, child: Text(l10n.permissionRemoved)),
                        ],
                      ),
                    ),
                ],
              ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(_error!, key: const ValueKey('form-error'), style: TextStyle(color: theme.colorScheme.error)),
            ],
            const SizedBox(height: 24),
            if (readOnlyReason == null)
              SaveButton(
                key: const ValueKey('member-save'),
                busy: _busy,
                onPressed: _save,
                label: _isNew ? l10n.sendInvitationAction : l10n.saveAction,
              ),
            // Nobody removes themselves here; an owner leaving goes through another owner.
            if (member != null && readOnlyReason == null && !isSelf) ...[
              const SizedBox(height: 12),
              if (member.status == MemberStatus.deactivated)
                OutlinedButton(
                  key: const ValueKey('member-reactivate'),
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                  onPressed: _busy || member.userId == null ? null : () => _setStatus(MemberStatus.active),
                  child: Text(l10n.reactivateAction),
                )
              else
                OutlinedButton(
                  key: const ValueKey('member-deactivate'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                    foregroundColor: theme.colorScheme.error,
                  ),
                  onPressed: _busy ? null : () => _setStatus(MemberStatus.deactivated),
                  child: Text(member.status == MemberStatus.invited ? l10n.cancelInvitationAction : l10n.deactivateAction),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
