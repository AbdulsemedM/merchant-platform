import 'package:flutter/foundation.dart';

import '../customers/customers.dart';
import '../sales/sales.dart';
import '../sync/entities.dart';

/// A command the server held back for the owner instead of recording it
/// (slice 5 spec §3.6, §4.7).
@immutable
class HeldCommand {
  const HeldCommand({
    required this.id,
    required this.entity,
    required this.entityId,
    required this.body,
    required this.reason,
    this.details = const {},
    required this.actorUserId,
    this.actorName,
    this.deviceCode,
    this.occurredAt,
    required this.receivedAt,
  });

  final String id;

  /// What it writes: one of [SyncedEntity]'s sales, returns, stock
  /// movements or counts, money received, or changes to a debt.
  final String entity;
  final String entityId;

  /// The command as the phone sent it.
  final Map<String, dynamic> body;

  /// `actor_deactivated`, `permission_denied`, `return_exceeds_sale` or `sale_quarantined`.
  final String reason;
  final Map<String, dynamic> details;
  final String actorUserId;
  final String? actorName;

  /// The number of the phone in the business: 2 is D02.
  final int? deviceCode;
  final DateTime? occurredAt;
  final DateTime receivedAt;

  String? get deviceLabel => deviceCode == null ? null : 'D${'$deviceCode'.padLeft(2, '0')}';

  /// When it was made, or received when the phone didn't say.
  DateTime get madeAt => (occurredAt ?? receivedAt).toLocal();

  /// The permission that was missing, for `permission_denied`.
  String? get missingPermission => details['permission'] as String?;

  /// The sale a return gives back from.
  String? get saleId => entity == SyncedEntity.saleReturns ? body['saleId'] as String? : null;

  /// The held sale; null for anything else, or when an older app wrote it in
  /// a way this one can't read.
  Sale? get sale => entity != SyncedEntity.sales
      ? null
      : _read(() => Sale.fromJson({..._made, 'returns': const <Object?>[]}).copyWith(status: SaleStatus.quarantined));

  /// The held return; null as for [sale].
  SaleReturn? get saleReturn => entity != SyncedEntity.saleReturns ? null : _read(() => SaleReturn.fromJson(_made));

  /// Whose debt it changes; null for a walk-in sale, a return or stock.
  String? get customerId => body['customerId'] as String?;

  /// Held money received. [customerName] is as this phone has it.
  CustomerPayment? payment(String customerName) => entity != SyncedEntity.customerPayments
      ? null
      : _read(
          () => CustomerPayment(
            id: entityId,
            customerId: customerId!,
            customerName: customerName,
            locationId: body['locationId'] as String,
            number: body['number'] as String,
            totalSantim: body['totalSantim'] as int,
            payments: [for (final p in body['payments'] as List) Payment.fromJson(p as Map<String, dynamic>)],
            owedAfterSantim: null,
            actorName: actorName,
            occurredAt: madeAt,
            status: SaleStatus.quarantined,
          ),
        );

  /// A held old debt or correction.
  CustomerEntry? get customerEntry => entity != SyncedEntity.customerEntries
      ? null
      : _read(
          () => CustomerEntry(
            id: entityId,
            kind: body['kind'] as String,
            reason: body['reason'] as String?,
            amountSantim: body['amountSantim'] as int,
            note: body['note'] as String?,
            actorName: actorName,
            locationId: body['locationId'] as String,
            occurredAt: madeAt,
            status: SaleStatus.quarantined,
          ),
        );

  Map<String, dynamic> get _made => {...body, 'actorUserId': actorUserId, 'actorName': actorName};

  static T? _read<T>(T Function() parse) {
    try {
      return parse();
    } on Object {
      return null;
    }
  }

  factory HeldCommand.fromJson(Map<String, dynamic> json) => HeldCommand(
    id: json['id'] as String,
    entity: json['entity'] as String,
    entityId: json['entityId'] as String,
    body: json['body'] as Map<String, dynamic>,
    reason: json['reason'] as String,
    details: (json['details'] as Map<String, dynamic>?) ?? const {},
    actorUserId: json['actorUserId'] as String,
    actorName: json['actorName'] as String?,
    deviceCode: json['deviceCode'] as int?,
    occurredAt: switch (json['occurredAt']) {
      final String at => DateTime.parse(at),
      _ => null,
    },
    receivedAt: DateTime.parse(json['receivedAt'] as String),
  );
}

/// What waits for review, oldest first, and how many in all: the server
/// answers at most 100 at a time (`GET /quarantine`).
@immutable
class HeldCommands {
  const HeldCommands(this.commands, this.total);

  final List<HeldCommand> commands;
  final int total;

  HeldCommand? saleOf(HeldCommand held) =>
      held.saleId == null ? null : commands.where((c) => c.entity == SyncedEntity.sales && c.entityId == held.saleId).firstOrNull;

  /// The returns of a held sale that wait with it (§4.7).
  List<HeldCommand> returnsOf(HeldCommand held) => [
    if (held.entity == SyncedEntity.sales)
      for (final c in commands)
        if (c.saleId == held.entityId) c,
  ];

  factory HeldCommands.fromJson(Map<String, dynamic> json) => HeldCommands([
    for (final c in json['commands'] as List) HeldCommand.fromJson(c as Map<String, dynamic>),
  ], json['total'] as int);
}
