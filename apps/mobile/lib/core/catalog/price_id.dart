import 'package:uuid/uuid.dart';

/// The namespace of price ids. Never change it: the API derives the same ids
/// (`master-data.ts`), and stored prices are keyed by them.
const priceIdNamespace = '3f0d7c52-8a4e-4b9f-9d2a-6c1e5b7a9f04';

/// A price's id, from its unit, level and location (slice 3 spec §4.5). Two
/// phones that set the same price offline get the same id, so the second one
/// to arrive is a version conflict rather than a duplicate.
String priceId(String productUnitId, String priceLevelId, String? locationId) =>
    const Uuid().v5(priceIdNamespace, '$productUnitId/$priceLevelId/${locationId ?? 'business'}');
