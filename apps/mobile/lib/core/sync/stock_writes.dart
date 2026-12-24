import 'package:drift/drift.dart';
import 'package:synclane/synclane.dart';

import '../db/app_database.dart';
import 'business_transport.dart';
import 'entities.dart';

/// A counted product: what was typed, in which unit, and what the phone
/// showed when it was typed (slice 4 spec §4.5).
typedef CountLine = ({String productId, String productUnitId, int factorMilli, int enteredMilli, int expectedMilli});

/// Moving stock on the phone, online or not (slice 4 spec §3, §8). Each
/// write saves its movements and queues the command in one transaction, in
/// the name of `actorId`. The server answers each with the balance version
/// it produced ([StockMovementsAdapter]).
class StockWrites {
  StockWrites(this._db, this._queue);

  final AppDatabase _db;
  final OperationQueue _queue;

  /// Opening stock (`unitCostSantim` optional) or an adjustment
  /// (`direction` `in` or `out`, with a reason). [enteredMilli] is in the
  /// unit typed, of [factorMilli] thousandths of the base unit.
  Future<void> move(
    String businessId, {
    required String actorId,
    required String id,
    required String locationId,
    required String productId,
    required String kind,
    String? direction,
    String? reason,
    required String productUnitId,
    required int factorMilli,
    required int enteredMilli,
    int? unitCostSantim,
    String? note,
    required DateTime occurredAt,
  }) => _db.transaction(() async {
    final quantity = enteredMilli * factorMilli ~/ 1000;
    await _db
        .into(_db.stockMovements)
        .insert(
          StockMovementsCompanion.insert(
            id: id,
            businessId: businessId,
            locationId: locationId,
            productId: productId,
            kind: kind,
            reason: Value(reason),
            quantityMilli: direction == 'out' ? -quantity : quantity,
            productUnitId: productUnitId,
            factorMilli: factorMilli,
            enteredMilli: enteredMilli,
            unitCostSantim: Value(unitCostSantim),
            note: Value(note),
            actorUserId: actorId,
            occurredAt: occurredAt,
          ),
        );
    await _queue.enqueue(
      SyncMutation.create(
        entity: SyncedEntity.stockMovements,
        id: id,
        data: {
          'id': id,
          'locationId': locationId,
          'productId': productId,
          'kind': kind,
          'direction': ?direction,
          'reason': ?reason,
          'productUnitId': productUnitId,
          // As used here: the unit may change before this is sent (ADR 0001 §8).
          'factorMilli': factorMilli,
          'enteredMilli': enteredMilli,
          'unitCostSantim': ?unitCostSantim,
          'note': ?note,
          'occurredAt': occurredAt.toUtc().toIso8601String(),
          actorKey: actorId,
        },
      ),
      accountId: businessId,
    );
  });

  /// A finished count: the counted lines are sent, and the phone records one
  /// movement per line that differs from what it expected.
  Future<void> count(
    String businessId, {
    required String actorId,
    required String id,
    required String locationId,
    required String scope,
    String? categoryId,
    String? note,
    required DateTime startedAt,
    required DateTime finishedAt,
    required List<CountLine> lines,
    required String Function() newId,
  }) => _db.transaction(() async {
    for (final line in lines) {
      final difference = line.enteredMilli * line.factorMilli ~/ 1000 - line.expectedMilli;
      if (difference == 0) continue;
      await _db
          .into(_db.stockMovements)
          .insert(
            StockMovementsCompanion.insert(
              id: newId(),
              businessId: businessId,
              locationId: locationId,
              productId: line.productId,
              kind: 'count',
              quantityMilli: difference,
              productUnitId: line.productUnitId,
              factorMilli: line.factorMilli,
              enteredMilli: line.enteredMilli,
              note: Value(note),
              countId: Value(id),
              actorUserId: actorId,
              occurredAt: finishedAt,
            ),
          );
    }
    await _queue.enqueue(
      SyncMutation.create(
        entity: SyncedEntity.stockCounts,
        id: id,
        data: {
          'id': id,
          'locationId': locationId,
          'scope': scope,
          'categoryId': ?categoryId,
          'note': ?note,
          'startedAt': startedAt.toUtc().toIso8601String(),
          'finishedAt': finishedAt.toUtc().toIso8601String(),
          'lines': [
            for (final l in lines)
              {
                'productId': l.productId,
                'productUnitId': l.productUnitId,
                'factorMilli': l.factorMilli,
                'enteredMilli': l.enteredMilli,
                'expectedMilli': l.expectedMilli,
              },
          ],
          actorKey: actorId,
        },
      ),
      accountId: businessId,
    );
  });

  /// Undoes a movement or count the person discarded from the sync screen.
  Future<void> undo(SyncOperation operation) async {
    final id = operation.entityId;
    switch (operation.entityName) {
      case SyncedEntity.stockMovements:
        await (_db.delete(_db.stockMovements)..where((m) => m.id.equals(id) & m.status.equals('pending'))).go();
      case SyncedEntity.stockCounts:
        await (_db.delete(_db.stockMovements)..where((m) => m.countId.equals(id) & m.status.equals('pending'))).go();
      default:
    }
  }
}
