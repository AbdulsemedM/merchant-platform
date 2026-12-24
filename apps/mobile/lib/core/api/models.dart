// Types for the slice 1 endpoints, mirroring packages/api-contract/openapi.json.
import 'package:flutter/foundation.dart';

@immutable
class UserProfile {
  const UserProfile({required this.id, required this.email, this.name, this.phone, required this.language});

  final String id;
  final String email;
  final String? name;
  final String? phone;
  final String language;

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    id: json['id'] as String,
    email: json['email'] as String,
    name: json['name'] as String?,
    phone: json['phone'] as String?,
    language: json['language'] as String,
  );

  Map<String, dynamic> toJson() => {'id': id, 'email': email, 'name': name, 'phone': phone, 'language': language};
}

@immutable
class Challenge {
  const Challenge({required this.challengeId, required this.expiresIn, required this.resendAfter});

  final String challengeId;
  final int expiresIn;
  final int resendAfter;

  factory Challenge.fromJson(Map<String, dynamic> json) => Challenge(
    challengeId: json['challengeId'] as String,
    expiresIn: json['expiresIn'] as int,
    resendAfter: json['resendAfter'] as int,
  );
}

@immutable
class Tokens {
  const Tokens({required this.accessToken, required this.refreshToken});

  final String accessToken;
  final String refreshToken;
}

@immutable
class SignInResult {
  const SignInResult({
    required this.tokens,
    required this.user,
    required this.isNewUser,
    this.hasPassword = true,
    this.passwordToken,
  });

  final Tokens tokens;
  final UserProfile user;
  final bool isNewUser;

  /// False for an account that has never set a password (slice 1b §3.4).
  final bool hasPassword;

  /// After a correct code: sets the password once, within 15 minutes (slice 1b §4.6).
  final String? passwordToken;

  factory SignInResult.fromJson(Map<String, dynamic> json) => SignInResult(
    tokens: Tokens(accessToken: json['accessToken'] as String, refreshToken: json['refreshToken'] as String),
    user: UserProfile.fromJson(json['user'] as Map<String, dynamic>),
    isNewUser: json['isNewUser'] as bool,
    hasPassword: json['hasPassword'] as bool? ?? true,
    passwordToken: json['passwordToken'] as String?,
  );
}

@immutable
class BusinessSummary {
  const BusinessSummary({required this.id, required this.name, this.phone, this.city, this.address, this.tin});

  final String id;
  final String name;
  final String? phone;

  /// These three are on receipts when set (slice 5 spec §3.4).
  final String? city;
  final String? address;
  final String? tin;

  factory BusinessSummary.fromJson(Map<String, dynamic> json) => BusinessSummary(
    id: json['id'] as String,
    name: json['name'] as String,
    phone: json['phone'] as String?,
    city: json['city'] as String?,
    address: json['address'] as String?,
    tin: json['tin'] as String?,
  );

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'phone': phone, 'city': city, 'address': address, 'tin': tin};

  @override
  bool operator ==(Object other) =>
      other is BusinessSummary &&
      (other.id, other.name, other.phone, other.city, other.address, other.tin) == (id, name, phone, city, address, tin);

  @override
  int get hashCode => Object.hash(id, name, phone, city, address, tin);
}

@immutable
class Invitation {
  const Invitation({required this.membershipId, required this.businessId, required this.businessName});

  final String membershipId;
  final String businessId;
  final String businessName;

  factory Invitation.fromJson(Map<String, dynamic> json) => Invitation(
    membershipId: json['membershipId'] as String,
    businessId: json['businessId'] as String,
    businessName: json['businessName'] as String,
  );
}

@immutable
class MyBusinesses {
  const MyBusinesses({required this.businesses, required this.invitations});

  final List<BusinessSummary> businesses;
  final List<Invitation> invitations;

  factory MyBusinesses.fromJson(Map<String, dynamic> json) => MyBusinesses(
    businesses: [
      for (final b in json['businesses'] as List) BusinessSummary.fromJson((b as Map<String, dynamic>)['business'] as Map<String, dynamic>),
    ],
    invitations: [for (final i in json['invitations'] as List) Invitation.fromJson(i as Map<String, dynamic>)],
  );
}

enum BusinessType { wholesale, miniMarket, shop, other }

extension BusinessTypeWire on BusinessType {
  String get wire => switch (this) {
    BusinessType.wholesale => 'wholesale',
    BusinessType.miniMarket => 'mini_market',
    BusinessType.shop => 'shop',
    BusinessType.other => 'other',
  };
}

/// What the signed-in person may do in a business (GET /businesses/:bid/access).
/// Cached on the device so permission checks work offline.
@immutable
class BusinessAccess {
  const BusinessAccess({
    required this.membershipId,
    required this.businessWideRole,
    required this.permissionsByLocation,
    required this.deviceCode,
    this.lockAfterMinutes = 5,
    this.lastNumber = 0,
  });

  final String membershipId;
  final String? businessWideRole;
  final Map<String, Set<String>> permissionsByLocation;

  /// This device in transaction numbers, e.g. `D03`.
  final String deviceCode;

  /// The business's lock time: the app locks after this many minutes without a touch.
  final int lockAfterMinutes;

  /// The highest sale or return counter the server knows for this device
  /// here (slice 5 spec §4.5). Kept in `sale_counters`, not with the access.
  final int lastNumber;

  bool get isOwner => businessWideRole == 'owner';

  /// Whether the person has [permission] at [locationId], or anywhere when omitted.
  bool can(String permission, [String? locationId]) => locationId != null
      ? (permissionsByLocation[locationId]?.contains(permission) ?? false)
      : permissionsByLocation.values.any((p) => p.contains(permission));

  factory BusinessAccess.fromJson(Map<String, dynamic> json) => BusinessAccess(
    membershipId: json['membershipId'] as String,
    businessWideRole: json['businessWideRole'] as String?,
    permissionsByLocation: {
      for (final e in (json['permissionsByLocation'] as Map<String, dynamic>).entries)
        e.key: {for (final p in e.value as List) p as String},
    },
    deviceCode: json['deviceCode'] as String,
    lockAfterMinutes: json['lockAfterMinutes'] as int? ?? 5,
    lastNumber: json['lastNumber'] as int? ?? 0,
  );

  Map<String, dynamic> toJson() => {
    'membershipId': membershipId,
    'businessWideRole': businessWideRole,
    'permissionsByLocation': {for (final e in permissionsByLocation.entries) e.key: e.value.toList()},
    'deviceCode': deviceCode,
    'lockAfterMinutes': lockAfterMinutes,
  };
}

// ---- Administration (slice 1 spec §3.5) ----

enum LocationKind { shop, warehouse }

@immutable
class Location {
  const Location({
    required this.id,
    required this.kind,
    required this.name,
    required this.code,
    required this.canSell,
    required this.active,
    required this.version,
  });

  final String id;
  final LocationKind kind;
  final String name;

  /// 2–4 letters or digits; appears in transaction numbers.
  final String code;
  final bool canSell;
  final bool active;
  final int version;

  factory Location.fromJson(Map<String, dynamic> json) => Location(
    id: json['id'] as String,
    kind: LocationKind.values.byName(json['kind'] as String),
    name: json['name'] as String,
    code: json['code'] as String,
    canSell: json['canSell'] as bool,
    active: json['active'] as bool,
    version: json['version'] as int,
  );
}

/// The four role templates (D-031). Owner is always business-wide.
enum Role { owner, manager, cashier, storekeeper }

/// Permissions a personal change can add or remove (everything but `business.owner`).
const overridablePermissions = [
  'sales.create',
  'sales.discount',
  'sales.return',
  'sales.credit',
  'prices.change',
  'products.manage',
  'costs.view',
  'payments.customer_collect',
  'customers.manage',
  'payments.supplier_pay',
  'expenses.record',
  'stock.view',
  'stock.receive',
  'stock.adjust',
  'stock.count',
  'transfers.approve',
  'reports.location',
  'reports.consolidated',
  'employees.manage',
  'locations.manage',
  'devices.manage',
  'data.export',
];

enum MemberStatus { invited, active, deactivated }

@immutable
class Member {
  const Member({
    required this.id,
    this.userId,
    required this.email,
    this.name,
    required this.status,
    this.businessWideRole,
    this.locations = const {},
    this.overrides = const {},
    required this.version,
  });

  final String id;

  /// Null until the person accepts the invitation.
  final String? userId;
  final String email;
  final String? name;
  final MemberStatus status;
  final Role? businessWideRole;

  /// Role per location id.
  final Map<String, Role> locations;

  /// Personal changes: permission → granted (true) or removed (false).
  final Map<String, bool> overrides;
  final int version;

  factory Member.fromJson(Map<String, dynamic> json) => Member(
    id: json['id'] as String,
    userId: json['userId'] as String?,
    email: json['email'] as String,
    name: json['name'] as String?,
    status: MemberStatus.values.byName(json['status'] as String),
    businessWideRole: switch (json['businessWideRole']) {
      final String r => Role.values.byName(r),
      _ => null,
    },
    locations: {
      for (final a in (json['locations'] as List).cast<Map<String, dynamic>>())
        a['locationId'] as String: Role.values.byName(a['role'] as String),
    },
    overrides: {
      for (final o in (json['overrides'] as List).cast<Map<String, dynamic>>()) o['permission'] as String: o['granted'] as bool,
    },
    version: json['version'] as int,
  );
}

@immutable
class Device {
  const Device({
    required this.deviceId,
    required this.code,
    this.model,
    required this.lastSeenAt,
    this.revokedAt,
    this.userNames = const [],
  });

  final String deviceId;

  /// e.g. `D03`.
  final String code;
  final String? model;
  final DateTime lastSeenAt;
  final DateTime? revokedAt;

  /// Members who have signed in on it.
  final List<String> userNames;

  bool get revoked => revokedAt != null;

  factory Device.fromJson(Map<String, dynamic> json) => Device(
    deviceId: json['deviceId'] as String,
    code: json['code'] as String,
    model: json['model'] as String?,
    lastSeenAt: DateTime.parse(json['lastSeenAt'] as String),
    revokedAt: switch (json['revokedAt']) {
      final String at => DateTime.parse(at),
      _ => null,
    },
    userNames: [
      for (final u in (json['users'] as List).cast<Map<String, dynamic>>()) (u['name'] as String?) ?? '',
    ].where((n) => n.isNotEmpty).toList(),
  );
}
