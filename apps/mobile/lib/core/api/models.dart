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
  const SignInResult({required this.tokens, required this.user, required this.isNewUser});

  final Tokens tokens;
  final UserProfile user;
  final bool isNewUser;
}

@immutable
class BusinessSummary {
  const BusinessSummary({required this.id, required this.name, this.phone});

  final String id;
  final String name;
  final String? phone;

  factory BusinessSummary.fromJson(Map<String, dynamic> json) =>
      BusinessSummary(id: json['id'] as String, name: json['name'] as String, phone: json['phone'] as String?);

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'phone': phone};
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
  });

  final String membershipId;
  final String? businessWideRole;
  final Map<String, Set<String>> permissionsByLocation;

  /// This device in transaction numbers, e.g. `D03`.
  final String deviceCode;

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
  );

  Map<String, dynamic> toJson() => {
    'membershipId': membershipId,
    'businessWideRole': businessWideRole,
    'permissionsByLocation': {for (final e in permissionsByLocation.entries) e.key: e.value.toList()},
    'deviceCode': deviceCode,
  };
}
