import 'package:drift/drift.dart';

import '../api/models.dart';
import '../db/app_database.dart';
import '../sales/sales.dart';

// What sales, returns and money received from customers share: their number
// and their payments (slice 5 spec §4.2, §4.5; slice 6 §4.4). Called in the
// transaction that saves the record.

/// `MK1-D03-000123`: the next counter of this phone in this business.
Future<String> nextNumber(AppDatabase db, String businessId, Location location, String deviceCode) async {
  if (location.code.isEmpty) throw StateError('The location has no code yet.');
  final row = await db
      .customSelect(
        'INSERT INTO sale_counters (business_id, last_number) VALUES (?, 1) '
        'ON CONFLICT (business_id) DO UPDATE SET last_number = last_number + 1 RETURNING last_number',
        variables: [Variable(businessId)],
      )
      .getSingle();
  return '${location.code}-$deviceCode-${'${row.read<int>('last_number')}'.padLeft(6, '0')}';
}

/// [payments] add up to [totalSantim], and only cash is given.
void checkPaid(List<Payment> payments, int totalSantim) {
  final paid = payments.fold(0, (sum, p) => sum + p.amountSantim);
  if (paid != totalSantim) throw ArgumentError('Payments of $paid for $totalSantim.');
  if (payments.any((p) => p.tenderedSantim != null && (p.method != 'cash' || p.tenderedSantim! < p.amountSantim))) {
    throw ArgumentError('Only cash is given, and at least its amount.');
  }
}

/// Saves the [payments] of one of the three.
Future<void> savePayments(AppDatabase db, List<Payment> payments, {String? saleId, String? returnId, String? customerPaymentId}) async {
  for (final (i, p) in payments.indexed) {
    await db
        .into(db.localPayments)
        .insert(
          LocalPaymentsCompanion.insert(
            id: p.id,
            saleId: Value(saleId),
            returnId: Value(returnId),
            customerPaymentId: Value(customerPaymentId),
            position: i,
            method: p.method,
            amountSantim: p.amountSantim,
            tenderedSantim: Value(p.tenderedSantim),
            reference: Value(p.reference),
          ),
        );
  }
}
