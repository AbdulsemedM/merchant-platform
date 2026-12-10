import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

// The app's SQLite database (ADR 0001: the local DB is the UI's source of
// truth). Slice 1 adds a read-only copy of what the server says about the
// people signed in on this phone: their businesses, each business's
// locations, and each person's access there (slice 1 spec §8). It lets the
// switcher, permission checks and location pickers work offline. Slice 2
// shares this database with synclane's storage (synclane_* tables), so a
// local write and its queued operation commit together. From slice 2 the
// locations and the business rows are synced copies (sync adapters write
// them; the location form writes them offline).

/// Businesses someone on this phone belongs to.
@DataClassName('BusinessRow')
class CachedBusinesses extends Table {
  @override
  String get tableName => 'cached_businesses';

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get phone => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Which person on this phone belongs to which business, in the server's order.
@DataClassName('MembershipRow')
class CachedMemberships extends Table {
  @override
  String get tableName => 'cached_memberships';

  TextColumn get userId => text()();
  TextColumn get businessId => text().references(CachedBusinesses, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();

  @override
  Set<Column> get primaryKey => {userId, businessId};
}

/// A person's roles and permissions in a business (GET /businesses/:bid/access).
@DataClassName('AccessRow')
class CachedAccess extends Table {
  @override
  String get tableName => 'cached_access';

  TextColumn get userId => text()();
  TextColumn get businessId => text().references(CachedBusinesses, #id, onDelete: KeyAction.cascade)();
  TextColumn get membershipId => text()();
  TextColumn get businessWideRole => text().nullable()();
  TextColumn get deviceCode => text()();

  /// `{locationId: [permission, …]}` as JSON. Always replaced whole, never queried inside.
  TextColumn get permissionsByLocation => text()();

  /// The business's lock time when this was fetched (added in schema 2).
  IntColumn get lockAfterMinutes => integer().withDefault(const Constant(5))();
  DateTimeColumn get fetchedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {userId, businessId};
}

@DataClassName('LocationRow')
@TableIndex(name: 'cached_locations_business', columns: {#businessId})
class CachedLocations extends Table {
  @override
  String get tableName => 'cached_locations';

  TextColumn get id => text()();
  TextColumn get businessId => text().references(CachedBusinesses, #id, onDelete: KeyAction.cascade)();
  TextColumn get kind => text()();
  TextColumn get name => text()();
  TextColumn get code => text()();
  BoolColumn get canSell => boolean()();
  BoolColumn get active => boolean()();

  /// The server's version; 0 for a location added on this phone and not sent yet.
  IntColumn get version => integer()();

  /// The server's order. Locations added on this phone go last.
  IntColumn get position => integer()();

  /// Set while a full resync runs (schema 3): rows the server no longer
  /// sends are deleted when it finishes.
  BoolColumn get stale => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [CachedBusinesses, CachedMemberships, CachedAccess, CachedLocations])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// The database file on the phone (`stock.sqlite` in the app's documents).
  factory AppDatabase.onDevice() => AppDatabase(driftDatabase(name: 'stock'));

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.addColumn(cachedAccess, cachedAccess.lockAfterMinutes);
      if (from < 3) await m.addColumn(cachedLocations, cachedLocations.stale);
    },
    // Deleting a business removes its rows in the other tables.
    beforeOpen: (details) async => customStatement('PRAGMA foreign_keys = ON'),
  );
}
