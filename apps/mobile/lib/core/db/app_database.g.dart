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
  static const VerificationMeta _pricesPerLocationMeta = const VerificationMeta(
    'pricesPerLocation',
  );
  @override
  late final GeneratedColumn<bool> pricesPerLocation = GeneratedColumn<bool>(
    'prices_per_location',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("prices_per_location" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _taxNameMeta = const VerificationMeta(
    'taxName',
  );
  @override
  late final GeneratedColumn<String> taxName = GeneratedColumn<String>(
    'tax_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _taxRateBpMeta = const VerificationMeta(
    'taxRateBp',
  );
  @override
  late final GeneratedColumn<int> taxRateBp = GeneratedColumn<int>(
    'tax_rate_bp',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _taxIncludedMeta = const VerificationMeta(
    'taxIncluded',
  );
  @override
  late final GeneratedColumn<bool> taxIncluded = GeneratedColumn<bool>(
    'tax_included',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("tax_included" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    phone,
    pricesPerLocation,
    taxName,
    taxRateBp,
    taxIncluded,
  ];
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
    if (data.containsKey('prices_per_location')) {
      context.handle(
        _pricesPerLocationMeta,
        pricesPerLocation.isAcceptableOrUnknown(
          data['prices_per_location']!,
          _pricesPerLocationMeta,
        ),
      );
    }
    if (data.containsKey('tax_name')) {
      context.handle(
        _taxNameMeta,
        taxName.isAcceptableOrUnknown(data['tax_name']!, _taxNameMeta),
      );
    }
    if (data.containsKey('tax_rate_bp')) {
      context.handle(
        _taxRateBpMeta,
        taxRateBp.isAcceptableOrUnknown(data['tax_rate_bp']!, _taxRateBpMeta),
      );
    }
    if (data.containsKey('tax_included')) {
      context.handle(
        _taxIncludedMeta,
        taxIncluded.isAcceptableOrUnknown(
          data['tax_included']!,
          _taxIncludedMeta,
        ),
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
      pricesPerLocation: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}prices_per_location'],
      )!,
      taxName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tax_name'],
      ),
      taxRateBp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tax_rate_bp'],
      ),
      taxIncluded: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}tax_included'],
      )!,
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

  /// Locations may have their own prices (schema 4, slice 3 spec §4.5).
  final bool pricesPerLocation;

  /// The business's sales tax, if any: its name, its rate in basis points
  /// (15% = 1500), and whether prices include it (schema 4, §4.11).
  final String? taxName;
  final int? taxRateBp;
  final bool taxIncluded;
  const BusinessRow({
    required this.id,
    required this.name,
    this.phone,
    required this.pricesPerLocation,
    this.taxName,
    this.taxRateBp,
    required this.taxIncluded,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    map['prices_per_location'] = Variable<bool>(pricesPerLocation);
    if (!nullToAbsent || taxName != null) {
      map['tax_name'] = Variable<String>(taxName);
    }
    if (!nullToAbsent || taxRateBp != null) {
      map['tax_rate_bp'] = Variable<int>(taxRateBp);
    }
    map['tax_included'] = Variable<bool>(taxIncluded);
    return map;
  }

  CachedBusinessesCompanion toCompanion(bool nullToAbsent) {
    return CachedBusinessesCompanion(
      id: Value(id),
      name: Value(name),
      phone: phone == null && nullToAbsent
          ? const Value.absent()
          : Value(phone),
      pricesPerLocation: Value(pricesPerLocation),
      taxName: taxName == null && nullToAbsent
          ? const Value.absent()
          : Value(taxName),
      taxRateBp: taxRateBp == null && nullToAbsent
          ? const Value.absent()
          : Value(taxRateBp),
      taxIncluded: Value(taxIncluded),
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
      pricesPerLocation: serializer.fromJson<bool>(json['pricesPerLocation']),
      taxName: serializer.fromJson<String?>(json['taxName']),
      taxRateBp: serializer.fromJson<int?>(json['taxRateBp']),
      taxIncluded: serializer.fromJson<bool>(json['taxIncluded']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'phone': serializer.toJson<String?>(phone),
      'pricesPerLocation': serializer.toJson<bool>(pricesPerLocation),
      'taxName': serializer.toJson<String?>(taxName),
      'taxRateBp': serializer.toJson<int?>(taxRateBp),
      'taxIncluded': serializer.toJson<bool>(taxIncluded),
    };
  }

  BusinessRow copyWith({
    String? id,
    String? name,
    Value<String?> phone = const Value.absent(),
    bool? pricesPerLocation,
    Value<String?> taxName = const Value.absent(),
    Value<int?> taxRateBp = const Value.absent(),
    bool? taxIncluded,
  }) => BusinessRow(
    id: id ?? this.id,
    name: name ?? this.name,
    phone: phone.present ? phone.value : this.phone,
    pricesPerLocation: pricesPerLocation ?? this.pricesPerLocation,
    taxName: taxName.present ? taxName.value : this.taxName,
    taxRateBp: taxRateBp.present ? taxRateBp.value : this.taxRateBp,
    taxIncluded: taxIncluded ?? this.taxIncluded,
  );
  BusinessRow copyWithCompanion(CachedBusinessesCompanion data) {
    return BusinessRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      phone: data.phone.present ? data.phone.value : this.phone,
      pricesPerLocation: data.pricesPerLocation.present
          ? data.pricesPerLocation.value
          : this.pricesPerLocation,
      taxName: data.taxName.present ? data.taxName.value : this.taxName,
      taxRateBp: data.taxRateBp.present ? data.taxRateBp.value : this.taxRateBp,
      taxIncluded: data.taxIncluded.present
          ? data.taxIncluded.value
          : this.taxIncluded,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BusinessRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('pricesPerLocation: $pricesPerLocation, ')
          ..write('taxName: $taxName, ')
          ..write('taxRateBp: $taxRateBp, ')
          ..write('taxIncluded: $taxIncluded')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    phone,
    pricesPerLocation,
    taxName,
    taxRateBp,
    taxIncluded,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BusinessRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.phone == this.phone &&
          other.pricesPerLocation == this.pricesPerLocation &&
          other.taxName == this.taxName &&
          other.taxRateBp == this.taxRateBp &&
          other.taxIncluded == this.taxIncluded);
}

class CachedBusinessesCompanion extends UpdateCompanion<BusinessRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> phone;
  final Value<bool> pricesPerLocation;
  final Value<String?> taxName;
  final Value<int?> taxRateBp;
  final Value<bool> taxIncluded;
  final Value<int> rowid;
  const CachedBusinessesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.phone = const Value.absent(),
    this.pricesPerLocation = const Value.absent(),
    this.taxName = const Value.absent(),
    this.taxRateBp = const Value.absent(),
    this.taxIncluded = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedBusinessesCompanion.insert({
    required String id,
    required String name,
    this.phone = const Value.absent(),
    this.pricesPerLocation = const Value.absent(),
    this.taxName = const Value.absent(),
    this.taxRateBp = const Value.absent(),
    this.taxIncluded = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name);
  static Insertable<BusinessRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? phone,
    Expression<bool>? pricesPerLocation,
    Expression<String>? taxName,
    Expression<int>? taxRateBp,
    Expression<bool>? taxIncluded,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (phone != null) 'phone': phone,
      if (pricesPerLocation != null) 'prices_per_location': pricesPerLocation,
      if (taxName != null) 'tax_name': taxName,
      if (taxRateBp != null) 'tax_rate_bp': taxRateBp,
      if (taxIncluded != null) 'tax_included': taxIncluded,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedBusinessesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String?>? phone,
    Value<bool>? pricesPerLocation,
    Value<String?>? taxName,
    Value<int?>? taxRateBp,
    Value<bool>? taxIncluded,
    Value<int>? rowid,
  }) {
    return CachedBusinessesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      pricesPerLocation: pricesPerLocation ?? this.pricesPerLocation,
      taxName: taxName ?? this.taxName,
      taxRateBp: taxRateBp ?? this.taxRateBp,
      taxIncluded: taxIncluded ?? this.taxIncluded,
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
    if (pricesPerLocation.present) {
      map['prices_per_location'] = Variable<bool>(pricesPerLocation.value);
    }
    if (taxName.present) {
      map['tax_name'] = Variable<String>(taxName.value);
    }
    if (taxRateBp.present) {
      map['tax_rate_bp'] = Variable<int>(taxRateBp.value);
    }
    if (taxIncluded.present) {
      map['tax_included'] = Variable<bool>(taxIncluded.value);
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
          ..write('pricesPerLocation: $pricesPerLocation, ')
          ..write('taxName: $taxName, ')
          ..write('taxRateBp: $taxRateBp, ')
          ..write('taxIncluded: $taxIncluded, ')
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

class $CachedCategoriesTable extends CachedCategories
    with TableInfo<$CachedCategoriesTable, CategoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedCategoriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortMeta = const VerificationMeta('sort');
  @override
  late final GeneratedColumn<int> sort = GeneratedColumn<int>(
    'sort',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
    name,
    sort,
    archived,
    version,
    stale,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<CategoryRow> instance, {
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
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('sort')) {
      context.handle(
        _sortMeta,
        sort.isAcceptableOrUnknown(data['sort']!, _sortMeta),
      );
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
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
  CategoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CategoryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      businessId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}business_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      sort: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort'],
      )!,
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      stale: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}stale'],
      )!,
    );
  }

  @override
  $CachedCategoriesTable createAlias(String alias) {
    return $CachedCategoriesTable(attachedDatabase, alias);
  }
}

class CategoryRow extends DataClass implements Insertable<CategoryRow> {
  final String id;
  final String businessId;
  final String name;
  final int sort;
  final bool archived;
  final int version;
  final bool stale;
  const CategoryRow({
    required this.id,
    required this.businessId,
    required this.name,
    required this.sort,
    required this.archived,
    required this.version,
    required this.stale,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['business_id'] = Variable<String>(businessId);
    map['name'] = Variable<String>(name);
    map['sort'] = Variable<int>(sort);
    map['archived'] = Variable<bool>(archived);
    map['version'] = Variable<int>(version);
    map['stale'] = Variable<bool>(stale);
    return map;
  }

  CachedCategoriesCompanion toCompanion(bool nullToAbsent) {
    return CachedCategoriesCompanion(
      id: Value(id),
      businessId: Value(businessId),
      name: Value(name),
      sort: Value(sort),
      archived: Value(archived),
      version: Value(version),
      stale: Value(stale),
    );
  }

  factory CategoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CategoryRow(
      id: serializer.fromJson<String>(json['id']),
      businessId: serializer.fromJson<String>(json['businessId']),
      name: serializer.fromJson<String>(json['name']),
      sort: serializer.fromJson<int>(json['sort']),
      archived: serializer.fromJson<bool>(json['archived']),
      version: serializer.fromJson<int>(json['version']),
      stale: serializer.fromJson<bool>(json['stale']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'businessId': serializer.toJson<String>(businessId),
      'name': serializer.toJson<String>(name),
      'sort': serializer.toJson<int>(sort),
      'archived': serializer.toJson<bool>(archived),
      'version': serializer.toJson<int>(version),
      'stale': serializer.toJson<bool>(stale),
    };
  }

  CategoryRow copyWith({
    String? id,
    String? businessId,
    String? name,
    int? sort,
    bool? archived,
    int? version,
    bool? stale,
  }) => CategoryRow(
    id: id ?? this.id,
    businessId: businessId ?? this.businessId,
    name: name ?? this.name,
    sort: sort ?? this.sort,
    archived: archived ?? this.archived,
    version: version ?? this.version,
    stale: stale ?? this.stale,
  );
  CategoryRow copyWithCompanion(CachedCategoriesCompanion data) {
    return CategoryRow(
      id: data.id.present ? data.id.value : this.id,
      businessId: data.businessId.present
          ? data.businessId.value
          : this.businessId,
      name: data.name.present ? data.name.value : this.name,
      sort: data.sort.present ? data.sort.value : this.sort,
      archived: data.archived.present ? data.archived.value : this.archived,
      version: data.version.present ? data.version.value : this.version,
      stale: data.stale.present ? data.stale.value : this.stale,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CategoryRow(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('name: $name, ')
          ..write('sort: $sort, ')
          ..write('archived: $archived, ')
          ..write('version: $version, ')
          ..write('stale: $stale')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, businessId, name, sort, archived, version, stale);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CategoryRow &&
          other.id == this.id &&
          other.businessId == this.businessId &&
          other.name == this.name &&
          other.sort == this.sort &&
          other.archived == this.archived &&
          other.version == this.version &&
          other.stale == this.stale);
}

class CachedCategoriesCompanion extends UpdateCompanion<CategoryRow> {
  final Value<String> id;
  final Value<String> businessId;
  final Value<String> name;
  final Value<int> sort;
  final Value<bool> archived;
  final Value<int> version;
  final Value<bool> stale;
  final Value<int> rowid;
  const CachedCategoriesCompanion({
    this.id = const Value.absent(),
    this.businessId = const Value.absent(),
    this.name = const Value.absent(),
    this.sort = const Value.absent(),
    this.archived = const Value.absent(),
    this.version = const Value.absent(),
    this.stale = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedCategoriesCompanion.insert({
    required String id,
    required String businessId,
    required String name,
    this.sort = const Value.absent(),
    this.archived = const Value.absent(),
    required int version,
    this.stale = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       businessId = Value(businessId),
       name = Value(name),
       version = Value(version);
  static Insertable<CategoryRow> custom({
    Expression<String>? id,
    Expression<String>? businessId,
    Expression<String>? name,
    Expression<int>? sort,
    Expression<bool>? archived,
    Expression<int>? version,
    Expression<bool>? stale,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (businessId != null) 'business_id': businessId,
      if (name != null) 'name': name,
      if (sort != null) 'sort': sort,
      if (archived != null) 'archived': archived,
      if (version != null) 'version': version,
      if (stale != null) 'stale': stale,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedCategoriesCompanion copyWith({
    Value<String>? id,
    Value<String>? businessId,
    Value<String>? name,
    Value<int>? sort,
    Value<bool>? archived,
    Value<int>? version,
    Value<bool>? stale,
    Value<int>? rowid,
  }) {
    return CachedCategoriesCompanion(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      name: name ?? this.name,
      sort: sort ?? this.sort,
      archived: archived ?? this.archived,
      version: version ?? this.version,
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
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (sort.present) {
      map['sort'] = Variable<int>(sort.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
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
    return (StringBuffer('CachedCategoriesCompanion(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('name: $name, ')
          ..write('sort: $sort, ')
          ..write('archived: $archived, ')
          ..write('version: $version, ')
          ..write('stale: $stale, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedProductsTable extends CachedProducts
    with TableInfo<$CachedProductsTable, ProductRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedProductsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameNormMeta = const VerificationMeta(
    'nameNorm',
  );
  @override
  late final GeneratedColumn<String> nameNorm = GeneratedColumn<String>(
    'name_norm',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _taxExemptMeta = const VerificationMeta(
    'taxExempt',
  );
  @override
  late final GeneratedColumn<bool> taxExempt = GeneratedColumn<bool>(
    'tax_exempt',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("tax_exempt" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
    name,
    nameNorm,
    categoryId,
    code,
    taxExempt,
    archived,
    version,
    stale,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_products';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProductRow> instance, {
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
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('name_norm')) {
      context.handle(
        _nameNormMeta,
        nameNorm.isAcceptableOrUnknown(data['name_norm']!, _nameNormMeta),
      );
    } else if (isInserting) {
      context.missing(_nameNormMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    }
    if (data.containsKey('tax_exempt')) {
      context.handle(
        _taxExemptMeta,
        taxExempt.isAcceptableOrUnknown(data['tax_exempt']!, _taxExemptMeta),
      );
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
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
  ProductRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      businessId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}business_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      nameNorm: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_norm'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      ),
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      ),
      taxExempt: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}tax_exempt'],
      )!,
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      stale: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}stale'],
      )!,
    );
  }

  @override
  $CachedProductsTable createAlias(String alias) {
    return $CachedProductsTable(attachedDatabase, alias);
  }
}

class ProductRow extends DataClass implements Insertable<ProductRow> {
  final String id;
  final String businessId;
  final String name;

  /// [name] normalized for search (`normalizeName`, §4.8).
  final String nameNorm;
  final String? categoryId;
  final String? code;
  final bool taxExempt;
  final bool archived;
  final int version;
  final bool stale;
  const ProductRow({
    required this.id,
    required this.businessId,
    required this.name,
    required this.nameNorm,
    this.categoryId,
    this.code,
    required this.taxExempt,
    required this.archived,
    required this.version,
    required this.stale,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['business_id'] = Variable<String>(businessId);
    map['name'] = Variable<String>(name);
    map['name_norm'] = Variable<String>(nameNorm);
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<String>(categoryId);
    }
    if (!nullToAbsent || code != null) {
      map['code'] = Variable<String>(code);
    }
    map['tax_exempt'] = Variable<bool>(taxExempt);
    map['archived'] = Variable<bool>(archived);
    map['version'] = Variable<int>(version);
    map['stale'] = Variable<bool>(stale);
    return map;
  }

  CachedProductsCompanion toCompanion(bool nullToAbsent) {
    return CachedProductsCompanion(
      id: Value(id),
      businessId: Value(businessId),
      name: Value(name),
      nameNorm: Value(nameNorm),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      code: code == null && nullToAbsent ? const Value.absent() : Value(code),
      taxExempt: Value(taxExempt),
      archived: Value(archived),
      version: Value(version),
      stale: Value(stale),
    );
  }

  factory ProductRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductRow(
      id: serializer.fromJson<String>(json['id']),
      businessId: serializer.fromJson<String>(json['businessId']),
      name: serializer.fromJson<String>(json['name']),
      nameNorm: serializer.fromJson<String>(json['nameNorm']),
      categoryId: serializer.fromJson<String?>(json['categoryId']),
      code: serializer.fromJson<String?>(json['code']),
      taxExempt: serializer.fromJson<bool>(json['taxExempt']),
      archived: serializer.fromJson<bool>(json['archived']),
      version: serializer.fromJson<int>(json['version']),
      stale: serializer.fromJson<bool>(json['stale']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'businessId': serializer.toJson<String>(businessId),
      'name': serializer.toJson<String>(name),
      'nameNorm': serializer.toJson<String>(nameNorm),
      'categoryId': serializer.toJson<String?>(categoryId),
      'code': serializer.toJson<String?>(code),
      'taxExempt': serializer.toJson<bool>(taxExempt),
      'archived': serializer.toJson<bool>(archived),
      'version': serializer.toJson<int>(version),
      'stale': serializer.toJson<bool>(stale),
    };
  }

  ProductRow copyWith({
    String? id,
    String? businessId,
    String? name,
    String? nameNorm,
    Value<String?> categoryId = const Value.absent(),
    Value<String?> code = const Value.absent(),
    bool? taxExempt,
    bool? archived,
    int? version,
    bool? stale,
  }) => ProductRow(
    id: id ?? this.id,
    businessId: businessId ?? this.businessId,
    name: name ?? this.name,
    nameNorm: nameNorm ?? this.nameNorm,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    code: code.present ? code.value : this.code,
    taxExempt: taxExempt ?? this.taxExempt,
    archived: archived ?? this.archived,
    version: version ?? this.version,
    stale: stale ?? this.stale,
  );
  ProductRow copyWithCompanion(CachedProductsCompanion data) {
    return ProductRow(
      id: data.id.present ? data.id.value : this.id,
      businessId: data.businessId.present
          ? data.businessId.value
          : this.businessId,
      name: data.name.present ? data.name.value : this.name,
      nameNorm: data.nameNorm.present ? data.nameNorm.value : this.nameNorm,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      code: data.code.present ? data.code.value : this.code,
      taxExempt: data.taxExempt.present ? data.taxExempt.value : this.taxExempt,
      archived: data.archived.present ? data.archived.value : this.archived,
      version: data.version.present ? data.version.value : this.version,
      stale: data.stale.present ? data.stale.value : this.stale,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductRow(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('name: $name, ')
          ..write('nameNorm: $nameNorm, ')
          ..write('categoryId: $categoryId, ')
          ..write('code: $code, ')
          ..write('taxExempt: $taxExempt, ')
          ..write('archived: $archived, ')
          ..write('version: $version, ')
          ..write('stale: $stale')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    businessId,
    name,
    nameNorm,
    categoryId,
    code,
    taxExempt,
    archived,
    version,
    stale,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductRow &&
          other.id == this.id &&
          other.businessId == this.businessId &&
          other.name == this.name &&
          other.nameNorm == this.nameNorm &&
          other.categoryId == this.categoryId &&
          other.code == this.code &&
          other.taxExempt == this.taxExempt &&
          other.archived == this.archived &&
          other.version == this.version &&
          other.stale == this.stale);
}

class CachedProductsCompanion extends UpdateCompanion<ProductRow> {
  final Value<String> id;
  final Value<String> businessId;
  final Value<String> name;
  final Value<String> nameNorm;
  final Value<String?> categoryId;
  final Value<String?> code;
  final Value<bool> taxExempt;
  final Value<bool> archived;
  final Value<int> version;
  final Value<bool> stale;
  final Value<int> rowid;
  const CachedProductsCompanion({
    this.id = const Value.absent(),
    this.businessId = const Value.absent(),
    this.name = const Value.absent(),
    this.nameNorm = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.code = const Value.absent(),
    this.taxExempt = const Value.absent(),
    this.archived = const Value.absent(),
    this.version = const Value.absent(),
    this.stale = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedProductsCompanion.insert({
    required String id,
    required String businessId,
    required String name,
    required String nameNorm,
    this.categoryId = const Value.absent(),
    this.code = const Value.absent(),
    this.taxExempt = const Value.absent(),
    this.archived = const Value.absent(),
    required int version,
    this.stale = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       businessId = Value(businessId),
       name = Value(name),
       nameNorm = Value(nameNorm),
       version = Value(version);
  static Insertable<ProductRow> custom({
    Expression<String>? id,
    Expression<String>? businessId,
    Expression<String>? name,
    Expression<String>? nameNorm,
    Expression<String>? categoryId,
    Expression<String>? code,
    Expression<bool>? taxExempt,
    Expression<bool>? archived,
    Expression<int>? version,
    Expression<bool>? stale,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (businessId != null) 'business_id': businessId,
      if (name != null) 'name': name,
      if (nameNorm != null) 'name_norm': nameNorm,
      if (categoryId != null) 'category_id': categoryId,
      if (code != null) 'code': code,
      if (taxExempt != null) 'tax_exempt': taxExempt,
      if (archived != null) 'archived': archived,
      if (version != null) 'version': version,
      if (stale != null) 'stale': stale,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedProductsCompanion copyWith({
    Value<String>? id,
    Value<String>? businessId,
    Value<String>? name,
    Value<String>? nameNorm,
    Value<String?>? categoryId,
    Value<String?>? code,
    Value<bool>? taxExempt,
    Value<bool>? archived,
    Value<int>? version,
    Value<bool>? stale,
    Value<int>? rowid,
  }) {
    return CachedProductsCompanion(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      name: name ?? this.name,
      nameNorm: nameNorm ?? this.nameNorm,
      categoryId: categoryId ?? this.categoryId,
      code: code ?? this.code,
      taxExempt: taxExempt ?? this.taxExempt,
      archived: archived ?? this.archived,
      version: version ?? this.version,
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
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (nameNorm.present) {
      map['name_norm'] = Variable<String>(nameNorm.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (taxExempt.present) {
      map['tax_exempt'] = Variable<bool>(taxExempt.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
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
    return (StringBuffer('CachedProductsCompanion(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('name: $name, ')
          ..write('nameNorm: $nameNorm, ')
          ..write('categoryId: $categoryId, ')
          ..write('code: $code, ')
          ..write('taxExempt: $taxExempt, ')
          ..write('archived: $archived, ')
          ..write('version: $version, ')
          ..write('stale: $stale, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedProductUnitsTable extends CachedProductUnits
    with TableInfo<$CachedProductUnitsTable, ProductUnitRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedProductUnitsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
    'product_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cached_products (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _unitKeyMeta = const VerificationMeta(
    'unitKey',
  );
  @override
  late final GeneratedColumn<String> unitKey = GeneratedColumn<String>(
    'unit_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _factorMilliMeta = const VerificationMeta(
    'factorMilli',
  );
  @override
  late final GeneratedColumn<int> factorMilli = GeneratedColumn<int>(
    'factor_milli',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isBaseMeta = const VerificationMeta('isBase');
  @override
  late final GeneratedColumn<bool> isBase = GeneratedColumn<bool>(
    'is_base',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_base" IN (0, 1))',
    ),
  );
  static const VerificationMeta _sortMeta = const VerificationMeta('sort');
  @override
  late final GeneratedColumn<int> sort = GeneratedColumn<int>(
    'sort',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    businessId,
    productId,
    unitKey,
    name,
    factorMilli,
    isBase,
    sort,
    archived,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_product_units';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProductUnitRow> instance, {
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
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('unit_key')) {
      context.handle(
        _unitKeyMeta,
        unitKey.isAcceptableOrUnknown(data['unit_key']!, _unitKeyMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('factor_milli')) {
      context.handle(
        _factorMilliMeta,
        factorMilli.isAcceptableOrUnknown(
          data['factor_milli']!,
          _factorMilliMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_factorMilliMeta);
    }
    if (data.containsKey('is_base')) {
      context.handle(
        _isBaseMeta,
        isBase.isAcceptableOrUnknown(data['is_base']!, _isBaseMeta),
      );
    } else if (isInserting) {
      context.missing(_isBaseMeta);
    }
    if (data.containsKey('sort')) {
      context.handle(
        _sortMeta,
        sort.isAcceptableOrUnknown(data['sort']!, _sortMeta),
      );
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProductUnitRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductUnitRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      businessId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}business_id'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      )!,
      unitKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_key'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      ),
      factorMilli: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}factor_milli'],
      )!,
      isBase: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_base'],
      )!,
      sort: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort'],
      )!,
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
    );
  }

  @override
  $CachedProductUnitsTable createAlias(String alias) {
    return $CachedProductUnitsTable(attachedDatabase, alias);
  }
}

class ProductUnitRow extends DataClass implements Insertable<ProductUnitRow> {
  final String id;
  final String businessId;
  final String productId;

  /// A unit from the app's list (`carton`), or null with [name] set.
  final String? unitKey;
  final String? name;

  /// Thousandths of the base unit per unit (ADR 0002): 1000 for the base unit.
  final int factorMilli;
  final bool isBase;
  final int sort;
  final bool archived;
  const ProductUnitRow({
    required this.id,
    required this.businessId,
    required this.productId,
    this.unitKey,
    this.name,
    required this.factorMilli,
    required this.isBase,
    required this.sort,
    required this.archived,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['business_id'] = Variable<String>(businessId);
    map['product_id'] = Variable<String>(productId);
    if (!nullToAbsent || unitKey != null) {
      map['unit_key'] = Variable<String>(unitKey);
    }
    if (!nullToAbsent || name != null) {
      map['name'] = Variable<String>(name);
    }
    map['factor_milli'] = Variable<int>(factorMilli);
    map['is_base'] = Variable<bool>(isBase);
    map['sort'] = Variable<int>(sort);
    map['archived'] = Variable<bool>(archived);
    return map;
  }

  CachedProductUnitsCompanion toCompanion(bool nullToAbsent) {
    return CachedProductUnitsCompanion(
      id: Value(id),
      businessId: Value(businessId),
      productId: Value(productId),
      unitKey: unitKey == null && nullToAbsent
          ? const Value.absent()
          : Value(unitKey),
      name: name == null && nullToAbsent ? const Value.absent() : Value(name),
      factorMilli: Value(factorMilli),
      isBase: Value(isBase),
      sort: Value(sort),
      archived: Value(archived),
    );
  }

  factory ProductUnitRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductUnitRow(
      id: serializer.fromJson<String>(json['id']),
      businessId: serializer.fromJson<String>(json['businessId']),
      productId: serializer.fromJson<String>(json['productId']),
      unitKey: serializer.fromJson<String?>(json['unitKey']),
      name: serializer.fromJson<String?>(json['name']),
      factorMilli: serializer.fromJson<int>(json['factorMilli']),
      isBase: serializer.fromJson<bool>(json['isBase']),
      sort: serializer.fromJson<int>(json['sort']),
      archived: serializer.fromJson<bool>(json['archived']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'businessId': serializer.toJson<String>(businessId),
      'productId': serializer.toJson<String>(productId),
      'unitKey': serializer.toJson<String?>(unitKey),
      'name': serializer.toJson<String?>(name),
      'factorMilli': serializer.toJson<int>(factorMilli),
      'isBase': serializer.toJson<bool>(isBase),
      'sort': serializer.toJson<int>(sort),
      'archived': serializer.toJson<bool>(archived),
    };
  }

  ProductUnitRow copyWith({
    String? id,
    String? businessId,
    String? productId,
    Value<String?> unitKey = const Value.absent(),
    Value<String?> name = const Value.absent(),
    int? factorMilli,
    bool? isBase,
    int? sort,
    bool? archived,
  }) => ProductUnitRow(
    id: id ?? this.id,
    businessId: businessId ?? this.businessId,
    productId: productId ?? this.productId,
    unitKey: unitKey.present ? unitKey.value : this.unitKey,
    name: name.present ? name.value : this.name,
    factorMilli: factorMilli ?? this.factorMilli,
    isBase: isBase ?? this.isBase,
    sort: sort ?? this.sort,
    archived: archived ?? this.archived,
  );
  ProductUnitRow copyWithCompanion(CachedProductUnitsCompanion data) {
    return ProductUnitRow(
      id: data.id.present ? data.id.value : this.id,
      businessId: data.businessId.present
          ? data.businessId.value
          : this.businessId,
      productId: data.productId.present ? data.productId.value : this.productId,
      unitKey: data.unitKey.present ? data.unitKey.value : this.unitKey,
      name: data.name.present ? data.name.value : this.name,
      factorMilli: data.factorMilli.present
          ? data.factorMilli.value
          : this.factorMilli,
      isBase: data.isBase.present ? data.isBase.value : this.isBase,
      sort: data.sort.present ? data.sort.value : this.sort,
      archived: data.archived.present ? data.archived.value : this.archived,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductUnitRow(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('productId: $productId, ')
          ..write('unitKey: $unitKey, ')
          ..write('name: $name, ')
          ..write('factorMilli: $factorMilli, ')
          ..write('isBase: $isBase, ')
          ..write('sort: $sort, ')
          ..write('archived: $archived')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    businessId,
    productId,
    unitKey,
    name,
    factorMilli,
    isBase,
    sort,
    archived,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductUnitRow &&
          other.id == this.id &&
          other.businessId == this.businessId &&
          other.productId == this.productId &&
          other.unitKey == this.unitKey &&
          other.name == this.name &&
          other.factorMilli == this.factorMilli &&
          other.isBase == this.isBase &&
          other.sort == this.sort &&
          other.archived == this.archived);
}

class CachedProductUnitsCompanion extends UpdateCompanion<ProductUnitRow> {
  final Value<String> id;
  final Value<String> businessId;
  final Value<String> productId;
  final Value<String?> unitKey;
  final Value<String?> name;
  final Value<int> factorMilli;
  final Value<bool> isBase;
  final Value<int> sort;
  final Value<bool> archived;
  final Value<int> rowid;
  const CachedProductUnitsCompanion({
    this.id = const Value.absent(),
    this.businessId = const Value.absent(),
    this.productId = const Value.absent(),
    this.unitKey = const Value.absent(),
    this.name = const Value.absent(),
    this.factorMilli = const Value.absent(),
    this.isBase = const Value.absent(),
    this.sort = const Value.absent(),
    this.archived = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedProductUnitsCompanion.insert({
    required String id,
    required String businessId,
    required String productId,
    this.unitKey = const Value.absent(),
    this.name = const Value.absent(),
    required int factorMilli,
    required bool isBase,
    this.sort = const Value.absent(),
    this.archived = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       businessId = Value(businessId),
       productId = Value(productId),
       factorMilli = Value(factorMilli),
       isBase = Value(isBase);
  static Insertable<ProductUnitRow> custom({
    Expression<String>? id,
    Expression<String>? businessId,
    Expression<String>? productId,
    Expression<String>? unitKey,
    Expression<String>? name,
    Expression<int>? factorMilli,
    Expression<bool>? isBase,
    Expression<int>? sort,
    Expression<bool>? archived,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (businessId != null) 'business_id': businessId,
      if (productId != null) 'product_id': productId,
      if (unitKey != null) 'unit_key': unitKey,
      if (name != null) 'name': name,
      if (factorMilli != null) 'factor_milli': factorMilli,
      if (isBase != null) 'is_base': isBase,
      if (sort != null) 'sort': sort,
      if (archived != null) 'archived': archived,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedProductUnitsCompanion copyWith({
    Value<String>? id,
    Value<String>? businessId,
    Value<String>? productId,
    Value<String?>? unitKey,
    Value<String?>? name,
    Value<int>? factorMilli,
    Value<bool>? isBase,
    Value<int>? sort,
    Value<bool>? archived,
    Value<int>? rowid,
  }) {
    return CachedProductUnitsCompanion(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      productId: productId ?? this.productId,
      unitKey: unitKey ?? this.unitKey,
      name: name ?? this.name,
      factorMilli: factorMilli ?? this.factorMilli,
      isBase: isBase ?? this.isBase,
      sort: sort ?? this.sort,
      archived: archived ?? this.archived,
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
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (unitKey.present) {
      map['unit_key'] = Variable<String>(unitKey.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (factorMilli.present) {
      map['factor_milli'] = Variable<int>(factorMilli.value);
    }
    if (isBase.present) {
      map['is_base'] = Variable<bool>(isBase.value);
    }
    if (sort.present) {
      map['sort'] = Variable<int>(sort.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedProductUnitsCompanion(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('productId: $productId, ')
          ..write('unitKey: $unitKey, ')
          ..write('name: $name, ')
          ..write('factorMilli: $factorMilli, ')
          ..write('isBase: $isBase, ')
          ..write('sort: $sort, ')
          ..write('archived: $archived, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedPriceLevelsTable extends CachedPriceLevels
    with TableInfo<$CachedPriceLevelsTable, PriceLevelRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedPriceLevelsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _levelKeyMeta = const VerificationMeta(
    'levelKey',
  );
  @override
  late final GeneratedColumn<String> levelKey = GeneratedColumn<String>(
    'level_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sortMeta = const VerificationMeta('sort');
  @override
  late final GeneratedColumn<int> sort = GeneratedColumn<int>(
    'sort',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
    levelKey,
    name,
    sort,
    archived,
    version,
    stale,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_price_levels';
  @override
  VerificationContext validateIntegrity(
    Insertable<PriceLevelRow> instance, {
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
    if (data.containsKey('level_key')) {
      context.handle(
        _levelKeyMeta,
        levelKey.isAcceptableOrUnknown(data['level_key']!, _levelKeyMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('sort')) {
      context.handle(
        _sortMeta,
        sort.isAcceptableOrUnknown(data['sort']!, _sortMeta),
      );
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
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
  PriceLevelRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PriceLevelRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      businessId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}business_id'],
      )!,
      levelKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}level_key'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      ),
      sort: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort'],
      )!,
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      stale: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}stale'],
      )!,
    );
  }

  @override
  $CachedPriceLevelsTable createAlias(String alias) {
    return $CachedPriceLevelsTable(attachedDatabase, alias);
  }
}

class PriceLevelRow extends DataClass implements Insertable<PriceLevelRow> {
  final String id;
  final String businessId;

  /// `retail` or `wholesale` until renamed, shown in each person's language.
  final String? levelKey;
  final String? name;
  final int sort;
  final bool archived;
  final int version;
  final bool stale;
  const PriceLevelRow({
    required this.id,
    required this.businessId,
    this.levelKey,
    this.name,
    required this.sort,
    required this.archived,
    required this.version,
    required this.stale,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['business_id'] = Variable<String>(businessId);
    if (!nullToAbsent || levelKey != null) {
      map['level_key'] = Variable<String>(levelKey);
    }
    if (!nullToAbsent || name != null) {
      map['name'] = Variable<String>(name);
    }
    map['sort'] = Variable<int>(sort);
    map['archived'] = Variable<bool>(archived);
    map['version'] = Variable<int>(version);
    map['stale'] = Variable<bool>(stale);
    return map;
  }

  CachedPriceLevelsCompanion toCompanion(bool nullToAbsent) {
    return CachedPriceLevelsCompanion(
      id: Value(id),
      businessId: Value(businessId),
      levelKey: levelKey == null && nullToAbsent
          ? const Value.absent()
          : Value(levelKey),
      name: name == null && nullToAbsent ? const Value.absent() : Value(name),
      sort: Value(sort),
      archived: Value(archived),
      version: Value(version),
      stale: Value(stale),
    );
  }

  factory PriceLevelRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PriceLevelRow(
      id: serializer.fromJson<String>(json['id']),
      businessId: serializer.fromJson<String>(json['businessId']),
      levelKey: serializer.fromJson<String?>(json['levelKey']),
      name: serializer.fromJson<String?>(json['name']),
      sort: serializer.fromJson<int>(json['sort']),
      archived: serializer.fromJson<bool>(json['archived']),
      version: serializer.fromJson<int>(json['version']),
      stale: serializer.fromJson<bool>(json['stale']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'businessId': serializer.toJson<String>(businessId),
      'levelKey': serializer.toJson<String?>(levelKey),
      'name': serializer.toJson<String?>(name),
      'sort': serializer.toJson<int>(sort),
      'archived': serializer.toJson<bool>(archived),
      'version': serializer.toJson<int>(version),
      'stale': serializer.toJson<bool>(stale),
    };
  }

  PriceLevelRow copyWith({
    String? id,
    String? businessId,
    Value<String?> levelKey = const Value.absent(),
    Value<String?> name = const Value.absent(),
    int? sort,
    bool? archived,
    int? version,
    bool? stale,
  }) => PriceLevelRow(
    id: id ?? this.id,
    businessId: businessId ?? this.businessId,
    levelKey: levelKey.present ? levelKey.value : this.levelKey,
    name: name.present ? name.value : this.name,
    sort: sort ?? this.sort,
    archived: archived ?? this.archived,
    version: version ?? this.version,
    stale: stale ?? this.stale,
  );
  PriceLevelRow copyWithCompanion(CachedPriceLevelsCompanion data) {
    return PriceLevelRow(
      id: data.id.present ? data.id.value : this.id,
      businessId: data.businessId.present
          ? data.businessId.value
          : this.businessId,
      levelKey: data.levelKey.present ? data.levelKey.value : this.levelKey,
      name: data.name.present ? data.name.value : this.name,
      sort: data.sort.present ? data.sort.value : this.sort,
      archived: data.archived.present ? data.archived.value : this.archived,
      version: data.version.present ? data.version.value : this.version,
      stale: data.stale.present ? data.stale.value : this.stale,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PriceLevelRow(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('levelKey: $levelKey, ')
          ..write('name: $name, ')
          ..write('sort: $sort, ')
          ..write('archived: $archived, ')
          ..write('version: $version, ')
          ..write('stale: $stale')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    businessId,
    levelKey,
    name,
    sort,
    archived,
    version,
    stale,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PriceLevelRow &&
          other.id == this.id &&
          other.businessId == this.businessId &&
          other.levelKey == this.levelKey &&
          other.name == this.name &&
          other.sort == this.sort &&
          other.archived == this.archived &&
          other.version == this.version &&
          other.stale == this.stale);
}

class CachedPriceLevelsCompanion extends UpdateCompanion<PriceLevelRow> {
  final Value<String> id;
  final Value<String> businessId;
  final Value<String?> levelKey;
  final Value<String?> name;
  final Value<int> sort;
  final Value<bool> archived;
  final Value<int> version;
  final Value<bool> stale;
  final Value<int> rowid;
  const CachedPriceLevelsCompanion({
    this.id = const Value.absent(),
    this.businessId = const Value.absent(),
    this.levelKey = const Value.absent(),
    this.name = const Value.absent(),
    this.sort = const Value.absent(),
    this.archived = const Value.absent(),
    this.version = const Value.absent(),
    this.stale = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedPriceLevelsCompanion.insert({
    required String id,
    required String businessId,
    this.levelKey = const Value.absent(),
    this.name = const Value.absent(),
    this.sort = const Value.absent(),
    this.archived = const Value.absent(),
    required int version,
    this.stale = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       businessId = Value(businessId),
       version = Value(version);
  static Insertable<PriceLevelRow> custom({
    Expression<String>? id,
    Expression<String>? businessId,
    Expression<String>? levelKey,
    Expression<String>? name,
    Expression<int>? sort,
    Expression<bool>? archived,
    Expression<int>? version,
    Expression<bool>? stale,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (businessId != null) 'business_id': businessId,
      if (levelKey != null) 'level_key': levelKey,
      if (name != null) 'name': name,
      if (sort != null) 'sort': sort,
      if (archived != null) 'archived': archived,
      if (version != null) 'version': version,
      if (stale != null) 'stale': stale,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedPriceLevelsCompanion copyWith({
    Value<String>? id,
    Value<String>? businessId,
    Value<String?>? levelKey,
    Value<String?>? name,
    Value<int>? sort,
    Value<bool>? archived,
    Value<int>? version,
    Value<bool>? stale,
    Value<int>? rowid,
  }) {
    return CachedPriceLevelsCompanion(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      levelKey: levelKey ?? this.levelKey,
      name: name ?? this.name,
      sort: sort ?? this.sort,
      archived: archived ?? this.archived,
      version: version ?? this.version,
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
    if (levelKey.present) {
      map['level_key'] = Variable<String>(levelKey.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (sort.present) {
      map['sort'] = Variable<int>(sort.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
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
    return (StringBuffer('CachedPriceLevelsCompanion(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('levelKey: $levelKey, ')
          ..write('name: $name, ')
          ..write('sort: $sort, ')
          ..write('archived: $archived, ')
          ..write('version: $version, ')
          ..write('stale: $stale, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedPricesTable extends CachedPrices
    with TableInfo<$CachedPricesTable, PriceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedPricesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _productUnitIdMeta = const VerificationMeta(
    'productUnitId',
  );
  @override
  late final GeneratedColumn<String> productUnitId = GeneratedColumn<String>(
    'product_unit_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _priceLevelIdMeta = const VerificationMeta(
    'priceLevelId',
  );
  @override
  late final GeneratedColumn<String> priceLevelId = GeneratedColumn<String>(
    'price_level_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _locationIdMeta = const VerificationMeta(
    'locationId',
  );
  @override
  late final GeneratedColumn<String> locationId = GeneratedColumn<String>(
    'location_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priceSantimMeta = const VerificationMeta(
    'priceSantim',
  );
  @override
  late final GeneratedColumn<int> priceSantim = GeneratedColumn<int>(
    'price_santim',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
    productUnitId,
    priceLevelId,
    locationId,
    priceSantim,
    version,
    stale,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_prices';
  @override
  VerificationContext validateIntegrity(
    Insertable<PriceRow> instance, {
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
    if (data.containsKey('product_unit_id')) {
      context.handle(
        _productUnitIdMeta,
        productUnitId.isAcceptableOrUnknown(
          data['product_unit_id']!,
          _productUnitIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_productUnitIdMeta);
    }
    if (data.containsKey('price_level_id')) {
      context.handle(
        _priceLevelIdMeta,
        priceLevelId.isAcceptableOrUnknown(
          data['price_level_id']!,
          _priceLevelIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_priceLevelIdMeta);
    }
    if (data.containsKey('location_id')) {
      context.handle(
        _locationIdMeta,
        locationId.isAcceptableOrUnknown(data['location_id']!, _locationIdMeta),
      );
    }
    if (data.containsKey('price_santim')) {
      context.handle(
        _priceSantimMeta,
        priceSantim.isAcceptableOrUnknown(
          data['price_santim']!,
          _priceSantimMeta,
        ),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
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
  PriceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PriceRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      businessId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}business_id'],
      )!,
      productUnitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_unit_id'],
      )!,
      priceLevelId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}price_level_id'],
      )!,
      locationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location_id'],
      ),
      priceSantim: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price_santim'],
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      stale: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}stale'],
      )!,
    );
  }

  @override
  $CachedPricesTable createAlias(String alias) {
    return $CachedPricesTable(attachedDatabase, alias);
  }
}

class PriceRow extends DataClass implements Insertable<PriceRow> {
  final String id;
  final String businessId;
  final String productUnitId;
  final String priceLevelId;
  final String? locationId;

  /// Santim (ADR 0002); null when cleared.
  final int? priceSantim;
  final int version;
  final bool stale;
  const PriceRow({
    required this.id,
    required this.businessId,
    required this.productUnitId,
    required this.priceLevelId,
    this.locationId,
    this.priceSantim,
    required this.version,
    required this.stale,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['business_id'] = Variable<String>(businessId);
    map['product_unit_id'] = Variable<String>(productUnitId);
    map['price_level_id'] = Variable<String>(priceLevelId);
    if (!nullToAbsent || locationId != null) {
      map['location_id'] = Variable<String>(locationId);
    }
    if (!nullToAbsent || priceSantim != null) {
      map['price_santim'] = Variable<int>(priceSantim);
    }
    map['version'] = Variable<int>(version);
    map['stale'] = Variable<bool>(stale);
    return map;
  }

  CachedPricesCompanion toCompanion(bool nullToAbsent) {
    return CachedPricesCompanion(
      id: Value(id),
      businessId: Value(businessId),
      productUnitId: Value(productUnitId),
      priceLevelId: Value(priceLevelId),
      locationId: locationId == null && nullToAbsent
          ? const Value.absent()
          : Value(locationId),
      priceSantim: priceSantim == null && nullToAbsent
          ? const Value.absent()
          : Value(priceSantim),
      version: Value(version),
      stale: Value(stale),
    );
  }

  factory PriceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PriceRow(
      id: serializer.fromJson<String>(json['id']),
      businessId: serializer.fromJson<String>(json['businessId']),
      productUnitId: serializer.fromJson<String>(json['productUnitId']),
      priceLevelId: serializer.fromJson<String>(json['priceLevelId']),
      locationId: serializer.fromJson<String?>(json['locationId']),
      priceSantim: serializer.fromJson<int?>(json['priceSantim']),
      version: serializer.fromJson<int>(json['version']),
      stale: serializer.fromJson<bool>(json['stale']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'businessId': serializer.toJson<String>(businessId),
      'productUnitId': serializer.toJson<String>(productUnitId),
      'priceLevelId': serializer.toJson<String>(priceLevelId),
      'locationId': serializer.toJson<String?>(locationId),
      'priceSantim': serializer.toJson<int?>(priceSantim),
      'version': serializer.toJson<int>(version),
      'stale': serializer.toJson<bool>(stale),
    };
  }

  PriceRow copyWith({
    String? id,
    String? businessId,
    String? productUnitId,
    String? priceLevelId,
    Value<String?> locationId = const Value.absent(),
    Value<int?> priceSantim = const Value.absent(),
    int? version,
    bool? stale,
  }) => PriceRow(
    id: id ?? this.id,
    businessId: businessId ?? this.businessId,
    productUnitId: productUnitId ?? this.productUnitId,
    priceLevelId: priceLevelId ?? this.priceLevelId,
    locationId: locationId.present ? locationId.value : this.locationId,
    priceSantim: priceSantim.present ? priceSantim.value : this.priceSantim,
    version: version ?? this.version,
    stale: stale ?? this.stale,
  );
  PriceRow copyWithCompanion(CachedPricesCompanion data) {
    return PriceRow(
      id: data.id.present ? data.id.value : this.id,
      businessId: data.businessId.present
          ? data.businessId.value
          : this.businessId,
      productUnitId: data.productUnitId.present
          ? data.productUnitId.value
          : this.productUnitId,
      priceLevelId: data.priceLevelId.present
          ? data.priceLevelId.value
          : this.priceLevelId,
      locationId: data.locationId.present
          ? data.locationId.value
          : this.locationId,
      priceSantim: data.priceSantim.present
          ? data.priceSantim.value
          : this.priceSantim,
      version: data.version.present ? data.version.value : this.version,
      stale: data.stale.present ? data.stale.value : this.stale,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PriceRow(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('productUnitId: $productUnitId, ')
          ..write('priceLevelId: $priceLevelId, ')
          ..write('locationId: $locationId, ')
          ..write('priceSantim: $priceSantim, ')
          ..write('version: $version, ')
          ..write('stale: $stale')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    businessId,
    productUnitId,
    priceLevelId,
    locationId,
    priceSantim,
    version,
    stale,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PriceRow &&
          other.id == this.id &&
          other.businessId == this.businessId &&
          other.productUnitId == this.productUnitId &&
          other.priceLevelId == this.priceLevelId &&
          other.locationId == this.locationId &&
          other.priceSantim == this.priceSantim &&
          other.version == this.version &&
          other.stale == this.stale);
}

class CachedPricesCompanion extends UpdateCompanion<PriceRow> {
  final Value<String> id;
  final Value<String> businessId;
  final Value<String> productUnitId;
  final Value<String> priceLevelId;
  final Value<String?> locationId;
  final Value<int?> priceSantim;
  final Value<int> version;
  final Value<bool> stale;
  final Value<int> rowid;
  const CachedPricesCompanion({
    this.id = const Value.absent(),
    this.businessId = const Value.absent(),
    this.productUnitId = const Value.absent(),
    this.priceLevelId = const Value.absent(),
    this.locationId = const Value.absent(),
    this.priceSantim = const Value.absent(),
    this.version = const Value.absent(),
    this.stale = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedPricesCompanion.insert({
    required String id,
    required String businessId,
    required String productUnitId,
    required String priceLevelId,
    this.locationId = const Value.absent(),
    this.priceSantim = const Value.absent(),
    required int version,
    this.stale = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       businessId = Value(businessId),
       productUnitId = Value(productUnitId),
       priceLevelId = Value(priceLevelId),
       version = Value(version);
  static Insertable<PriceRow> custom({
    Expression<String>? id,
    Expression<String>? businessId,
    Expression<String>? productUnitId,
    Expression<String>? priceLevelId,
    Expression<String>? locationId,
    Expression<int>? priceSantim,
    Expression<int>? version,
    Expression<bool>? stale,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (businessId != null) 'business_id': businessId,
      if (productUnitId != null) 'product_unit_id': productUnitId,
      if (priceLevelId != null) 'price_level_id': priceLevelId,
      if (locationId != null) 'location_id': locationId,
      if (priceSantim != null) 'price_santim': priceSantim,
      if (version != null) 'version': version,
      if (stale != null) 'stale': stale,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedPricesCompanion copyWith({
    Value<String>? id,
    Value<String>? businessId,
    Value<String>? productUnitId,
    Value<String>? priceLevelId,
    Value<String?>? locationId,
    Value<int?>? priceSantim,
    Value<int>? version,
    Value<bool>? stale,
    Value<int>? rowid,
  }) {
    return CachedPricesCompanion(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      productUnitId: productUnitId ?? this.productUnitId,
      priceLevelId: priceLevelId ?? this.priceLevelId,
      locationId: locationId ?? this.locationId,
      priceSantim: priceSantim ?? this.priceSantim,
      version: version ?? this.version,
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
    if (productUnitId.present) {
      map['product_unit_id'] = Variable<String>(productUnitId.value);
    }
    if (priceLevelId.present) {
      map['price_level_id'] = Variable<String>(priceLevelId.value);
    }
    if (locationId.present) {
      map['location_id'] = Variable<String>(locationId.value);
    }
    if (priceSantim.present) {
      map['price_santim'] = Variable<int>(priceSantim.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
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
    return (StringBuffer('CachedPricesCompanion(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('productUnitId: $productUnitId, ')
          ..write('priceLevelId: $priceLevelId, ')
          ..write('locationId: $locationId, ')
          ..write('priceSantim: $priceSantim, ')
          ..write('version: $version, ')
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
  late final $CachedCategoriesTable cachedCategories = $CachedCategoriesTable(
    this,
  );
  late final $CachedProductsTable cachedProducts = $CachedProductsTable(this);
  late final $CachedProductUnitsTable cachedProductUnits =
      $CachedProductUnitsTable(this);
  late final $CachedPriceLevelsTable cachedPriceLevels =
      $CachedPriceLevelsTable(this);
  late final $CachedPricesTable cachedPrices = $CachedPricesTable(this);
  late final Index cachedLocationsBusiness = Index(
    'cached_locations_business',
    'CREATE INDEX cached_locations_business ON cached_locations (business_id)',
  );
  late final Index cachedProductsSearch = Index(
    'cached_products_search',
    'CREATE INDEX cached_products_search ON cached_products (business_id, name_norm)',
  );
  late final Index cachedProductUnitsProduct = Index(
    'cached_product_units_product',
    'CREATE INDEX cached_product_units_product ON cached_product_units (product_id)',
  );
  late final Index cachedPricesUnit = Index(
    'cached_prices_unit',
    'CREATE INDEX cached_prices_unit ON cached_prices (product_unit_id)',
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
    cachedCategories,
    cachedProducts,
    cachedProductUnits,
    cachedPriceLevels,
    cachedPrices,
    cachedLocationsBusiness,
    cachedProductsSearch,
    cachedProductUnitsProduct,
    cachedPricesUnit,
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
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cached_businesses',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('cached_categories', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cached_businesses',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('cached_products', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cached_businesses',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('cached_product_units', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cached_products',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('cached_product_units', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cached_businesses',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('cached_price_levels', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cached_businesses',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('cached_prices', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$CachedBusinessesTableCreateCompanionBuilder =
    CachedBusinessesCompanion Function({
      required String id,
      required String name,
      Value<String?> phone,
      Value<bool> pricesPerLocation,
      Value<String?> taxName,
      Value<int?> taxRateBp,
      Value<bool> taxIncluded,
      Value<int> rowid,
    });
typedef $$CachedBusinessesTableUpdateCompanionBuilder =
    CachedBusinessesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String?> phone,
      Value<bool> pricesPerLocation,
      Value<String?> taxName,
      Value<int?> taxRateBp,
      Value<bool> taxIncluded,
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

  static MultiTypedResultKey<$CachedCategoriesTable, List<CategoryRow>>
  _cachedCategoriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.cachedCategories,
    aliasName: $_aliasNameGenerator(
      db.cachedBusinesses.id,
      db.cachedCategories.businessId,
    ),
  );

  $$CachedCategoriesTableProcessedTableManager get cachedCategoriesRefs {
    final manager = $$CachedCategoriesTableTableManager(
      $_db,
      $_db.cachedCategories,
    ).filter((f) => f.businessId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _cachedCategoriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CachedProductsTable, List<ProductRow>>
  _cachedProductsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.cachedProducts,
    aliasName: $_aliasNameGenerator(
      db.cachedBusinesses.id,
      db.cachedProducts.businessId,
    ),
  );

  $$CachedProductsTableProcessedTableManager get cachedProductsRefs {
    final manager = $$CachedProductsTableTableManager(
      $_db,
      $_db.cachedProducts,
    ).filter((f) => f.businessId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_cachedProductsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CachedProductUnitsTable, List<ProductUnitRow>>
  _cachedProductUnitsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.cachedProductUnits,
        aliasName: $_aliasNameGenerator(
          db.cachedBusinesses.id,
          db.cachedProductUnits.businessId,
        ),
      );

  $$CachedProductUnitsTableProcessedTableManager get cachedProductUnitsRefs {
    final manager = $$CachedProductUnitsTableTableManager(
      $_db,
      $_db.cachedProductUnits,
    ).filter((f) => f.businessId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _cachedProductUnitsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CachedPriceLevelsTable, List<PriceLevelRow>>
  _cachedPriceLevelsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.cachedPriceLevels,
        aliasName: $_aliasNameGenerator(
          db.cachedBusinesses.id,
          db.cachedPriceLevels.businessId,
        ),
      );

  $$CachedPriceLevelsTableProcessedTableManager get cachedPriceLevelsRefs {
    final manager = $$CachedPriceLevelsTableTableManager(
      $_db,
      $_db.cachedPriceLevels,
    ).filter((f) => f.businessId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _cachedPriceLevelsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CachedPricesTable, List<PriceRow>>
  _cachedPricesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.cachedPrices,
    aliasName: $_aliasNameGenerator(
      db.cachedBusinesses.id,
      db.cachedPrices.businessId,
    ),
  );

  $$CachedPricesTableProcessedTableManager get cachedPricesRefs {
    final manager = $$CachedPricesTableTableManager(
      $_db,
      $_db.cachedPrices,
    ).filter((f) => f.businessId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_cachedPricesRefsTable($_db));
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

  ColumnFilters<bool> get pricesPerLocation => $composableBuilder(
    column: $table.pricesPerLocation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get taxName => $composableBuilder(
    column: $table.taxName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get taxRateBp => $composableBuilder(
    column: $table.taxRateBp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get taxIncluded => $composableBuilder(
    column: $table.taxIncluded,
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

  Expression<bool> cachedCategoriesRefs(
    Expression<bool> Function($$CachedCategoriesTableFilterComposer f) f,
  ) {
    final $$CachedCategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cachedCategories,
      getReferencedColumn: (t) => t.businessId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CachedCategoriesTableFilterComposer(
            $db: $db,
            $table: $db.cachedCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> cachedProductsRefs(
    Expression<bool> Function($$CachedProductsTableFilterComposer f) f,
  ) {
    final $$CachedProductsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cachedProducts,
      getReferencedColumn: (t) => t.businessId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CachedProductsTableFilterComposer(
            $db: $db,
            $table: $db.cachedProducts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> cachedProductUnitsRefs(
    Expression<bool> Function($$CachedProductUnitsTableFilterComposer f) f,
  ) {
    final $$CachedProductUnitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cachedProductUnits,
      getReferencedColumn: (t) => t.businessId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CachedProductUnitsTableFilterComposer(
            $db: $db,
            $table: $db.cachedProductUnits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> cachedPriceLevelsRefs(
    Expression<bool> Function($$CachedPriceLevelsTableFilterComposer f) f,
  ) {
    final $$CachedPriceLevelsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cachedPriceLevels,
      getReferencedColumn: (t) => t.businessId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CachedPriceLevelsTableFilterComposer(
            $db: $db,
            $table: $db.cachedPriceLevels,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> cachedPricesRefs(
    Expression<bool> Function($$CachedPricesTableFilterComposer f) f,
  ) {
    final $$CachedPricesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cachedPrices,
      getReferencedColumn: (t) => t.businessId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CachedPricesTableFilterComposer(
            $db: $db,
            $table: $db.cachedPrices,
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

  ColumnOrderings<bool> get pricesPerLocation => $composableBuilder(
    column: $table.pricesPerLocation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get taxName => $composableBuilder(
    column: $table.taxName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get taxRateBp => $composableBuilder(
    column: $table.taxRateBp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get taxIncluded => $composableBuilder(
    column: $table.taxIncluded,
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

  GeneratedColumn<bool> get pricesPerLocation => $composableBuilder(
    column: $table.pricesPerLocation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get taxName =>
      $composableBuilder(column: $table.taxName, builder: (column) => column);

  GeneratedColumn<int> get taxRateBp =>
      $composableBuilder(column: $table.taxRateBp, builder: (column) => column);

  GeneratedColumn<bool> get taxIncluded => $composableBuilder(
    column: $table.taxIncluded,
    builder: (column) => column,
  );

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

  Expression<T> cachedCategoriesRefs<T extends Object>(
    Expression<T> Function($$CachedCategoriesTableAnnotationComposer a) f,
  ) {
    final $$CachedCategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cachedCategories,
      getReferencedColumn: (t) => t.businessId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CachedCategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.cachedCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> cachedProductsRefs<T extends Object>(
    Expression<T> Function($$CachedProductsTableAnnotationComposer a) f,
  ) {
    final $$CachedProductsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cachedProducts,
      getReferencedColumn: (t) => t.businessId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CachedProductsTableAnnotationComposer(
            $db: $db,
            $table: $db.cachedProducts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> cachedProductUnitsRefs<T extends Object>(
    Expression<T> Function($$CachedProductUnitsTableAnnotationComposer a) f,
  ) {
    final $$CachedProductUnitsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.cachedProductUnits,
          getReferencedColumn: (t) => t.businessId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CachedProductUnitsTableAnnotationComposer(
                $db: $db,
                $table: $db.cachedProductUnits,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> cachedPriceLevelsRefs<T extends Object>(
    Expression<T> Function($$CachedPriceLevelsTableAnnotationComposer a) f,
  ) {
    final $$CachedPriceLevelsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.cachedPriceLevels,
          getReferencedColumn: (t) => t.businessId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CachedPriceLevelsTableAnnotationComposer(
                $db: $db,
                $table: $db.cachedPriceLevels,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> cachedPricesRefs<T extends Object>(
    Expression<T> Function($$CachedPricesTableAnnotationComposer a) f,
  ) {
    final $$CachedPricesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cachedPrices,
      getReferencedColumn: (t) => t.businessId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CachedPricesTableAnnotationComposer(
            $db: $db,
            $table: $db.cachedPrices,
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
            bool cachedCategoriesRefs,
            bool cachedProductsRefs,
            bool cachedProductUnitsRefs,
            bool cachedPriceLevelsRefs,
            bool cachedPricesRefs,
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
                Value<bool> pricesPerLocation = const Value.absent(),
                Value<String?> taxName = const Value.absent(),
                Value<int?> taxRateBp = const Value.absent(),
                Value<bool> taxIncluded = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedBusinessesCompanion(
                id: id,
                name: name,
                phone: phone,
                pricesPerLocation: pricesPerLocation,
                taxName: taxName,
                taxRateBp: taxRateBp,
                taxIncluded: taxIncluded,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String?> phone = const Value.absent(),
                Value<bool> pricesPerLocation = const Value.absent(),
                Value<String?> taxName = const Value.absent(),
                Value<int?> taxRateBp = const Value.absent(),
                Value<bool> taxIncluded = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedBusinessesCompanion.insert(
                id: id,
                name: name,
                phone: phone,
                pricesPerLocation: pricesPerLocation,
                taxName: taxName,
                taxRateBp: taxRateBp,
                taxIncluded: taxIncluded,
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
                cachedCategoriesRefs = false,
                cachedProductsRefs = false,
                cachedProductUnitsRefs = false,
                cachedPriceLevelsRefs = false,
                cachedPricesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (cachedMembershipsRefs) db.cachedMemberships,
                    if (cachedAccessRefs) db.cachedAccess,
                    if (cachedLocationsRefs) db.cachedLocations,
                    if (cachedCategoriesRefs) db.cachedCategories,
                    if (cachedProductsRefs) db.cachedProducts,
                    if (cachedProductUnitsRefs) db.cachedProductUnits,
                    if (cachedPriceLevelsRefs) db.cachedPriceLevels,
                    if (cachedPricesRefs) db.cachedPrices,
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
                      if (cachedCategoriesRefs)
                        await $_getPrefetchedData<
                          BusinessRow,
                          $CachedBusinessesTable,
                          CategoryRow
                        >(
                          currentTable: table,
                          referencedTable: $$CachedBusinessesTableReferences
                              ._cachedCategoriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CachedBusinessesTableReferences(
                                db,
                                table,
                                p0,
                              ).cachedCategoriesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.businessId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (cachedProductsRefs)
                        await $_getPrefetchedData<
                          BusinessRow,
                          $CachedBusinessesTable,
                          ProductRow
                        >(
                          currentTable: table,
                          referencedTable: $$CachedBusinessesTableReferences
                              ._cachedProductsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CachedBusinessesTableReferences(
                                db,
                                table,
                                p0,
                              ).cachedProductsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.businessId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (cachedProductUnitsRefs)
                        await $_getPrefetchedData<
                          BusinessRow,
                          $CachedBusinessesTable,
                          ProductUnitRow
                        >(
                          currentTable: table,
                          referencedTable: $$CachedBusinessesTableReferences
                              ._cachedProductUnitsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CachedBusinessesTableReferences(
                                db,
                                table,
                                p0,
                              ).cachedProductUnitsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.businessId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (cachedPriceLevelsRefs)
                        await $_getPrefetchedData<
                          BusinessRow,
                          $CachedBusinessesTable,
                          PriceLevelRow
                        >(
                          currentTable: table,
                          referencedTable: $$CachedBusinessesTableReferences
                              ._cachedPriceLevelsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CachedBusinessesTableReferences(
                                db,
                                table,
                                p0,
                              ).cachedPriceLevelsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.businessId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (cachedPricesRefs)
                        await $_getPrefetchedData<
                          BusinessRow,
                          $CachedBusinessesTable,
                          PriceRow
                        >(
                          currentTable: table,
                          referencedTable: $$CachedBusinessesTableReferences
                              ._cachedPricesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CachedBusinessesTableReferences(
                                db,
                                table,
                                p0,
                              ).cachedPricesRefs,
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
        bool cachedCategoriesRefs,
        bool cachedProductsRefs,
        bool cachedProductUnitsRefs,
        bool cachedPriceLevelsRefs,
        bool cachedPricesRefs,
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
typedef $$CachedCategoriesTableCreateCompanionBuilder =
    CachedCategoriesCompanion Function({
      required String id,
      required String businessId,
      required String name,
      Value<int> sort,
      Value<bool> archived,
      required int version,
      Value<bool> stale,
      Value<int> rowid,
    });
typedef $$CachedCategoriesTableUpdateCompanionBuilder =
    CachedCategoriesCompanion Function({
      Value<String> id,
      Value<String> businessId,
      Value<String> name,
      Value<int> sort,
      Value<bool> archived,
      Value<int> version,
      Value<bool> stale,
      Value<int> rowid,
    });

final class $$CachedCategoriesTableReferences
    extends BaseReferences<_$AppDatabase, $CachedCategoriesTable, CategoryRow> {
  $$CachedCategoriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CachedBusinessesTable _businessIdTable(_$AppDatabase db) =>
      db.cachedBusinesses.createAlias(
        $_aliasNameGenerator(
          db.cachedCategories.businessId,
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

class $$CachedCategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $CachedCategoriesTable> {
  $$CachedCategoriesTableFilterComposer({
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

  ColumnFilters<int> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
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

class $$CachedCategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedCategoriesTable> {
  $$CachedCategoriesTableOrderingComposer({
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

  ColumnOrderings<int> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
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

class $$CachedCategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedCategoriesTable> {
  $$CachedCategoriesTableAnnotationComposer({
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

  GeneratedColumn<int> get sort =>
      $composableBuilder(column: $table.sort, builder: (column) => column);

  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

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

class $$CachedCategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedCategoriesTable,
          CategoryRow,
          $$CachedCategoriesTableFilterComposer,
          $$CachedCategoriesTableOrderingComposer,
          $$CachedCategoriesTableAnnotationComposer,
          $$CachedCategoriesTableCreateCompanionBuilder,
          $$CachedCategoriesTableUpdateCompanionBuilder,
          (CategoryRow, $$CachedCategoriesTableReferences),
          CategoryRow,
          PrefetchHooks Function({bool businessId})
        > {
  $$CachedCategoriesTableTableManager(
    _$AppDatabase db,
    $CachedCategoriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedCategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedCategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedCategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> businessId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> sort = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<bool> stale = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedCategoriesCompanion(
                id: id,
                businessId: businessId,
                name: name,
                sort: sort,
                archived: archived,
                version: version,
                stale: stale,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String businessId,
                required String name,
                Value<int> sort = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                required int version,
                Value<bool> stale = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedCategoriesCompanion.insert(
                id: id,
                businessId: businessId,
                name: name,
                sort: sort,
                archived: archived,
                version: version,
                stale: stale,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$CachedCategoriesTableReferences(db, table, e),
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
                                    $$CachedCategoriesTableReferences
                                        ._businessIdTable(db),
                                referencedColumn:
                                    $$CachedCategoriesTableReferences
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

typedef $$CachedCategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedCategoriesTable,
      CategoryRow,
      $$CachedCategoriesTableFilterComposer,
      $$CachedCategoriesTableOrderingComposer,
      $$CachedCategoriesTableAnnotationComposer,
      $$CachedCategoriesTableCreateCompanionBuilder,
      $$CachedCategoriesTableUpdateCompanionBuilder,
      (CategoryRow, $$CachedCategoriesTableReferences),
      CategoryRow,
      PrefetchHooks Function({bool businessId})
    >;
typedef $$CachedProductsTableCreateCompanionBuilder =
    CachedProductsCompanion Function({
      required String id,
      required String businessId,
      required String name,
      required String nameNorm,
      Value<String?> categoryId,
      Value<String?> code,
      Value<bool> taxExempt,
      Value<bool> archived,
      required int version,
      Value<bool> stale,
      Value<int> rowid,
    });
typedef $$CachedProductsTableUpdateCompanionBuilder =
    CachedProductsCompanion Function({
      Value<String> id,
      Value<String> businessId,
      Value<String> name,
      Value<String> nameNorm,
      Value<String?> categoryId,
      Value<String?> code,
      Value<bool> taxExempt,
      Value<bool> archived,
      Value<int> version,
      Value<bool> stale,
      Value<int> rowid,
    });

final class $$CachedProductsTableReferences
    extends BaseReferences<_$AppDatabase, $CachedProductsTable, ProductRow> {
  $$CachedProductsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CachedBusinessesTable _businessIdTable(_$AppDatabase db) =>
      db.cachedBusinesses.createAlias(
        $_aliasNameGenerator(
          db.cachedProducts.businessId,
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

  static MultiTypedResultKey<$CachedProductUnitsTable, List<ProductUnitRow>>
  _cachedProductUnitsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.cachedProductUnits,
        aliasName: $_aliasNameGenerator(
          db.cachedProducts.id,
          db.cachedProductUnits.productId,
        ),
      );

  $$CachedProductUnitsTableProcessedTableManager get cachedProductUnitsRefs {
    final manager = $$CachedProductUnitsTableTableManager(
      $_db,
      $_db.cachedProductUnits,
    ).filter((f) => f.productId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _cachedProductUnitsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CachedProductsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedProductsTable> {
  $$CachedProductsTableFilterComposer({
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

  ColumnFilters<String> get nameNorm => $composableBuilder(
    column: $table.nameNorm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get taxExempt => $composableBuilder(
    column: $table.taxExempt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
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

  Expression<bool> cachedProductUnitsRefs(
    Expression<bool> Function($$CachedProductUnitsTableFilterComposer f) f,
  ) {
    final $$CachedProductUnitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cachedProductUnits,
      getReferencedColumn: (t) => t.productId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CachedProductUnitsTableFilterComposer(
            $db: $db,
            $table: $db.cachedProductUnits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CachedProductsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedProductsTable> {
  $$CachedProductsTableOrderingComposer({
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

  ColumnOrderings<String> get nameNorm => $composableBuilder(
    column: $table.nameNorm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get taxExempt => $composableBuilder(
    column: $table.taxExempt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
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

class $$CachedProductsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedProductsTable> {
  $$CachedProductsTableAnnotationComposer({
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

  GeneratedColumn<String> get nameNorm =>
      $composableBuilder(column: $table.nameNorm, builder: (column) => column);

  GeneratedColumn<String> get categoryId => $composableBuilder(
    column: $table.categoryId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<bool> get taxExempt =>
      $composableBuilder(column: $table.taxExempt, builder: (column) => column);

  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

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

  Expression<T> cachedProductUnitsRefs<T extends Object>(
    Expression<T> Function($$CachedProductUnitsTableAnnotationComposer a) f,
  ) {
    final $$CachedProductUnitsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.cachedProductUnits,
          getReferencedColumn: (t) => t.productId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CachedProductUnitsTableAnnotationComposer(
                $db: $db,
                $table: $db.cachedProductUnits,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$CachedProductsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedProductsTable,
          ProductRow,
          $$CachedProductsTableFilterComposer,
          $$CachedProductsTableOrderingComposer,
          $$CachedProductsTableAnnotationComposer,
          $$CachedProductsTableCreateCompanionBuilder,
          $$CachedProductsTableUpdateCompanionBuilder,
          (ProductRow, $$CachedProductsTableReferences),
          ProductRow,
          PrefetchHooks Function({bool businessId, bool cachedProductUnitsRefs})
        > {
  $$CachedProductsTableTableManager(
    _$AppDatabase db,
    $CachedProductsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedProductsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedProductsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedProductsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> businessId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> nameNorm = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                Value<String?> code = const Value.absent(),
                Value<bool> taxExempt = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<bool> stale = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedProductsCompanion(
                id: id,
                businessId: businessId,
                name: name,
                nameNorm: nameNorm,
                categoryId: categoryId,
                code: code,
                taxExempt: taxExempt,
                archived: archived,
                version: version,
                stale: stale,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String businessId,
                required String name,
                required String nameNorm,
                Value<String?> categoryId = const Value.absent(),
                Value<String?> code = const Value.absent(),
                Value<bool> taxExempt = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                required int version,
                Value<bool> stale = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedProductsCompanion.insert(
                id: id,
                businessId: businessId,
                name: name,
                nameNorm: nameNorm,
                categoryId: categoryId,
                code: code,
                taxExempt: taxExempt,
                archived: archived,
                version: version,
                stale: stale,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$CachedProductsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({businessId = false, cachedProductUnitsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (cachedProductUnitsRefs) db.cachedProductUnits,
                  ],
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
                                        $$CachedProductsTableReferences
                                            ._businessIdTable(db),
                                    referencedColumn:
                                        $$CachedProductsTableReferences
                                            ._businessIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (cachedProductUnitsRefs)
                        await $_getPrefetchedData<
                          ProductRow,
                          $CachedProductsTable,
                          ProductUnitRow
                        >(
                          currentTable: table,
                          referencedTable: $$CachedProductsTableReferences
                              ._cachedProductUnitsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CachedProductsTableReferences(
                                db,
                                table,
                                p0,
                              ).cachedProductUnitsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.productId == item.id,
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

typedef $$CachedProductsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedProductsTable,
      ProductRow,
      $$CachedProductsTableFilterComposer,
      $$CachedProductsTableOrderingComposer,
      $$CachedProductsTableAnnotationComposer,
      $$CachedProductsTableCreateCompanionBuilder,
      $$CachedProductsTableUpdateCompanionBuilder,
      (ProductRow, $$CachedProductsTableReferences),
      ProductRow,
      PrefetchHooks Function({bool businessId, bool cachedProductUnitsRefs})
    >;
typedef $$CachedProductUnitsTableCreateCompanionBuilder =
    CachedProductUnitsCompanion Function({
      required String id,
      required String businessId,
      required String productId,
      Value<String?> unitKey,
      Value<String?> name,
      required int factorMilli,
      required bool isBase,
      Value<int> sort,
      Value<bool> archived,
      Value<int> rowid,
    });
typedef $$CachedProductUnitsTableUpdateCompanionBuilder =
    CachedProductUnitsCompanion Function({
      Value<String> id,
      Value<String> businessId,
      Value<String> productId,
      Value<String?> unitKey,
      Value<String?> name,
      Value<int> factorMilli,
      Value<bool> isBase,
      Value<int> sort,
      Value<bool> archived,
      Value<int> rowid,
    });

final class $$CachedProductUnitsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $CachedProductUnitsTable,
          ProductUnitRow
        > {
  $$CachedProductUnitsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CachedBusinessesTable _businessIdTable(_$AppDatabase db) =>
      db.cachedBusinesses.createAlias(
        $_aliasNameGenerator(
          db.cachedProductUnits.businessId,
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

  static $CachedProductsTable _productIdTable(_$AppDatabase db) =>
      db.cachedProducts.createAlias(
        $_aliasNameGenerator(
          db.cachedProductUnits.productId,
          db.cachedProducts.id,
        ),
      );

  $$CachedProductsTableProcessedTableManager get productId {
    final $_column = $_itemColumn<String>('product_id')!;

    final manager = $$CachedProductsTableTableManager(
      $_db,
      $_db.cachedProducts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CachedProductUnitsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedProductUnitsTable> {
  $$CachedProductUnitsTableFilterComposer({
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

  ColumnFilters<String> get unitKey => $composableBuilder(
    column: $table.unitKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get factorMilli => $composableBuilder(
    column: $table.factorMilli,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isBase => $composableBuilder(
    column: $table.isBase,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get archived => $composableBuilder(
    column: $table.archived,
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

  $$CachedProductsTableFilterComposer get productId {
    final $$CachedProductsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.cachedProducts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CachedProductsTableFilterComposer(
            $db: $db,
            $table: $db.cachedProducts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CachedProductUnitsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedProductUnitsTable> {
  $$CachedProductUnitsTableOrderingComposer({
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

  ColumnOrderings<String> get unitKey => $composableBuilder(
    column: $table.unitKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get factorMilli => $composableBuilder(
    column: $table.factorMilli,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isBase => $composableBuilder(
    column: $table.isBase,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get archived => $composableBuilder(
    column: $table.archived,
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

  $$CachedProductsTableOrderingComposer get productId {
    final $$CachedProductsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.cachedProducts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CachedProductsTableOrderingComposer(
            $db: $db,
            $table: $db.cachedProducts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CachedProductUnitsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedProductUnitsTable> {
  $$CachedProductUnitsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get unitKey =>
      $composableBuilder(column: $table.unitKey, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get factorMilli => $composableBuilder(
    column: $table.factorMilli,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isBase =>
      $composableBuilder(column: $table.isBase, builder: (column) => column);

  GeneratedColumn<int> get sort =>
      $composableBuilder(column: $table.sort, builder: (column) => column);

  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);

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

  $$CachedProductsTableAnnotationComposer get productId {
    final $$CachedProductsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.cachedProducts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CachedProductsTableAnnotationComposer(
            $db: $db,
            $table: $db.cachedProducts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CachedProductUnitsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedProductUnitsTable,
          ProductUnitRow,
          $$CachedProductUnitsTableFilterComposer,
          $$CachedProductUnitsTableOrderingComposer,
          $$CachedProductUnitsTableAnnotationComposer,
          $$CachedProductUnitsTableCreateCompanionBuilder,
          $$CachedProductUnitsTableUpdateCompanionBuilder,
          (ProductUnitRow, $$CachedProductUnitsTableReferences),
          ProductUnitRow,
          PrefetchHooks Function({bool businessId, bool productId})
        > {
  $$CachedProductUnitsTableTableManager(
    _$AppDatabase db,
    $CachedProductUnitsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedProductUnitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedProductUnitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedProductUnitsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> businessId = const Value.absent(),
                Value<String> productId = const Value.absent(),
                Value<String?> unitKey = const Value.absent(),
                Value<String?> name = const Value.absent(),
                Value<int> factorMilli = const Value.absent(),
                Value<bool> isBase = const Value.absent(),
                Value<int> sort = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedProductUnitsCompanion(
                id: id,
                businessId: businessId,
                productId: productId,
                unitKey: unitKey,
                name: name,
                factorMilli: factorMilli,
                isBase: isBase,
                sort: sort,
                archived: archived,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String businessId,
                required String productId,
                Value<String?> unitKey = const Value.absent(),
                Value<String?> name = const Value.absent(),
                required int factorMilli,
                required bool isBase,
                Value<int> sort = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedProductUnitsCompanion.insert(
                id: id,
                businessId: businessId,
                productId: productId,
                unitKey: unitKey,
                name: name,
                factorMilli: factorMilli,
                isBase: isBase,
                sort: sort,
                archived: archived,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$CachedProductUnitsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({businessId = false, productId = false}) {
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
                                    $$CachedProductUnitsTableReferences
                                        ._businessIdTable(db),
                                referencedColumn:
                                    $$CachedProductUnitsTableReferences
                                        ._businessIdTable(db)
                                        .id,
                              )
                              as T;
                    }
                    if (productId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.productId,
                                referencedTable:
                                    $$CachedProductUnitsTableReferences
                                        ._productIdTable(db),
                                referencedColumn:
                                    $$CachedProductUnitsTableReferences
                                        ._productIdTable(db)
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

typedef $$CachedProductUnitsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedProductUnitsTable,
      ProductUnitRow,
      $$CachedProductUnitsTableFilterComposer,
      $$CachedProductUnitsTableOrderingComposer,
      $$CachedProductUnitsTableAnnotationComposer,
      $$CachedProductUnitsTableCreateCompanionBuilder,
      $$CachedProductUnitsTableUpdateCompanionBuilder,
      (ProductUnitRow, $$CachedProductUnitsTableReferences),
      ProductUnitRow,
      PrefetchHooks Function({bool businessId, bool productId})
    >;
typedef $$CachedPriceLevelsTableCreateCompanionBuilder =
    CachedPriceLevelsCompanion Function({
      required String id,
      required String businessId,
      Value<String?> levelKey,
      Value<String?> name,
      Value<int> sort,
      Value<bool> archived,
      required int version,
      Value<bool> stale,
      Value<int> rowid,
    });
typedef $$CachedPriceLevelsTableUpdateCompanionBuilder =
    CachedPriceLevelsCompanion Function({
      Value<String> id,
      Value<String> businessId,
      Value<String?> levelKey,
      Value<String?> name,
      Value<int> sort,
      Value<bool> archived,
      Value<int> version,
      Value<bool> stale,
      Value<int> rowid,
    });

final class $$CachedPriceLevelsTableReferences
    extends
        BaseReferences<_$AppDatabase, $CachedPriceLevelsTable, PriceLevelRow> {
  $$CachedPriceLevelsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CachedBusinessesTable _businessIdTable(_$AppDatabase db) =>
      db.cachedBusinesses.createAlias(
        $_aliasNameGenerator(
          db.cachedPriceLevels.businessId,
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

class $$CachedPriceLevelsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedPriceLevelsTable> {
  $$CachedPriceLevelsTableFilterComposer({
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

  ColumnFilters<String> get levelKey => $composableBuilder(
    column: $table.levelKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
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

class $$CachedPriceLevelsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedPriceLevelsTable> {
  $$CachedPriceLevelsTableOrderingComposer({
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

  ColumnOrderings<String> get levelKey => $composableBuilder(
    column: $table.levelKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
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

class $$CachedPriceLevelsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedPriceLevelsTable> {
  $$CachedPriceLevelsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get levelKey =>
      $composableBuilder(column: $table.levelKey, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get sort =>
      $composableBuilder(column: $table.sort, builder: (column) => column);

  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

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

class $$CachedPriceLevelsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedPriceLevelsTable,
          PriceLevelRow,
          $$CachedPriceLevelsTableFilterComposer,
          $$CachedPriceLevelsTableOrderingComposer,
          $$CachedPriceLevelsTableAnnotationComposer,
          $$CachedPriceLevelsTableCreateCompanionBuilder,
          $$CachedPriceLevelsTableUpdateCompanionBuilder,
          (PriceLevelRow, $$CachedPriceLevelsTableReferences),
          PriceLevelRow,
          PrefetchHooks Function({bool businessId})
        > {
  $$CachedPriceLevelsTableTableManager(
    _$AppDatabase db,
    $CachedPriceLevelsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedPriceLevelsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedPriceLevelsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedPriceLevelsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> businessId = const Value.absent(),
                Value<String?> levelKey = const Value.absent(),
                Value<String?> name = const Value.absent(),
                Value<int> sort = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<bool> stale = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedPriceLevelsCompanion(
                id: id,
                businessId: businessId,
                levelKey: levelKey,
                name: name,
                sort: sort,
                archived: archived,
                version: version,
                stale: stale,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String businessId,
                Value<String?> levelKey = const Value.absent(),
                Value<String?> name = const Value.absent(),
                Value<int> sort = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                required int version,
                Value<bool> stale = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedPriceLevelsCompanion.insert(
                id: id,
                businessId: businessId,
                levelKey: levelKey,
                name: name,
                sort: sort,
                archived: archived,
                version: version,
                stale: stale,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$CachedPriceLevelsTableReferences(db, table, e),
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
                                    $$CachedPriceLevelsTableReferences
                                        ._businessIdTable(db),
                                referencedColumn:
                                    $$CachedPriceLevelsTableReferences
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

typedef $$CachedPriceLevelsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedPriceLevelsTable,
      PriceLevelRow,
      $$CachedPriceLevelsTableFilterComposer,
      $$CachedPriceLevelsTableOrderingComposer,
      $$CachedPriceLevelsTableAnnotationComposer,
      $$CachedPriceLevelsTableCreateCompanionBuilder,
      $$CachedPriceLevelsTableUpdateCompanionBuilder,
      (PriceLevelRow, $$CachedPriceLevelsTableReferences),
      PriceLevelRow,
      PrefetchHooks Function({bool businessId})
    >;
typedef $$CachedPricesTableCreateCompanionBuilder =
    CachedPricesCompanion Function({
      required String id,
      required String businessId,
      required String productUnitId,
      required String priceLevelId,
      Value<String?> locationId,
      Value<int?> priceSantim,
      required int version,
      Value<bool> stale,
      Value<int> rowid,
    });
typedef $$CachedPricesTableUpdateCompanionBuilder =
    CachedPricesCompanion Function({
      Value<String> id,
      Value<String> businessId,
      Value<String> productUnitId,
      Value<String> priceLevelId,
      Value<String?> locationId,
      Value<int?> priceSantim,
      Value<int> version,
      Value<bool> stale,
      Value<int> rowid,
    });

final class $$CachedPricesTableReferences
    extends BaseReferences<_$AppDatabase, $CachedPricesTable, PriceRow> {
  $$CachedPricesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CachedBusinessesTable _businessIdTable(_$AppDatabase db) =>
      db.cachedBusinesses.createAlias(
        $_aliasNameGenerator(
          db.cachedPrices.businessId,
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

class $$CachedPricesTableFilterComposer
    extends Composer<_$AppDatabase, $CachedPricesTable> {
  $$CachedPricesTableFilterComposer({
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

  ColumnFilters<String> get productUnitId => $composableBuilder(
    column: $table.productUnitId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get priceLevelId => $composableBuilder(
    column: $table.priceLevelId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priceSantim => $composableBuilder(
    column: $table.priceSantim,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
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

class $$CachedPricesTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedPricesTable> {
  $$CachedPricesTableOrderingComposer({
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

  ColumnOrderings<String> get productUnitId => $composableBuilder(
    column: $table.productUnitId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priceLevelId => $composableBuilder(
    column: $table.priceLevelId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priceSantim => $composableBuilder(
    column: $table.priceSantim,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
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

class $$CachedPricesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedPricesTable> {
  $$CachedPricesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get productUnitId => $composableBuilder(
    column: $table.productUnitId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get priceLevelId => $composableBuilder(
    column: $table.priceLevelId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get priceSantim => $composableBuilder(
    column: $table.priceSantim,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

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

class $$CachedPricesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedPricesTable,
          PriceRow,
          $$CachedPricesTableFilterComposer,
          $$CachedPricesTableOrderingComposer,
          $$CachedPricesTableAnnotationComposer,
          $$CachedPricesTableCreateCompanionBuilder,
          $$CachedPricesTableUpdateCompanionBuilder,
          (PriceRow, $$CachedPricesTableReferences),
          PriceRow,
          PrefetchHooks Function({bool businessId})
        > {
  $$CachedPricesTableTableManager(_$AppDatabase db, $CachedPricesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedPricesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedPricesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedPricesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> businessId = const Value.absent(),
                Value<String> productUnitId = const Value.absent(),
                Value<String> priceLevelId = const Value.absent(),
                Value<String?> locationId = const Value.absent(),
                Value<int?> priceSantim = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<bool> stale = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedPricesCompanion(
                id: id,
                businessId: businessId,
                productUnitId: productUnitId,
                priceLevelId: priceLevelId,
                locationId: locationId,
                priceSantim: priceSantim,
                version: version,
                stale: stale,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String businessId,
                required String productUnitId,
                required String priceLevelId,
                Value<String?> locationId = const Value.absent(),
                Value<int?> priceSantim = const Value.absent(),
                required int version,
                Value<bool> stale = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedPricesCompanion.insert(
                id: id,
                businessId: businessId,
                productUnitId: productUnitId,
                priceLevelId: priceLevelId,
                locationId: locationId,
                priceSantim: priceSantim,
                version: version,
                stale: stale,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$CachedPricesTableReferences(db, table, e),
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
                                referencedTable: $$CachedPricesTableReferences
                                    ._businessIdTable(db),
                                referencedColumn: $$CachedPricesTableReferences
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

typedef $$CachedPricesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedPricesTable,
      PriceRow,
      $$CachedPricesTableFilterComposer,
      $$CachedPricesTableOrderingComposer,
      $$CachedPricesTableAnnotationComposer,
      $$CachedPricesTableCreateCompanionBuilder,
      $$CachedPricesTableUpdateCompanionBuilder,
      (PriceRow, $$CachedPricesTableReferences),
      PriceRow,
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
  $$CachedCategoriesTableTableManager get cachedCategories =>
      $$CachedCategoriesTableTableManager(_db, _db.cachedCategories);
  $$CachedProductsTableTableManager get cachedProducts =>
      $$CachedProductsTableTableManager(_db, _db.cachedProducts);
  $$CachedProductUnitsTableTableManager get cachedProductUnits =>
      $$CachedProductUnitsTableTableManager(_db, _db.cachedProductUnits);
  $$CachedPriceLevelsTableTableManager get cachedPriceLevels =>
      $$CachedPriceLevelsTableTableManager(_db, _db.cachedPriceLevels);
  $$CachedPricesTableTableManager get cachedPrices =>
      $$CachedPricesTableTableManager(_db, _db.cachedPrices);
}
