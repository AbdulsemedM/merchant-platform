// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CachedBusinessesTable extends CachedBusinesses
    with TableInfo<$CachedBusinessesTable, BusinessRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedBusinessesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, phone];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_businesses';
  @override
  VerificationContext validateIntegrity(
    Insertable<BusinessRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BusinessRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BusinessRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      ),
    );
  }

  @override
  $CachedBusinessesTable createAlias(String alias) {
    return $CachedBusinessesTable(attachedDatabase, alias);
  }
}

class BusinessRow extends DataClass implements Insertable<BusinessRow> {
  final String id;
  final String name;
  final String? phone;
  const BusinessRow({required this.id, required this.name, this.phone});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    return map;
  }

  CachedBusinessesCompanion toCompanion(bool nullToAbsent) {
    return CachedBusinessesCompanion(
      id: Value(id),
      name: Value(name),
      phone: phone == null && nullToAbsent
          ? const Value.absent()
          : Value(phone),
    );
  }

  factory BusinessRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BusinessRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      phone: serializer.fromJson<String?>(json['phone']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'phone': serializer.toJson<String?>(phone),
    };
  }

  BusinessRow copyWith({
    String? id,
    String? name,
    Value<String?> phone = const Value.absent(),
  }) => BusinessRow(
    id: id ?? this.id,
    name: name ?? this.name,
    phone: phone.present ? phone.value : this.phone,
  );
  BusinessRow copyWithCompanion(CachedBusinessesCompanion data) {
    return BusinessRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      phone: data.phone.present ? data.phone.value : this.phone,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BusinessRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('phone: $phone')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, phone);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BusinessRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.phone == this.phone);
}

class CachedBusinessesCompanion extends UpdateCompanion<BusinessRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> phone;
  final Value<int> rowid;
  const CachedBusinessesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.phone = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedBusinessesCompanion.insert({
    required String id,
    required String name,
    this.phone = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name);
  static Insertable<BusinessRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? phone,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (phone != null) 'phone': phone,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedBusinessesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String?>? phone,
    Value<int>? rowid,
  }) {
    return CachedBusinessesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedBusinessesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedMembershipsTable extends CachedMemberships
    with TableInfo<$CachedMembershipsTable, MembershipRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedMembershipsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _businessIdMeta = const VerificationMeta(
    'businessId',
  );
  @override
  late final GeneratedColumn<String> businessId = GeneratedColumn<String>(
    'business_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cached_businesses (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [userId, businessId, position];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_memberships';
  @override
  VerificationContext validateIntegrity(
    Insertable<MembershipRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('business_id')) {
      context.handle(
        _businessIdMeta,
        businessId.isAcceptableOrUnknown(data['business_id']!, _businessIdMeta),
      );
    } else if (isInserting) {
      context.missing(_businessIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId, businessId};
  @override
  MembershipRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MembershipRow(
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      businessId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}business_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $CachedMembershipsTable createAlias(String alias) {
    return $CachedMembershipsTable(attachedDatabase, alias);
  }
}

class MembershipRow extends DataClass implements Insertable<MembershipRow> {
  final String userId;
  final String businessId;
  final int position;
  const MembershipRow({
    required this.userId,
    required this.businessId,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    map['business_id'] = Variable<String>(businessId);
    map['position'] = Variable<int>(position);
    return map;
  }

  CachedMembershipsCompanion toCompanion(bool nullToAbsent) {
    return CachedMembershipsCompanion(
      userId: Value(userId),
      businessId: Value(businessId),
      position: Value(position),
    );
  }

  factory MembershipRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MembershipRow(
      userId: serializer.fromJson<String>(json['userId']),
      businessId: serializer.fromJson<String>(json['businessId']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'businessId': serializer.toJson<String>(businessId),
      'position': serializer.toJson<int>(position),
    };
  }

  MembershipRow copyWith({String? userId, String? businessId, int? position}) =>
      MembershipRow(
        userId: userId ?? this.userId,
        businessId: businessId ?? this.businessId,
        position: position ?? this.position,
      );
  MembershipRow copyWithCompanion(CachedMembershipsCompanion data) {
    return MembershipRow(
      userId: data.userId.present ? data.userId.value : this.userId,
      businessId: data.businessId.present
          ? data.businessId.value
          : this.businessId,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MembershipRow(')
          ..write('userId: $userId, ')
          ..write('businessId: $businessId, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(userId, businessId, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MembershipRow &&
          other.userId == this.userId &&
          other.businessId == this.businessId &&
          other.position == this.position);
}

class CachedMembershipsCompanion extends UpdateCompanion<MembershipRow> {
  final Value<String> userId;
  final Value<String> businessId;
  final Value<int> position;
  final Value<int> rowid;
  const CachedMembershipsCompanion({
    this.userId = const Value.absent(),
    this.businessId = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedMembershipsCompanion.insert({
    required String userId,
    required String businessId,
    required int position,
    this.rowid = const Value.absent(),
  }) : userId = Value(userId),
       businessId = Value(businessId),
       position = Value(position);
  static Insertable<MembershipRow> custom({
    Expression<String>? userId,
    Expression<String>? businessId,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (businessId != null) 'business_id': businessId,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedMembershipsCompanion copyWith({
    Value<String>? userId,
    Value<String>? businessId,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return CachedMembershipsCompanion(
      userId: userId ?? this.userId,
      businessId: businessId ?? this.businessId,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedMembershipsCompanion(')
          ..write('userId: $userId, ')
          ..write('businessId: $businessId, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedAccessTable extends CachedAccess
    with TableInfo<$CachedAccessTable, AccessRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedAccessTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _businessIdMeta = const VerificationMeta(
    'businessId',
  );
  @override
  late final GeneratedColumn<String> businessId = GeneratedColumn<String>(
    'business_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cached_businesses (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _membershipIdMeta = const VerificationMeta(
    'membershipId',
  );
  @override
  late final GeneratedColumn<String> membershipId = GeneratedColumn<String>(
    'membership_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _businessWideRoleMeta = const VerificationMeta(
    'businessWideRole',
  );
  @override
  late final GeneratedColumn<String> businessWideRole = GeneratedColumn<String>(
    'business_wide_role',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deviceCodeMeta = const VerificationMeta(
    'deviceCode',
  );
  @override
  late final GeneratedColumn<String> deviceCode = GeneratedColumn<String>(
    'device_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _permissionsByLocationMeta =
      const VerificationMeta('permissionsByLocation');
  @override
  late final GeneratedColumn<String> permissionsByLocation =
      GeneratedColumn<String>(
        'permissions_by_location',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _lockAfterMinutesMeta = const VerificationMeta(
    'lockAfterMinutes',
  );
  @override
  late final GeneratedColumn<int> lockAfterMinutes = GeneratedColumn<int>(
    'lock_after_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(5),
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta(
    'fetchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    userId,
    businessId,
    membershipId,
    businessWideRole,
    deviceCode,
    permissionsByLocation,
    lockAfterMinutes,
    fetchedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_access';
  @override
  VerificationContext validateIntegrity(
    Insertable<AccessRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('business_id')) {
      context.handle(
        _businessIdMeta,
        businessId.isAcceptableOrUnknown(data['business_id']!, _businessIdMeta),
      );
    } else if (isInserting) {
      context.missing(_businessIdMeta);
    }
    if (data.containsKey('membership_id')) {
      context.handle(
        _membershipIdMeta,
        membershipId.isAcceptableOrUnknown(
          data['membership_id']!,
          _membershipIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_membershipIdMeta);
    }
    if (data.containsKey('business_wide_role')) {
      context.handle(
        _businessWideRoleMeta,
        businessWideRole.isAcceptableOrUnknown(
          data['business_wide_role']!,
          _businessWideRoleMeta,
        ),
      );
    }
    if (data.containsKey('device_code')) {
      context.handle(
        _deviceCodeMeta,
        deviceCode.isAcceptableOrUnknown(data['device_code']!, _deviceCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceCodeMeta);
    }
    if (data.containsKey('permissions_by_location')) {
      context.handle(
        _permissionsByLocationMeta,
        permissionsByLocation.isAcceptableOrUnknown(
          data['permissions_by_location']!,
          _permissionsByLocationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_permissionsByLocationMeta);
    }
    if (data.containsKey('lock_after_minutes')) {
      context.handle(
        _lockAfterMinutesMeta,
        lockAfterMinutes.isAcceptableOrUnknown(
          data['lock_after_minutes']!,
          _lockAfterMinutesMeta,
        ),
      );
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId, businessId};
  @override
  AccessRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AccessRow(
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      businessId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}business_id'],
      )!,
      membershipId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}membership_id'],
      )!,
      businessWideRole: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}business_wide_role'],
      ),
      deviceCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_code'],
      )!,
      permissionsByLocation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}permissions_by_location'],
      )!,
      lockAfterMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lock_after_minutes'],
      )!,
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fetched_at'],
      )!,
    );
  }

  @override
  $CachedAccessTable createAlias(String alias) {
    return $CachedAccessTable(attachedDatabase, alias);
  }
}

class AccessRow extends DataClass implements Insertable<AccessRow> {
  final String userId;
  final String businessId;
  final String membershipId;
  final String? businessWideRole;
  final String deviceCode;

  /// `{locationId: [permission, …]}` as JSON. Always replaced whole, never queried inside.
  final String permissionsByLocation;

  /// The business's lock time when this was fetched (added in schema 2).
  final int lockAfterMinutes;
  final DateTime fetchedAt;
  const AccessRow({
    required this.userId,
    required this.businessId,
    required this.membershipId,
    this.businessWideRole,
    required this.deviceCode,
    required this.permissionsByLocation,
    required this.lockAfterMinutes,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    map['business_id'] = Variable<String>(businessId);
    map['membership_id'] = Variable<String>(membershipId);
    if (!nullToAbsent || businessWideRole != null) {
      map['business_wide_role'] = Variable<String>(businessWideRole);
    }
    map['device_code'] = Variable<String>(deviceCode);
    map['permissions_by_location'] = Variable<String>(permissionsByLocation);
    map['lock_after_minutes'] = Variable<int>(lockAfterMinutes);
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    return map;
  }

  CachedAccessCompanion toCompanion(bool nullToAbsent) {
    return CachedAccessCompanion(
      userId: Value(userId),
      businessId: Value(businessId),
      membershipId: Value(membershipId),
      businessWideRole: businessWideRole == null && nullToAbsent
          ? const Value.absent()
          : Value(businessWideRole),
      deviceCode: Value(deviceCode),
      permissionsByLocation: Value(permissionsByLocation),
      lockAfterMinutes: Value(lockAfterMinutes),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory AccessRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AccessRow(
      userId: serializer.fromJson<String>(json['userId']),
      businessId: serializer.fromJson<String>(json['businessId']),
      membershipId: serializer.fromJson<String>(json['membershipId']),
      businessWideRole: serializer.fromJson<String?>(json['businessWideRole']),
      deviceCode: serializer.fromJson<String>(json['deviceCode']),
      permissionsByLocation: serializer.fromJson<String>(
        json['permissionsByLocation'],
      ),
      lockAfterMinutes: serializer.fromJson<int>(json['lockAfterMinutes']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'businessId': serializer.toJson<String>(businessId),
      'membershipId': serializer.toJson<String>(membershipId),
      'businessWideRole': serializer.toJson<String?>(businessWideRole),
      'deviceCode': serializer.toJson<String>(deviceCode),
      'permissionsByLocation': serializer.toJson<String>(permissionsByLocation),
      'lockAfterMinutes': serializer.toJson<int>(lockAfterMinutes),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
    };
  }

  AccessRow copyWith({
    String? userId,
    String? businessId,
    String? membershipId,
    Value<String?> businessWideRole = const Value.absent(),
    String? deviceCode,
    String? permissionsByLocation,
    int? lockAfterMinutes,
    DateTime? fetchedAt,
  }) => AccessRow(
    userId: userId ?? this.userId,
    businessId: businessId ?? this.businessId,
    membershipId: membershipId ?? this.membershipId,
    businessWideRole: businessWideRole.present
        ? businessWideRole.value
        : this.businessWideRole,
    deviceCode: deviceCode ?? this.deviceCode,
    permissionsByLocation: permissionsByLocation ?? this.permissionsByLocation,
    lockAfterMinutes: lockAfterMinutes ?? this.lockAfterMinutes,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
  AccessRow copyWithCompanion(CachedAccessCompanion data) {
    return AccessRow(
      userId: data.userId.present ? data.userId.value : this.userId,
      businessId: data.businessId.present
          ? data.businessId.value
          : this.businessId,
      membershipId: data.membershipId.present
          ? data.membershipId.value
          : this.membershipId,
      businessWideRole: data.businessWideRole.present
          ? data.businessWideRole.value
          : this.businessWideRole,
      deviceCode: data.deviceCode.present
          ? data.deviceCode.value
          : this.deviceCode,
      permissionsByLocation: data.permissionsByLocation.present
          ? data.permissionsByLocation.value
          : this.permissionsByLocation,
      lockAfterMinutes: data.lockAfterMinutes.present
          ? data.lockAfterMinutes.value
          : this.lockAfterMinutes,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AccessRow(')
          ..write('userId: $userId, ')
          ..write('businessId: $businessId, ')
          ..write('membershipId: $membershipId, ')
          ..write('businessWideRole: $businessWideRole, ')
          ..write('deviceCode: $deviceCode, ')
          ..write('permissionsByLocation: $permissionsByLocation, ')
          ..write('lockAfterMinutes: $lockAfterMinutes, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    userId,
    businessId,
    membershipId,
    businessWideRole,
    deviceCode,
    permissionsByLocation,
    lockAfterMinutes,
    fetchedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AccessRow &&
          other.userId == this.userId &&
          other.businessId == this.businessId &&
          other.membershipId == this.membershipId &&
          other.businessWideRole == this.businessWideRole &&
          other.deviceCode == this.deviceCode &&
          other.permissionsByLocation == this.permissionsByLocation &&
          other.lockAfterMinutes == this.lockAfterMinutes &&
          other.fetchedAt == this.fetchedAt);
}

class CachedAccessCompanion extends UpdateCompanion<AccessRow> {
  final Value<String> userId;
  final Value<String> businessId;
  final Value<String> membershipId;
  final Value<String?> businessWideRole;
  final Value<String> deviceCode;
  final Value<String> permissionsByLocation;
  final Value<int> lockAfterMinutes;
  final Value<DateTime> fetchedAt;
  final Value<int> rowid;
  const CachedAccessCompanion({
    this.userId = const Value.absent(),
    this.businessId = const Value.absent(),
    this.membershipId = const Value.absent(),
    this.businessWideRole = const Value.absent(),
    this.deviceCode = const Value.absent(),
    this.permissionsByLocation = const Value.absent(),
    this.lockAfterMinutes = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedAccessCompanion.insert({
    required String userId,
    required String businessId,
    required String membershipId,
    this.businessWideRole = const Value.absent(),
    required String deviceCode,
    required String permissionsByLocation,
    this.lockAfterMinutes = const Value.absent(),
    required DateTime fetchedAt,
    this.rowid = const Value.absent(),
  }) : userId = Value(userId),
       businessId = Value(businessId),
       membershipId = Value(membershipId),
       deviceCode = Value(deviceCode),
       permissionsByLocation = Value(permissionsByLocation),
       fetchedAt = Value(fetchedAt);
  static Insertable<AccessRow> custom({
    Expression<String>? userId,
    Expression<String>? businessId,
    Expression<String>? membershipId,
    Expression<String>? businessWideRole,
    Expression<String>? deviceCode,
    Expression<String>? permissionsByLocation,
    Expression<int>? lockAfterMinutes,
    Expression<DateTime>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (businessId != null) 'business_id': businessId,
      if (membershipId != null) 'membership_id': membershipId,
      if (businessWideRole != null) 'business_wide_role': businessWideRole,
      if (deviceCode != null) 'device_code': deviceCode,
      if (permissionsByLocation != null)
        'permissions_by_location': permissionsByLocation,
      if (lockAfterMinutes != null) 'lock_after_minutes': lockAfterMinutes,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedAccessCompanion copyWith({
    Value<String>? userId,
    Value<String>? businessId,
    Value<String>? membershipId,
    Value<String?>? businessWideRole,
    Value<String>? deviceCode,
    Value<String>? permissionsByLocation,
    Value<int>? lockAfterMinutes,
    Value<DateTime>? fetchedAt,
    Value<int>? rowid,
  }) {
    return CachedAccessCompanion(
      userId: userId ?? this.userId,
      businessId: businessId ?? this.businessId,
      membershipId: membershipId ?? this.membershipId,
      businessWideRole: businessWideRole ?? this.businessWideRole,
      deviceCode: deviceCode ?? this.deviceCode,
      permissionsByLocation:
          permissionsByLocation ?? this.permissionsByLocation,
      lockAfterMinutes: lockAfterMinutes ?? this.lockAfterMinutes,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (membershipId.present) {
      map['membership_id'] = Variable<String>(membershipId.value);
    }
    if (businessWideRole.present) {
      map['business_wide_role'] = Variable<String>(businessWideRole.value);
    }
    if (deviceCode.present) {
      map['device_code'] = Variable<String>(deviceCode.value);
    }
    if (permissionsByLocation.present) {
      map['permissions_by_location'] = Variable<String>(
        permissionsByLocation.value,
      );
    }
    if (lockAfterMinutes.present) {
      map['lock_after_minutes'] = Variable<int>(lockAfterMinutes.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedAccessCompanion(')
          ..write('userId: $userId, ')
          ..write('businessId: $businessId, ')
          ..write('membershipId: $membershipId, ')
          ..write('businessWideRole: $businessWideRole, ')
          ..write('deviceCode: $deviceCode, ')
          ..write('permissionsByLocation: $permissionsByLocation, ')
          ..write('lockAfterMinutes: $lockAfterMinutes, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedLocationsTable extends CachedLocations
    with TableInfo<$CachedLocationsTable, LocationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedLocationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _businessIdMeta = const VerificationMeta(
    'businessId',
  );
  @override
  late final GeneratedColumn<String> businessId = GeneratedColumn<String>(
    'business_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cached_businesses (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _canSellMeta = const VerificationMeta(
    'canSell',
  );
  @override
  late final GeneratedColumn<bool> canSell = GeneratedColumn<bool>(
    'can_sell',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("can_sell" IN (0, 1))',
    ),
  );
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<bool> active = GeneratedColumn<bool>(
    'active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("active" IN (0, 1))',
    ),
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _staleMeta = const VerificationMeta('stale');
  @override
  late final GeneratedColumn<bool> stale = GeneratedColumn<bool>(
    'stale',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("stale" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    businessId,
    kind,
    name,
    code,
    canSell,
    active,
    version,
    position,
    stale,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_locations';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocationRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('business_id')) {
      context.handle(
        _businessIdMeta,
        businessId.isAcceptableOrUnknown(data['business_id']!, _businessIdMeta),
      );
    } else if (isInserting) {
      context.missing(_businessIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('can_sell')) {
      context.handle(
        _canSellMeta,
        canSell.isAcceptableOrUnknown(data['can_sell']!, _canSellMeta),
      );
    } else if (isInserting) {
      context.missing(_canSellMeta);
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    } else if (isInserting) {
      context.missing(_activeMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('stale')) {
      context.handle(
        _staleMeta,
        stale.isAcceptableOrUnknown(data['stale']!, _staleMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocationRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      businessId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}business_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      canSell: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}can_sell'],
      )!,
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      stale: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}stale'],
      )!,
    );
  }

  @override
  $CachedLocationsTable createAlias(String alias) {
    return $CachedLocationsTable(attachedDatabase, alias);
  }
}

class LocationRow extends DataClass implements Insertable<LocationRow> {
  final String id;
  final String businessId;
  final String kind;
  final String name;
  final String code;
  final bool canSell;
  final bool active;

  /// The server's version; 0 for a location added on this phone and not sent yet.
  final int version;

  /// The server's order. Locations added on this phone go last.
  final int position;

  /// Set while a full resync runs (schema 3): rows the server no longer
  /// sends are deleted when it finishes.
  final bool stale;
  const LocationRow({
    required this.id,
    required this.businessId,
    required this.kind,
    required this.name,
    required this.code,
    required this.canSell,
    required this.active,
    required this.version,
    required this.position,
    required this.stale,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['business_id'] = Variable<String>(businessId);
    map['kind'] = Variable<String>(kind);
    map['name'] = Variable<String>(name);
    map['code'] = Variable<String>(code);
    map['can_sell'] = Variable<bool>(canSell);
    map['active'] = Variable<bool>(active);
    map['version'] = Variable<int>(version);
    map['position'] = Variable<int>(position);
    map['stale'] = Variable<bool>(stale);
    return map;
  }

  CachedLocationsCompanion toCompanion(bool nullToAbsent) {
    return CachedLocationsCompanion(
      id: Value(id),
      businessId: Value(businessId),
      kind: Value(kind),
      name: Value(name),
      code: Value(code),
      canSell: Value(canSell),
      active: Value(active),
      version: Value(version),
      position: Value(position),
      stale: Value(stale),
    );
  }

  factory LocationRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocationRow(
      id: serializer.fromJson<String>(json['id']),
      businessId: serializer.fromJson<String>(json['businessId']),
      kind: serializer.fromJson<String>(json['kind']),
      name: serializer.fromJson<String>(json['name']),
      code: serializer.fromJson<String>(json['code']),
      canSell: serializer.fromJson<bool>(json['canSell']),
      active: serializer.fromJson<bool>(json['active']),
      version: serializer.fromJson<int>(json['version']),
      position: serializer.fromJson<int>(json['position']),
      stale: serializer.fromJson<bool>(json['stale']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'businessId': serializer.toJson<String>(businessId),
      'kind': serializer.toJson<String>(kind),
      'name': serializer.toJson<String>(name),
      'code': serializer.toJson<String>(code),
      'canSell': serializer.toJson<bool>(canSell),
      'active': serializer.toJson<bool>(active),
      'version': serializer.toJson<int>(version),
      'position': serializer.toJson<int>(position),
      'stale': serializer.toJson<bool>(stale),
    };
  }

  LocationRow copyWith({
    String? id,
    String? businessId,
    String? kind,
    String? name,
    String? code,
    bool? canSell,
    bool? active,
    int? version,
    int? position,
    bool? stale,
  }) => LocationRow(
    id: id ?? this.id,
    businessId: businessId ?? this.businessId,
    kind: kind ?? this.kind,
    name: name ?? this.name,
    code: code ?? this.code,
    canSell: canSell ?? this.canSell,
    active: active ?? this.active,
    version: version ?? this.version,
    position: position ?? this.position,
    stale: stale ?? this.stale,
  );
  LocationRow copyWithCompanion(CachedLocationsCompanion data) {
    return LocationRow(
      id: data.id.present ? data.id.value : this.id,
      businessId: data.businessId.present
          ? data.businessId.value
          : this.businessId,
      kind: data.kind.present ? data.kind.value : this.kind,
      name: data.name.present ? data.name.value : this.name,
      code: data.code.present ? data.code.value : this.code,
      canSell: data.canSell.present ? data.canSell.value : this.canSell,
      active: data.active.present ? data.active.value : this.active,
      version: data.version.present ? data.version.value : this.version,
      position: data.position.present ? data.position.value : this.position,
      stale: data.stale.present ? data.stale.value : this.stale,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocationRow(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('code: $code, ')
          ..write('canSell: $canSell, ')
          ..write('active: $active, ')
          ..write('version: $version, ')
          ..write('position: $position, ')
          ..write('stale: $stale')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    businessId,
    kind,
    name,
    code,
    canSell,
    active,
    version,
    position,
    stale,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocationRow &&
          other.id == this.id &&
          other.businessId == this.businessId &&
          other.kind == this.kind &&
          other.name == this.name &&
          other.code == this.code &&
          other.canSell == this.canSell &&
          other.active == this.active &&
          other.version == this.version &&
          other.position == this.position &&
          other.stale == this.stale);
}

class CachedLocationsCompanion extends UpdateCompanion<LocationRow> {
  final Value<String> id;
  final Value<String> businessId;
  final Value<String> kind;
  final Value<String> name;
  final Value<String> code;
  final Value<bool> canSell;
  final Value<bool> active;
  final Value<int> version;
  final Value<int> position;
  final Value<bool> stale;
  final Value<int> rowid;
  const CachedLocationsCompanion({
    this.id = const Value.absent(),
    this.businessId = const Value.absent(),
    this.kind = const Value.absent(),
    this.name = const Value.absent(),
    this.code = const Value.absent(),
    this.canSell = const Value.absent(),
    this.active = const Value.absent(),
    this.version = const Value.absent(),
    this.position = const Value.absent(),
    this.stale = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedLocationsCompanion.insert({
    required String id,
    required String businessId,
    required String kind,
    required String name,
    required String code,
    required bool canSell,
    required bool active,
    required int version,
    required int position,
    this.stale = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       businessId = Value(businessId),
       kind = Value(kind),
       name = Value(name),
       code = Value(code),
       canSell = Value(canSell),
       active = Value(active),
       version = Value(version),
       position = Value(position);
  static Insertable<LocationRow> custom({
    Expression<String>? id,
    Expression<String>? businessId,
    Expression<String>? kind,
    Expression<String>? name,
    Expression<String>? code,
    Expression<bool>? canSell,
    Expression<bool>? active,
    Expression<int>? version,
    Expression<int>? position,
    Expression<bool>? stale,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (businessId != null) 'business_id': businessId,
      if (kind != null) 'kind': kind,
      if (name != null) 'name': name,
      if (code != null) 'code': code,
      if (canSell != null) 'can_sell': canSell,
      if (active != null) 'active': active,
      if (version != null) 'version': version,
      if (position != null) 'position': position,
      if (stale != null) 'stale': stale,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedLocationsCompanion copyWith({
    Value<String>? id,
    Value<String>? businessId,
    Value<String>? kind,
    Value<String>? name,
    Value<String>? code,
    Value<bool>? canSell,
    Value<bool>? active,
    Value<int>? version,
    Value<int>? position,
    Value<bool>? stale,
    Value<int>? rowid,
  }) {
    return CachedLocationsCompanion(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      kind: kind ?? this.kind,
      name: name ?? this.name,
      code: code ?? this.code,
      canSell: canSell ?? this.canSell,
      active: active ?? this.active,
      version: version ?? this.version,
      position: position ?? this.position,
      stale: stale ?? this.stale,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (canSell.present) {
      map['can_sell'] = Variable<bool>(canSell.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (stale.present) {
      map['stale'] = Variable<bool>(stale.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedLocationsCompanion(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('code: $code, ')
          ..write('canSell: $canSell, ')
          ..write('active: $active, ')
          ..write('version: $version, ')
          ..write('position: $position, ')
          ..write('stale: $stale, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CachedBusinessesTable cachedBusinesses = $CachedBusinessesTable(
    this,
  );
  late final $CachedMembershipsTable cachedMemberships =
      $CachedMembershipsTable(this);
  late final $CachedAccessTable cachedAccess = $CachedAccessTable(this);
  late final $CachedLocationsTable cachedLocations = $CachedLocationsTable(
    this,
  );
  late final Index cachedLocationsBusiness = Index(
    'cached_locations_business',
    'CREATE INDEX cached_locations_business ON cached_locations (business_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    cachedBusinesses,
    cachedMemberships,
    cachedAccess,
    cachedLocations,
    cachedLocationsBusiness,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cached_businesses',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('cached_memberships', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cached_businesses',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('cached_access', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cached_businesses',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('cached_locations', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$CachedBusinessesTableCreateCompanionBuilder =
    CachedBusinessesCompanion Function({
      required String id,
      required String name,
      Value<String?> phone,
      Value<int> rowid,
    });
typedef $$CachedBusinessesTableUpdateCompanionBuilder =
    CachedBusinessesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String?> phone,
      Value<int> rowid,
    });

final class $$CachedBusinessesTableReferences
    extends BaseReferences<_$AppDatabase, $CachedBusinessesTable, BusinessRow> {
  $$CachedBusinessesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$CachedMembershipsTable, List<MembershipRow>>
  _cachedMembershipsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.cachedMemberships,
        aliasName: $_aliasNameGenerator(
          db.cachedBusinesses.id,
          db.cachedMemberships.businessId,
        ),
      );

  $$CachedMembershipsTableProcessedTableManager get cachedMembershipsRefs {
    final manager = $$CachedMembershipsTableTableManager(
      $_db,
      $_db.cachedMemberships,
    ).filter((f) => f.businessId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _cachedMembershipsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CachedAccessTable, List<AccessRow>>
  _cachedAccessRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.cachedAccess,
    aliasName: $_aliasNameGenerator(
      db.cachedBusinesses.id,
      db.cachedAccess.businessId,
    ),
  );

  $$CachedAccessTableProcessedTableManager get cachedAccessRefs {
    final manager = $$CachedAccessTableTableManager(
      $_db,
      $_db.cachedAccess,
    ).filter((f) => f.businessId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_cachedAccessRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CachedLocationsTable, List<LocationRow>>
  _cachedLocationsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.cachedLocations,
    aliasName: $_aliasNameGenerator(
      db.cachedBusinesses.id,
      db.cachedLocations.businessId,
    ),
  );

  $$CachedLocationsTableProcessedTableManager get cachedLocationsRefs {
    final manager = $$CachedLocationsTableTableManager(
      $_db,
      $_db.cachedLocations,
    ).filter((f) => f.businessId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _cachedLocationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CachedBusinessesTableFilterComposer
    extends Composer<_$AppDatabase, $CachedBusinessesTable> {
  $$CachedBusinessesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> cachedMembershipsRefs(
    Expression<bool> Function($$CachedMembershipsTableFilterComposer f) f,
  ) {
    final $$CachedMembershipsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cachedMemberships,
      getReferencedColumn: (t) => t.businessId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CachedMembershipsTableFilterComposer(
            $db: $db,
            $table: $db.cachedMemberships,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> cachedAccessRefs(
    Expression<bool> Function($$CachedAccessTableFilterComposer f) f,
  ) {
    final $$CachedAccessTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cachedAccess,
      getReferencedColumn: (t) => t.businessId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CachedAccessTableFilterComposer(
            $db: $db,
            $table: $db.cachedAccess,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> cachedLocationsRefs(
    Expression<bool> Function($$CachedLocationsTableFilterComposer f) f,
  ) {
    final $$CachedLocationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cachedLocations,
      getReferencedColumn: (t) => t.businessId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CachedLocationsTableFilterComposer(
            $db: $db,
            $table: $db.cachedLocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CachedBusinessesTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedBusinessesTable> {
  $$CachedBusinessesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedBusinessesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedBusinessesTable> {
  $$CachedBusinessesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  Expression<T> cachedMembershipsRefs<T extends Object>(
    Expression<T> Function($$CachedMembershipsTableAnnotationComposer a) f,
  ) {
    final $$CachedMembershipsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.cachedMemberships,
          getReferencedColumn: (t) => t.businessId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CachedMembershipsTableAnnotationComposer(
                $db: $db,
                $table: $db.cachedMemberships,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> cachedAccessRefs<T extends Object>(
    Expression<T> Function($$CachedAccessTableAnnotationComposer a) f,
  ) {
    final $$CachedAccessTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cachedAccess,
      getReferencedColumn: (t) => t.businessId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CachedAccessTableAnnotationComposer(
            $db: $db,
            $table: $db.cachedAccess,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> cachedLocationsRefs<T extends Object>(
    Expression<T> Function($$CachedLocationsTableAnnotationComposer a) f,
  ) {
    final $$CachedLocationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cachedLocations,
      getReferencedColumn: (t) => t.businessId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CachedLocationsTableAnnotationComposer(
            $db: $db,
            $table: $db.cachedLocations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CachedBusinessesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedBusinessesTable,
          BusinessRow,
          $$CachedBusinessesTableFilterComposer,
          $$CachedBusinessesTableOrderingComposer,
          $$CachedBusinessesTableAnnotationComposer,
          $$CachedBusinessesTableCreateCompanionBuilder,
          $$CachedBusinessesTableUpdateCompanionBuilder,
          (BusinessRow, $$CachedBusinessesTableReferences),
          BusinessRow,
          PrefetchHooks Function({
            bool cachedMembershipsRefs,
            bool cachedAccessRefs,
            bool cachedLocationsRefs,
          })
        > {
  $$CachedBusinessesTableTableManager(
    _$AppDatabase db,
    $CachedBusinessesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedBusinessesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedBusinessesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedBusinessesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedBusinessesCompanion(
                id: id,
                name: name,
                phone: phone,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String?> phone = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedBusinessesCompanion.insert(
                id: id,
                name: name,
                phone: phone,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$CachedBusinessesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                cachedMembershipsRefs = false,
                cachedAccessRefs = false,
                cachedLocationsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (cachedMembershipsRefs) db.cachedMemberships,
                    if (cachedAccessRefs) db.cachedAccess,
                    if (cachedLocationsRefs) db.cachedLocations,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (cachedMembershipsRefs)
                        await $_getPrefetchedData<
                          BusinessRow,
                          $CachedBusinessesTable,
                          MembershipRow
                        >(
                          currentTable: table,
                          referencedTable: $$CachedBusinessesTableReferences
                              ._cachedMembershipsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CachedBusinessesTableReferences(
                                db,
                                table,
                                p0,
                              ).cachedMembershipsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.businessId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (cachedAccessRefs)
                        await $_getPrefetchedData<
                          BusinessRow,
                          $CachedBusinessesTable,
                          AccessRow
                        >(
                          currentTable: table,
                          referencedTable: $$CachedBusinessesTableReferences
                              ._cachedAccessRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CachedBusinessesTableReferences(
                                db,
                                table,
                                p0,
                              ).cachedAccessRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.businessId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (cachedLocationsRefs)
                        await $_getPrefetchedData<
                          BusinessRow,
                          $CachedBusinessesTable,
                          LocationRow
                        >(
                          currentTable: table,
                          referencedTable: $$CachedBusinessesTableReferences
                              ._cachedLocationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CachedBusinessesTableReferences(
                                db,
                                table,
                                p0,
                              ).cachedLocationsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.businessId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CachedBusinessesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedBusinessesTable,
      BusinessRow,
      $$CachedBusinessesTableFilterComposer,
      $$CachedBusinessesTableOrderingComposer,
      $$CachedBusinessesTableAnnotationComposer,
      $$CachedBusinessesTableCreateCompanionBuilder,
      $$CachedBusinessesTableUpdateCompanionBuilder,
      (BusinessRow, $$CachedBusinessesTableReferences),
      BusinessRow,
      PrefetchHooks Function({
        bool cachedMembershipsRefs,
        bool cachedAccessRefs,
        bool cachedLocationsRefs,
      })
    >;
typedef $$CachedMembershipsTableCreateCompanionBuilder =
    CachedMembershipsCompanion Function({
      required String userId,
      required String businessId,
      required int position,
      Value<int> rowid,
    });
typedef $$CachedMembershipsTableUpdateCompanionBuilder =
    CachedMembershipsCompanion Function({
      Value<String> userId,
      Value<String> businessId,
      Value<int> position,
      Value<int> rowid,
    });

final class $$CachedMembershipsTableReferences
    extends
        BaseReferences<_$AppDatabase, $CachedMembershipsTable, MembershipRow> {
  $$CachedMembershipsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CachedBusinessesTable _businessIdTable(_$AppDatabase db) =>
      db.cachedBusinesses.createAlias(
        $_aliasNameGenerator(
          db.cachedMemberships.businessId,
          db.cachedBusinesses.id,
        ),
      );

  $$CachedBusinessesTableProcessedTableManager get businessId {
    final $_column = $_itemColumn<String>('business_id')!;

    final manager = $$CachedBusinessesTableTableManager(
      $_db,
      $_db.cachedBusinesses,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_businessIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CachedMembershipsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedMembershipsTable> {
  $$CachedMembershipsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  $$CachedBusinessesTableFilterComposer get businessId {
    final $$CachedBusinessesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.businessId,
      referencedTable: $db.cachedBusinesses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CachedBusinessesTableFilterComposer(
            $db: $db,
            $table: $db.cachedBusinesses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CachedMembershipsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedMembershipsTable> {
  $$CachedMembershipsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  $$CachedBusinessesTableOrderingComposer get businessId {
    final $$CachedBusinessesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.businessId,
      referencedTable: $db.cachedBusinesses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CachedBusinessesTableOrderingComposer(
            $db: $db,
            $table: $db.cachedBusinesses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CachedMembershipsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedMembershipsTable> {
  $$CachedMembershipsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  $$CachedBusinessesTableAnnotationComposer get businessId {
    final $$CachedBusinessesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.businessId,
      referencedTable: $db.cachedBusinesses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CachedBusinessesTableAnnotationComposer(
            $db: $db,
            $table: $db.cachedBusinesses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CachedMembershipsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedMembershipsTable,
          MembershipRow,
          $$CachedMembershipsTableFilterComposer,
          $$CachedMembershipsTableOrderingComposer,
          $$CachedMembershipsTableAnnotationComposer,
          $$CachedMembershipsTableCreateCompanionBuilder,
          $$CachedMembershipsTableUpdateCompanionBuilder,
          (MembershipRow, $$CachedMembershipsTableReferences),
          MembershipRow,
          PrefetchHooks Function({bool businessId})
        > {
  $$CachedMembershipsTableTableManager(
    _$AppDatabase db,
    $CachedMembershipsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedMembershipsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedMembershipsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedMembershipsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> userId = const Value.absent(),
                Value<String> businessId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedMembershipsCompanion(
                userId: userId,
                businessId: businessId,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String userId,
                required String businessId,
                required int position,
                Value<int> rowid = const Value.absent(),
              }) => CachedMembershipsCompanion.insert(
                userId: userId,
                businessId: businessId,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$CachedMembershipsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({businessId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (businessId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.businessId,
                                referencedTable:
                                    $$CachedMembershipsTableReferences
                                        ._businessIdTable(db),
                                referencedColumn:
                                    $$CachedMembershipsTableReferences
                                        ._businessIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$CachedMembershipsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedMembershipsTable,
      MembershipRow,
      $$CachedMembershipsTableFilterComposer,
      $$CachedMembershipsTableOrderingComposer,
      $$CachedMembershipsTableAnnotationComposer,
      $$CachedMembershipsTableCreateCompanionBuilder,
      $$CachedMembershipsTableUpdateCompanionBuilder,
      (MembershipRow, $$CachedMembershipsTableReferences),
      MembershipRow,
      PrefetchHooks Function({bool businessId})
    >;
typedef $$CachedAccessTableCreateCompanionBuilder =
    CachedAccessCompanion Function({
      required String userId,
      required String businessId,
      required String membershipId,
      Value<String?> businessWideRole,
      required String deviceCode,
      required String permissionsByLocation,
      Value<int> lockAfterMinutes,
      required DateTime fetchedAt,
      Value<int> rowid,
    });
typedef $$CachedAccessTableUpdateCompanionBuilder =
    CachedAccessCompanion Function({
      Value<String> userId,
      Value<String> businessId,
      Value<String> membershipId,
      Value<String?> businessWideRole,
      Value<String> deviceCode,
      Value<String> permissionsByLocation,
      Value<int> lockAfterMinutes,
      Value<DateTime> fetchedAt,
      Value<int> rowid,
    });

final class $$CachedAccessTableReferences
    extends BaseReferences<_$AppDatabase, $CachedAccessTable, AccessRow> {
  $$CachedAccessTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CachedBusinessesTable _businessIdTable(_$AppDatabase db) =>
      db.cachedBusinesses.createAlias(
        $_aliasNameGenerator(
          db.cachedAccess.businessId,
          db.cachedBusinesses.id,
        ),
      );

  $$CachedBusinessesTableProcessedTableManager get businessId {
    final $_column = $_itemColumn<String>('business_id')!;

    final manager = $$CachedBusinessesTableTableManager(
      $_db,
      $_db.cachedBusinesses,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_businessIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CachedAccessTableFilterComposer
    extends Composer<_$AppDatabase, $CachedAccessTable> {
  $$CachedAccessTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get membershipId => $composableBuilder(
    column: $table.membershipId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get businessWideRole => $composableBuilder(
    column: $table.businessWideRole,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceCode => $composableBuilder(
    column: $table.deviceCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get permissionsByLocation => $composableBuilder(
    column: $table.permissionsByLocation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lockAfterMinutes => $composableBuilder(
    column: $table.lockAfterMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CachedBusinessesTableFilterComposer get businessId {
    final $$CachedBusinessesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.businessId,
      referencedTable: $db.cachedBusinesses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CachedBusinessesTableFilterComposer(
            $db: $db,
            $table: $db.cachedBusinesses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CachedAccessTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedAccessTable> {
  $$CachedAccessTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get membershipId => $composableBuilder(
    column: $table.membershipId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get businessWideRole => $composableBuilder(
    column: $table.businessWideRole,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceCode => $composableBuilder(
    column: $table.deviceCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get permissionsByLocation => $composableBuilder(
    column: $table.permissionsByLocation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lockAfterMinutes => $composableBuilder(
    column: $table.lockAfterMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CachedBusinessesTableOrderingComposer get businessId {
    final $$CachedBusinessesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.businessId,
      referencedTable: $db.cachedBusinesses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CachedBusinessesTableOrderingComposer(
            $db: $db,
            $table: $db.cachedBusinesses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CachedAccessTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedAccessTable> {
  $$CachedAccessTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get membershipId => $composableBuilder(
    column: $table.membershipId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get businessWideRole => $composableBuilder(
    column: $table.businessWideRole,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deviceCode => $composableBuilder(
    column: $table.deviceCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get permissionsByLocation => $composableBuilder(
    column: $table.permissionsByLocation,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lockAfterMinutes => $composableBuilder(
    column: $table.lockAfterMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);

  $$CachedBusinessesTableAnnotationComposer get businessId {
    final $$CachedBusinessesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.businessId,
      referencedTable: $db.cachedBusinesses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CachedBusinessesTableAnnotationComposer(
            $db: $db,
            $table: $db.cachedBusinesses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CachedAccessTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedAccessTable,
          AccessRow,
          $$CachedAccessTableFilterComposer,
          $$CachedAccessTableOrderingComposer,
          $$CachedAccessTableAnnotationComposer,
          $$CachedAccessTableCreateCompanionBuilder,
          $$CachedAccessTableUpdateCompanionBuilder,
          (AccessRow, $$CachedAccessTableReferences),
          AccessRow,
          PrefetchHooks Function({bool businessId})
        > {
  $$CachedAccessTableTableManager(_$AppDatabase db, $CachedAccessTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedAccessTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedAccessTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedAccessTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> userId = const Value.absent(),
                Value<String> businessId = const Value.absent(),
                Value<String> membershipId = const Value.absent(),
                Value<String?> businessWideRole = const Value.absent(),
                Value<String> deviceCode = const Value.absent(),
                Value<String> permissionsByLocation = const Value.absent(),
                Value<int> lockAfterMinutes = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedAccessCompanion(
                userId: userId,
                businessId: businessId,
                membershipId: membershipId,
                businessWideRole: businessWideRole,
                deviceCode: deviceCode,
                permissionsByLocation: permissionsByLocation,
                lockAfterMinutes: lockAfterMinutes,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String userId,
                required String businessId,
                required String membershipId,
                Value<String?> businessWideRole = const Value.absent(),
                required String deviceCode,
                required String permissionsByLocation,
                Value<int> lockAfterMinutes = const Value.absent(),
                required DateTime fetchedAt,
                Value<int> rowid = const Value.absent(),
              }) => CachedAccessCompanion.insert(
                userId: userId,
                businessId: businessId,
                membershipId: membershipId,
                businessWideRole: businessWideRole,
                deviceCode: deviceCode,
                permissionsByLocation: permissionsByLocation,
                lockAfterMinutes: lockAfterMinutes,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$CachedAccessTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({businessId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (businessId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.businessId,
                                referencedTable: $$CachedAccessTableReferences
                                    ._businessIdTable(db),
                                referencedColumn: $$CachedAccessTableReferences
                                    ._businessIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$CachedAccessTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedAccessTable,
      AccessRow,
      $$CachedAccessTableFilterComposer,
      $$CachedAccessTableOrderingComposer,
      $$CachedAccessTableAnnotationComposer,
      $$CachedAccessTableCreateCompanionBuilder,
      $$CachedAccessTableUpdateCompanionBuilder,
      (AccessRow, $$CachedAccessTableReferences),
      AccessRow,
      PrefetchHooks Function({bool businessId})
    >;
typedef $$CachedLocationsTableCreateCompanionBuilder =
    CachedLocationsCompanion Function({
      required String id,
      required String businessId,
      required String kind,
      required String name,
      required String code,
      required bool canSell,
      required bool active,
      required int version,
      required int position,
      Value<bool> stale,
      Value<int> rowid,
    });
typedef $$CachedLocationsTableUpdateCompanionBuilder =
    CachedLocationsCompanion Function({
      Value<String> id,
      Value<String> businessId,
      Value<String> kind,
      Value<String> name,
      Value<String> code,
      Value<bool> canSell,
      Value<bool> active,
      Value<int> version,
      Value<int> position,
      Value<bool> stale,
      Value<int> rowid,
    });

final class $$CachedLocationsTableReferences
    extends BaseReferences<_$AppDatabase, $CachedLocationsTable, LocationRow> {
  $$CachedLocationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CachedBusinessesTable _businessIdTable(_$AppDatabase db) =>
      db.cachedBusinesses.createAlias(
        $_aliasNameGenerator(
          db.cachedLocations.businessId,
          db.cachedBusinesses.id,
        ),
      );

  $$CachedBusinessesTableProcessedTableManager get businessId {
    final $_column = $_itemColumn<String>('business_id')!;

    final manager = $$CachedBusinessesTableTableManager(
      $_db,
      $_db.cachedBusinesses,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_businessIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CachedLocationsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedLocationsTable> {
  $$CachedLocationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get canSell => $composableBuilder(
    column: $table.canSell,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get stale => $composableBuilder(
    column: $table.stale,
    builder: (column) => ColumnFilters(column),
  );

  $$CachedBusinessesTableFilterComposer get businessId {
    final $$CachedBusinessesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.businessId,
      referencedTable: $db.cachedBusinesses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CachedBusinessesTableFilterComposer(
            $db: $db,
            $table: $db.cachedBusinesses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CachedLocationsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedLocationsTable> {
  $$CachedLocationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get canSell => $composableBuilder(
    column: $table.canSell,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get stale => $composableBuilder(
    column: $table.stale,
    builder: (column) => ColumnOrderings(column),
  );

  $$CachedBusinessesTableOrderingComposer get businessId {
    final $$CachedBusinessesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.businessId,
      referencedTable: $db.cachedBusinesses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CachedBusinessesTableOrderingComposer(
            $db: $db,
            $table: $db.cachedBusinesses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CachedLocationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedLocationsTable> {
  $$CachedLocationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<bool> get canSell =>
      $composableBuilder(column: $table.canSell, builder: (column) => column);

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<bool> get stale =>
      $composableBuilder(column: $table.stale, builder: (column) => column);

  $$CachedBusinessesTableAnnotationComposer get businessId {
    final $$CachedBusinessesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.businessId,
      referencedTable: $db.cachedBusinesses,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CachedBusinessesTableAnnotationComposer(
            $db: $db,
            $table: $db.cachedBusinesses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CachedLocationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedLocationsTable,
          LocationRow,
          $$CachedLocationsTableFilterComposer,
          $$CachedLocationsTableOrderingComposer,
          $$CachedLocationsTableAnnotationComposer,
          $$CachedLocationsTableCreateCompanionBuilder,
          $$CachedLocationsTableUpdateCompanionBuilder,
          (LocationRow, $$CachedLocationsTableReferences),
          LocationRow,
          PrefetchHooks Function({bool businessId})
        > {
  $$CachedLocationsTableTableManager(
    _$AppDatabase db,
    $CachedLocationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedLocationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedLocationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedLocationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> businessId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<bool> canSell = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<bool> stale = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedLocationsCompanion(
                id: id,
                businessId: businessId,
                kind: kind,
                name: name,
                code: code,
                canSell: canSell,
                active: active,
                version: version,
                position: position,
                stale: stale,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String businessId,
                required String kind,
                required String name,
                required String code,
                required bool canSell,
                required bool active,
                required int version,
                required int position,
                Value<bool> stale = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedLocationsCompanion.insert(
                id: id,
                businessId: businessId,
                kind: kind,
                name: name,
                code: code,
                canSell: canSell,
                active: active,
                version: version,
                position: position,
                stale: stale,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$CachedLocationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({businessId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (businessId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.businessId,
                                referencedTable:
                                    $$CachedLocationsTableReferences
                                        ._businessIdTable(db),
                                referencedColumn:
                                    $$CachedLocationsTableReferences
                                        ._businessIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$CachedLocationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedLocationsTable,
      LocationRow,
      $$CachedLocationsTableFilterComposer,
      $$CachedLocationsTableOrderingComposer,
      $$CachedLocationsTableAnnotationComposer,
      $$CachedLocationsTableCreateCompanionBuilder,
      $$CachedLocationsTableUpdateCompanionBuilder,
      (LocationRow, $$CachedLocationsTableReferences),
      LocationRow,
      PrefetchHooks Function({bool businessId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CachedBusinessesTableTableManager get cachedBusinesses =>
      $$CachedBusinessesTableTableManager(_db, _db.cachedBusinesses);
  $$CachedMembershipsTableTableManager get cachedMemberships =>
      $$CachedMembershipsTableTableManager(_db, _db.cachedMemberships);
  $$CachedAccessTableTableManager get cachedAccess =>
      $$CachedAccessTableTableManager(_db, _db.cachedAccess);
  $$CachedLocationsTableTableManager get cachedLocations =>
      $$CachedLocationsTableTableManager(_db, _db.cachedLocations);
}
