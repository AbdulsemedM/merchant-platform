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
  static const VerificationMeta _cityMeta = const VerificationMeta('city');
  @override
  late final GeneratedColumn<String> city = GeneratedColumn<String>(
    'city',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _addressMeta = const VerificationMeta(
    'address',
  );
  @override
  late final GeneratedColumn<String> address = GeneratedColumn<String>(
    'address',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tinMeta = const VerificationMeta('tin');
  @override
  late final GeneratedColumn<String> tin = GeneratedColumn<String>(
    'tin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    city,
    address,
    tin,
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
    if (data.containsKey('city')) {
      context.handle(
        _cityMeta,
        city.isAcceptableOrUnknown(data['city']!, _cityMeta),
      );
    }
    if (data.containsKey('address')) {
      context.handle(
        _addressMeta,
        address.isAcceptableOrUnknown(data['address']!, _addressMeta),
      );
    }
    if (data.containsKey('tin')) {
      context.handle(
        _tinMeta,
        tin.isAcceptableOrUnknown(data['tin']!, _tinMeta),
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
      city: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}city'],
      ),
      address: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address'],
      ),
      tin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tin'],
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

  /// Locations may have their own prices (schema 4, slice 3 spec §4.5).
  final bool pricesPerLocation;

  /// The business's sales tax, if any: its name, its rate in basis points
  /// (15% = 1500), and whether prices include it (schema 4, §4.11).
  final String? taxName;
  final int? taxRateBp;
  final bool taxIncluded;

  /// On receipts when set (schema 7, slice 5 spec §3.4).
  final String? city;
  final String? address;
  final String? tin;
  const BusinessRow({
    required this.id,
    required this.name,
    this.phone,
    required this.pricesPerLocation,
    this.taxName,
    this.taxRateBp,
    required this.taxIncluded,
    this.city,
    this.address,
    this.tin,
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
    if (!nullToAbsent || city != null) {
      map['city'] = Variable<String>(city);
    }
    if (!nullToAbsent || address != null) {
      map['address'] = Variable<String>(address);
    }
    if (!nullToAbsent || tin != null) {
      map['tin'] = Variable<String>(tin);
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
      pricesPerLocation: Value(pricesPerLocation),
      taxName: taxName == null && nullToAbsent
          ? const Value.absent()
          : Value(taxName),
      taxRateBp: taxRateBp == null && nullToAbsent
          ? const Value.absent()
          : Value(taxRateBp),
      taxIncluded: Value(taxIncluded),
      city: city == null && nullToAbsent ? const Value.absent() : Value(city),
      address: address == null && nullToAbsent
          ? const Value.absent()
          : Value(address),
      tin: tin == null && nullToAbsent ? const Value.absent() : Value(tin),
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
      city: serializer.fromJson<String?>(json['city']),
      address: serializer.fromJson<String?>(json['address']),
      tin: serializer.fromJson<String?>(json['tin']),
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
      'city': serializer.toJson<String?>(city),
      'address': serializer.toJson<String?>(address),
      'tin': serializer.toJson<String?>(tin),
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
    Value<String?> city = const Value.absent(),
    Value<String?> address = const Value.absent(),
    Value<String?> tin = const Value.absent(),
  }) => BusinessRow(
    id: id ?? this.id,
    name: name ?? this.name,
    phone: phone.present ? phone.value : this.phone,
    pricesPerLocation: pricesPerLocation ?? this.pricesPerLocation,
    taxName: taxName.present ? taxName.value : this.taxName,
    taxRateBp: taxRateBp.present ? taxRateBp.value : this.taxRateBp,
    taxIncluded: taxIncluded ?? this.taxIncluded,
    city: city.present ? city.value : this.city,
    address: address.present ? address.value : this.address,
    tin: tin.present ? tin.value : this.tin,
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
      city: data.city.present ? data.city.value : this.city,
      address: data.address.present ? data.address.value : this.address,
      tin: data.tin.present ? data.tin.value : this.tin,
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
          ..write('taxIncluded: $taxIncluded, ')
          ..write('city: $city, ')
          ..write('address: $address, ')
          ..write('tin: $tin')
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
    city,
    address,
    tin,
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
          other.taxIncluded == this.taxIncluded &&
          other.city == this.city &&
          other.address == this.address &&
          other.tin == this.tin);
}

class CachedBusinessesCompanion extends UpdateCompanion<BusinessRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> phone;
  final Value<bool> pricesPerLocation;
  final Value<String?> taxName;
  final Value<int?> taxRateBp;
  final Value<bool> taxIncluded;
  final Value<String?> city;
  final Value<String?> address;
  final Value<String?> tin;
  final Value<int> rowid;
  const CachedBusinessesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.phone = const Value.absent(),
    this.pricesPerLocation = const Value.absent(),
    this.taxName = const Value.absent(),
    this.taxRateBp = const Value.absent(),
    this.taxIncluded = const Value.absent(),
    this.city = const Value.absent(),
    this.address = const Value.absent(),
    this.tin = const Value.absent(),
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
    this.city = const Value.absent(),
    this.address = const Value.absent(),
    this.tin = const Value.absent(),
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
    Expression<String>? city,
    Expression<String>? address,
    Expression<String>? tin,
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
      if (city != null) 'city': city,
      if (address != null) 'address': address,
      if (tin != null) 'tin': tin,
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
    Value<String?>? city,
    Value<String?>? address,
    Value<String?>? tin,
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
      city: city ?? this.city,
      address: address ?? this.address,
      tin: tin ?? this.tin,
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
    if (city.present) {
      map['city'] = Variable<String>(city.value);
    }
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    if (tin.present) {
      map['tin'] = Variable<String>(tin.value);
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
          ..write('city: $city, ')
          ..write('address: $address, ')
          ..write('tin: $tin, ')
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
  static const VerificationMeta _lowStockMilliMeta = const VerificationMeta(
    'lowStockMilli',
  );
  @override
  late final GeneratedColumn<int> lowStockMilli = GeneratedColumn<int>(
    'low_stock_milli',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
    lowStockMilli,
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
    if (data.containsKey('low_stock_milli')) {
      context.handle(
        _lowStockMilliMeta,
        lowStockMilli.isAcceptableOrUnknown(
          data['low_stock_milli']!,
          _lowStockMilliMeta,
        ),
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
      lowStockMilli: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}low_stock_milli'],
      ),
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

  /// Low stock at or below this, in thousandths of the base unit (schema 5, slice 4 §3.4).
  final int? lowStockMilli;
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
    this.lowStockMilli,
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
    if (!nullToAbsent || lowStockMilli != null) {
      map['low_stock_milli'] = Variable<int>(lowStockMilli);
    }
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
      lowStockMilli: lowStockMilli == null && nullToAbsent
          ? const Value.absent()
          : Value(lowStockMilli),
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
      lowStockMilli: serializer.fromJson<int?>(json['lowStockMilli']),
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
      'lowStockMilli': serializer.toJson<int?>(lowStockMilli),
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
    Value<int?> lowStockMilli = const Value.absent(),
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
    lowStockMilli: lowStockMilli.present
        ? lowStockMilli.value
        : this.lowStockMilli,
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
      lowStockMilli: data.lowStockMilli.present
          ? data.lowStockMilli.value
          : this.lowStockMilli,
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
          ..write('stale: $stale, ')
          ..write('lowStockMilli: $lowStockMilli')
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
    lowStockMilli,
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
          other.stale == this.stale &&
          other.lowStockMilli == this.lowStockMilli);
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
  final Value<int?> lowStockMilli;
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
    this.lowStockMilli = const Value.absent(),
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
    this.lowStockMilli = const Value.absent(),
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
    Expression<int>? lowStockMilli,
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
      if (lowStockMilli != null) 'low_stock_milli': lowStockMilli,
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
    Value<int?>? lowStockMilli,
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
      lowStockMilli: lowStockMilli ?? this.lowStockMilli,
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
    if (lowStockMilli.present) {
      map['low_stock_milli'] = Variable<int>(lowStockMilli.value);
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
          ..write('lowStockMilli: $lowStockMilli, ')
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

class $CachedStockBalancesTable extends CachedStockBalances
    with TableInfo<$CachedStockBalancesTable, StockBalanceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedStockBalancesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _locationIdMeta = const VerificationMeta(
    'locationId',
  );
  @override
  late final GeneratedColumn<String> locationId = GeneratedColumn<String>(
    'location_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  );
  static const VerificationMeta _quantityMilliMeta = const VerificationMeta(
    'quantityMilli',
  );
  @override
  late final GeneratedColumn<int> quantityMilli = GeneratedColumn<int>(
    'quantity_milli',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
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
    businessId,
    locationId,
    productId,
    quantityMilli,
    version,
    stale,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_stock_balances';
  @override
  VerificationContext validateIntegrity(
    Insertable<StockBalanceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('business_id')) {
      context.handle(
        _businessIdMeta,
        businessId.isAcceptableOrUnknown(data['business_id']!, _businessIdMeta),
      );
    } else if (isInserting) {
      context.missing(_businessIdMeta);
    }
    if (data.containsKey('location_id')) {
      context.handle(
        _locationIdMeta,
        locationId.isAcceptableOrUnknown(data['location_id']!, _locationIdMeta),
      );
    } else if (isInserting) {
      context.missing(_locationIdMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('quantity_milli')) {
      context.handle(
        _quantityMilliMeta,
        quantityMilli.isAcceptableOrUnknown(
          data['quantity_milli']!,
          _quantityMilliMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_quantityMilliMeta);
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
  Set<GeneratedColumn> get $primaryKey => {locationId, productId};
  @override
  StockBalanceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StockBalanceRow(
      businessId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}business_id'],
      )!,
      locationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location_id'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      )!,
      quantityMilli: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity_milli'],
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
  $CachedStockBalancesTable createAlias(String alias) {
    return $CachedStockBalancesTable(attachedDatabase, alias);
  }
}

class StockBalanceRow extends DataClass implements Insertable<StockBalanceRow> {
  final String businessId;
  final String locationId;
  final String productId;

  /// Thousandths of the base unit; may be below zero (D-021).
  final int quantityMilli;
  final int version;
  final bool stale;
  const StockBalanceRow({
    required this.businessId,
    required this.locationId,
    required this.productId,
    required this.quantityMilli,
    required this.version,
    required this.stale,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['business_id'] = Variable<String>(businessId);
    map['location_id'] = Variable<String>(locationId);
    map['product_id'] = Variable<String>(productId);
    map['quantity_milli'] = Variable<int>(quantityMilli);
    map['version'] = Variable<int>(version);
    map['stale'] = Variable<bool>(stale);
    return map;
  }

  CachedStockBalancesCompanion toCompanion(bool nullToAbsent) {
    return CachedStockBalancesCompanion(
      businessId: Value(businessId),
      locationId: Value(locationId),
      productId: Value(productId),
      quantityMilli: Value(quantityMilli),
      version: Value(version),
      stale: Value(stale),
    );
  }

  factory StockBalanceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StockBalanceRow(
      businessId: serializer.fromJson<String>(json['businessId']),
      locationId: serializer.fromJson<String>(json['locationId']),
      productId: serializer.fromJson<String>(json['productId']),
      quantityMilli: serializer.fromJson<int>(json['quantityMilli']),
      version: serializer.fromJson<int>(json['version']),
      stale: serializer.fromJson<bool>(json['stale']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'businessId': serializer.toJson<String>(businessId),
      'locationId': serializer.toJson<String>(locationId),
      'productId': serializer.toJson<String>(productId),
      'quantityMilli': serializer.toJson<int>(quantityMilli),
      'version': serializer.toJson<int>(version),
      'stale': serializer.toJson<bool>(stale),
    };
  }

  StockBalanceRow copyWith({
    String? businessId,
    String? locationId,
    String? productId,
    int? quantityMilli,
    int? version,
    bool? stale,
  }) => StockBalanceRow(
    businessId: businessId ?? this.businessId,
    locationId: locationId ?? this.locationId,
    productId: productId ?? this.productId,
    quantityMilli: quantityMilli ?? this.quantityMilli,
    version: version ?? this.version,
    stale: stale ?? this.stale,
  );
  StockBalanceRow copyWithCompanion(CachedStockBalancesCompanion data) {
    return StockBalanceRow(
      businessId: data.businessId.present
          ? data.businessId.value
          : this.businessId,
      locationId: data.locationId.present
          ? data.locationId.value
          : this.locationId,
      productId: data.productId.present ? data.productId.value : this.productId,
      quantityMilli: data.quantityMilli.present
          ? data.quantityMilli.value
          : this.quantityMilli,
      version: data.version.present ? data.version.value : this.version,
      stale: data.stale.present ? data.stale.value : this.stale,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StockBalanceRow(')
          ..write('businessId: $businessId, ')
          ..write('locationId: $locationId, ')
          ..write('productId: $productId, ')
          ..write('quantityMilli: $quantityMilli, ')
          ..write('version: $version, ')
          ..write('stale: $stale')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    businessId,
    locationId,
    productId,
    quantityMilli,
    version,
    stale,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StockBalanceRow &&
          other.businessId == this.businessId &&
          other.locationId == this.locationId &&
          other.productId == this.productId &&
          other.quantityMilli == this.quantityMilli &&
          other.version == this.version &&
          other.stale == this.stale);
}

class CachedStockBalancesCompanion extends UpdateCompanion<StockBalanceRow> {
  final Value<String> businessId;
  final Value<String> locationId;
  final Value<String> productId;
  final Value<int> quantityMilli;
  final Value<int> version;
  final Value<bool> stale;
  final Value<int> rowid;
  const CachedStockBalancesCompanion({
    this.businessId = const Value.absent(),
    this.locationId = const Value.absent(),
    this.productId = const Value.absent(),
    this.quantityMilli = const Value.absent(),
    this.version = const Value.absent(),
    this.stale = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedStockBalancesCompanion.insert({
    required String businessId,
    required String locationId,
    required String productId,
    required int quantityMilli,
    required int version,
    this.stale = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : businessId = Value(businessId),
       locationId = Value(locationId),
       productId = Value(productId),
       quantityMilli = Value(quantityMilli),
       version = Value(version);
  static Insertable<StockBalanceRow> custom({
    Expression<String>? businessId,
    Expression<String>? locationId,
    Expression<String>? productId,
    Expression<int>? quantityMilli,
    Expression<int>? version,
    Expression<bool>? stale,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (businessId != null) 'business_id': businessId,
      if (locationId != null) 'location_id': locationId,
      if (productId != null) 'product_id': productId,
      if (quantityMilli != null) 'quantity_milli': quantityMilli,
      if (version != null) 'version': version,
      if (stale != null) 'stale': stale,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedStockBalancesCompanion copyWith({
    Value<String>? businessId,
    Value<String>? locationId,
    Value<String>? productId,
    Value<int>? quantityMilli,
    Value<int>? version,
    Value<bool>? stale,
    Value<int>? rowid,
  }) {
    return CachedStockBalancesCompanion(
      businessId: businessId ?? this.businessId,
      locationId: locationId ?? this.locationId,
      productId: productId ?? this.productId,
      quantityMilli: quantityMilli ?? this.quantityMilli,
      version: version ?? this.version,
      stale: stale ?? this.stale,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (locationId.present) {
      map['location_id'] = Variable<String>(locationId.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (quantityMilli.present) {
      map['quantity_milli'] = Variable<int>(quantityMilli.value);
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
    return (StringBuffer('CachedStockBalancesCompanion(')
          ..write('businessId: $businessId, ')
          ..write('locationId: $locationId, ')
          ..write('productId: $productId, ')
          ..write('quantityMilli: $quantityMilli, ')
          ..write('version: $version, ')
          ..write('stale: $stale, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StockMovementsTable extends StockMovements
    with TableInfo<$StockMovementsTable, StockMovementRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StockMovementsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _locationIdMeta = const VerificationMeta(
    'locationId',
  );
  @override
  late final GeneratedColumn<String> locationId = GeneratedColumn<String>(
    'location_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _quantityMilliMeta = const VerificationMeta(
    'quantityMilli',
  );
  @override
  late final GeneratedColumn<int> quantityMilli = GeneratedColumn<int>(
    'quantity_milli',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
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
  static const VerificationMeta _enteredMilliMeta = const VerificationMeta(
    'enteredMilli',
  );
  @override
  late final GeneratedColumn<int> enteredMilli = GeneratedColumn<int>(
    'entered_milli',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitCostSantimMeta = const VerificationMeta(
    'unitCostSantim',
  );
  @override
  late final GeneratedColumn<int> unitCostSantim = GeneratedColumn<int>(
    'unit_cost_santim',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _countIdMeta = const VerificationMeta(
    'countId',
  );
  @override
  late final GeneratedColumn<String> countId = GeneratedColumn<String>(
    'count_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _actorUserIdMeta = const VerificationMeta(
    'actorUserId',
  );
  @override
  late final GeneratedColumn<String> actorUserId = GeneratedColumn<String>(
    'actor_user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  @override
  late final GeneratedColumn<DateTime> occurredAt = GeneratedColumn<DateTime>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _balanceVersionMeta = const VerificationMeta(
    'balanceVersion',
  );
  @override
  late final GeneratedColumn<int> balanceVersion = GeneratedColumn<int>(
    'balance_version',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    businessId,
    locationId,
    productId,
    kind,
    reason,
    quantityMilli,
    productUnitId,
    factorMilli,
    enteredMilli,
    unitCostSantim,
    note,
    countId,
    actorUserId,
    occurredAt,
    status,
    balanceVersion,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stock_movements';
  @override
  VerificationContext validateIntegrity(
    Insertable<StockMovementRow> instance, {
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
    if (data.containsKey('location_id')) {
      context.handle(
        _locationIdMeta,
        locationId.isAcceptableOrUnknown(data['location_id']!, _locationIdMeta),
      );
    } else if (isInserting) {
      context.missing(_locationIdMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    }
    if (data.containsKey('quantity_milli')) {
      context.handle(
        _quantityMilliMeta,
        quantityMilli.isAcceptableOrUnknown(
          data['quantity_milli']!,
          _quantityMilliMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_quantityMilliMeta);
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
    if (data.containsKey('entered_milli')) {
      context.handle(
        _enteredMilliMeta,
        enteredMilli.isAcceptableOrUnknown(
          data['entered_milli']!,
          _enteredMilliMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_enteredMilliMeta);
    }
    if (data.containsKey('unit_cost_santim')) {
      context.handle(
        _unitCostSantimMeta,
        unitCostSantim.isAcceptableOrUnknown(
          data['unit_cost_santim']!,
          _unitCostSantimMeta,
        ),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('count_id')) {
      context.handle(
        _countIdMeta,
        countId.isAcceptableOrUnknown(data['count_id']!, _countIdMeta),
      );
    }
    if (data.containsKey('actor_user_id')) {
      context.handle(
        _actorUserIdMeta,
        actorUserId.isAcceptableOrUnknown(
          data['actor_user_id']!,
          _actorUserIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_actorUserIdMeta);
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('balance_version')) {
      context.handle(
        _balanceVersionMeta,
        balanceVersion.isAcceptableOrUnknown(
          data['balance_version']!,
          _balanceVersionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StockMovementRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StockMovementRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      businessId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}business_id'],
      )!,
      locationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location_id'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      ),
      quantityMilli: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity_milli'],
      )!,
      productUnitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_unit_id'],
      )!,
      factorMilli: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}factor_milli'],
      )!,
      enteredMilli: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}entered_milli'],
      )!,
      unitCostSantim: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}unit_cost_santim'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      countId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}count_id'],
      ),
      actorUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}actor_user_id'],
      )!,
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}occurred_at'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      balanceVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}balance_version'],
      ),
    );
  }

  @override
  $StockMovementsTable createAlias(String alias) {
    return $StockMovementsTable(attachedDatabase, alias);
  }
}

class StockMovementRow extends DataClass
    implements Insertable<StockMovementRow> {
  final String id;
  final String businessId;
  final String locationId;
  final String productId;

  /// `opening`, `adjustment`, `count`, `sale` or `return`.
  final String kind;
  final String? reason;

  /// Signed thousandths of the base unit: in is positive.
  final int quantityMilli;
  final String productUnitId;
  final int factorMilli;
  final int enteredMilli;
  final int? unitCostSantim;
  final String? note;

  /// The count this difference came from; the count's operation carries it.
  final String? countId;
  final String actorUserId;
  final DateTime occurredAt;
  final String status;
  final int? balanceVersion;
  const StockMovementRow({
    required this.id,
    required this.businessId,
    required this.locationId,
    required this.productId,
    required this.kind,
    this.reason,
    required this.quantityMilli,
    required this.productUnitId,
    required this.factorMilli,
    required this.enteredMilli,
    this.unitCostSantim,
    this.note,
    this.countId,
    required this.actorUserId,
    required this.occurredAt,
    required this.status,
    this.balanceVersion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['business_id'] = Variable<String>(businessId);
    map['location_id'] = Variable<String>(locationId);
    map['product_id'] = Variable<String>(productId);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || reason != null) {
      map['reason'] = Variable<String>(reason);
    }
    map['quantity_milli'] = Variable<int>(quantityMilli);
    map['product_unit_id'] = Variable<String>(productUnitId);
    map['factor_milli'] = Variable<int>(factorMilli);
    map['entered_milli'] = Variable<int>(enteredMilli);
    if (!nullToAbsent || unitCostSantim != null) {
      map['unit_cost_santim'] = Variable<int>(unitCostSantim);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || countId != null) {
      map['count_id'] = Variable<String>(countId);
    }
    map['actor_user_id'] = Variable<String>(actorUserId);
    map['occurred_at'] = Variable<DateTime>(occurredAt);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || balanceVersion != null) {
      map['balance_version'] = Variable<int>(balanceVersion);
    }
    return map;
  }

  StockMovementsCompanion toCompanion(bool nullToAbsent) {
    return StockMovementsCompanion(
      id: Value(id),
      businessId: Value(businessId),
      locationId: Value(locationId),
      productId: Value(productId),
      kind: Value(kind),
      reason: reason == null && nullToAbsent
          ? const Value.absent()
          : Value(reason),
      quantityMilli: Value(quantityMilli),
      productUnitId: Value(productUnitId),
      factorMilli: Value(factorMilli),
      enteredMilli: Value(enteredMilli),
      unitCostSantim: unitCostSantim == null && nullToAbsent
          ? const Value.absent()
          : Value(unitCostSantim),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      countId: countId == null && nullToAbsent
          ? const Value.absent()
          : Value(countId),
      actorUserId: Value(actorUserId),
      occurredAt: Value(occurredAt),
      status: Value(status),
      balanceVersion: balanceVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(balanceVersion),
    );
  }

  factory StockMovementRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StockMovementRow(
      id: serializer.fromJson<String>(json['id']),
      businessId: serializer.fromJson<String>(json['businessId']),
      locationId: serializer.fromJson<String>(json['locationId']),
      productId: serializer.fromJson<String>(json['productId']),
      kind: serializer.fromJson<String>(json['kind']),
      reason: serializer.fromJson<String?>(json['reason']),
      quantityMilli: serializer.fromJson<int>(json['quantityMilli']),
      productUnitId: serializer.fromJson<String>(json['productUnitId']),
      factorMilli: serializer.fromJson<int>(json['factorMilli']),
      enteredMilli: serializer.fromJson<int>(json['enteredMilli']),
      unitCostSantim: serializer.fromJson<int?>(json['unitCostSantim']),
      note: serializer.fromJson<String?>(json['note']),
      countId: serializer.fromJson<String?>(json['countId']),
      actorUserId: serializer.fromJson<String>(json['actorUserId']),
      occurredAt: serializer.fromJson<DateTime>(json['occurredAt']),
      status: serializer.fromJson<String>(json['status']),
      balanceVersion: serializer.fromJson<int?>(json['balanceVersion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'businessId': serializer.toJson<String>(businessId),
      'locationId': serializer.toJson<String>(locationId),
      'productId': serializer.toJson<String>(productId),
      'kind': serializer.toJson<String>(kind),
      'reason': serializer.toJson<String?>(reason),
      'quantityMilli': serializer.toJson<int>(quantityMilli),
      'productUnitId': serializer.toJson<String>(productUnitId),
      'factorMilli': serializer.toJson<int>(factorMilli),
      'enteredMilli': serializer.toJson<int>(enteredMilli),
      'unitCostSantim': serializer.toJson<int?>(unitCostSantim),
      'note': serializer.toJson<String?>(note),
      'countId': serializer.toJson<String?>(countId),
      'actorUserId': serializer.toJson<String>(actorUserId),
      'occurredAt': serializer.toJson<DateTime>(occurredAt),
      'status': serializer.toJson<String>(status),
      'balanceVersion': serializer.toJson<int?>(balanceVersion),
    };
  }

  StockMovementRow copyWith({
    String? id,
    String? businessId,
    String? locationId,
    String? productId,
    String? kind,
    Value<String?> reason = const Value.absent(),
    int? quantityMilli,
    String? productUnitId,
    int? factorMilli,
    int? enteredMilli,
    Value<int?> unitCostSantim = const Value.absent(),
    Value<String?> note = const Value.absent(),
    Value<String?> countId = const Value.absent(),
    String? actorUserId,
    DateTime? occurredAt,
    String? status,
    Value<int?> balanceVersion = const Value.absent(),
  }) => StockMovementRow(
    id: id ?? this.id,
    businessId: businessId ?? this.businessId,
    locationId: locationId ?? this.locationId,
    productId: productId ?? this.productId,
    kind: kind ?? this.kind,
    reason: reason.present ? reason.value : this.reason,
    quantityMilli: quantityMilli ?? this.quantityMilli,
    productUnitId: productUnitId ?? this.productUnitId,
    factorMilli: factorMilli ?? this.factorMilli,
    enteredMilli: enteredMilli ?? this.enteredMilli,
    unitCostSantim: unitCostSantim.present
        ? unitCostSantim.value
        : this.unitCostSantim,
    note: note.present ? note.value : this.note,
    countId: countId.present ? countId.value : this.countId,
    actorUserId: actorUserId ?? this.actorUserId,
    occurredAt: occurredAt ?? this.occurredAt,
    status: status ?? this.status,
    balanceVersion: balanceVersion.present
        ? balanceVersion.value
        : this.balanceVersion,
  );
  StockMovementRow copyWithCompanion(StockMovementsCompanion data) {
    return StockMovementRow(
      id: data.id.present ? data.id.value : this.id,
      businessId: data.businessId.present
          ? data.businessId.value
          : this.businessId,
      locationId: data.locationId.present
          ? data.locationId.value
          : this.locationId,
      productId: data.productId.present ? data.productId.value : this.productId,
      kind: data.kind.present ? data.kind.value : this.kind,
      reason: data.reason.present ? data.reason.value : this.reason,
      quantityMilli: data.quantityMilli.present
          ? data.quantityMilli.value
          : this.quantityMilli,
      productUnitId: data.productUnitId.present
          ? data.productUnitId.value
          : this.productUnitId,
      factorMilli: data.factorMilli.present
          ? data.factorMilli.value
          : this.factorMilli,
      enteredMilli: data.enteredMilli.present
          ? data.enteredMilli.value
          : this.enteredMilli,
      unitCostSantim: data.unitCostSantim.present
          ? data.unitCostSantim.value
          : this.unitCostSantim,
      note: data.note.present ? data.note.value : this.note,
      countId: data.countId.present ? data.countId.value : this.countId,
      actorUserId: data.actorUserId.present
          ? data.actorUserId.value
          : this.actorUserId,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      status: data.status.present ? data.status.value : this.status,
      balanceVersion: data.balanceVersion.present
          ? data.balanceVersion.value
          : this.balanceVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StockMovementRow(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('locationId: $locationId, ')
          ..write('productId: $productId, ')
          ..write('kind: $kind, ')
          ..write('reason: $reason, ')
          ..write('quantityMilli: $quantityMilli, ')
          ..write('productUnitId: $productUnitId, ')
          ..write('factorMilli: $factorMilli, ')
          ..write('enteredMilli: $enteredMilli, ')
          ..write('unitCostSantim: $unitCostSantim, ')
          ..write('note: $note, ')
          ..write('countId: $countId, ')
          ..write('actorUserId: $actorUserId, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('status: $status, ')
          ..write('balanceVersion: $balanceVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    businessId,
    locationId,
    productId,
    kind,
    reason,
    quantityMilli,
    productUnitId,
    factorMilli,
    enteredMilli,
    unitCostSantim,
    note,
    countId,
    actorUserId,
    occurredAt,
    status,
    balanceVersion,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StockMovementRow &&
          other.id == this.id &&
          other.businessId == this.businessId &&
          other.locationId == this.locationId &&
          other.productId == this.productId &&
          other.kind == this.kind &&
          other.reason == this.reason &&
          other.quantityMilli == this.quantityMilli &&
          other.productUnitId == this.productUnitId &&
          other.factorMilli == this.factorMilli &&
          other.enteredMilli == this.enteredMilli &&
          other.unitCostSantim == this.unitCostSantim &&
          other.note == this.note &&
          other.countId == this.countId &&
          other.actorUserId == this.actorUserId &&
          other.occurredAt == this.occurredAt &&
          other.status == this.status &&
          other.balanceVersion == this.balanceVersion);
}

class StockMovementsCompanion extends UpdateCompanion<StockMovementRow> {
  final Value<String> id;
  final Value<String> businessId;
  final Value<String> locationId;
  final Value<String> productId;
  final Value<String> kind;
  final Value<String?> reason;
  final Value<int> quantityMilli;
  final Value<String> productUnitId;
  final Value<int> factorMilli;
  final Value<int> enteredMilli;
  final Value<int?> unitCostSantim;
  final Value<String?> note;
  final Value<String?> countId;
  final Value<String> actorUserId;
  final Value<DateTime> occurredAt;
  final Value<String> status;
  final Value<int?> balanceVersion;
  final Value<int> rowid;
  const StockMovementsCompanion({
    this.id = const Value.absent(),
    this.businessId = const Value.absent(),
    this.locationId = const Value.absent(),
    this.productId = const Value.absent(),
    this.kind = const Value.absent(),
    this.reason = const Value.absent(),
    this.quantityMilli = const Value.absent(),
    this.productUnitId = const Value.absent(),
    this.factorMilli = const Value.absent(),
    this.enteredMilli = const Value.absent(),
    this.unitCostSantim = const Value.absent(),
    this.note = const Value.absent(),
    this.countId = const Value.absent(),
    this.actorUserId = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.status = const Value.absent(),
    this.balanceVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StockMovementsCompanion.insert({
    required String id,
    required String businessId,
    required String locationId,
    required String productId,
    required String kind,
    this.reason = const Value.absent(),
    required int quantityMilli,
    required String productUnitId,
    required int factorMilli,
    required int enteredMilli,
    this.unitCostSantim = const Value.absent(),
    this.note = const Value.absent(),
    this.countId = const Value.absent(),
    required String actorUserId,
    required DateTime occurredAt,
    this.status = const Value.absent(),
    this.balanceVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       businessId = Value(businessId),
       locationId = Value(locationId),
       productId = Value(productId),
       kind = Value(kind),
       quantityMilli = Value(quantityMilli),
       productUnitId = Value(productUnitId),
       factorMilli = Value(factorMilli),
       enteredMilli = Value(enteredMilli),
       actorUserId = Value(actorUserId),
       occurredAt = Value(occurredAt);
  static Insertable<StockMovementRow> custom({
    Expression<String>? id,
    Expression<String>? businessId,
    Expression<String>? locationId,
    Expression<String>? productId,
    Expression<String>? kind,
    Expression<String>? reason,
    Expression<int>? quantityMilli,
    Expression<String>? productUnitId,
    Expression<int>? factorMilli,
    Expression<int>? enteredMilli,
    Expression<int>? unitCostSantim,
    Expression<String>? note,
    Expression<String>? countId,
    Expression<String>? actorUserId,
    Expression<DateTime>? occurredAt,
    Expression<String>? status,
    Expression<int>? balanceVersion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (businessId != null) 'business_id': businessId,
      if (locationId != null) 'location_id': locationId,
      if (productId != null) 'product_id': productId,
      if (kind != null) 'kind': kind,
      if (reason != null) 'reason': reason,
      if (quantityMilli != null) 'quantity_milli': quantityMilli,
      if (productUnitId != null) 'product_unit_id': productUnitId,
      if (factorMilli != null) 'factor_milli': factorMilli,
      if (enteredMilli != null) 'entered_milli': enteredMilli,
      if (unitCostSantim != null) 'unit_cost_santim': unitCostSantim,
      if (note != null) 'note': note,
      if (countId != null) 'count_id': countId,
      if (actorUserId != null) 'actor_user_id': actorUserId,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (status != null) 'status': status,
      if (balanceVersion != null) 'balance_version': balanceVersion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StockMovementsCompanion copyWith({
    Value<String>? id,
    Value<String>? businessId,
    Value<String>? locationId,
    Value<String>? productId,
    Value<String>? kind,
    Value<String?>? reason,
    Value<int>? quantityMilli,
    Value<String>? productUnitId,
    Value<int>? factorMilli,
    Value<int>? enteredMilli,
    Value<int?>? unitCostSantim,
    Value<String?>? note,
    Value<String?>? countId,
    Value<String>? actorUserId,
    Value<DateTime>? occurredAt,
    Value<String>? status,
    Value<int?>? balanceVersion,
    Value<int>? rowid,
  }) {
    return StockMovementsCompanion(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      locationId: locationId ?? this.locationId,
      productId: productId ?? this.productId,
      kind: kind ?? this.kind,
      reason: reason ?? this.reason,
      quantityMilli: quantityMilli ?? this.quantityMilli,
      productUnitId: productUnitId ?? this.productUnitId,
      factorMilli: factorMilli ?? this.factorMilli,
      enteredMilli: enteredMilli ?? this.enteredMilli,
      unitCostSantim: unitCostSantim ?? this.unitCostSantim,
      note: note ?? this.note,
      countId: countId ?? this.countId,
      actorUserId: actorUserId ?? this.actorUserId,
      occurredAt: occurredAt ?? this.occurredAt,
      status: status ?? this.status,
      balanceVersion: balanceVersion ?? this.balanceVersion,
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
    if (locationId.present) {
      map['location_id'] = Variable<String>(locationId.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (quantityMilli.present) {
      map['quantity_milli'] = Variable<int>(quantityMilli.value);
    }
    if (productUnitId.present) {
      map['product_unit_id'] = Variable<String>(productUnitId.value);
    }
    if (factorMilli.present) {
      map['factor_milli'] = Variable<int>(factorMilli.value);
    }
    if (enteredMilli.present) {
      map['entered_milli'] = Variable<int>(enteredMilli.value);
    }
    if (unitCostSantim.present) {
      map['unit_cost_santim'] = Variable<int>(unitCostSantim.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (countId.present) {
      map['count_id'] = Variable<String>(countId.value);
    }
    if (actorUserId.present) {
      map['actor_user_id'] = Variable<String>(actorUserId.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<DateTime>(occurredAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (balanceVersion.present) {
      map['balance_version'] = Variable<int>(balanceVersion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StockMovementsCompanion(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('locationId: $locationId, ')
          ..write('productId: $productId, ')
          ..write('kind: $kind, ')
          ..write('reason: $reason, ')
          ..write('quantityMilli: $quantityMilli, ')
          ..write('productUnitId: $productUnitId, ')
          ..write('factorMilli: $factorMilli, ')
          ..write('enteredMilli: $enteredMilli, ')
          ..write('unitCostSantim: $unitCostSantim, ')
          ..write('note: $note, ')
          ..write('countId: $countId, ')
          ..write('actorUserId: $actorUserId, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('status: $status, ')
          ..write('balanceVersion: $balanceVersion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CartsTable extends Carts with TableInfo<$CartsTable, CartRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CartsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _locationIdMeta = const VerificationMeta(
    'locationId',
  );
  @override
  late final GeneratedColumn<String> locationId = GeneratedColumn<String>(
    'location_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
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
  static const VerificationMeta _discountSantimMeta = const VerificationMeta(
    'discountSantim',
  );
  @override
  late final GeneratedColumn<int> discountSantim = GeneratedColumn<int>(
    'discount_santim',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _discountReasonMeta = const VerificationMeta(
    'discountReason',
  );
  @override
  late final GeneratedColumn<String> discountReason = GeneratedColumn<String>(
    'discount_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _customerIdMeta = const VerificationMeta(
    'customerId',
  );
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    businessId,
    locationId,
    userId,
    priceLevelId,
    discountSantim,
    discountReason,
    customerId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'carts';
  @override
  VerificationContext validateIntegrity(
    Insertable<CartRow> instance, {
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
    if (data.containsKey('location_id')) {
      context.handle(
        _locationIdMeta,
        locationId.isAcceptableOrUnknown(data['location_id']!, _locationIdMeta),
      );
    } else if (isInserting) {
      context.missing(_locationIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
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
    if (data.containsKey('discount_santim')) {
      context.handle(
        _discountSantimMeta,
        discountSantim.isAcceptableOrUnknown(
          data['discount_santim']!,
          _discountSantimMeta,
        ),
      );
    }
    if (data.containsKey('discount_reason')) {
      context.handle(
        _discountReasonMeta,
        discountReason.isAcceptableOrUnknown(
          data['discount_reason']!,
          _discountReasonMeta,
        ),
      );
    }
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {locationId, userId},
  ];
  @override
  CartRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CartRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      businessId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}business_id'],
      )!,
      locationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location_id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      priceLevelId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}price_level_id'],
      )!,
      discountSantim: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}discount_santim'],
      )!,
      discountReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}discount_reason'],
      ),
      customerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_id'],
      ),
    );
  }

  @override
  $CartsTable createAlias(String alias) {
    return $CartsTable(attachedDatabase, alias);
  }
}

class CartRow extends DataClass implements Insertable<CartRow> {
  final String id;
  final String businessId;
  final String locationId;
  final String userId;
  final String priceLevelId;
  final int discountSantim;
  final String? discountReason;

  /// Who is buying, once chosen (schema 8, slice 6 §3.1).
  final String? customerId;
  const CartRow({
    required this.id,
    required this.businessId,
    required this.locationId,
    required this.userId,
    required this.priceLevelId,
    required this.discountSantim,
    this.discountReason,
    this.customerId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['business_id'] = Variable<String>(businessId);
    map['location_id'] = Variable<String>(locationId);
    map['user_id'] = Variable<String>(userId);
    map['price_level_id'] = Variable<String>(priceLevelId);
    map['discount_santim'] = Variable<int>(discountSantim);
    if (!nullToAbsent || discountReason != null) {
      map['discount_reason'] = Variable<String>(discountReason);
    }
    if (!nullToAbsent || customerId != null) {
      map['customer_id'] = Variable<String>(customerId);
    }
    return map;
  }

  CartsCompanion toCompanion(bool nullToAbsent) {
    return CartsCompanion(
      id: Value(id),
      businessId: Value(businessId),
      locationId: Value(locationId),
      userId: Value(userId),
      priceLevelId: Value(priceLevelId),
      discountSantim: Value(discountSantim),
      discountReason: discountReason == null && nullToAbsent
          ? const Value.absent()
          : Value(discountReason),
      customerId: customerId == null && nullToAbsent
          ? const Value.absent()
          : Value(customerId),
    );
  }

  factory CartRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CartRow(
      id: serializer.fromJson<String>(json['id']),
      businessId: serializer.fromJson<String>(json['businessId']),
      locationId: serializer.fromJson<String>(json['locationId']),
      userId: serializer.fromJson<String>(json['userId']),
      priceLevelId: serializer.fromJson<String>(json['priceLevelId']),
      discountSantim: serializer.fromJson<int>(json['discountSantim']),
      discountReason: serializer.fromJson<String?>(json['discountReason']),
      customerId: serializer.fromJson<String?>(json['customerId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'businessId': serializer.toJson<String>(businessId),
      'locationId': serializer.toJson<String>(locationId),
      'userId': serializer.toJson<String>(userId),
      'priceLevelId': serializer.toJson<String>(priceLevelId),
      'discountSantim': serializer.toJson<int>(discountSantim),
      'discountReason': serializer.toJson<String?>(discountReason),
      'customerId': serializer.toJson<String?>(customerId),
    };
  }

  CartRow copyWith({
    String? id,
    String? businessId,
    String? locationId,
    String? userId,
    String? priceLevelId,
    int? discountSantim,
    Value<String?> discountReason = const Value.absent(),
    Value<String?> customerId = const Value.absent(),
  }) => CartRow(
    id: id ?? this.id,
    businessId: businessId ?? this.businessId,
    locationId: locationId ?? this.locationId,
    userId: userId ?? this.userId,
    priceLevelId: priceLevelId ?? this.priceLevelId,
    discountSantim: discountSantim ?? this.discountSantim,
    discountReason: discountReason.present
        ? discountReason.value
        : this.discountReason,
    customerId: customerId.present ? customerId.value : this.customerId,
  );
  CartRow copyWithCompanion(CartsCompanion data) {
    return CartRow(
      id: data.id.present ? data.id.value : this.id,
      businessId: data.businessId.present
          ? data.businessId.value
          : this.businessId,
      locationId: data.locationId.present
          ? data.locationId.value
          : this.locationId,
      userId: data.userId.present ? data.userId.value : this.userId,
      priceLevelId: data.priceLevelId.present
          ? data.priceLevelId.value
          : this.priceLevelId,
      discountSantim: data.discountSantim.present
          ? data.discountSantim.value
          : this.discountSantim,
      discountReason: data.discountReason.present
          ? data.discountReason.value
          : this.discountReason,
      customerId: data.customerId.present
          ? data.customerId.value
          : this.customerId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CartRow(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('locationId: $locationId, ')
          ..write('userId: $userId, ')
          ..write('priceLevelId: $priceLevelId, ')
          ..write('discountSantim: $discountSantim, ')
          ..write('discountReason: $discountReason, ')
          ..write('customerId: $customerId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    businessId,
    locationId,
    userId,
    priceLevelId,
    discountSantim,
    discountReason,
    customerId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CartRow &&
          other.id == this.id &&
          other.businessId == this.businessId &&
          other.locationId == this.locationId &&
          other.userId == this.userId &&
          other.priceLevelId == this.priceLevelId &&
          other.discountSantim == this.discountSantim &&
          other.discountReason == this.discountReason &&
          other.customerId == this.customerId);
}

class CartsCompanion extends UpdateCompanion<CartRow> {
  final Value<String> id;
  final Value<String> businessId;
  final Value<String> locationId;
  final Value<String> userId;
  final Value<String> priceLevelId;
  final Value<int> discountSantim;
  final Value<String?> discountReason;
  final Value<String?> customerId;
  final Value<int> rowid;
  const CartsCompanion({
    this.id = const Value.absent(),
    this.businessId = const Value.absent(),
    this.locationId = const Value.absent(),
    this.userId = const Value.absent(),
    this.priceLevelId = const Value.absent(),
    this.discountSantim = const Value.absent(),
    this.discountReason = const Value.absent(),
    this.customerId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CartsCompanion.insert({
    required String id,
    required String businessId,
    required String locationId,
    required String userId,
    required String priceLevelId,
    this.discountSantim = const Value.absent(),
    this.discountReason = const Value.absent(),
    this.customerId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       businessId = Value(businessId),
       locationId = Value(locationId),
       userId = Value(userId),
       priceLevelId = Value(priceLevelId);
  static Insertable<CartRow> custom({
    Expression<String>? id,
    Expression<String>? businessId,
    Expression<String>? locationId,
    Expression<String>? userId,
    Expression<String>? priceLevelId,
    Expression<int>? discountSantim,
    Expression<String>? discountReason,
    Expression<String>? customerId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (businessId != null) 'business_id': businessId,
      if (locationId != null) 'location_id': locationId,
      if (userId != null) 'user_id': userId,
      if (priceLevelId != null) 'price_level_id': priceLevelId,
      if (discountSantim != null) 'discount_santim': discountSantim,
      if (discountReason != null) 'discount_reason': discountReason,
      if (customerId != null) 'customer_id': customerId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CartsCompanion copyWith({
    Value<String>? id,
    Value<String>? businessId,
    Value<String>? locationId,
    Value<String>? userId,
    Value<String>? priceLevelId,
    Value<int>? discountSantim,
    Value<String?>? discountReason,
    Value<String?>? customerId,
    Value<int>? rowid,
  }) {
    return CartsCompanion(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      locationId: locationId ?? this.locationId,
      userId: userId ?? this.userId,
      priceLevelId: priceLevelId ?? this.priceLevelId,
      discountSantim: discountSantim ?? this.discountSantim,
      discountReason: discountReason ?? this.discountReason,
      customerId: customerId ?? this.customerId,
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
    if (locationId.present) {
      map['location_id'] = Variable<String>(locationId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (priceLevelId.present) {
      map['price_level_id'] = Variable<String>(priceLevelId.value);
    }
    if (discountSantim.present) {
      map['discount_santim'] = Variable<int>(discountSantim.value);
    }
    if (discountReason.present) {
      map['discount_reason'] = Variable<String>(discountReason.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CartsCompanion(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('locationId: $locationId, ')
          ..write('userId: $userId, ')
          ..write('priceLevelId: $priceLevelId, ')
          ..write('discountSantim: $discountSantim, ')
          ..write('discountReason: $discountReason, ')
          ..write('customerId: $customerId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CartLinesTable extends CartLines
    with TableInfo<$CartLinesTable, CartLineRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CartLinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cartIdMeta = const VerificationMeta('cartId');
  @override
  late final GeneratedColumn<String> cartId = GeneratedColumn<String>(
    'cart_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES carts (id) ON DELETE CASCADE',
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
  static const VerificationMeta _quantityMilliMeta = const VerificationMeta(
    'quantityMilli',
  );
  @override
  late final GeneratedColumn<int> quantityMilli = GeneratedColumn<int>(
    'quantity_milli',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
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
  static const VerificationMeta _priceReasonMeta = const VerificationMeta(
    'priceReason',
  );
  @override
  late final GeneratedColumn<String> priceReason = GeneratedColumn<String>(
    'price_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _seenPriceSantimMeta = const VerificationMeta(
    'seenPriceSantim',
  );
  @override
  late final GeneratedColumn<int> seenPriceSantim = GeneratedColumn<int>(
    'seen_price_santim',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    cartId,
    position,
    productId,
    productUnitId,
    quantityMilli,
    priceSantim,
    priceReason,
    seenPriceSantim,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cart_lines';
  @override
  VerificationContext validateIntegrity(
    Insertable<CartLineRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('cart_id')) {
      context.handle(
        _cartIdMeta,
        cartId.isAcceptableOrUnknown(data['cart_id']!, _cartIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cartIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productIdMeta);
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
    if (data.containsKey('quantity_milli')) {
      context.handle(
        _quantityMilliMeta,
        quantityMilli.isAcceptableOrUnknown(
          data['quantity_milli']!,
          _quantityMilliMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_quantityMilliMeta);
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
    if (data.containsKey('price_reason')) {
      context.handle(
        _priceReasonMeta,
        priceReason.isAcceptableOrUnknown(
          data['price_reason']!,
          _priceReasonMeta,
        ),
      );
    }
    if (data.containsKey('seen_price_santim')) {
      context.handle(
        _seenPriceSantimMeta,
        seenPriceSantim.isAcceptableOrUnknown(
          data['seen_price_santim']!,
          _seenPriceSantimMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CartLineRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CartLineRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      cartId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cart_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      )!,
      productUnitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_unit_id'],
      )!,
      quantityMilli: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity_milli'],
      )!,
      priceSantim: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price_santim'],
      ),
      priceReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}price_reason'],
      ),
      seenPriceSantim: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seen_price_santim'],
      ),
    );
  }

  @override
  $CartLinesTable createAlias(String alias) {
    return $CartLinesTable(attachedDatabase, alias);
  }
}

class CartLineRow extends DataClass implements Insertable<CartLineRow> {
  final String id;
  final String cartId;
  final int position;
  final String productId;
  final String productUnitId;

  /// Thousandths of the unit.
  final int quantityMilli;

  /// The price typed for this sale; null: the price that is set.
  final int? priceSantim;
  final String? priceReason;

  /// The set price the person last saw, to tell them when it changed (§3.2).
  final int? seenPriceSantim;
  const CartLineRow({
    required this.id,
    required this.cartId,
    required this.position,
    required this.productId,
    required this.productUnitId,
    required this.quantityMilli,
    this.priceSantim,
    this.priceReason,
    this.seenPriceSantim,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['cart_id'] = Variable<String>(cartId);
    map['position'] = Variable<int>(position);
    map['product_id'] = Variable<String>(productId);
    map['product_unit_id'] = Variable<String>(productUnitId);
    map['quantity_milli'] = Variable<int>(quantityMilli);
    if (!nullToAbsent || priceSantim != null) {
      map['price_santim'] = Variable<int>(priceSantim);
    }
    if (!nullToAbsent || priceReason != null) {
      map['price_reason'] = Variable<String>(priceReason);
    }
    if (!nullToAbsent || seenPriceSantim != null) {
      map['seen_price_santim'] = Variable<int>(seenPriceSantim);
    }
    return map;
  }

  CartLinesCompanion toCompanion(bool nullToAbsent) {
    return CartLinesCompanion(
      id: Value(id),
      cartId: Value(cartId),
      position: Value(position),
      productId: Value(productId),
      productUnitId: Value(productUnitId),
      quantityMilli: Value(quantityMilli),
      priceSantim: priceSantim == null && nullToAbsent
          ? const Value.absent()
          : Value(priceSantim),
      priceReason: priceReason == null && nullToAbsent
          ? const Value.absent()
          : Value(priceReason),
      seenPriceSantim: seenPriceSantim == null && nullToAbsent
          ? const Value.absent()
          : Value(seenPriceSantim),
    );
  }

  factory CartLineRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CartLineRow(
      id: serializer.fromJson<String>(json['id']),
      cartId: serializer.fromJson<String>(json['cartId']),
      position: serializer.fromJson<int>(json['position']),
      productId: serializer.fromJson<String>(json['productId']),
      productUnitId: serializer.fromJson<String>(json['productUnitId']),
      quantityMilli: serializer.fromJson<int>(json['quantityMilli']),
      priceSantim: serializer.fromJson<int?>(json['priceSantim']),
      priceReason: serializer.fromJson<String?>(json['priceReason']),
      seenPriceSantim: serializer.fromJson<int?>(json['seenPriceSantim']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'cartId': serializer.toJson<String>(cartId),
      'position': serializer.toJson<int>(position),
      'productId': serializer.toJson<String>(productId),
      'productUnitId': serializer.toJson<String>(productUnitId),
      'quantityMilli': serializer.toJson<int>(quantityMilli),
      'priceSantim': serializer.toJson<int?>(priceSantim),
      'priceReason': serializer.toJson<String?>(priceReason),
      'seenPriceSantim': serializer.toJson<int?>(seenPriceSantim),
    };
  }

  CartLineRow copyWith({
    String? id,
    String? cartId,
    int? position,
    String? productId,
    String? productUnitId,
    int? quantityMilli,
    Value<int?> priceSantim = const Value.absent(),
    Value<String?> priceReason = const Value.absent(),
    Value<int?> seenPriceSantim = const Value.absent(),
  }) => CartLineRow(
    id: id ?? this.id,
    cartId: cartId ?? this.cartId,
    position: position ?? this.position,
    productId: productId ?? this.productId,
    productUnitId: productUnitId ?? this.productUnitId,
    quantityMilli: quantityMilli ?? this.quantityMilli,
    priceSantim: priceSantim.present ? priceSantim.value : this.priceSantim,
    priceReason: priceReason.present ? priceReason.value : this.priceReason,
    seenPriceSantim: seenPriceSantim.present
        ? seenPriceSantim.value
        : this.seenPriceSantim,
  );
  CartLineRow copyWithCompanion(CartLinesCompanion data) {
    return CartLineRow(
      id: data.id.present ? data.id.value : this.id,
      cartId: data.cartId.present ? data.cartId.value : this.cartId,
      position: data.position.present ? data.position.value : this.position,
      productId: data.productId.present ? data.productId.value : this.productId,
      productUnitId: data.productUnitId.present
          ? data.productUnitId.value
          : this.productUnitId,
      quantityMilli: data.quantityMilli.present
          ? data.quantityMilli.value
          : this.quantityMilli,
      priceSantim: data.priceSantim.present
          ? data.priceSantim.value
          : this.priceSantim,
      priceReason: data.priceReason.present
          ? data.priceReason.value
          : this.priceReason,
      seenPriceSantim: data.seenPriceSantim.present
          ? data.seenPriceSantim.value
          : this.seenPriceSantim,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CartLineRow(')
          ..write('id: $id, ')
          ..write('cartId: $cartId, ')
          ..write('position: $position, ')
          ..write('productId: $productId, ')
          ..write('productUnitId: $productUnitId, ')
          ..write('quantityMilli: $quantityMilli, ')
          ..write('priceSantim: $priceSantim, ')
          ..write('priceReason: $priceReason, ')
          ..write('seenPriceSantim: $seenPriceSantim')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    cartId,
    position,
    productId,
    productUnitId,
    quantityMilli,
    priceSantim,
    priceReason,
    seenPriceSantim,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CartLineRow &&
          other.id == this.id &&
          other.cartId == this.cartId &&
          other.position == this.position &&
          other.productId == this.productId &&
          other.productUnitId == this.productUnitId &&
          other.quantityMilli == this.quantityMilli &&
          other.priceSantim == this.priceSantim &&
          other.priceReason == this.priceReason &&
          other.seenPriceSantim == this.seenPriceSantim);
}

class CartLinesCompanion extends UpdateCompanion<CartLineRow> {
  final Value<String> id;
  final Value<String> cartId;
  final Value<int> position;
  final Value<String> productId;
  final Value<String> productUnitId;
  final Value<int> quantityMilli;
  final Value<int?> priceSantim;
  final Value<String?> priceReason;
  final Value<int?> seenPriceSantim;
  final Value<int> rowid;
  const CartLinesCompanion({
    this.id = const Value.absent(),
    this.cartId = const Value.absent(),
    this.position = const Value.absent(),
    this.productId = const Value.absent(),
    this.productUnitId = const Value.absent(),
    this.quantityMilli = const Value.absent(),
    this.priceSantim = const Value.absent(),
    this.priceReason = const Value.absent(),
    this.seenPriceSantim = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CartLinesCompanion.insert({
    required String id,
    required String cartId,
    required int position,
    required String productId,
    required String productUnitId,
    required int quantityMilli,
    this.priceSantim = const Value.absent(),
    this.priceReason = const Value.absent(),
    this.seenPriceSantim = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       cartId = Value(cartId),
       position = Value(position),
       productId = Value(productId),
       productUnitId = Value(productUnitId),
       quantityMilli = Value(quantityMilli);
  static Insertable<CartLineRow> custom({
    Expression<String>? id,
    Expression<String>? cartId,
    Expression<int>? position,
    Expression<String>? productId,
    Expression<String>? productUnitId,
    Expression<int>? quantityMilli,
    Expression<int>? priceSantim,
    Expression<String>? priceReason,
    Expression<int>? seenPriceSantim,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (cartId != null) 'cart_id': cartId,
      if (position != null) 'position': position,
      if (productId != null) 'product_id': productId,
      if (productUnitId != null) 'product_unit_id': productUnitId,
      if (quantityMilli != null) 'quantity_milli': quantityMilli,
      if (priceSantim != null) 'price_santim': priceSantim,
      if (priceReason != null) 'price_reason': priceReason,
      if (seenPriceSantim != null) 'seen_price_santim': seenPriceSantim,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CartLinesCompanion copyWith({
    Value<String>? id,
    Value<String>? cartId,
    Value<int>? position,
    Value<String>? productId,
    Value<String>? productUnitId,
    Value<int>? quantityMilli,
    Value<int?>? priceSantim,
    Value<String?>? priceReason,
    Value<int?>? seenPriceSantim,
    Value<int>? rowid,
  }) {
    return CartLinesCompanion(
      id: id ?? this.id,
      cartId: cartId ?? this.cartId,
      position: position ?? this.position,
      productId: productId ?? this.productId,
      productUnitId: productUnitId ?? this.productUnitId,
      quantityMilli: quantityMilli ?? this.quantityMilli,
      priceSantim: priceSantim ?? this.priceSantim,
      priceReason: priceReason ?? this.priceReason,
      seenPriceSantim: seenPriceSantim ?? this.seenPriceSantim,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (cartId.present) {
      map['cart_id'] = Variable<String>(cartId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (productUnitId.present) {
      map['product_unit_id'] = Variable<String>(productUnitId.value);
    }
    if (quantityMilli.present) {
      map['quantity_milli'] = Variable<int>(quantityMilli.value);
    }
    if (priceSantim.present) {
      map['price_santim'] = Variable<int>(priceSantim.value);
    }
    if (priceReason.present) {
      map['price_reason'] = Variable<String>(priceReason.value);
    }
    if (seenPriceSantim.present) {
      map['seen_price_santim'] = Variable<int>(seenPriceSantim.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CartLinesCompanion(')
          ..write('id: $id, ')
          ..write('cartId: $cartId, ')
          ..write('position: $position, ')
          ..write('productId: $productId, ')
          ..write('productUnitId: $productUnitId, ')
          ..write('quantityMilli: $quantityMilli, ')
          ..write('priceSantim: $priceSantim, ')
          ..write('priceReason: $priceReason, ')
          ..write('seenPriceSantim: $seenPriceSantim, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SaleCountersTable extends SaleCounters
    with TableInfo<$SaleCountersTable, SaleCounterRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SaleCountersTable(this.attachedDatabase, [this._alias]);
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
  );
  static const VerificationMeta _lastNumberMeta = const VerificationMeta(
    'lastNumber',
  );
  @override
  late final GeneratedColumn<int> lastNumber = GeneratedColumn<int>(
    'last_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [businessId, lastNumber];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sale_counters';
  @override
  VerificationContext validateIntegrity(
    Insertable<SaleCounterRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('business_id')) {
      context.handle(
        _businessIdMeta,
        businessId.isAcceptableOrUnknown(data['business_id']!, _businessIdMeta),
      );
    } else if (isInserting) {
      context.missing(_businessIdMeta);
    }
    if (data.containsKey('last_number')) {
      context.handle(
        _lastNumberMeta,
        lastNumber.isAcceptableOrUnknown(data['last_number']!, _lastNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_lastNumberMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {businessId};
  @override
  SaleCounterRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SaleCounterRow(
      businessId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}business_id'],
      )!,
      lastNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_number'],
      )!,
    );
  }

  @override
  $SaleCountersTable createAlias(String alias) {
    return $SaleCountersTable(attachedDatabase, alias);
  }
}

class SaleCounterRow extends DataClass implements Insertable<SaleCounterRow> {
  final String businessId;
  final int lastNumber;
  const SaleCounterRow({required this.businessId, required this.lastNumber});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['business_id'] = Variable<String>(businessId);
    map['last_number'] = Variable<int>(lastNumber);
    return map;
  }

  SaleCountersCompanion toCompanion(bool nullToAbsent) {
    return SaleCountersCompanion(
      businessId: Value(businessId),
      lastNumber: Value(lastNumber),
    );
  }

  factory SaleCounterRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SaleCounterRow(
      businessId: serializer.fromJson<String>(json['businessId']),
      lastNumber: serializer.fromJson<int>(json['lastNumber']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'businessId': serializer.toJson<String>(businessId),
      'lastNumber': serializer.toJson<int>(lastNumber),
    };
  }

  SaleCounterRow copyWith({String? businessId, int? lastNumber}) =>
      SaleCounterRow(
        businessId: businessId ?? this.businessId,
        lastNumber: lastNumber ?? this.lastNumber,
      );
  SaleCounterRow copyWithCompanion(SaleCountersCompanion data) {
    return SaleCounterRow(
      businessId: data.businessId.present
          ? data.businessId.value
          : this.businessId,
      lastNumber: data.lastNumber.present
          ? data.lastNumber.value
          : this.lastNumber,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SaleCounterRow(')
          ..write('businessId: $businessId, ')
          ..write('lastNumber: $lastNumber')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(businessId, lastNumber);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SaleCounterRow &&
          other.businessId == this.businessId &&
          other.lastNumber == this.lastNumber);
}

class SaleCountersCompanion extends UpdateCompanion<SaleCounterRow> {
  final Value<String> businessId;
  final Value<int> lastNumber;
  final Value<int> rowid;
  const SaleCountersCompanion({
    this.businessId = const Value.absent(),
    this.lastNumber = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SaleCountersCompanion.insert({
    required String businessId,
    required int lastNumber,
    this.rowid = const Value.absent(),
  }) : businessId = Value(businessId),
       lastNumber = Value(lastNumber);
  static Insertable<SaleCounterRow> custom({
    Expression<String>? businessId,
    Expression<int>? lastNumber,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (businessId != null) 'business_id': businessId,
      if (lastNumber != null) 'last_number': lastNumber,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SaleCountersCompanion copyWith({
    Value<String>? businessId,
    Value<int>? lastNumber,
    Value<int>? rowid,
  }) {
    return SaleCountersCompanion(
      businessId: businessId ?? this.businessId,
      lastNumber: lastNumber ?? this.lastNumber,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (lastNumber.present) {
      map['last_number'] = Variable<int>(lastNumber.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SaleCountersCompanion(')
          ..write('businessId: $businessId, ')
          ..write('lastNumber: $lastNumber, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalSalesTable extends LocalSales
    with TableInfo<$LocalSalesTable, LocalSaleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalSalesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _locationIdMeta = const VerificationMeta(
    'locationId',
  );
  @override
  late final GeneratedColumn<String> locationId = GeneratedColumn<String>(
    'location_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<String> number = GeneratedColumn<String>(
    'number',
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
  static const VerificationMeta _taxIncludedMeta = const VerificationMeta(
    'taxIncluded',
  );
  @override
  late final GeneratedColumn<bool> taxIncluded = GeneratedColumn<bool>(
    'tax_included',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("tax_included" IN (0, 1))',
    ),
  );
  static const VerificationMeta _discountSantimMeta = const VerificationMeta(
    'discountSantim',
  );
  @override
  late final GeneratedColumn<int> discountSantim = GeneratedColumn<int>(
    'discount_santim',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _discountReasonMeta = const VerificationMeta(
    'discountReason',
  );
  @override
  late final GeneratedColumn<String> discountReason = GeneratedColumn<String>(
    'discount_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _taxSantimMeta = const VerificationMeta(
    'taxSantim',
  );
  @override
  late final GeneratedColumn<int> taxSantim = GeneratedColumn<int>(
    'tax_santim',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalSantimMeta = const VerificationMeta(
    'totalSantim',
  );
  @override
  late final GeneratedColumn<int> totalSantim = GeneratedColumn<int>(
    'total_santim',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actorUserIdMeta = const VerificationMeta(
    'actorUserId',
  );
  @override
  late final GeneratedColumn<String> actorUserId = GeneratedColumn<String>(
    'actor_user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actorNameMeta = const VerificationMeta(
    'actorName',
  );
  @override
  late final GeneratedColumn<String> actorName = GeneratedColumn<String>(
    'actor_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  @override
  late final GeneratedColumn<DateTime> occurredAt = GeneratedColumn<DateTime>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _customerIdMeta = const VerificationMeta(
    'customerId',
  );
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _customerNameMeta = const VerificationMeta(
    'customerName',
  );
  @override
  late final GeneratedColumn<String> customerName = GeneratedColumn<String>(
    'customer_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _creditSantimMeta = const VerificationMeta(
    'creditSantim',
  );
  @override
  late final GeneratedColumn<int> creditSantim = GeneratedColumn<int>(
    'credit_santim',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    businessId,
    locationId,
    number,
    priceLevelId,
    taxName,
    taxIncluded,
    discountSantim,
    discountReason,
    taxSantim,
    totalSantim,
    actorUserId,
    actorName,
    occurredAt,
    status,
    customerId,
    customerName,
    creditSantim,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_sales';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalSaleRow> instance, {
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
    if (data.containsKey('location_id')) {
      context.handle(
        _locationIdMeta,
        locationId.isAcceptableOrUnknown(data['location_id']!, _locationIdMeta),
      );
    } else if (isInserting) {
      context.missing(_locationIdMeta);
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    } else if (isInserting) {
      context.missing(_numberMeta);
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
    if (data.containsKey('tax_name')) {
      context.handle(
        _taxNameMeta,
        taxName.isAcceptableOrUnknown(data['tax_name']!, _taxNameMeta),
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
    } else if (isInserting) {
      context.missing(_taxIncludedMeta);
    }
    if (data.containsKey('discount_santim')) {
      context.handle(
        _discountSantimMeta,
        discountSantim.isAcceptableOrUnknown(
          data['discount_santim']!,
          _discountSantimMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_discountSantimMeta);
    }
    if (data.containsKey('discount_reason')) {
      context.handle(
        _discountReasonMeta,
        discountReason.isAcceptableOrUnknown(
          data['discount_reason']!,
          _discountReasonMeta,
        ),
      );
    }
    if (data.containsKey('tax_santim')) {
      context.handle(
        _taxSantimMeta,
        taxSantim.isAcceptableOrUnknown(data['tax_santim']!, _taxSantimMeta),
      );
    } else if (isInserting) {
      context.missing(_taxSantimMeta);
    }
    if (data.containsKey('total_santim')) {
      context.handle(
        _totalSantimMeta,
        totalSantim.isAcceptableOrUnknown(
          data['total_santim']!,
          _totalSantimMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalSantimMeta);
    }
    if (data.containsKey('actor_user_id')) {
      context.handle(
        _actorUserIdMeta,
        actorUserId.isAcceptableOrUnknown(
          data['actor_user_id']!,
          _actorUserIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_actorUserIdMeta);
    }
    if (data.containsKey('actor_name')) {
      context.handle(
        _actorNameMeta,
        actorName.isAcceptableOrUnknown(data['actor_name']!, _actorNameMeta),
      );
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
      );
    }
    if (data.containsKey('customer_name')) {
      context.handle(
        _customerNameMeta,
        customerName.isAcceptableOrUnknown(
          data['customer_name']!,
          _customerNameMeta,
        ),
      );
    }
    if (data.containsKey('credit_santim')) {
      context.handle(
        _creditSantimMeta,
        creditSantim.isAcceptableOrUnknown(
          data['credit_santim']!,
          _creditSantimMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalSaleRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalSaleRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      businessId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}business_id'],
      )!,
      locationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location_id'],
      )!,
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}number'],
      )!,
      priceLevelId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}price_level_id'],
      )!,
      taxName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tax_name'],
      ),
      taxIncluded: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}tax_included'],
      )!,
      discountSantim: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}discount_santim'],
      )!,
      discountReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}discount_reason'],
      ),
      taxSantim: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tax_santim'],
      )!,
      totalSantim: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_santim'],
      )!,
      actorUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}actor_user_id'],
      )!,
      actorName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}actor_name'],
      ),
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}occurred_at'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      customerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_id'],
      ),
      customerName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_name'],
      ),
      creditSantim: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}credit_santim'],
      )!,
    );
  }

  @override
  $LocalSalesTable createAlias(String alias) {
    return $LocalSalesTable(attachedDatabase, alias);
  }
}

class LocalSaleRow extends DataClass implements Insertable<LocalSaleRow> {
  final String id;
  final String businessId;
  final String locationId;
  final String number;
  final String priceLevelId;
  final String? taxName;
  final bool taxIncluded;
  final int discountSantim;
  final String? discountReason;
  final int taxSantim;
  final int totalSantim;
  final String actorUserId;
  final String? actorName;
  final DateTime occurredAt;
  final String status;

  /// The customer, their name then, and what was left unpaid (schema 8, slice 6 §4.3).
  final String? customerId;
  final String? customerName;
  final int creditSantim;
  const LocalSaleRow({
    required this.id,
    required this.businessId,
    required this.locationId,
    required this.number,
    required this.priceLevelId,
    this.taxName,
    required this.taxIncluded,
    required this.discountSantim,
    this.discountReason,
    required this.taxSantim,
    required this.totalSantim,
    required this.actorUserId,
    this.actorName,
    required this.occurredAt,
    required this.status,
    this.customerId,
    this.customerName,
    required this.creditSantim,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['business_id'] = Variable<String>(businessId);
    map['location_id'] = Variable<String>(locationId);
    map['number'] = Variable<String>(number);
    map['price_level_id'] = Variable<String>(priceLevelId);
    if (!nullToAbsent || taxName != null) {
      map['tax_name'] = Variable<String>(taxName);
    }
    map['tax_included'] = Variable<bool>(taxIncluded);
    map['discount_santim'] = Variable<int>(discountSantim);
    if (!nullToAbsent || discountReason != null) {
      map['discount_reason'] = Variable<String>(discountReason);
    }
    map['tax_santim'] = Variable<int>(taxSantim);
    map['total_santim'] = Variable<int>(totalSantim);
    map['actor_user_id'] = Variable<String>(actorUserId);
    if (!nullToAbsent || actorName != null) {
      map['actor_name'] = Variable<String>(actorName);
    }
    map['occurred_at'] = Variable<DateTime>(occurredAt);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || customerId != null) {
      map['customer_id'] = Variable<String>(customerId);
    }
    if (!nullToAbsent || customerName != null) {
      map['customer_name'] = Variable<String>(customerName);
    }
    map['credit_santim'] = Variable<int>(creditSantim);
    return map;
  }

  LocalSalesCompanion toCompanion(bool nullToAbsent) {
    return LocalSalesCompanion(
      id: Value(id),
      businessId: Value(businessId),
      locationId: Value(locationId),
      number: Value(number),
      priceLevelId: Value(priceLevelId),
      taxName: taxName == null && nullToAbsent
          ? const Value.absent()
          : Value(taxName),
      taxIncluded: Value(taxIncluded),
      discountSantim: Value(discountSantim),
      discountReason: discountReason == null && nullToAbsent
          ? const Value.absent()
          : Value(discountReason),
      taxSantim: Value(taxSantim),
      totalSantim: Value(totalSantim),
      actorUserId: Value(actorUserId),
      actorName: actorName == null && nullToAbsent
          ? const Value.absent()
          : Value(actorName),
      occurredAt: Value(occurredAt),
      status: Value(status),
      customerId: customerId == null && nullToAbsent
          ? const Value.absent()
          : Value(customerId),
      customerName: customerName == null && nullToAbsent
          ? const Value.absent()
          : Value(customerName),
      creditSantim: Value(creditSantim),
    );
  }

  factory LocalSaleRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalSaleRow(
      id: serializer.fromJson<String>(json['id']),
      businessId: serializer.fromJson<String>(json['businessId']),
      locationId: serializer.fromJson<String>(json['locationId']),
      number: serializer.fromJson<String>(json['number']),
      priceLevelId: serializer.fromJson<String>(json['priceLevelId']),
      taxName: serializer.fromJson<String?>(json['taxName']),
      taxIncluded: serializer.fromJson<bool>(json['taxIncluded']),
      discountSantim: serializer.fromJson<int>(json['discountSantim']),
      discountReason: serializer.fromJson<String?>(json['discountReason']),
      taxSantim: serializer.fromJson<int>(json['taxSantim']),
      totalSantim: serializer.fromJson<int>(json['totalSantim']),
      actorUserId: serializer.fromJson<String>(json['actorUserId']),
      actorName: serializer.fromJson<String?>(json['actorName']),
      occurredAt: serializer.fromJson<DateTime>(json['occurredAt']),
      status: serializer.fromJson<String>(json['status']),
      customerId: serializer.fromJson<String?>(json['customerId']),
      customerName: serializer.fromJson<String?>(json['customerName']),
      creditSantim: serializer.fromJson<int>(json['creditSantim']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'businessId': serializer.toJson<String>(businessId),
      'locationId': serializer.toJson<String>(locationId),
      'number': serializer.toJson<String>(number),
      'priceLevelId': serializer.toJson<String>(priceLevelId),
      'taxName': serializer.toJson<String?>(taxName),
      'taxIncluded': serializer.toJson<bool>(taxIncluded),
      'discountSantim': serializer.toJson<int>(discountSantim),
      'discountReason': serializer.toJson<String?>(discountReason),
      'taxSantim': serializer.toJson<int>(taxSantim),
      'totalSantim': serializer.toJson<int>(totalSantim),
      'actorUserId': serializer.toJson<String>(actorUserId),
      'actorName': serializer.toJson<String?>(actorName),
      'occurredAt': serializer.toJson<DateTime>(occurredAt),
      'status': serializer.toJson<String>(status),
      'customerId': serializer.toJson<String?>(customerId),
      'customerName': serializer.toJson<String?>(customerName),
      'creditSantim': serializer.toJson<int>(creditSantim),
    };
  }

  LocalSaleRow copyWith({
    String? id,
    String? businessId,
    String? locationId,
    String? number,
    String? priceLevelId,
    Value<String?> taxName = const Value.absent(),
    bool? taxIncluded,
    int? discountSantim,
    Value<String?> discountReason = const Value.absent(),
    int? taxSantim,
    int? totalSantim,
    String? actorUserId,
    Value<String?> actorName = const Value.absent(),
    DateTime? occurredAt,
    String? status,
    Value<String?> customerId = const Value.absent(),
    Value<String?> customerName = const Value.absent(),
    int? creditSantim,
  }) => LocalSaleRow(
    id: id ?? this.id,
    businessId: businessId ?? this.businessId,
    locationId: locationId ?? this.locationId,
    number: number ?? this.number,
    priceLevelId: priceLevelId ?? this.priceLevelId,
    taxName: taxName.present ? taxName.value : this.taxName,
    taxIncluded: taxIncluded ?? this.taxIncluded,
    discountSantim: discountSantim ?? this.discountSantim,
    discountReason: discountReason.present
        ? discountReason.value
        : this.discountReason,
    taxSantim: taxSantim ?? this.taxSantim,
    totalSantim: totalSantim ?? this.totalSantim,
    actorUserId: actorUserId ?? this.actorUserId,
    actorName: actorName.present ? actorName.value : this.actorName,
    occurredAt: occurredAt ?? this.occurredAt,
    status: status ?? this.status,
    customerId: customerId.present ? customerId.value : this.customerId,
    customerName: customerName.present ? customerName.value : this.customerName,
    creditSantim: creditSantim ?? this.creditSantim,
  );
  LocalSaleRow copyWithCompanion(LocalSalesCompanion data) {
    return LocalSaleRow(
      id: data.id.present ? data.id.value : this.id,
      businessId: data.businessId.present
          ? data.businessId.value
          : this.businessId,
      locationId: data.locationId.present
          ? data.locationId.value
          : this.locationId,
      number: data.number.present ? data.number.value : this.number,
      priceLevelId: data.priceLevelId.present
          ? data.priceLevelId.value
          : this.priceLevelId,
      taxName: data.taxName.present ? data.taxName.value : this.taxName,
      taxIncluded: data.taxIncluded.present
          ? data.taxIncluded.value
          : this.taxIncluded,
      discountSantim: data.discountSantim.present
          ? data.discountSantim.value
          : this.discountSantim,
      discountReason: data.discountReason.present
          ? data.discountReason.value
          : this.discountReason,
      taxSantim: data.taxSantim.present ? data.taxSantim.value : this.taxSantim,
      totalSantim: data.totalSantim.present
          ? data.totalSantim.value
          : this.totalSantim,
      actorUserId: data.actorUserId.present
          ? data.actorUserId.value
          : this.actorUserId,
      actorName: data.actorName.present ? data.actorName.value : this.actorName,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      status: data.status.present ? data.status.value : this.status,
      customerId: data.customerId.present
          ? data.customerId.value
          : this.customerId,
      customerName: data.customerName.present
          ? data.customerName.value
          : this.customerName,
      creditSantim: data.creditSantim.present
          ? data.creditSantim.value
          : this.creditSantim,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalSaleRow(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('locationId: $locationId, ')
          ..write('number: $number, ')
          ..write('priceLevelId: $priceLevelId, ')
          ..write('taxName: $taxName, ')
          ..write('taxIncluded: $taxIncluded, ')
          ..write('discountSantim: $discountSantim, ')
          ..write('discountReason: $discountReason, ')
          ..write('taxSantim: $taxSantim, ')
          ..write('totalSantim: $totalSantim, ')
          ..write('actorUserId: $actorUserId, ')
          ..write('actorName: $actorName, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('status: $status, ')
          ..write('customerId: $customerId, ')
          ..write('customerName: $customerName, ')
          ..write('creditSantim: $creditSantim')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    businessId,
    locationId,
    number,
    priceLevelId,
    taxName,
    taxIncluded,
    discountSantim,
    discountReason,
    taxSantim,
    totalSantim,
    actorUserId,
    actorName,
    occurredAt,
    status,
    customerId,
    customerName,
    creditSantim,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalSaleRow &&
          other.id == this.id &&
          other.businessId == this.businessId &&
          other.locationId == this.locationId &&
          other.number == this.number &&
          other.priceLevelId == this.priceLevelId &&
          other.taxName == this.taxName &&
          other.taxIncluded == this.taxIncluded &&
          other.discountSantim == this.discountSantim &&
          other.discountReason == this.discountReason &&
          other.taxSantim == this.taxSantim &&
          other.totalSantim == this.totalSantim &&
          other.actorUserId == this.actorUserId &&
          other.actorName == this.actorName &&
          other.occurredAt == this.occurredAt &&
          other.status == this.status &&
          other.customerId == this.customerId &&
          other.customerName == this.customerName &&
          other.creditSantim == this.creditSantim);
}

class LocalSalesCompanion extends UpdateCompanion<LocalSaleRow> {
  final Value<String> id;
  final Value<String> businessId;
  final Value<String> locationId;
  final Value<String> number;
  final Value<String> priceLevelId;
  final Value<String?> taxName;
  final Value<bool> taxIncluded;
  final Value<int> discountSantim;
  final Value<String?> discountReason;
  final Value<int> taxSantim;
  final Value<int> totalSantim;
  final Value<String> actorUserId;
  final Value<String?> actorName;
  final Value<DateTime> occurredAt;
  final Value<String> status;
  final Value<String?> customerId;
  final Value<String?> customerName;
  final Value<int> creditSantim;
  final Value<int> rowid;
  const LocalSalesCompanion({
    this.id = const Value.absent(),
    this.businessId = const Value.absent(),
    this.locationId = const Value.absent(),
    this.number = const Value.absent(),
    this.priceLevelId = const Value.absent(),
    this.taxName = const Value.absent(),
    this.taxIncluded = const Value.absent(),
    this.discountSantim = const Value.absent(),
    this.discountReason = const Value.absent(),
    this.taxSantim = const Value.absent(),
    this.totalSantim = const Value.absent(),
    this.actorUserId = const Value.absent(),
    this.actorName = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.status = const Value.absent(),
    this.customerId = const Value.absent(),
    this.customerName = const Value.absent(),
    this.creditSantim = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalSalesCompanion.insert({
    required String id,
    required String businessId,
    required String locationId,
    required String number,
    required String priceLevelId,
    this.taxName = const Value.absent(),
    required bool taxIncluded,
    required int discountSantim,
    this.discountReason = const Value.absent(),
    required int taxSantim,
    required int totalSantim,
    required String actorUserId,
    this.actorName = const Value.absent(),
    required DateTime occurredAt,
    this.status = const Value.absent(),
    this.customerId = const Value.absent(),
    this.customerName = const Value.absent(),
    this.creditSantim = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       businessId = Value(businessId),
       locationId = Value(locationId),
       number = Value(number),
       priceLevelId = Value(priceLevelId),
       taxIncluded = Value(taxIncluded),
       discountSantim = Value(discountSantim),
       taxSantim = Value(taxSantim),
       totalSantim = Value(totalSantim),
       actorUserId = Value(actorUserId),
       occurredAt = Value(occurredAt);
  static Insertable<LocalSaleRow> custom({
    Expression<String>? id,
    Expression<String>? businessId,
    Expression<String>? locationId,
    Expression<String>? number,
    Expression<String>? priceLevelId,
    Expression<String>? taxName,
    Expression<bool>? taxIncluded,
    Expression<int>? discountSantim,
    Expression<String>? discountReason,
    Expression<int>? taxSantim,
    Expression<int>? totalSantim,
    Expression<String>? actorUserId,
    Expression<String>? actorName,
    Expression<DateTime>? occurredAt,
    Expression<String>? status,
    Expression<String>? customerId,
    Expression<String>? customerName,
    Expression<int>? creditSantim,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (businessId != null) 'business_id': businessId,
      if (locationId != null) 'location_id': locationId,
      if (number != null) 'number': number,
      if (priceLevelId != null) 'price_level_id': priceLevelId,
      if (taxName != null) 'tax_name': taxName,
      if (taxIncluded != null) 'tax_included': taxIncluded,
      if (discountSantim != null) 'discount_santim': discountSantim,
      if (discountReason != null) 'discount_reason': discountReason,
      if (taxSantim != null) 'tax_santim': taxSantim,
      if (totalSantim != null) 'total_santim': totalSantim,
      if (actorUserId != null) 'actor_user_id': actorUserId,
      if (actorName != null) 'actor_name': actorName,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (status != null) 'status': status,
      if (customerId != null) 'customer_id': customerId,
      if (customerName != null) 'customer_name': customerName,
      if (creditSantim != null) 'credit_santim': creditSantim,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalSalesCompanion copyWith({
    Value<String>? id,
    Value<String>? businessId,
    Value<String>? locationId,
    Value<String>? number,
    Value<String>? priceLevelId,
    Value<String?>? taxName,
    Value<bool>? taxIncluded,
    Value<int>? discountSantim,
    Value<String?>? discountReason,
    Value<int>? taxSantim,
    Value<int>? totalSantim,
    Value<String>? actorUserId,
    Value<String?>? actorName,
    Value<DateTime>? occurredAt,
    Value<String>? status,
    Value<String?>? customerId,
    Value<String?>? customerName,
    Value<int>? creditSantim,
    Value<int>? rowid,
  }) {
    return LocalSalesCompanion(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      locationId: locationId ?? this.locationId,
      number: number ?? this.number,
      priceLevelId: priceLevelId ?? this.priceLevelId,
      taxName: taxName ?? this.taxName,
      taxIncluded: taxIncluded ?? this.taxIncluded,
      discountSantim: discountSantim ?? this.discountSantim,
      discountReason: discountReason ?? this.discountReason,
      taxSantim: taxSantim ?? this.taxSantim,
      totalSantim: totalSantim ?? this.totalSantim,
      actorUserId: actorUserId ?? this.actorUserId,
      actorName: actorName ?? this.actorName,
      occurredAt: occurredAt ?? this.occurredAt,
      status: status ?? this.status,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      creditSantim: creditSantim ?? this.creditSantim,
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
    if (locationId.present) {
      map['location_id'] = Variable<String>(locationId.value);
    }
    if (number.present) {
      map['number'] = Variable<String>(number.value);
    }
    if (priceLevelId.present) {
      map['price_level_id'] = Variable<String>(priceLevelId.value);
    }
    if (taxName.present) {
      map['tax_name'] = Variable<String>(taxName.value);
    }
    if (taxIncluded.present) {
      map['tax_included'] = Variable<bool>(taxIncluded.value);
    }
    if (discountSantim.present) {
      map['discount_santim'] = Variable<int>(discountSantim.value);
    }
    if (discountReason.present) {
      map['discount_reason'] = Variable<String>(discountReason.value);
    }
    if (taxSantim.present) {
      map['tax_santim'] = Variable<int>(taxSantim.value);
    }
    if (totalSantim.present) {
      map['total_santim'] = Variable<int>(totalSantim.value);
    }
    if (actorUserId.present) {
      map['actor_user_id'] = Variable<String>(actorUserId.value);
    }
    if (actorName.present) {
      map['actor_name'] = Variable<String>(actorName.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<DateTime>(occurredAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (customerName.present) {
      map['customer_name'] = Variable<String>(customerName.value);
    }
    if (creditSantim.present) {
      map['credit_santim'] = Variable<int>(creditSantim.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalSalesCompanion(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('locationId: $locationId, ')
          ..write('number: $number, ')
          ..write('priceLevelId: $priceLevelId, ')
          ..write('taxName: $taxName, ')
          ..write('taxIncluded: $taxIncluded, ')
          ..write('discountSantim: $discountSantim, ')
          ..write('discountReason: $discountReason, ')
          ..write('taxSantim: $taxSantim, ')
          ..write('totalSantim: $totalSantim, ')
          ..write('actorUserId: $actorUserId, ')
          ..write('actorName: $actorName, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('status: $status, ')
          ..write('customerId: $customerId, ')
          ..write('customerName: $customerName, ')
          ..write('creditSantim: $creditSantim, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalSaleLinesTable extends LocalSaleLines
    with TableInfo<$LocalSaleLinesTable, LocalSaleLineRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalSaleLinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _saleIdMeta = const VerificationMeta('saleId');
  @override
  late final GeneratedColumn<String> saleId = GeneratedColumn<String>(
    'sale_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES local_sales (id) ON DELETE CASCADE',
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
  );
  static const VerificationMeta _productNameMeta = const VerificationMeta(
    'productName',
  );
  @override
  late final GeneratedColumn<String> productName = GeneratedColumn<String>(
    'product_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _unitNameMeta = const VerificationMeta(
    'unitName',
  );
  @override
  late final GeneratedColumn<String> unitName = GeneratedColumn<String>(
    'unit_name',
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
  static const VerificationMeta _quantityMilliMeta = const VerificationMeta(
    'quantityMilli',
  );
  @override
  late final GeneratedColumn<int> quantityMilli = GeneratedColumn<int>(
    'quantity_milli',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _listPriceSantimMeta = const VerificationMeta(
    'listPriceSantim',
  );
  @override
  late final GeneratedColumn<int> listPriceSantim = GeneratedColumn<int>(
    'list_price_santim',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priceSantimMeta = const VerificationMeta(
    'priceSantim',
  );
  @override
  late final GeneratedColumn<int> priceSantim = GeneratedColumn<int>(
    'price_santim',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _priceReasonMeta = const VerificationMeta(
    'priceReason',
  );
  @override
  late final GeneratedColumn<String> priceReason = GeneratedColumn<String>(
    'price_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _amountSantimMeta = const VerificationMeta(
    'amountSantim',
  );
  @override
  late final GeneratedColumn<int> amountSantim = GeneratedColumn<int>(
    'amount_santim',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _discountSantimMeta = const VerificationMeta(
    'discountSantim',
  );
  @override
  late final GeneratedColumn<int> discountSantim = GeneratedColumn<int>(
    'discount_santim',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _taxRateBpMeta = const VerificationMeta(
    'taxRateBp',
  );
  @override
  late final GeneratedColumn<int> taxRateBp = GeneratedColumn<int>(
    'tax_rate_bp',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _taxSantimMeta = const VerificationMeta(
    'taxSantim',
  );
  @override
  late final GeneratedColumn<int> taxSantim = GeneratedColumn<int>(
    'tax_santim',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalSantimMeta = const VerificationMeta(
    'totalSantim',
  );
  @override
  late final GeneratedColumn<int> totalSantim = GeneratedColumn<int>(
    'total_santim',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    saleId,
    position,
    productId,
    productName,
    productUnitId,
    unitKey,
    unitName,
    factorMilli,
    quantityMilli,
    listPriceSantim,
    priceSantim,
    priceReason,
    amountSantim,
    discountSantim,
    taxRateBp,
    taxSantim,
    totalSantim,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_sale_lines';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalSaleLineRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('sale_id')) {
      context.handle(
        _saleIdMeta,
        saleId.isAcceptableOrUnknown(data['sale_id']!, _saleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_saleIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('product_name')) {
      context.handle(
        _productNameMeta,
        productName.isAcceptableOrUnknown(
          data['product_name']!,
          _productNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_productNameMeta);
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
    if (data.containsKey('unit_key')) {
      context.handle(
        _unitKeyMeta,
        unitKey.isAcceptableOrUnknown(data['unit_key']!, _unitKeyMeta),
      );
    }
    if (data.containsKey('unit_name')) {
      context.handle(
        _unitNameMeta,
        unitName.isAcceptableOrUnknown(data['unit_name']!, _unitNameMeta),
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
    if (data.containsKey('quantity_milli')) {
      context.handle(
        _quantityMilliMeta,
        quantityMilli.isAcceptableOrUnknown(
          data['quantity_milli']!,
          _quantityMilliMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_quantityMilliMeta);
    }
    if (data.containsKey('list_price_santim')) {
      context.handle(
        _listPriceSantimMeta,
        listPriceSantim.isAcceptableOrUnknown(
          data['list_price_santim']!,
          _listPriceSantimMeta,
        ),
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
    } else if (isInserting) {
      context.missing(_priceSantimMeta);
    }
    if (data.containsKey('price_reason')) {
      context.handle(
        _priceReasonMeta,
        priceReason.isAcceptableOrUnknown(
          data['price_reason']!,
          _priceReasonMeta,
        ),
      );
    }
    if (data.containsKey('amount_santim')) {
      context.handle(
        _amountSantimMeta,
        amountSantim.isAcceptableOrUnknown(
          data['amount_santim']!,
          _amountSantimMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountSantimMeta);
    }
    if (data.containsKey('discount_santim')) {
      context.handle(
        _discountSantimMeta,
        discountSantim.isAcceptableOrUnknown(
          data['discount_santim']!,
          _discountSantimMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_discountSantimMeta);
    }
    if (data.containsKey('tax_rate_bp')) {
      context.handle(
        _taxRateBpMeta,
        taxRateBp.isAcceptableOrUnknown(data['tax_rate_bp']!, _taxRateBpMeta),
      );
    } else if (isInserting) {
      context.missing(_taxRateBpMeta);
    }
    if (data.containsKey('tax_santim')) {
      context.handle(
        _taxSantimMeta,
        taxSantim.isAcceptableOrUnknown(data['tax_santim']!, _taxSantimMeta),
      );
    } else if (isInserting) {
      context.missing(_taxSantimMeta);
    }
    if (data.containsKey('total_santim')) {
      context.handle(
        _totalSantimMeta,
        totalSantim.isAcceptableOrUnknown(
          data['total_santim']!,
          _totalSantimMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalSantimMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalSaleLineRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalSaleLineRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      saleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sale_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      )!,
      productName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_name'],
      )!,
      productUnitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_unit_id'],
      )!,
      unitKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_key'],
      ),
      unitName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_name'],
      ),
      factorMilli: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}factor_milli'],
      )!,
      quantityMilli: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity_milli'],
      )!,
      listPriceSantim: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}list_price_santim'],
      ),
      priceSantim: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price_santim'],
      )!,
      priceReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}price_reason'],
      ),
      amountSantim: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_santim'],
      )!,
      discountSantim: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}discount_santim'],
      )!,
      taxRateBp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tax_rate_bp'],
      )!,
      taxSantim: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tax_santim'],
      )!,
      totalSantim: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_santim'],
      )!,
    );
  }

  @override
  $LocalSaleLinesTable createAlias(String alias) {
    return $LocalSaleLinesTable(attachedDatabase, alias);
  }
}

class LocalSaleLineRow extends DataClass
    implements Insertable<LocalSaleLineRow> {
  final String id;
  final String saleId;
  final int position;
  final String productId;
  final String productName;
  final String productUnitId;
  final String? unitKey;
  final String? unitName;
  final int factorMilli;
  final int quantityMilli;
  final int? listPriceSantim;
  final int priceSantim;
  final String? priceReason;
  final int amountSantim;
  final int discountSantim;
  final int taxRateBp;
  final int taxSantim;
  final int totalSantim;
  const LocalSaleLineRow({
    required this.id,
    required this.saleId,
    required this.position,
    required this.productId,
    required this.productName,
    required this.productUnitId,
    this.unitKey,
    this.unitName,
    required this.factorMilli,
    required this.quantityMilli,
    this.listPriceSantim,
    required this.priceSantim,
    this.priceReason,
    required this.amountSantim,
    required this.discountSantim,
    required this.taxRateBp,
    required this.taxSantim,
    required this.totalSantim,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['sale_id'] = Variable<String>(saleId);
    map['position'] = Variable<int>(position);
    map['product_id'] = Variable<String>(productId);
    map['product_name'] = Variable<String>(productName);
    map['product_unit_id'] = Variable<String>(productUnitId);
    if (!nullToAbsent || unitKey != null) {
      map['unit_key'] = Variable<String>(unitKey);
    }
    if (!nullToAbsent || unitName != null) {
      map['unit_name'] = Variable<String>(unitName);
    }
    map['factor_milli'] = Variable<int>(factorMilli);
    map['quantity_milli'] = Variable<int>(quantityMilli);
    if (!nullToAbsent || listPriceSantim != null) {
      map['list_price_santim'] = Variable<int>(listPriceSantim);
    }
    map['price_santim'] = Variable<int>(priceSantim);
    if (!nullToAbsent || priceReason != null) {
      map['price_reason'] = Variable<String>(priceReason);
    }
    map['amount_santim'] = Variable<int>(amountSantim);
    map['discount_santim'] = Variable<int>(discountSantim);
    map['tax_rate_bp'] = Variable<int>(taxRateBp);
    map['tax_santim'] = Variable<int>(taxSantim);
    map['total_santim'] = Variable<int>(totalSantim);
    return map;
  }

  LocalSaleLinesCompanion toCompanion(bool nullToAbsent) {
    return LocalSaleLinesCompanion(
      id: Value(id),
      saleId: Value(saleId),
      position: Value(position),
      productId: Value(productId),
      productName: Value(productName),
      productUnitId: Value(productUnitId),
      unitKey: unitKey == null && nullToAbsent
          ? const Value.absent()
          : Value(unitKey),
      unitName: unitName == null && nullToAbsent
          ? const Value.absent()
          : Value(unitName),
      factorMilli: Value(factorMilli),
      quantityMilli: Value(quantityMilli),
      listPriceSantim: listPriceSantim == null && nullToAbsent
          ? const Value.absent()
          : Value(listPriceSantim),
      priceSantim: Value(priceSantim),
      priceReason: priceReason == null && nullToAbsent
          ? const Value.absent()
          : Value(priceReason),
      amountSantim: Value(amountSantim),
      discountSantim: Value(discountSantim),
      taxRateBp: Value(taxRateBp),
      taxSantim: Value(taxSantim),
      totalSantim: Value(totalSantim),
    );
  }

  factory LocalSaleLineRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalSaleLineRow(
      id: serializer.fromJson<String>(json['id']),
      saleId: serializer.fromJson<String>(json['saleId']),
      position: serializer.fromJson<int>(json['position']),
      productId: serializer.fromJson<String>(json['productId']),
      productName: serializer.fromJson<String>(json['productName']),
      productUnitId: serializer.fromJson<String>(json['productUnitId']),
      unitKey: serializer.fromJson<String?>(json['unitKey']),
      unitName: serializer.fromJson<String?>(json['unitName']),
      factorMilli: serializer.fromJson<int>(json['factorMilli']),
      quantityMilli: serializer.fromJson<int>(json['quantityMilli']),
      listPriceSantim: serializer.fromJson<int?>(json['listPriceSantim']),
      priceSantim: serializer.fromJson<int>(json['priceSantim']),
      priceReason: serializer.fromJson<String?>(json['priceReason']),
      amountSantim: serializer.fromJson<int>(json['amountSantim']),
      discountSantim: serializer.fromJson<int>(json['discountSantim']),
      taxRateBp: serializer.fromJson<int>(json['taxRateBp']),
      taxSantim: serializer.fromJson<int>(json['taxSantim']),
      totalSantim: serializer.fromJson<int>(json['totalSantim']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'saleId': serializer.toJson<String>(saleId),
      'position': serializer.toJson<int>(position),
      'productId': serializer.toJson<String>(productId),
      'productName': serializer.toJson<String>(productName),
      'productUnitId': serializer.toJson<String>(productUnitId),
      'unitKey': serializer.toJson<String?>(unitKey),
      'unitName': serializer.toJson<String?>(unitName),
      'factorMilli': serializer.toJson<int>(factorMilli),
      'quantityMilli': serializer.toJson<int>(quantityMilli),
      'listPriceSantim': serializer.toJson<int?>(listPriceSantim),
      'priceSantim': serializer.toJson<int>(priceSantim),
      'priceReason': serializer.toJson<String?>(priceReason),
      'amountSantim': serializer.toJson<int>(amountSantim),
      'discountSantim': serializer.toJson<int>(discountSantim),
      'taxRateBp': serializer.toJson<int>(taxRateBp),
      'taxSantim': serializer.toJson<int>(taxSantim),
      'totalSantim': serializer.toJson<int>(totalSantim),
    };
  }

  LocalSaleLineRow copyWith({
    String? id,
    String? saleId,
    int? position,
    String? productId,
    String? productName,
    String? productUnitId,
    Value<String?> unitKey = const Value.absent(),
    Value<String?> unitName = const Value.absent(),
    int? factorMilli,
    int? quantityMilli,
    Value<int?> listPriceSantim = const Value.absent(),
    int? priceSantim,
    Value<String?> priceReason = const Value.absent(),
    int? amountSantim,
    int? discountSantim,
    int? taxRateBp,
    int? taxSantim,
    int? totalSantim,
  }) => LocalSaleLineRow(
    id: id ?? this.id,
    saleId: saleId ?? this.saleId,
    position: position ?? this.position,
    productId: productId ?? this.productId,
    productName: productName ?? this.productName,
    productUnitId: productUnitId ?? this.productUnitId,
    unitKey: unitKey.present ? unitKey.value : this.unitKey,
    unitName: unitName.present ? unitName.value : this.unitName,
    factorMilli: factorMilli ?? this.factorMilli,
    quantityMilli: quantityMilli ?? this.quantityMilli,
    listPriceSantim: listPriceSantim.present
        ? listPriceSantim.value
        : this.listPriceSantim,
    priceSantim: priceSantim ?? this.priceSantim,
    priceReason: priceReason.present ? priceReason.value : this.priceReason,
    amountSantim: amountSantim ?? this.amountSantim,
    discountSantim: discountSantim ?? this.discountSantim,
    taxRateBp: taxRateBp ?? this.taxRateBp,
    taxSantim: taxSantim ?? this.taxSantim,
    totalSantim: totalSantim ?? this.totalSantim,
  );
  LocalSaleLineRow copyWithCompanion(LocalSaleLinesCompanion data) {
    return LocalSaleLineRow(
      id: data.id.present ? data.id.value : this.id,
      saleId: data.saleId.present ? data.saleId.value : this.saleId,
      position: data.position.present ? data.position.value : this.position,
      productId: data.productId.present ? data.productId.value : this.productId,
      productName: data.productName.present
          ? data.productName.value
          : this.productName,
      productUnitId: data.productUnitId.present
          ? data.productUnitId.value
          : this.productUnitId,
      unitKey: data.unitKey.present ? data.unitKey.value : this.unitKey,
      unitName: data.unitName.present ? data.unitName.value : this.unitName,
      factorMilli: data.factorMilli.present
          ? data.factorMilli.value
          : this.factorMilli,
      quantityMilli: data.quantityMilli.present
          ? data.quantityMilli.value
          : this.quantityMilli,
      listPriceSantim: data.listPriceSantim.present
          ? data.listPriceSantim.value
          : this.listPriceSantim,
      priceSantim: data.priceSantim.present
          ? data.priceSantim.value
          : this.priceSantim,
      priceReason: data.priceReason.present
          ? data.priceReason.value
          : this.priceReason,
      amountSantim: data.amountSantim.present
          ? data.amountSantim.value
          : this.amountSantim,
      discountSantim: data.discountSantim.present
          ? data.discountSantim.value
          : this.discountSantim,
      taxRateBp: data.taxRateBp.present ? data.taxRateBp.value : this.taxRateBp,
      taxSantim: data.taxSantim.present ? data.taxSantim.value : this.taxSantim,
      totalSantim: data.totalSantim.present
          ? data.totalSantim.value
          : this.totalSantim,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalSaleLineRow(')
          ..write('id: $id, ')
          ..write('saleId: $saleId, ')
          ..write('position: $position, ')
          ..write('productId: $productId, ')
          ..write('productName: $productName, ')
          ..write('productUnitId: $productUnitId, ')
          ..write('unitKey: $unitKey, ')
          ..write('unitName: $unitName, ')
          ..write('factorMilli: $factorMilli, ')
          ..write('quantityMilli: $quantityMilli, ')
          ..write('listPriceSantim: $listPriceSantim, ')
          ..write('priceSantim: $priceSantim, ')
          ..write('priceReason: $priceReason, ')
          ..write('amountSantim: $amountSantim, ')
          ..write('discountSantim: $discountSantim, ')
          ..write('taxRateBp: $taxRateBp, ')
          ..write('taxSantim: $taxSantim, ')
          ..write('totalSantim: $totalSantim')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    saleId,
    position,
    productId,
    productName,
    productUnitId,
    unitKey,
    unitName,
    factorMilli,
    quantityMilli,
    listPriceSantim,
    priceSantim,
    priceReason,
    amountSantim,
    discountSantim,
    taxRateBp,
    taxSantim,
    totalSantim,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalSaleLineRow &&
          other.id == this.id &&
          other.saleId == this.saleId &&
          other.position == this.position &&
          other.productId == this.productId &&
          other.productName == this.productName &&
          other.productUnitId == this.productUnitId &&
          other.unitKey == this.unitKey &&
          other.unitName == this.unitName &&
          other.factorMilli == this.factorMilli &&
          other.quantityMilli == this.quantityMilli &&
          other.listPriceSantim == this.listPriceSantim &&
          other.priceSantim == this.priceSantim &&
          other.priceReason == this.priceReason &&
          other.amountSantim == this.amountSantim &&
          other.discountSantim == this.discountSantim &&
          other.taxRateBp == this.taxRateBp &&
          other.taxSantim == this.taxSantim &&
          other.totalSantim == this.totalSantim);
}

class LocalSaleLinesCompanion extends UpdateCompanion<LocalSaleLineRow> {
  final Value<String> id;
  final Value<String> saleId;
  final Value<int> position;
  final Value<String> productId;
  final Value<String> productName;
  final Value<String> productUnitId;
  final Value<String?> unitKey;
  final Value<String?> unitName;
  final Value<int> factorMilli;
  final Value<int> quantityMilli;
  final Value<int?> listPriceSantim;
  final Value<int> priceSantim;
  final Value<String?> priceReason;
  final Value<int> amountSantim;
  final Value<int> discountSantim;
  final Value<int> taxRateBp;
  final Value<int> taxSantim;
  final Value<int> totalSantim;
  final Value<int> rowid;
  const LocalSaleLinesCompanion({
    this.id = const Value.absent(),
    this.saleId = const Value.absent(),
    this.position = const Value.absent(),
    this.productId = const Value.absent(),
    this.productName = const Value.absent(),
    this.productUnitId = const Value.absent(),
    this.unitKey = const Value.absent(),
    this.unitName = const Value.absent(),
    this.factorMilli = const Value.absent(),
    this.quantityMilli = const Value.absent(),
    this.listPriceSantim = const Value.absent(),
    this.priceSantim = const Value.absent(),
    this.priceReason = const Value.absent(),
    this.amountSantim = const Value.absent(),
    this.discountSantim = const Value.absent(),
    this.taxRateBp = const Value.absent(),
    this.taxSantim = const Value.absent(),
    this.totalSantim = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalSaleLinesCompanion.insert({
    required String id,
    required String saleId,
    required int position,
    required String productId,
    required String productName,
    required String productUnitId,
    this.unitKey = const Value.absent(),
    this.unitName = const Value.absent(),
    required int factorMilli,
    required int quantityMilli,
    this.listPriceSantim = const Value.absent(),
    required int priceSantim,
    this.priceReason = const Value.absent(),
    required int amountSantim,
    required int discountSantim,
    required int taxRateBp,
    required int taxSantim,
    required int totalSantim,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       saleId = Value(saleId),
       position = Value(position),
       productId = Value(productId),
       productName = Value(productName),
       productUnitId = Value(productUnitId),
       factorMilli = Value(factorMilli),
       quantityMilli = Value(quantityMilli),
       priceSantim = Value(priceSantim),
       amountSantim = Value(amountSantim),
       discountSantim = Value(discountSantim),
       taxRateBp = Value(taxRateBp),
       taxSantim = Value(taxSantim),
       totalSantim = Value(totalSantim);
  static Insertable<LocalSaleLineRow> custom({
    Expression<String>? id,
    Expression<String>? saleId,
    Expression<int>? position,
    Expression<String>? productId,
    Expression<String>? productName,
    Expression<String>? productUnitId,
    Expression<String>? unitKey,
    Expression<String>? unitName,
    Expression<int>? factorMilli,
    Expression<int>? quantityMilli,
    Expression<int>? listPriceSantim,
    Expression<int>? priceSantim,
    Expression<String>? priceReason,
    Expression<int>? amountSantim,
    Expression<int>? discountSantim,
    Expression<int>? taxRateBp,
    Expression<int>? taxSantim,
    Expression<int>? totalSantim,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (saleId != null) 'sale_id': saleId,
      if (position != null) 'position': position,
      if (productId != null) 'product_id': productId,
      if (productName != null) 'product_name': productName,
      if (productUnitId != null) 'product_unit_id': productUnitId,
      if (unitKey != null) 'unit_key': unitKey,
      if (unitName != null) 'unit_name': unitName,
      if (factorMilli != null) 'factor_milli': factorMilli,
      if (quantityMilli != null) 'quantity_milli': quantityMilli,
      if (listPriceSantim != null) 'list_price_santim': listPriceSantim,
      if (priceSantim != null) 'price_santim': priceSantim,
      if (priceReason != null) 'price_reason': priceReason,
      if (amountSantim != null) 'amount_santim': amountSantim,
      if (discountSantim != null) 'discount_santim': discountSantim,
      if (taxRateBp != null) 'tax_rate_bp': taxRateBp,
      if (taxSantim != null) 'tax_santim': taxSantim,
      if (totalSantim != null) 'total_santim': totalSantim,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalSaleLinesCompanion copyWith({
    Value<String>? id,
    Value<String>? saleId,
    Value<int>? position,
    Value<String>? productId,
    Value<String>? productName,
    Value<String>? productUnitId,
    Value<String?>? unitKey,
    Value<String?>? unitName,
    Value<int>? factorMilli,
    Value<int>? quantityMilli,
    Value<int?>? listPriceSantim,
    Value<int>? priceSantim,
    Value<String?>? priceReason,
    Value<int>? amountSantim,
    Value<int>? discountSantim,
    Value<int>? taxRateBp,
    Value<int>? taxSantim,
    Value<int>? totalSantim,
    Value<int>? rowid,
  }) {
    return LocalSaleLinesCompanion(
      id: id ?? this.id,
      saleId: saleId ?? this.saleId,
      position: position ?? this.position,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      productUnitId: productUnitId ?? this.productUnitId,
      unitKey: unitKey ?? this.unitKey,
      unitName: unitName ?? this.unitName,
      factorMilli: factorMilli ?? this.factorMilli,
      quantityMilli: quantityMilli ?? this.quantityMilli,
      listPriceSantim: listPriceSantim ?? this.listPriceSantim,
      priceSantim: priceSantim ?? this.priceSantim,
      priceReason: priceReason ?? this.priceReason,
      amountSantim: amountSantim ?? this.amountSantim,
      discountSantim: discountSantim ?? this.discountSantim,
      taxRateBp: taxRateBp ?? this.taxRateBp,
      taxSantim: taxSantim ?? this.taxSantim,
      totalSantim: totalSantim ?? this.totalSantim,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (saleId.present) {
      map['sale_id'] = Variable<String>(saleId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (productName.present) {
      map['product_name'] = Variable<String>(productName.value);
    }
    if (productUnitId.present) {
      map['product_unit_id'] = Variable<String>(productUnitId.value);
    }
    if (unitKey.present) {
      map['unit_key'] = Variable<String>(unitKey.value);
    }
    if (unitName.present) {
      map['unit_name'] = Variable<String>(unitName.value);
    }
    if (factorMilli.present) {
      map['factor_milli'] = Variable<int>(factorMilli.value);
    }
    if (quantityMilli.present) {
      map['quantity_milli'] = Variable<int>(quantityMilli.value);
    }
    if (listPriceSantim.present) {
      map['list_price_santim'] = Variable<int>(listPriceSantim.value);
    }
    if (priceSantim.present) {
      map['price_santim'] = Variable<int>(priceSantim.value);
    }
    if (priceReason.present) {
      map['price_reason'] = Variable<String>(priceReason.value);
    }
    if (amountSantim.present) {
      map['amount_santim'] = Variable<int>(amountSantim.value);
    }
    if (discountSantim.present) {
      map['discount_santim'] = Variable<int>(discountSantim.value);
    }
    if (taxRateBp.present) {
      map['tax_rate_bp'] = Variable<int>(taxRateBp.value);
    }
    if (taxSantim.present) {
      map['tax_santim'] = Variable<int>(taxSantim.value);
    }
    if (totalSantim.present) {
      map['total_santim'] = Variable<int>(totalSantim.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalSaleLinesCompanion(')
          ..write('id: $id, ')
          ..write('saleId: $saleId, ')
          ..write('position: $position, ')
          ..write('productId: $productId, ')
          ..write('productName: $productName, ')
          ..write('productUnitId: $productUnitId, ')
          ..write('unitKey: $unitKey, ')
          ..write('unitName: $unitName, ')
          ..write('factorMilli: $factorMilli, ')
          ..write('quantityMilli: $quantityMilli, ')
          ..write('listPriceSantim: $listPriceSantim, ')
          ..write('priceSantim: $priceSantim, ')
          ..write('priceReason: $priceReason, ')
          ..write('amountSantim: $amountSantim, ')
          ..write('discountSantim: $discountSantim, ')
          ..write('taxRateBp: $taxRateBp, ')
          ..write('taxSantim: $taxSantim, ')
          ..write('totalSantim: $totalSantim, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalReturnsTable extends LocalReturns
    with TableInfo<$LocalReturnsTable, LocalReturnRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalReturnsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _saleIdMeta = const VerificationMeta('saleId');
  @override
  late final GeneratedColumn<String> saleId = GeneratedColumn<String>(
    'sale_id',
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
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<String> number = GeneratedColumn<String>(
    'number',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _taxSantimMeta = const VerificationMeta(
    'taxSantim',
  );
  @override
  late final GeneratedColumn<int> taxSantim = GeneratedColumn<int>(
    'tax_santim',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalSantimMeta = const VerificationMeta(
    'totalSantim',
  );
  @override
  late final GeneratedColumn<int> totalSantim = GeneratedColumn<int>(
    'total_santim',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actorUserIdMeta = const VerificationMeta(
    'actorUserId',
  );
  @override
  late final GeneratedColumn<String> actorUserId = GeneratedColumn<String>(
    'actor_user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actorNameMeta = const VerificationMeta(
    'actorName',
  );
  @override
  late final GeneratedColumn<String> actorName = GeneratedColumn<String>(
    'actor_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  @override
  late final GeneratedColumn<DateTime> occurredAt = GeneratedColumn<DateTime>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _creditSantimMeta = const VerificationMeta(
    'creditSantim',
  );
  @override
  late final GeneratedColumn<int> creditSantim = GeneratedColumn<int>(
    'credit_santim',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    businessId,
    saleId,
    locationId,
    number,
    reason,
    taxSantim,
    totalSantim,
    actorUserId,
    actorName,
    occurredAt,
    status,
    creditSantim,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_returns';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalReturnRow> instance, {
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
    if (data.containsKey('sale_id')) {
      context.handle(
        _saleIdMeta,
        saleId.isAcceptableOrUnknown(data['sale_id']!, _saleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_saleIdMeta);
    }
    if (data.containsKey('location_id')) {
      context.handle(
        _locationIdMeta,
        locationId.isAcceptableOrUnknown(data['location_id']!, _locationIdMeta),
      );
    } else if (isInserting) {
      context.missing(_locationIdMeta);
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    } else if (isInserting) {
      context.missing(_reasonMeta);
    }
    if (data.containsKey('tax_santim')) {
      context.handle(
        _taxSantimMeta,
        taxSantim.isAcceptableOrUnknown(data['tax_santim']!, _taxSantimMeta),
      );
    } else if (isInserting) {
      context.missing(_taxSantimMeta);
    }
    if (data.containsKey('total_santim')) {
      context.handle(
        _totalSantimMeta,
        totalSantim.isAcceptableOrUnknown(
          data['total_santim']!,
          _totalSantimMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalSantimMeta);
    }
    if (data.containsKey('actor_user_id')) {
      context.handle(
        _actorUserIdMeta,
        actorUserId.isAcceptableOrUnknown(
          data['actor_user_id']!,
          _actorUserIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_actorUserIdMeta);
    }
    if (data.containsKey('actor_name')) {
      context.handle(
        _actorNameMeta,
        actorName.isAcceptableOrUnknown(data['actor_name']!, _actorNameMeta),
      );
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('credit_santim')) {
      context.handle(
        _creditSantimMeta,
        creditSantim.isAcceptableOrUnknown(
          data['credit_santim']!,
          _creditSantimMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalReturnRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalReturnRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      businessId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}business_id'],
      )!,
      saleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sale_id'],
      )!,
      locationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location_id'],
      )!,
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}number'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      )!,
      taxSantim: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tax_santim'],
      )!,
      totalSantim: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_santim'],
      )!,
      actorUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}actor_user_id'],
      )!,
      actorName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}actor_name'],
      ),
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}occurred_at'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      creditSantim: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}credit_santim'],
      )!,
    );
  }

  @override
  $LocalReturnsTable createAlias(String alias) {
    return $LocalReturnsTable(attachedDatabase, alias);
  }
}

class LocalReturnRow extends DataClass implements Insertable<LocalReturnRow> {
  final String id;
  final String businessId;
  final String saleId;
  final String locationId;
  final String number;
  final String reason;
  final int taxSantim;
  final int totalSantim;
  final String actorUserId;
  final String? actorName;
  final DateTime occurredAt;
  final String status;

  /// The part taken off what the customer owes (schema 8, slice 6 §4.5).
  final int creditSantim;
  const LocalReturnRow({
    required this.id,
    required this.businessId,
    required this.saleId,
    required this.locationId,
    required this.number,
    required this.reason,
    required this.taxSantim,
    required this.totalSantim,
    required this.actorUserId,
    this.actorName,
    required this.occurredAt,
    required this.status,
    required this.creditSantim,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['business_id'] = Variable<String>(businessId);
    map['sale_id'] = Variable<String>(saleId);
    map['location_id'] = Variable<String>(locationId);
    map['number'] = Variable<String>(number);
    map['reason'] = Variable<String>(reason);
    map['tax_santim'] = Variable<int>(taxSantim);
    map['total_santim'] = Variable<int>(totalSantim);
    map['actor_user_id'] = Variable<String>(actorUserId);
    if (!nullToAbsent || actorName != null) {
      map['actor_name'] = Variable<String>(actorName);
    }
    map['occurred_at'] = Variable<DateTime>(occurredAt);
    map['status'] = Variable<String>(status);
    map['credit_santim'] = Variable<int>(creditSantim);
    return map;
  }

  LocalReturnsCompanion toCompanion(bool nullToAbsent) {
    return LocalReturnsCompanion(
      id: Value(id),
      businessId: Value(businessId),
      saleId: Value(saleId),
      locationId: Value(locationId),
      number: Value(number),
      reason: Value(reason),
      taxSantim: Value(taxSantim),
      totalSantim: Value(totalSantim),
      actorUserId: Value(actorUserId),
      actorName: actorName == null && nullToAbsent
          ? const Value.absent()
          : Value(actorName),
      occurredAt: Value(occurredAt),
      status: Value(status),
      creditSantim: Value(creditSantim),
    );
  }

  factory LocalReturnRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalReturnRow(
      id: serializer.fromJson<String>(json['id']),
      businessId: serializer.fromJson<String>(json['businessId']),
      saleId: serializer.fromJson<String>(json['saleId']),
      locationId: serializer.fromJson<String>(json['locationId']),
      number: serializer.fromJson<String>(json['number']),
      reason: serializer.fromJson<String>(json['reason']),
      taxSantim: serializer.fromJson<int>(json['taxSantim']),
      totalSantim: serializer.fromJson<int>(json['totalSantim']),
      actorUserId: serializer.fromJson<String>(json['actorUserId']),
      actorName: serializer.fromJson<String?>(json['actorName']),
      occurredAt: serializer.fromJson<DateTime>(json['occurredAt']),
      status: serializer.fromJson<String>(json['status']),
      creditSantim: serializer.fromJson<int>(json['creditSantim']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'businessId': serializer.toJson<String>(businessId),
      'saleId': serializer.toJson<String>(saleId),
      'locationId': serializer.toJson<String>(locationId),
      'number': serializer.toJson<String>(number),
      'reason': serializer.toJson<String>(reason),
      'taxSantim': serializer.toJson<int>(taxSantim),
      'totalSantim': serializer.toJson<int>(totalSantim),
      'actorUserId': serializer.toJson<String>(actorUserId),
      'actorName': serializer.toJson<String?>(actorName),
      'occurredAt': serializer.toJson<DateTime>(occurredAt),
      'status': serializer.toJson<String>(status),
      'creditSantim': serializer.toJson<int>(creditSantim),
    };
  }

  LocalReturnRow copyWith({
    String? id,
    String? businessId,
    String? saleId,
    String? locationId,
    String? number,
    String? reason,
    int? taxSantim,
    int? totalSantim,
    String? actorUserId,
    Value<String?> actorName = const Value.absent(),
    DateTime? occurredAt,
    String? status,
    int? creditSantim,
  }) => LocalReturnRow(
    id: id ?? this.id,
    businessId: businessId ?? this.businessId,
    saleId: saleId ?? this.saleId,
    locationId: locationId ?? this.locationId,
    number: number ?? this.number,
    reason: reason ?? this.reason,
    taxSantim: taxSantim ?? this.taxSantim,
    totalSantim: totalSantim ?? this.totalSantim,
    actorUserId: actorUserId ?? this.actorUserId,
    actorName: actorName.present ? actorName.value : this.actorName,
    occurredAt: occurredAt ?? this.occurredAt,
    status: status ?? this.status,
    creditSantim: creditSantim ?? this.creditSantim,
  );
  LocalReturnRow copyWithCompanion(LocalReturnsCompanion data) {
    return LocalReturnRow(
      id: data.id.present ? data.id.value : this.id,
      businessId: data.businessId.present
          ? data.businessId.value
          : this.businessId,
      saleId: data.saleId.present ? data.saleId.value : this.saleId,
      locationId: data.locationId.present
          ? data.locationId.value
          : this.locationId,
      number: data.number.present ? data.number.value : this.number,
      reason: data.reason.present ? data.reason.value : this.reason,
      taxSantim: data.taxSantim.present ? data.taxSantim.value : this.taxSantim,
      totalSantim: data.totalSantim.present
          ? data.totalSantim.value
          : this.totalSantim,
      actorUserId: data.actorUserId.present
          ? data.actorUserId.value
          : this.actorUserId,
      actorName: data.actorName.present ? data.actorName.value : this.actorName,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      status: data.status.present ? data.status.value : this.status,
      creditSantim: data.creditSantim.present
          ? data.creditSantim.value
          : this.creditSantim,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalReturnRow(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('saleId: $saleId, ')
          ..write('locationId: $locationId, ')
          ..write('number: $number, ')
          ..write('reason: $reason, ')
          ..write('taxSantim: $taxSantim, ')
          ..write('totalSantim: $totalSantim, ')
          ..write('actorUserId: $actorUserId, ')
          ..write('actorName: $actorName, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('status: $status, ')
          ..write('creditSantim: $creditSantim')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    businessId,
    saleId,
    locationId,
    number,
    reason,
    taxSantim,
    totalSantim,
    actorUserId,
    actorName,
    occurredAt,
    status,
    creditSantim,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalReturnRow &&
          other.id == this.id &&
          other.businessId == this.businessId &&
          other.saleId == this.saleId &&
          other.locationId == this.locationId &&
          other.number == this.number &&
          other.reason == this.reason &&
          other.taxSantim == this.taxSantim &&
          other.totalSantim == this.totalSantim &&
          other.actorUserId == this.actorUserId &&
          other.actorName == this.actorName &&
          other.occurredAt == this.occurredAt &&
          other.status == this.status &&
          other.creditSantim == this.creditSantim);
}

class LocalReturnsCompanion extends UpdateCompanion<LocalReturnRow> {
  final Value<String> id;
  final Value<String> businessId;
  final Value<String> saleId;
  final Value<String> locationId;
  final Value<String> number;
  final Value<String> reason;
  final Value<int> taxSantim;
  final Value<int> totalSantim;
  final Value<String> actorUserId;
  final Value<String?> actorName;
  final Value<DateTime> occurredAt;
  final Value<String> status;
  final Value<int> creditSantim;
  final Value<int> rowid;
  const LocalReturnsCompanion({
    this.id = const Value.absent(),
    this.businessId = const Value.absent(),
    this.saleId = const Value.absent(),
    this.locationId = const Value.absent(),
    this.number = const Value.absent(),
    this.reason = const Value.absent(),
    this.taxSantim = const Value.absent(),
    this.totalSantim = const Value.absent(),
    this.actorUserId = const Value.absent(),
    this.actorName = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.status = const Value.absent(),
    this.creditSantim = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalReturnsCompanion.insert({
    required String id,
    required String businessId,
    required String saleId,
    required String locationId,
    required String number,
    required String reason,
    required int taxSantim,
    required int totalSantim,
    required String actorUserId,
    this.actorName = const Value.absent(),
    required DateTime occurredAt,
    this.status = const Value.absent(),
    this.creditSantim = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       businessId = Value(businessId),
       saleId = Value(saleId),
       locationId = Value(locationId),
       number = Value(number),
       reason = Value(reason),
       taxSantim = Value(taxSantim),
       totalSantim = Value(totalSantim),
       actorUserId = Value(actorUserId),
       occurredAt = Value(occurredAt);
  static Insertable<LocalReturnRow> custom({
    Expression<String>? id,
    Expression<String>? businessId,
    Expression<String>? saleId,
    Expression<String>? locationId,
    Expression<String>? number,
    Expression<String>? reason,
    Expression<int>? taxSantim,
    Expression<int>? totalSantim,
    Expression<String>? actorUserId,
    Expression<String>? actorName,
    Expression<DateTime>? occurredAt,
    Expression<String>? status,
    Expression<int>? creditSantim,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (businessId != null) 'business_id': businessId,
      if (saleId != null) 'sale_id': saleId,
      if (locationId != null) 'location_id': locationId,
      if (number != null) 'number': number,
      if (reason != null) 'reason': reason,
      if (taxSantim != null) 'tax_santim': taxSantim,
      if (totalSantim != null) 'total_santim': totalSantim,
      if (actorUserId != null) 'actor_user_id': actorUserId,
      if (actorName != null) 'actor_name': actorName,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (status != null) 'status': status,
      if (creditSantim != null) 'credit_santim': creditSantim,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalReturnsCompanion copyWith({
    Value<String>? id,
    Value<String>? businessId,
    Value<String>? saleId,
    Value<String>? locationId,
    Value<String>? number,
    Value<String>? reason,
    Value<int>? taxSantim,
    Value<int>? totalSantim,
    Value<String>? actorUserId,
    Value<String?>? actorName,
    Value<DateTime>? occurredAt,
    Value<String>? status,
    Value<int>? creditSantim,
    Value<int>? rowid,
  }) {
    return LocalReturnsCompanion(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      saleId: saleId ?? this.saleId,
      locationId: locationId ?? this.locationId,
      number: number ?? this.number,
      reason: reason ?? this.reason,
      taxSantim: taxSantim ?? this.taxSantim,
      totalSantim: totalSantim ?? this.totalSantim,
      actorUserId: actorUserId ?? this.actorUserId,
      actorName: actorName ?? this.actorName,
      occurredAt: occurredAt ?? this.occurredAt,
      status: status ?? this.status,
      creditSantim: creditSantim ?? this.creditSantim,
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
    if (saleId.present) {
      map['sale_id'] = Variable<String>(saleId.value);
    }
    if (locationId.present) {
      map['location_id'] = Variable<String>(locationId.value);
    }
    if (number.present) {
      map['number'] = Variable<String>(number.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (taxSantim.present) {
      map['tax_santim'] = Variable<int>(taxSantim.value);
    }
    if (totalSantim.present) {
      map['total_santim'] = Variable<int>(totalSantim.value);
    }
    if (actorUserId.present) {
      map['actor_user_id'] = Variable<String>(actorUserId.value);
    }
    if (actorName.present) {
      map['actor_name'] = Variable<String>(actorName.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<DateTime>(occurredAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (creditSantim.present) {
      map['credit_santim'] = Variable<int>(creditSantim.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalReturnsCompanion(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('saleId: $saleId, ')
          ..write('locationId: $locationId, ')
          ..write('number: $number, ')
          ..write('reason: $reason, ')
          ..write('taxSantim: $taxSantim, ')
          ..write('totalSantim: $totalSantim, ')
          ..write('actorUserId: $actorUserId, ')
          ..write('actorName: $actorName, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('status: $status, ')
          ..write('creditSantim: $creditSantim, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalReturnLinesTable extends LocalReturnLines
    with TableInfo<$LocalReturnLinesTable, LocalReturnLineRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalReturnLinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _returnIdMeta = const VerificationMeta(
    'returnId',
  );
  @override
  late final GeneratedColumn<String> returnId = GeneratedColumn<String>(
    'return_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES local_returns (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _saleLineIdMeta = const VerificationMeta(
    'saleLineId',
  );
  @override
  late final GeneratedColumn<String> saleLineId = GeneratedColumn<String>(
    'sale_line_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityMilliMeta = const VerificationMeta(
    'quantityMilli',
  );
  @override
  late final GeneratedColumn<int> quantityMilli = GeneratedColumn<int>(
    'quantity_milli',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _restockMeta = const VerificationMeta(
    'restock',
  );
  @override
  late final GeneratedColumn<bool> restock = GeneratedColumn<bool>(
    'restock',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("restock" IN (0, 1))',
    ),
  );
  static const VerificationMeta _taxSantimMeta = const VerificationMeta(
    'taxSantim',
  );
  @override
  late final GeneratedColumn<int> taxSantim = GeneratedColumn<int>(
    'tax_santim',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalSantimMeta = const VerificationMeta(
    'totalSantim',
  );
  @override
  late final GeneratedColumn<int> totalSantim = GeneratedColumn<int>(
    'total_santim',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    returnId,
    saleLineId,
    quantityMilli,
    restock,
    taxSantim,
    totalSantim,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_return_lines';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalReturnLineRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('return_id')) {
      context.handle(
        _returnIdMeta,
        returnId.isAcceptableOrUnknown(data['return_id']!, _returnIdMeta),
      );
    } else if (isInserting) {
      context.missing(_returnIdMeta);
    }
    if (data.containsKey('sale_line_id')) {
      context.handle(
        _saleLineIdMeta,
        saleLineId.isAcceptableOrUnknown(
          data['sale_line_id']!,
          _saleLineIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_saleLineIdMeta);
    }
    if (data.containsKey('quantity_milli')) {
      context.handle(
        _quantityMilliMeta,
        quantityMilli.isAcceptableOrUnknown(
          data['quantity_milli']!,
          _quantityMilliMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_quantityMilliMeta);
    }
    if (data.containsKey('restock')) {
      context.handle(
        _restockMeta,
        restock.isAcceptableOrUnknown(data['restock']!, _restockMeta),
      );
    } else if (isInserting) {
      context.missing(_restockMeta);
    }
    if (data.containsKey('tax_santim')) {
      context.handle(
        _taxSantimMeta,
        taxSantim.isAcceptableOrUnknown(data['tax_santim']!, _taxSantimMeta),
      );
    } else if (isInserting) {
      context.missing(_taxSantimMeta);
    }
    if (data.containsKey('total_santim')) {
      context.handle(
        _totalSantimMeta,
        totalSantim.isAcceptableOrUnknown(
          data['total_santim']!,
          _totalSantimMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalSantimMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalReturnLineRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalReturnLineRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      returnId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}return_id'],
      )!,
      saleLineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sale_line_id'],
      )!,
      quantityMilli: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity_milli'],
      )!,
      restock: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}restock'],
      )!,
      taxSantim: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tax_santim'],
      )!,
      totalSantim: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_santim'],
      )!,
    );
  }

  @override
  $LocalReturnLinesTable createAlias(String alias) {
    return $LocalReturnLinesTable(attachedDatabase, alias);
  }
}

class LocalReturnLineRow extends DataClass
    implements Insertable<LocalReturnLineRow> {
  final String id;
  final String returnId;
  final String saleLineId;
  final int quantityMilli;
  final bool restock;
  final int taxSantim;
  final int totalSantim;
  const LocalReturnLineRow({
    required this.id,
    required this.returnId,
    required this.saleLineId,
    required this.quantityMilli,
    required this.restock,
    required this.taxSantim,
    required this.totalSantim,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['return_id'] = Variable<String>(returnId);
    map['sale_line_id'] = Variable<String>(saleLineId);
    map['quantity_milli'] = Variable<int>(quantityMilli);
    map['restock'] = Variable<bool>(restock);
    map['tax_santim'] = Variable<int>(taxSantim);
    map['total_santim'] = Variable<int>(totalSantim);
    return map;
  }

  LocalReturnLinesCompanion toCompanion(bool nullToAbsent) {
    return LocalReturnLinesCompanion(
      id: Value(id),
      returnId: Value(returnId),
      saleLineId: Value(saleLineId),
      quantityMilli: Value(quantityMilli),
      restock: Value(restock),
      taxSantim: Value(taxSantim),
      totalSantim: Value(totalSantim),
    );
  }

  factory LocalReturnLineRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalReturnLineRow(
      id: serializer.fromJson<String>(json['id']),
      returnId: serializer.fromJson<String>(json['returnId']),
      saleLineId: serializer.fromJson<String>(json['saleLineId']),
      quantityMilli: serializer.fromJson<int>(json['quantityMilli']),
      restock: serializer.fromJson<bool>(json['restock']),
      taxSantim: serializer.fromJson<int>(json['taxSantim']),
      totalSantim: serializer.fromJson<int>(json['totalSantim']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'returnId': serializer.toJson<String>(returnId),
      'saleLineId': serializer.toJson<String>(saleLineId),
      'quantityMilli': serializer.toJson<int>(quantityMilli),
      'restock': serializer.toJson<bool>(restock),
      'taxSantim': serializer.toJson<int>(taxSantim),
      'totalSantim': serializer.toJson<int>(totalSantim),
    };
  }

  LocalReturnLineRow copyWith({
    String? id,
    String? returnId,
    String? saleLineId,
    int? quantityMilli,
    bool? restock,
    int? taxSantim,
    int? totalSantim,
  }) => LocalReturnLineRow(
    id: id ?? this.id,
    returnId: returnId ?? this.returnId,
    saleLineId: saleLineId ?? this.saleLineId,
    quantityMilli: quantityMilli ?? this.quantityMilli,
    restock: restock ?? this.restock,
    taxSantim: taxSantim ?? this.taxSantim,
    totalSantim: totalSantim ?? this.totalSantim,
  );
  LocalReturnLineRow copyWithCompanion(LocalReturnLinesCompanion data) {
    return LocalReturnLineRow(
      id: data.id.present ? data.id.value : this.id,
      returnId: data.returnId.present ? data.returnId.value : this.returnId,
      saleLineId: data.saleLineId.present
          ? data.saleLineId.value
          : this.saleLineId,
      quantityMilli: data.quantityMilli.present
          ? data.quantityMilli.value
          : this.quantityMilli,
      restock: data.restock.present ? data.restock.value : this.restock,
      taxSantim: data.taxSantim.present ? data.taxSantim.value : this.taxSantim,
      totalSantim: data.totalSantim.present
          ? data.totalSantim.value
          : this.totalSantim,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalReturnLineRow(')
          ..write('id: $id, ')
          ..write('returnId: $returnId, ')
          ..write('saleLineId: $saleLineId, ')
          ..write('quantityMilli: $quantityMilli, ')
          ..write('restock: $restock, ')
          ..write('taxSantim: $taxSantim, ')
          ..write('totalSantim: $totalSantim')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    returnId,
    saleLineId,
    quantityMilli,
    restock,
    taxSantim,
    totalSantim,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalReturnLineRow &&
          other.id == this.id &&
          other.returnId == this.returnId &&
          other.saleLineId == this.saleLineId &&
          other.quantityMilli == this.quantityMilli &&
          other.restock == this.restock &&
          other.taxSantim == this.taxSantim &&
          other.totalSantim == this.totalSantim);
}

class LocalReturnLinesCompanion extends UpdateCompanion<LocalReturnLineRow> {
  final Value<String> id;
  final Value<String> returnId;
  final Value<String> saleLineId;
  final Value<int> quantityMilli;
  final Value<bool> restock;
  final Value<int> taxSantim;
  final Value<int> totalSantim;
  final Value<int> rowid;
  const LocalReturnLinesCompanion({
    this.id = const Value.absent(),
    this.returnId = const Value.absent(),
    this.saleLineId = const Value.absent(),
    this.quantityMilli = const Value.absent(),
    this.restock = const Value.absent(),
    this.taxSantim = const Value.absent(),
    this.totalSantim = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalReturnLinesCompanion.insert({
    required String id,
    required String returnId,
    required String saleLineId,
    required int quantityMilli,
    required bool restock,
    required int taxSantim,
    required int totalSantim,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       returnId = Value(returnId),
       saleLineId = Value(saleLineId),
       quantityMilli = Value(quantityMilli),
       restock = Value(restock),
       taxSantim = Value(taxSantim),
       totalSantim = Value(totalSantim);
  static Insertable<LocalReturnLineRow> custom({
    Expression<String>? id,
    Expression<String>? returnId,
    Expression<String>? saleLineId,
    Expression<int>? quantityMilli,
    Expression<bool>? restock,
    Expression<int>? taxSantim,
    Expression<int>? totalSantim,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (returnId != null) 'return_id': returnId,
      if (saleLineId != null) 'sale_line_id': saleLineId,
      if (quantityMilli != null) 'quantity_milli': quantityMilli,
      if (restock != null) 'restock': restock,
      if (taxSantim != null) 'tax_santim': taxSantim,
      if (totalSantim != null) 'total_santim': totalSantim,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalReturnLinesCompanion copyWith({
    Value<String>? id,
    Value<String>? returnId,
    Value<String>? saleLineId,
    Value<int>? quantityMilli,
    Value<bool>? restock,
    Value<int>? taxSantim,
    Value<int>? totalSantim,
    Value<int>? rowid,
  }) {
    return LocalReturnLinesCompanion(
      id: id ?? this.id,
      returnId: returnId ?? this.returnId,
      saleLineId: saleLineId ?? this.saleLineId,
      quantityMilli: quantityMilli ?? this.quantityMilli,
      restock: restock ?? this.restock,
      taxSantim: taxSantim ?? this.taxSantim,
      totalSantim: totalSantim ?? this.totalSantim,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (returnId.present) {
      map['return_id'] = Variable<String>(returnId.value);
    }
    if (saleLineId.present) {
      map['sale_line_id'] = Variable<String>(saleLineId.value);
    }
    if (quantityMilli.present) {
      map['quantity_milli'] = Variable<int>(quantityMilli.value);
    }
    if (restock.present) {
      map['restock'] = Variable<bool>(restock.value);
    }
    if (taxSantim.present) {
      map['tax_santim'] = Variable<int>(taxSantim.value);
    }
    if (totalSantim.present) {
      map['total_santim'] = Variable<int>(totalSantim.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalReturnLinesCompanion(')
          ..write('id: $id, ')
          ..write('returnId: $returnId, ')
          ..write('saleLineId: $saleLineId, ')
          ..write('quantityMilli: $quantityMilli, ')
          ..write('restock: $restock, ')
          ..write('taxSantim: $taxSantim, ')
          ..write('totalSantim: $totalSantim, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalCustomerPaymentsTable extends LocalCustomerPayments
    with TableInfo<$LocalCustomerPaymentsTable, LocalCustomerPaymentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalCustomerPaymentsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _customerIdMeta = const VerificationMeta(
    'customerId',
  );
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customerNameMeta = const VerificationMeta(
    'customerName',
  );
  @override
  late final GeneratedColumn<String> customerName = GeneratedColumn<String>(
    'customer_name',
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
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<String> number = GeneratedColumn<String>(
    'number',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalSantimMeta = const VerificationMeta(
    'totalSantim',
  );
  @override
  late final GeneratedColumn<int> totalSantim = GeneratedColumn<int>(
    'total_santim',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _owedAfterSantimMeta = const VerificationMeta(
    'owedAfterSantim',
  );
  @override
  late final GeneratedColumn<int> owedAfterSantim = GeneratedColumn<int>(
    'owed_after_santim',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actorUserIdMeta = const VerificationMeta(
    'actorUserId',
  );
  @override
  late final GeneratedColumn<String> actorUserId = GeneratedColumn<String>(
    'actor_user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actorNameMeta = const VerificationMeta(
    'actorName',
  );
  @override
  late final GeneratedColumn<String> actorName = GeneratedColumn<String>(
    'actor_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  @override
  late final GeneratedColumn<DateTime> occurredAt = GeneratedColumn<DateTime>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    businessId,
    customerId,
    customerName,
    locationId,
    number,
    totalSantim,
    owedAfterSantim,
    actorUserId,
    actorName,
    occurredAt,
    status,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_customer_payments';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalCustomerPaymentRow> instance, {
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
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_customerIdMeta);
    }
    if (data.containsKey('customer_name')) {
      context.handle(
        _customerNameMeta,
        customerName.isAcceptableOrUnknown(
          data['customer_name']!,
          _customerNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_customerNameMeta);
    }
    if (data.containsKey('location_id')) {
      context.handle(
        _locationIdMeta,
        locationId.isAcceptableOrUnknown(data['location_id']!, _locationIdMeta),
      );
    } else if (isInserting) {
      context.missing(_locationIdMeta);
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('total_santim')) {
      context.handle(
        _totalSantimMeta,
        totalSantim.isAcceptableOrUnknown(
          data['total_santim']!,
          _totalSantimMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalSantimMeta);
    }
    if (data.containsKey('owed_after_santim')) {
      context.handle(
        _owedAfterSantimMeta,
        owedAfterSantim.isAcceptableOrUnknown(
          data['owed_after_santim']!,
          _owedAfterSantimMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_owedAfterSantimMeta);
    }
    if (data.containsKey('actor_user_id')) {
      context.handle(
        _actorUserIdMeta,
        actorUserId.isAcceptableOrUnknown(
          data['actor_user_id']!,
          _actorUserIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_actorUserIdMeta);
    }
    if (data.containsKey('actor_name')) {
      context.handle(
        _actorNameMeta,
        actorName.isAcceptableOrUnknown(data['actor_name']!, _actorNameMeta),
      );
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalCustomerPaymentRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalCustomerPaymentRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      businessId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}business_id'],
      )!,
      customerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_id'],
      )!,
      customerName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_name'],
      )!,
      locationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location_id'],
      )!,
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}number'],
      )!,
      totalSantim: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_santim'],
      )!,
      owedAfterSantim: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}owed_after_santim'],
      )!,
      actorUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}actor_user_id'],
      )!,
      actorName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}actor_name'],
      ),
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}occurred_at'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
    );
  }

  @override
  $LocalCustomerPaymentsTable createAlias(String alias) {
    return $LocalCustomerPaymentsTable(attachedDatabase, alias);
  }
}

class LocalCustomerPaymentRow extends DataClass
    implements Insertable<LocalCustomerPaymentRow> {
  final String id;
  final String businessId;
  final String customerId;
  final String customerName;
  final String locationId;
  final String number;
  final int totalSantim;

  /// What they owed after it, as this phone knew it.
  final int owedAfterSantim;
  final String actorUserId;
  final String? actorName;
  final DateTime occurredAt;
  final String status;
  const LocalCustomerPaymentRow({
    required this.id,
    required this.businessId,
    required this.customerId,
    required this.customerName,
    required this.locationId,
    required this.number,
    required this.totalSantim,
    required this.owedAfterSantim,
    required this.actorUserId,
    this.actorName,
    required this.occurredAt,
    required this.status,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['business_id'] = Variable<String>(businessId);
    map['customer_id'] = Variable<String>(customerId);
    map['customer_name'] = Variable<String>(customerName);
    map['location_id'] = Variable<String>(locationId);
    map['number'] = Variable<String>(number);
    map['total_santim'] = Variable<int>(totalSantim);
    map['owed_after_santim'] = Variable<int>(owedAfterSantim);
    map['actor_user_id'] = Variable<String>(actorUserId);
    if (!nullToAbsent || actorName != null) {
      map['actor_name'] = Variable<String>(actorName);
    }
    map['occurred_at'] = Variable<DateTime>(occurredAt);
    map['status'] = Variable<String>(status);
    return map;
  }

  LocalCustomerPaymentsCompanion toCompanion(bool nullToAbsent) {
    return LocalCustomerPaymentsCompanion(
      id: Value(id),
      businessId: Value(businessId),
      customerId: Value(customerId),
      customerName: Value(customerName),
      locationId: Value(locationId),
      number: Value(number),
      totalSantim: Value(totalSantim),
      owedAfterSantim: Value(owedAfterSantim),
      actorUserId: Value(actorUserId),
      actorName: actorName == null && nullToAbsent
          ? const Value.absent()
          : Value(actorName),
      occurredAt: Value(occurredAt),
      status: Value(status),
    );
  }

  factory LocalCustomerPaymentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalCustomerPaymentRow(
      id: serializer.fromJson<String>(json['id']),
      businessId: serializer.fromJson<String>(json['businessId']),
      customerId: serializer.fromJson<String>(json['customerId']),
      customerName: serializer.fromJson<String>(json['customerName']),
      locationId: serializer.fromJson<String>(json['locationId']),
      number: serializer.fromJson<String>(json['number']),
      totalSantim: serializer.fromJson<int>(json['totalSantim']),
      owedAfterSantim: serializer.fromJson<int>(json['owedAfterSantim']),
      actorUserId: serializer.fromJson<String>(json['actorUserId']),
      actorName: serializer.fromJson<String?>(json['actorName']),
      occurredAt: serializer.fromJson<DateTime>(json['occurredAt']),
      status: serializer.fromJson<String>(json['status']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'businessId': serializer.toJson<String>(businessId),
      'customerId': serializer.toJson<String>(customerId),
      'customerName': serializer.toJson<String>(customerName),
      'locationId': serializer.toJson<String>(locationId),
      'number': serializer.toJson<String>(number),
      'totalSantim': serializer.toJson<int>(totalSantim),
      'owedAfterSantim': serializer.toJson<int>(owedAfterSantim),
      'actorUserId': serializer.toJson<String>(actorUserId),
      'actorName': serializer.toJson<String?>(actorName),
      'occurredAt': serializer.toJson<DateTime>(occurredAt),
      'status': serializer.toJson<String>(status),
    };
  }

  LocalCustomerPaymentRow copyWith({
    String? id,
    String? businessId,
    String? customerId,
    String? customerName,
    String? locationId,
    String? number,
    int? totalSantim,
    int? owedAfterSantim,
    String? actorUserId,
    Value<String?> actorName = const Value.absent(),
    DateTime? occurredAt,
    String? status,
  }) => LocalCustomerPaymentRow(
    id: id ?? this.id,
    businessId: businessId ?? this.businessId,
    customerId: customerId ?? this.customerId,
    customerName: customerName ?? this.customerName,
    locationId: locationId ?? this.locationId,
    number: number ?? this.number,
    totalSantim: totalSantim ?? this.totalSantim,
    owedAfterSantim: owedAfterSantim ?? this.owedAfterSantim,
    actorUserId: actorUserId ?? this.actorUserId,
    actorName: actorName.present ? actorName.value : this.actorName,
    occurredAt: occurredAt ?? this.occurredAt,
    status: status ?? this.status,
  );
  LocalCustomerPaymentRow copyWithCompanion(
    LocalCustomerPaymentsCompanion data,
  ) {
    return LocalCustomerPaymentRow(
      id: data.id.present ? data.id.value : this.id,
      businessId: data.businessId.present
          ? data.businessId.value
          : this.businessId,
      customerId: data.customerId.present
          ? data.customerId.value
          : this.customerId,
      customerName: data.customerName.present
          ? data.customerName.value
          : this.customerName,
      locationId: data.locationId.present
          ? data.locationId.value
          : this.locationId,
      number: data.number.present ? data.number.value : this.number,
      totalSantim: data.totalSantim.present
          ? data.totalSantim.value
          : this.totalSantim,
      owedAfterSantim: data.owedAfterSantim.present
          ? data.owedAfterSantim.value
          : this.owedAfterSantim,
      actorUserId: data.actorUserId.present
          ? data.actorUserId.value
          : this.actorUserId,
      actorName: data.actorName.present ? data.actorName.value : this.actorName,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalCustomerPaymentRow(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('customerId: $customerId, ')
          ..write('customerName: $customerName, ')
          ..write('locationId: $locationId, ')
          ..write('number: $number, ')
          ..write('totalSantim: $totalSantim, ')
          ..write('owedAfterSantim: $owedAfterSantim, ')
          ..write('actorUserId: $actorUserId, ')
          ..write('actorName: $actorName, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    businessId,
    customerId,
    customerName,
    locationId,
    number,
    totalSantim,
    owedAfterSantim,
    actorUserId,
    actorName,
    occurredAt,
    status,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalCustomerPaymentRow &&
          other.id == this.id &&
          other.businessId == this.businessId &&
          other.customerId == this.customerId &&
          other.customerName == this.customerName &&
          other.locationId == this.locationId &&
          other.number == this.number &&
          other.totalSantim == this.totalSantim &&
          other.owedAfterSantim == this.owedAfterSantim &&
          other.actorUserId == this.actorUserId &&
          other.actorName == this.actorName &&
          other.occurredAt == this.occurredAt &&
          other.status == this.status);
}

class LocalCustomerPaymentsCompanion
    extends UpdateCompanion<LocalCustomerPaymentRow> {
  final Value<String> id;
  final Value<String> businessId;
  final Value<String> customerId;
  final Value<String> customerName;
  final Value<String> locationId;
  final Value<String> number;
  final Value<int> totalSantim;
  final Value<int> owedAfterSantim;
  final Value<String> actorUserId;
  final Value<String?> actorName;
  final Value<DateTime> occurredAt;
  final Value<String> status;
  final Value<int> rowid;
  const LocalCustomerPaymentsCompanion({
    this.id = const Value.absent(),
    this.businessId = const Value.absent(),
    this.customerId = const Value.absent(),
    this.customerName = const Value.absent(),
    this.locationId = const Value.absent(),
    this.number = const Value.absent(),
    this.totalSantim = const Value.absent(),
    this.owedAfterSantim = const Value.absent(),
    this.actorUserId = const Value.absent(),
    this.actorName = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.status = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalCustomerPaymentsCompanion.insert({
    required String id,
    required String businessId,
    required String customerId,
    required String customerName,
    required String locationId,
    required String number,
    required int totalSantim,
    required int owedAfterSantim,
    required String actorUserId,
    this.actorName = const Value.absent(),
    required DateTime occurredAt,
    this.status = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       businessId = Value(businessId),
       customerId = Value(customerId),
       customerName = Value(customerName),
       locationId = Value(locationId),
       number = Value(number),
       totalSantim = Value(totalSantim),
       owedAfterSantim = Value(owedAfterSantim),
       actorUserId = Value(actorUserId),
       occurredAt = Value(occurredAt);
  static Insertable<LocalCustomerPaymentRow> custom({
    Expression<String>? id,
    Expression<String>? businessId,
    Expression<String>? customerId,
    Expression<String>? customerName,
    Expression<String>? locationId,
    Expression<String>? number,
    Expression<int>? totalSantim,
    Expression<int>? owedAfterSantim,
    Expression<String>? actorUserId,
    Expression<String>? actorName,
    Expression<DateTime>? occurredAt,
    Expression<String>? status,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (businessId != null) 'business_id': businessId,
      if (customerId != null) 'customer_id': customerId,
      if (customerName != null) 'customer_name': customerName,
      if (locationId != null) 'location_id': locationId,
      if (number != null) 'number': number,
      if (totalSantim != null) 'total_santim': totalSantim,
      if (owedAfterSantim != null) 'owed_after_santim': owedAfterSantim,
      if (actorUserId != null) 'actor_user_id': actorUserId,
      if (actorName != null) 'actor_name': actorName,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (status != null) 'status': status,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalCustomerPaymentsCompanion copyWith({
    Value<String>? id,
    Value<String>? businessId,
    Value<String>? customerId,
    Value<String>? customerName,
    Value<String>? locationId,
    Value<String>? number,
    Value<int>? totalSantim,
    Value<int>? owedAfterSantim,
    Value<String>? actorUserId,
    Value<String?>? actorName,
    Value<DateTime>? occurredAt,
    Value<String>? status,
    Value<int>? rowid,
  }) {
    return LocalCustomerPaymentsCompanion(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      locationId: locationId ?? this.locationId,
      number: number ?? this.number,
      totalSantim: totalSantim ?? this.totalSantim,
      owedAfterSantim: owedAfterSantim ?? this.owedAfterSantim,
      actorUserId: actorUserId ?? this.actorUserId,
      actorName: actorName ?? this.actorName,
      occurredAt: occurredAt ?? this.occurredAt,
      status: status ?? this.status,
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
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (customerName.present) {
      map['customer_name'] = Variable<String>(customerName.value);
    }
    if (locationId.present) {
      map['location_id'] = Variable<String>(locationId.value);
    }
    if (number.present) {
      map['number'] = Variable<String>(number.value);
    }
    if (totalSantim.present) {
      map['total_santim'] = Variable<int>(totalSantim.value);
    }
    if (owedAfterSantim.present) {
      map['owed_after_santim'] = Variable<int>(owedAfterSantim.value);
    }
    if (actorUserId.present) {
      map['actor_user_id'] = Variable<String>(actorUserId.value);
    }
    if (actorName.present) {
      map['actor_name'] = Variable<String>(actorName.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<DateTime>(occurredAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalCustomerPaymentsCompanion(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('customerId: $customerId, ')
          ..write('customerName: $customerName, ')
          ..write('locationId: $locationId, ')
          ..write('number: $number, ')
          ..write('totalSantim: $totalSantim, ')
          ..write('owedAfterSantim: $owedAfterSantim, ')
          ..write('actorUserId: $actorUserId, ')
          ..write('actorName: $actorName, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('status: $status, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalPaymentsTable extends LocalPayments
    with TableInfo<$LocalPaymentsTable, LocalPaymentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalPaymentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _saleIdMeta = const VerificationMeta('saleId');
  @override
  late final GeneratedColumn<String> saleId = GeneratedColumn<String>(
    'sale_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES local_sales (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _returnIdMeta = const VerificationMeta(
    'returnId',
  );
  @override
  late final GeneratedColumn<String> returnId = GeneratedColumn<String>(
    'return_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES local_returns (id) ON DELETE CASCADE',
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
  static const VerificationMeta _methodMeta = const VerificationMeta('method');
  @override
  late final GeneratedColumn<String> method = GeneratedColumn<String>(
    'method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountSantimMeta = const VerificationMeta(
    'amountSantim',
  );
  @override
  late final GeneratedColumn<int> amountSantim = GeneratedColumn<int>(
    'amount_santim',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tenderedSantimMeta = const VerificationMeta(
    'tenderedSantim',
  );
  @override
  late final GeneratedColumn<int> tenderedSantim = GeneratedColumn<int>(
    'tendered_santim',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _referenceMeta = const VerificationMeta(
    'reference',
  );
  @override
  late final GeneratedColumn<String> reference = GeneratedColumn<String>(
    'reference',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _customerPaymentIdMeta = const VerificationMeta(
    'customerPaymentId',
  );
  @override
  late final GeneratedColumn<String> customerPaymentId =
      GeneratedColumn<String>(
        'customer_payment_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES local_customer_payments (id) ON DELETE CASCADE',
        ),
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    saleId,
    returnId,
    position,
    method,
    amountSantim,
    tenderedSantim,
    reference,
    customerPaymentId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_payments';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalPaymentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('sale_id')) {
      context.handle(
        _saleIdMeta,
        saleId.isAcceptableOrUnknown(data['sale_id']!, _saleIdMeta),
      );
    }
    if (data.containsKey('return_id')) {
      context.handle(
        _returnIdMeta,
        returnId.isAcceptableOrUnknown(data['return_id']!, _returnIdMeta),
      );
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('method')) {
      context.handle(
        _methodMeta,
        method.isAcceptableOrUnknown(data['method']!, _methodMeta),
      );
    } else if (isInserting) {
      context.missing(_methodMeta);
    }
    if (data.containsKey('amount_santim')) {
      context.handle(
        _amountSantimMeta,
        amountSantim.isAcceptableOrUnknown(
          data['amount_santim']!,
          _amountSantimMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountSantimMeta);
    }
    if (data.containsKey('tendered_santim')) {
      context.handle(
        _tenderedSantimMeta,
        tenderedSantim.isAcceptableOrUnknown(
          data['tendered_santim']!,
          _tenderedSantimMeta,
        ),
      );
    }
    if (data.containsKey('reference')) {
      context.handle(
        _referenceMeta,
        reference.isAcceptableOrUnknown(data['reference']!, _referenceMeta),
      );
    }
    if (data.containsKey('customer_payment_id')) {
      context.handle(
        _customerPaymentIdMeta,
        customerPaymentId.isAcceptableOrUnknown(
          data['customer_payment_id']!,
          _customerPaymentIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalPaymentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalPaymentRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      saleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sale_id'],
      ),
      returnId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}return_id'],
      ),
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      method: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}method'],
      )!,
      amountSantim: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_santim'],
      )!,
      tenderedSantim: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tendered_santim'],
      ),
      reference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference'],
      ),
      customerPaymentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_payment_id'],
      ),
    );
  }

  @override
  $LocalPaymentsTable createAlias(String alias) {
    return $LocalPaymentsTable(attachedDatabase, alias);
  }
}

class LocalPaymentRow extends DataClass implements Insertable<LocalPaymentRow> {
  final String id;
  final String? saleId;
  final String? returnId;
  final int position;
  final String method;
  final int amountSantim;

  /// Cash only: what the customer gave.
  final int? tenderedSantim;
  final String? reference;

  /// Schema 8 (slice 6 §4.4).
  final String? customerPaymentId;
  const LocalPaymentRow({
    required this.id,
    this.saleId,
    this.returnId,
    required this.position,
    required this.method,
    required this.amountSantim,
    this.tenderedSantim,
    this.reference,
    this.customerPaymentId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || saleId != null) {
      map['sale_id'] = Variable<String>(saleId);
    }
    if (!nullToAbsent || returnId != null) {
      map['return_id'] = Variable<String>(returnId);
    }
    map['position'] = Variable<int>(position);
    map['method'] = Variable<String>(method);
    map['amount_santim'] = Variable<int>(amountSantim);
    if (!nullToAbsent || tenderedSantim != null) {
      map['tendered_santim'] = Variable<int>(tenderedSantim);
    }
    if (!nullToAbsent || reference != null) {
      map['reference'] = Variable<String>(reference);
    }
    if (!nullToAbsent || customerPaymentId != null) {
      map['customer_payment_id'] = Variable<String>(customerPaymentId);
    }
    return map;
  }

  LocalPaymentsCompanion toCompanion(bool nullToAbsent) {
    return LocalPaymentsCompanion(
      id: Value(id),
      saleId: saleId == null && nullToAbsent
          ? const Value.absent()
          : Value(saleId),
      returnId: returnId == null && nullToAbsent
          ? const Value.absent()
          : Value(returnId),
      position: Value(position),
      method: Value(method),
      amountSantim: Value(amountSantim),
      tenderedSantim: tenderedSantim == null && nullToAbsent
          ? const Value.absent()
          : Value(tenderedSantim),
      reference: reference == null && nullToAbsent
          ? const Value.absent()
          : Value(reference),
      customerPaymentId: customerPaymentId == null && nullToAbsent
          ? const Value.absent()
          : Value(customerPaymentId),
    );
  }

  factory LocalPaymentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalPaymentRow(
      id: serializer.fromJson<String>(json['id']),
      saleId: serializer.fromJson<String?>(json['saleId']),
      returnId: serializer.fromJson<String?>(json['returnId']),
      position: serializer.fromJson<int>(json['position']),
      method: serializer.fromJson<String>(json['method']),
      amountSantim: serializer.fromJson<int>(json['amountSantim']),
      tenderedSantim: serializer.fromJson<int?>(json['tenderedSantim']),
      reference: serializer.fromJson<String?>(json['reference']),
      customerPaymentId: serializer.fromJson<String?>(
        json['customerPaymentId'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'saleId': serializer.toJson<String?>(saleId),
      'returnId': serializer.toJson<String?>(returnId),
      'position': serializer.toJson<int>(position),
      'method': serializer.toJson<String>(method),
      'amountSantim': serializer.toJson<int>(amountSantim),
      'tenderedSantim': serializer.toJson<int?>(tenderedSantim),
      'reference': serializer.toJson<String?>(reference),
      'customerPaymentId': serializer.toJson<String?>(customerPaymentId),
    };
  }

  LocalPaymentRow copyWith({
    String? id,
    Value<String?> saleId = const Value.absent(),
    Value<String?> returnId = const Value.absent(),
    int? position,
    String? method,
    int? amountSantim,
    Value<int?> tenderedSantim = const Value.absent(),
    Value<String?> reference = const Value.absent(),
    Value<String?> customerPaymentId = const Value.absent(),
  }) => LocalPaymentRow(
    id: id ?? this.id,
    saleId: saleId.present ? saleId.value : this.saleId,
    returnId: returnId.present ? returnId.value : this.returnId,
    position: position ?? this.position,
    method: method ?? this.method,
    amountSantim: amountSantim ?? this.amountSantim,
    tenderedSantim: tenderedSantim.present
        ? tenderedSantim.value
        : this.tenderedSantim,
    reference: reference.present ? reference.value : this.reference,
    customerPaymentId: customerPaymentId.present
        ? customerPaymentId.value
        : this.customerPaymentId,
  );
  LocalPaymentRow copyWithCompanion(LocalPaymentsCompanion data) {
    return LocalPaymentRow(
      id: data.id.present ? data.id.value : this.id,
      saleId: data.saleId.present ? data.saleId.value : this.saleId,
      returnId: data.returnId.present ? data.returnId.value : this.returnId,
      position: data.position.present ? data.position.value : this.position,
      method: data.method.present ? data.method.value : this.method,
      amountSantim: data.amountSantim.present
          ? data.amountSantim.value
          : this.amountSantim,
      tenderedSantim: data.tenderedSantim.present
          ? data.tenderedSantim.value
          : this.tenderedSantim,
      reference: data.reference.present ? data.reference.value : this.reference,
      customerPaymentId: data.customerPaymentId.present
          ? data.customerPaymentId.value
          : this.customerPaymentId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalPaymentRow(')
          ..write('id: $id, ')
          ..write('saleId: $saleId, ')
          ..write('returnId: $returnId, ')
          ..write('position: $position, ')
          ..write('method: $method, ')
          ..write('amountSantim: $amountSantim, ')
          ..write('tenderedSantim: $tenderedSantim, ')
          ..write('reference: $reference, ')
          ..write('customerPaymentId: $customerPaymentId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    saleId,
    returnId,
    position,
    method,
    amountSantim,
    tenderedSantim,
    reference,
    customerPaymentId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalPaymentRow &&
          other.id == this.id &&
          other.saleId == this.saleId &&
          other.returnId == this.returnId &&
          other.position == this.position &&
          other.method == this.method &&
          other.amountSantim == this.amountSantim &&
          other.tenderedSantim == this.tenderedSantim &&
          other.reference == this.reference &&
          other.customerPaymentId == this.customerPaymentId);
}

class LocalPaymentsCompanion extends UpdateCompanion<LocalPaymentRow> {
  final Value<String> id;
  final Value<String?> saleId;
  final Value<String?> returnId;
  final Value<int> position;
  final Value<String> method;
  final Value<int> amountSantim;
  final Value<int?> tenderedSantim;
  final Value<String?> reference;
  final Value<String?> customerPaymentId;
  final Value<int> rowid;
  const LocalPaymentsCompanion({
    this.id = const Value.absent(),
    this.saleId = const Value.absent(),
    this.returnId = const Value.absent(),
    this.position = const Value.absent(),
    this.method = const Value.absent(),
    this.amountSantim = const Value.absent(),
    this.tenderedSantim = const Value.absent(),
    this.reference = const Value.absent(),
    this.customerPaymentId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalPaymentsCompanion.insert({
    required String id,
    this.saleId = const Value.absent(),
    this.returnId = const Value.absent(),
    required int position,
    required String method,
    required int amountSantim,
    this.tenderedSantim = const Value.absent(),
    this.reference = const Value.absent(),
    this.customerPaymentId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       position = Value(position),
       method = Value(method),
       amountSantim = Value(amountSantim);
  static Insertable<LocalPaymentRow> custom({
    Expression<String>? id,
    Expression<String>? saleId,
    Expression<String>? returnId,
    Expression<int>? position,
    Expression<String>? method,
    Expression<int>? amountSantim,
    Expression<int>? tenderedSantim,
    Expression<String>? reference,
    Expression<String>? customerPaymentId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (saleId != null) 'sale_id': saleId,
      if (returnId != null) 'return_id': returnId,
      if (position != null) 'position': position,
      if (method != null) 'method': method,
      if (amountSantim != null) 'amount_santim': amountSantim,
      if (tenderedSantim != null) 'tendered_santim': tenderedSantim,
      if (reference != null) 'reference': reference,
      if (customerPaymentId != null) 'customer_payment_id': customerPaymentId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalPaymentsCompanion copyWith({
    Value<String>? id,
    Value<String?>? saleId,
    Value<String?>? returnId,
    Value<int>? position,
    Value<String>? method,
    Value<int>? amountSantim,
    Value<int?>? tenderedSantim,
    Value<String?>? reference,
    Value<String?>? customerPaymentId,
    Value<int>? rowid,
  }) {
    return LocalPaymentsCompanion(
      id: id ?? this.id,
      saleId: saleId ?? this.saleId,
      returnId: returnId ?? this.returnId,
      position: position ?? this.position,
      method: method ?? this.method,
      amountSantim: amountSantim ?? this.amountSantim,
      tenderedSantim: tenderedSantim ?? this.tenderedSantim,
      reference: reference ?? this.reference,
      customerPaymentId: customerPaymentId ?? this.customerPaymentId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (saleId.present) {
      map['sale_id'] = Variable<String>(saleId.value);
    }
    if (returnId.present) {
      map['return_id'] = Variable<String>(returnId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (method.present) {
      map['method'] = Variable<String>(method.value);
    }
    if (amountSantim.present) {
      map['amount_santim'] = Variable<int>(amountSantim.value);
    }
    if (tenderedSantim.present) {
      map['tendered_santim'] = Variable<int>(tenderedSantim.value);
    }
    if (reference.present) {
      map['reference'] = Variable<String>(reference.value);
    }
    if (customerPaymentId.present) {
      map['customer_payment_id'] = Variable<String>(customerPaymentId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalPaymentsCompanion(')
          ..write('id: $id, ')
          ..write('saleId: $saleId, ')
          ..write('returnId: $returnId, ')
          ..write('position: $position, ')
          ..write('method: $method, ')
          ..write('amountSantim: $amountSantim, ')
          ..write('tenderedSantim: $tenderedSantim, ')
          ..write('reference: $reference, ')
          ..write('customerPaymentId: $customerPaymentId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedCustomersTable extends CachedCustomers
    with TableInfo<$CachedCustomersTable, CustomerRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedCustomersTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _phoneDigitsMeta = const VerificationMeta(
    'phoneDigits',
  );
  @override
  late final GeneratedColumn<String> phoneDigits = GeneratedColumn<String>(
    'phone_digits',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _creditLimitSantimMeta = const VerificationMeta(
    'creditLimitSantim',
  );
  @override
  late final GeneratedColumn<int> creditLimitSantim = GeneratedColumn<int>(
    'credit_limit_santim',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
    phone,
    phoneDigits,
    note,
    creditLimitSantim,
    archived,
    version,
    stale,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_customers';
  @override
  VerificationContext validateIntegrity(
    Insertable<CustomerRow> instance, {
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
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('phone_digits')) {
      context.handle(
        _phoneDigitsMeta,
        phoneDigits.isAcceptableOrUnknown(
          data['phone_digits']!,
          _phoneDigitsMeta,
        ),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('credit_limit_santim')) {
      context.handle(
        _creditLimitSantimMeta,
        creditLimitSantim.isAcceptableOrUnknown(
          data['credit_limit_santim']!,
          _creditLimitSantimMeta,
        ),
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
  CustomerRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomerRow(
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
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      ),
      phoneDigits: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone_digits'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      creditLimitSantim: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}credit_limit_santim'],
      ),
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
  $CachedCustomersTable createAlias(String alias) {
    return $CachedCustomersTable(attachedDatabase, alias);
  }
}

class CustomerRow extends DataClass implements Insertable<CustomerRow> {
  final String id;
  final String businessId;
  final String name;

  /// [name] normalized for search, as for products.
  final String nameNorm;
  final String? phone;

  /// [phone] as `phoneDigits` gives it, for search and to find the same number.
  final String phoneDigits;
  final String? note;

  /// The most they may owe; null: no limit, 0: no credit.
  final int? creditLimitSantim;
  final bool archived;
  final int version;
  final bool stale;
  const CustomerRow({
    required this.id,
    required this.businessId,
    required this.name,
    required this.nameNorm,
    this.phone,
    required this.phoneDigits,
    this.note,
    this.creditLimitSantim,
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
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    map['phone_digits'] = Variable<String>(phoneDigits);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || creditLimitSantim != null) {
      map['credit_limit_santim'] = Variable<int>(creditLimitSantim);
    }
    map['archived'] = Variable<bool>(archived);
    map['version'] = Variable<int>(version);
    map['stale'] = Variable<bool>(stale);
    return map;
  }

  CachedCustomersCompanion toCompanion(bool nullToAbsent) {
    return CachedCustomersCompanion(
      id: Value(id),
      businessId: Value(businessId),
      name: Value(name),
      nameNorm: Value(nameNorm),
      phone: phone == null && nullToAbsent
          ? const Value.absent()
          : Value(phone),
      phoneDigits: Value(phoneDigits),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      creditLimitSantim: creditLimitSantim == null && nullToAbsent
          ? const Value.absent()
          : Value(creditLimitSantim),
      archived: Value(archived),
      version: Value(version),
      stale: Value(stale),
    );
  }

  factory CustomerRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomerRow(
      id: serializer.fromJson<String>(json['id']),
      businessId: serializer.fromJson<String>(json['businessId']),
      name: serializer.fromJson<String>(json['name']),
      nameNorm: serializer.fromJson<String>(json['nameNorm']),
      phone: serializer.fromJson<String?>(json['phone']),
      phoneDigits: serializer.fromJson<String>(json['phoneDigits']),
      note: serializer.fromJson<String?>(json['note']),
      creditLimitSantim: serializer.fromJson<int?>(json['creditLimitSantim']),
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
      'phone': serializer.toJson<String?>(phone),
      'phoneDigits': serializer.toJson<String>(phoneDigits),
      'note': serializer.toJson<String?>(note),
      'creditLimitSantim': serializer.toJson<int?>(creditLimitSantim),
      'archived': serializer.toJson<bool>(archived),
      'version': serializer.toJson<int>(version),
      'stale': serializer.toJson<bool>(stale),
    };
  }

  CustomerRow copyWith({
    String? id,
    String? businessId,
    String? name,
    String? nameNorm,
    Value<String?> phone = const Value.absent(),
    String? phoneDigits,
    Value<String?> note = const Value.absent(),
    Value<int?> creditLimitSantim = const Value.absent(),
    bool? archived,
    int? version,
    bool? stale,
  }) => CustomerRow(
    id: id ?? this.id,
    businessId: businessId ?? this.businessId,
    name: name ?? this.name,
    nameNorm: nameNorm ?? this.nameNorm,
    phone: phone.present ? phone.value : this.phone,
    phoneDigits: phoneDigits ?? this.phoneDigits,
    note: note.present ? note.value : this.note,
    creditLimitSantim: creditLimitSantim.present
        ? creditLimitSantim.value
        : this.creditLimitSantim,
    archived: archived ?? this.archived,
    version: version ?? this.version,
    stale: stale ?? this.stale,
  );
  CustomerRow copyWithCompanion(CachedCustomersCompanion data) {
    return CustomerRow(
      id: data.id.present ? data.id.value : this.id,
      businessId: data.businessId.present
          ? data.businessId.value
          : this.businessId,
      name: data.name.present ? data.name.value : this.name,
      nameNorm: data.nameNorm.present ? data.nameNorm.value : this.nameNorm,
      phone: data.phone.present ? data.phone.value : this.phone,
      phoneDigits: data.phoneDigits.present
          ? data.phoneDigits.value
          : this.phoneDigits,
      note: data.note.present ? data.note.value : this.note,
      creditLimitSantim: data.creditLimitSantim.present
          ? data.creditLimitSantim.value
          : this.creditLimitSantim,
      archived: data.archived.present ? data.archived.value : this.archived,
      version: data.version.present ? data.version.value : this.version,
      stale: data.stale.present ? data.stale.value : this.stale,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomerRow(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('name: $name, ')
          ..write('nameNorm: $nameNorm, ')
          ..write('phone: $phone, ')
          ..write('phoneDigits: $phoneDigits, ')
          ..write('note: $note, ')
          ..write('creditLimitSantim: $creditLimitSantim, ')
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
    phone,
    phoneDigits,
    note,
    creditLimitSantim,
    archived,
    version,
    stale,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomerRow &&
          other.id == this.id &&
          other.businessId == this.businessId &&
          other.name == this.name &&
          other.nameNorm == this.nameNorm &&
          other.phone == this.phone &&
          other.phoneDigits == this.phoneDigits &&
          other.note == this.note &&
          other.creditLimitSantim == this.creditLimitSantim &&
          other.archived == this.archived &&
          other.version == this.version &&
          other.stale == this.stale);
}

class CachedCustomersCompanion extends UpdateCompanion<CustomerRow> {
  final Value<String> id;
  final Value<String> businessId;
  final Value<String> name;
  final Value<String> nameNorm;
  final Value<String?> phone;
  final Value<String> phoneDigits;
  final Value<String?> note;
  final Value<int?> creditLimitSantim;
  final Value<bool> archived;
  final Value<int> version;
  final Value<bool> stale;
  final Value<int> rowid;
  const CachedCustomersCompanion({
    this.id = const Value.absent(),
    this.businessId = const Value.absent(),
    this.name = const Value.absent(),
    this.nameNorm = const Value.absent(),
    this.phone = const Value.absent(),
    this.phoneDigits = const Value.absent(),
    this.note = const Value.absent(),
    this.creditLimitSantim = const Value.absent(),
    this.archived = const Value.absent(),
    this.version = const Value.absent(),
    this.stale = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedCustomersCompanion.insert({
    required String id,
    required String businessId,
    required String name,
    required String nameNorm,
    this.phone = const Value.absent(),
    this.phoneDigits = const Value.absent(),
    this.note = const Value.absent(),
    this.creditLimitSantim = const Value.absent(),
    this.archived = const Value.absent(),
    required int version,
    this.stale = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       businessId = Value(businessId),
       name = Value(name),
       nameNorm = Value(nameNorm),
       version = Value(version);
  static Insertable<CustomerRow> custom({
    Expression<String>? id,
    Expression<String>? businessId,
    Expression<String>? name,
    Expression<String>? nameNorm,
    Expression<String>? phone,
    Expression<String>? phoneDigits,
    Expression<String>? note,
    Expression<int>? creditLimitSantim,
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
      if (phone != null) 'phone': phone,
      if (phoneDigits != null) 'phone_digits': phoneDigits,
      if (note != null) 'note': note,
      if (creditLimitSantim != null) 'credit_limit_santim': creditLimitSantim,
      if (archived != null) 'archived': archived,
      if (version != null) 'version': version,
      if (stale != null) 'stale': stale,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedCustomersCompanion copyWith({
    Value<String>? id,
    Value<String>? businessId,
    Value<String>? name,
    Value<String>? nameNorm,
    Value<String?>? phone,
    Value<String>? phoneDigits,
    Value<String?>? note,
    Value<int?>? creditLimitSantim,
    Value<bool>? archived,
    Value<int>? version,
    Value<bool>? stale,
    Value<int>? rowid,
  }) {
    return CachedCustomersCompanion(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      name: name ?? this.name,
      nameNorm: nameNorm ?? this.nameNorm,
      phone: phone ?? this.phone,
      phoneDigits: phoneDigits ?? this.phoneDigits,
      note: note ?? this.note,
      creditLimitSantim: creditLimitSantim ?? this.creditLimitSantim,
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
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (phoneDigits.present) {
      map['phone_digits'] = Variable<String>(phoneDigits.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (creditLimitSantim.present) {
      map['credit_limit_santim'] = Variable<int>(creditLimitSantim.value);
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
    return (StringBuffer('CachedCustomersCompanion(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('name: $name, ')
          ..write('nameNorm: $nameNorm, ')
          ..write('phone: $phone, ')
          ..write('phoneDigits: $phoneDigits, ')
          ..write('note: $note, ')
          ..write('creditLimitSantim: $creditLimitSantim, ')
          ..write('archived: $archived, ')
          ..write('version: $version, ')
          ..write('stale: $stale, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedCustomerBalancesTable extends CachedCustomerBalances
    with TableInfo<$CachedCustomerBalancesTable, CustomerBalanceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedCustomerBalancesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _customerIdMeta = const VerificationMeta(
    'customerId',
  );
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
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
  static const VerificationMeta _balanceSantimMeta = const VerificationMeta(
    'balanceSantim',
  );
  @override
  late final GeneratedColumn<int> balanceSantim = GeneratedColumn<int>(
    'balance_santim',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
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
  static const VerificationMeta _lastPaidAtMeta = const VerificationMeta(
    'lastPaidAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastPaidAt = GeneratedColumn<DateTime>(
    'last_paid_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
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
    customerId,
    businessId,
    balanceSantim,
    version,
    lastPaidAt,
    stale,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_customer_balances';
  @override
  VerificationContext validateIntegrity(
    Insertable<CustomerBalanceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_customerIdMeta);
    }
    if (data.containsKey('business_id')) {
      context.handle(
        _businessIdMeta,
        businessId.isAcceptableOrUnknown(data['business_id']!, _businessIdMeta),
      );
    } else if (isInserting) {
      context.missing(_businessIdMeta);
    }
    if (data.containsKey('balance_santim')) {
      context.handle(
        _balanceSantimMeta,
        balanceSantim.isAcceptableOrUnknown(
          data['balance_santim']!,
          _balanceSantimMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_balanceSantimMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('last_paid_at')) {
      context.handle(
        _lastPaidAtMeta,
        lastPaidAt.isAcceptableOrUnknown(
          data['last_paid_at']!,
          _lastPaidAtMeta,
        ),
      );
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
  Set<GeneratedColumn> get $primaryKey => {customerId};
  @override
  CustomerBalanceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomerBalanceRow(
      customerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_id'],
      )!,
      businessId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}business_id'],
      )!,
      balanceSantim: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}balance_santim'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      lastPaidAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_paid_at'],
      ),
      stale: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}stale'],
      )!,
    );
  }

  @override
  $CachedCustomerBalancesTable createAlias(String alias) {
    return $CachedCustomerBalancesTable(attachedDatabase, alias);
  }
}

class CustomerBalanceRow extends DataClass
    implements Insertable<CustomerBalanceRow> {
  final String customerId;
  final String businessId;

  /// Below zero when they paid ahead.
  final int balanceSantim;
  final int version;
  final DateTime? lastPaidAt;
  final bool stale;
  const CustomerBalanceRow({
    required this.customerId,
    required this.businessId,
    required this.balanceSantim,
    required this.version,
    this.lastPaidAt,
    required this.stale,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['customer_id'] = Variable<String>(customerId);
    map['business_id'] = Variable<String>(businessId);
    map['balance_santim'] = Variable<int>(balanceSantim);
    map['version'] = Variable<int>(version);
    if (!nullToAbsent || lastPaidAt != null) {
      map['last_paid_at'] = Variable<DateTime>(lastPaidAt);
    }
    map['stale'] = Variable<bool>(stale);
    return map;
  }

  CachedCustomerBalancesCompanion toCompanion(bool nullToAbsent) {
    return CachedCustomerBalancesCompanion(
      customerId: Value(customerId),
      businessId: Value(businessId),
      balanceSantim: Value(balanceSantim),
      version: Value(version),
      lastPaidAt: lastPaidAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPaidAt),
      stale: Value(stale),
    );
  }

  factory CustomerBalanceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomerBalanceRow(
      customerId: serializer.fromJson<String>(json['customerId']),
      businessId: serializer.fromJson<String>(json['businessId']),
      balanceSantim: serializer.fromJson<int>(json['balanceSantim']),
      version: serializer.fromJson<int>(json['version']),
      lastPaidAt: serializer.fromJson<DateTime?>(json['lastPaidAt']),
      stale: serializer.fromJson<bool>(json['stale']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'customerId': serializer.toJson<String>(customerId),
      'businessId': serializer.toJson<String>(businessId),
      'balanceSantim': serializer.toJson<int>(balanceSantim),
      'version': serializer.toJson<int>(version),
      'lastPaidAt': serializer.toJson<DateTime?>(lastPaidAt),
      'stale': serializer.toJson<bool>(stale),
    };
  }

  CustomerBalanceRow copyWith({
    String? customerId,
    String? businessId,
    int? balanceSantim,
    int? version,
    Value<DateTime?> lastPaidAt = const Value.absent(),
    bool? stale,
  }) => CustomerBalanceRow(
    customerId: customerId ?? this.customerId,
    businessId: businessId ?? this.businessId,
    balanceSantim: balanceSantim ?? this.balanceSantim,
    version: version ?? this.version,
    lastPaidAt: lastPaidAt.present ? lastPaidAt.value : this.lastPaidAt,
    stale: stale ?? this.stale,
  );
  CustomerBalanceRow copyWithCompanion(CachedCustomerBalancesCompanion data) {
    return CustomerBalanceRow(
      customerId: data.customerId.present
          ? data.customerId.value
          : this.customerId,
      businessId: data.businessId.present
          ? data.businessId.value
          : this.businessId,
      balanceSantim: data.balanceSantim.present
          ? data.balanceSantim.value
          : this.balanceSantim,
      version: data.version.present ? data.version.value : this.version,
      lastPaidAt: data.lastPaidAt.present
          ? data.lastPaidAt.value
          : this.lastPaidAt,
      stale: data.stale.present ? data.stale.value : this.stale,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomerBalanceRow(')
          ..write('customerId: $customerId, ')
          ..write('businessId: $businessId, ')
          ..write('balanceSantim: $balanceSantim, ')
          ..write('version: $version, ')
          ..write('lastPaidAt: $lastPaidAt, ')
          ..write('stale: $stale')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    customerId,
    businessId,
    balanceSantim,
    version,
    lastPaidAt,
    stale,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomerBalanceRow &&
          other.customerId == this.customerId &&
          other.businessId == this.businessId &&
          other.balanceSantim == this.balanceSantim &&
          other.version == this.version &&
          other.lastPaidAt == this.lastPaidAt &&
          other.stale == this.stale);
}

class CachedCustomerBalancesCompanion
    extends UpdateCompanion<CustomerBalanceRow> {
  final Value<String> customerId;
  final Value<String> businessId;
  final Value<int> balanceSantim;
  final Value<int> version;
  final Value<DateTime?> lastPaidAt;
  final Value<bool> stale;
  final Value<int> rowid;
  const CachedCustomerBalancesCompanion({
    this.customerId = const Value.absent(),
    this.businessId = const Value.absent(),
    this.balanceSantim = const Value.absent(),
    this.version = const Value.absent(),
    this.lastPaidAt = const Value.absent(),
    this.stale = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedCustomerBalancesCompanion.insert({
    required String customerId,
    required String businessId,
    required int balanceSantim,
    required int version,
    this.lastPaidAt = const Value.absent(),
    this.stale = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : customerId = Value(customerId),
       businessId = Value(businessId),
       balanceSantim = Value(balanceSantim),
       version = Value(version);
  static Insertable<CustomerBalanceRow> custom({
    Expression<String>? customerId,
    Expression<String>? businessId,
    Expression<int>? balanceSantim,
    Expression<int>? version,
    Expression<DateTime>? lastPaidAt,
    Expression<bool>? stale,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (customerId != null) 'customer_id': customerId,
      if (businessId != null) 'business_id': businessId,
      if (balanceSantim != null) 'balance_santim': balanceSantim,
      if (version != null) 'version': version,
      if (lastPaidAt != null) 'last_paid_at': lastPaidAt,
      if (stale != null) 'stale': stale,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedCustomerBalancesCompanion copyWith({
    Value<String>? customerId,
    Value<String>? businessId,
    Value<int>? balanceSantim,
    Value<int>? version,
    Value<DateTime?>? lastPaidAt,
    Value<bool>? stale,
    Value<int>? rowid,
  }) {
    return CachedCustomerBalancesCompanion(
      customerId: customerId ?? this.customerId,
      businessId: businessId ?? this.businessId,
      balanceSantim: balanceSantim ?? this.balanceSantim,
      version: version ?? this.version,
      lastPaidAt: lastPaidAt ?? this.lastPaidAt,
      stale: stale ?? this.stale,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (businessId.present) {
      map['business_id'] = Variable<String>(businessId.value);
    }
    if (balanceSantim.present) {
      map['balance_santim'] = Variable<int>(balanceSantim.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (lastPaidAt.present) {
      map['last_paid_at'] = Variable<DateTime>(lastPaidAt.value);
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
    return (StringBuffer('CachedCustomerBalancesCompanion(')
          ..write('customerId: $customerId, ')
          ..write('businessId: $businessId, ')
          ..write('balanceSantim: $balanceSantim, ')
          ..write('version: $version, ')
          ..write('lastPaidAt: $lastPaidAt, ')
          ..write('stale: $stale, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalCustomerEntriesTable extends LocalCustomerEntries
    with TableInfo<$LocalCustomerEntriesTable, CustomerEntryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalCustomerEntriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _customerIdMeta = const VerificationMeta(
    'customerId',
  );
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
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
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _amountSantimMeta = const VerificationMeta(
    'amountSantim',
  );
  @override
  late final GeneratedColumn<int> amountSantim = GeneratedColumn<int>(
    'amount_santim',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<String> number = GeneratedColumn<String>(
    'number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalSantimMeta = const VerificationMeta(
    'totalSantim',
  );
  @override
  late final GeneratedColumn<int> totalSantim = GeneratedColumn<int>(
    'total_santim',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _actorUserIdMeta = const VerificationMeta(
    'actorUserId',
  );
  @override
  late final GeneratedColumn<String> actorUserId = GeneratedColumn<String>(
    'actor_user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actorNameMeta = const VerificationMeta(
    'actorName',
  );
  @override
  late final GeneratedColumn<String> actorName = GeneratedColumn<String>(
    'actor_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  @override
  late final GeneratedColumn<DateTime> occurredAt = GeneratedColumn<DateTime>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _balanceVersionMeta = const VerificationMeta(
    'balanceVersion',
  );
  @override
  late final GeneratedColumn<int> balanceVersion = GeneratedColumn<int>(
    'balance_version',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    businessId,
    customerId,
    locationId,
    kind,
    reason,
    amountSantim,
    number,
    totalSantim,
    note,
    actorUserId,
    actorName,
    occurredAt,
    status,
    balanceVersion,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_customer_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<CustomerEntryRow> instance, {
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
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_customerIdMeta);
    }
    if (data.containsKey('location_id')) {
      context.handle(
        _locationIdMeta,
        locationId.isAcceptableOrUnknown(data['location_id']!, _locationIdMeta),
      );
    } else if (isInserting) {
      context.missing(_locationIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    }
    if (data.containsKey('amount_santim')) {
      context.handle(
        _amountSantimMeta,
        amountSantim.isAcceptableOrUnknown(
          data['amount_santim']!,
          _amountSantimMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountSantimMeta);
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    }
    if (data.containsKey('total_santim')) {
      context.handle(
        _totalSantimMeta,
        totalSantim.isAcceptableOrUnknown(
          data['total_santim']!,
          _totalSantimMeta,
        ),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('actor_user_id')) {
      context.handle(
        _actorUserIdMeta,
        actorUserId.isAcceptableOrUnknown(
          data['actor_user_id']!,
          _actorUserIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_actorUserIdMeta);
    }
    if (data.containsKey('actor_name')) {
      context.handle(
        _actorNameMeta,
        actorName.isAcceptableOrUnknown(data['actor_name']!, _actorNameMeta),
      );
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('balance_version')) {
      context.handle(
        _balanceVersionMeta,
        balanceVersion.isAcceptableOrUnknown(
          data['balance_version']!,
          _balanceVersionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CustomerEntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomerEntryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      businessId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}business_id'],
      )!,
      customerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_id'],
      )!,
      locationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      ),
      amountSantim: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_santim'],
      )!,
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}number'],
      ),
      totalSantim: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_santim'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      actorUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}actor_user_id'],
      )!,
      actorName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}actor_name'],
      ),
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}occurred_at'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      balanceVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}balance_version'],
      ),
    );
  }

  @override
  $LocalCustomerEntriesTable createAlias(String alias) {
    return $LocalCustomerEntriesTable(attachedDatabase, alias);
  }
}

class CustomerEntryRow extends DataClass
    implements Insertable<CustomerEntryRow> {
  final String id;
  final String businessId;
  final String customerId;
  final String locationId;

  /// `opening`, `sale`, `return`, `payment` or `correction`.
  final String kind;
  final String? reason;

  /// Santim; positive when they owe more.
  final int amountSantim;

  /// The number and the whole amount of the sale, return or payment.
  final String? number;
  final int? totalSantim;
  final String? note;
  final String actorUserId;
  final String? actorName;
  final DateTime occurredAt;
  final String status;
  final int? balanceVersion;
  const CustomerEntryRow({
    required this.id,
    required this.businessId,
    required this.customerId,
    required this.locationId,
    required this.kind,
    this.reason,
    required this.amountSantim,
    this.number,
    this.totalSantim,
    this.note,
    required this.actorUserId,
    this.actorName,
    required this.occurredAt,
    required this.status,
    this.balanceVersion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['business_id'] = Variable<String>(businessId);
    map['customer_id'] = Variable<String>(customerId);
    map['location_id'] = Variable<String>(locationId);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || reason != null) {
      map['reason'] = Variable<String>(reason);
    }
    map['amount_santim'] = Variable<int>(amountSantim);
    if (!nullToAbsent || number != null) {
      map['number'] = Variable<String>(number);
    }
    if (!nullToAbsent || totalSantim != null) {
      map['total_santim'] = Variable<int>(totalSantim);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['actor_user_id'] = Variable<String>(actorUserId);
    if (!nullToAbsent || actorName != null) {
      map['actor_name'] = Variable<String>(actorName);
    }
    map['occurred_at'] = Variable<DateTime>(occurredAt);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || balanceVersion != null) {
      map['balance_version'] = Variable<int>(balanceVersion);
    }
    return map;
  }

  LocalCustomerEntriesCompanion toCompanion(bool nullToAbsent) {
    return LocalCustomerEntriesCompanion(
      id: Value(id),
      businessId: Value(businessId),
      customerId: Value(customerId),
      locationId: Value(locationId),
      kind: Value(kind),
      reason: reason == null && nullToAbsent
          ? const Value.absent()
          : Value(reason),
      amountSantim: Value(amountSantim),
      number: number == null && nullToAbsent
          ? const Value.absent()
          : Value(number),
      totalSantim: totalSantim == null && nullToAbsent
          ? const Value.absent()
          : Value(totalSantim),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      actorUserId: Value(actorUserId),
      actorName: actorName == null && nullToAbsent
          ? const Value.absent()
          : Value(actorName),
      occurredAt: Value(occurredAt),
      status: Value(status),
      balanceVersion: balanceVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(balanceVersion),
    );
  }

  factory CustomerEntryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomerEntryRow(
      id: serializer.fromJson<String>(json['id']),
      businessId: serializer.fromJson<String>(json['businessId']),
      customerId: serializer.fromJson<String>(json['customerId']),
      locationId: serializer.fromJson<String>(json['locationId']),
      kind: serializer.fromJson<String>(json['kind']),
      reason: serializer.fromJson<String?>(json['reason']),
      amountSantim: serializer.fromJson<int>(json['amountSantim']),
      number: serializer.fromJson<String?>(json['number']),
      totalSantim: serializer.fromJson<int?>(json['totalSantim']),
      note: serializer.fromJson<String?>(json['note']),
      actorUserId: serializer.fromJson<String>(json['actorUserId']),
      actorName: serializer.fromJson<String?>(json['actorName']),
      occurredAt: serializer.fromJson<DateTime>(json['occurredAt']),
      status: serializer.fromJson<String>(json['status']),
      balanceVersion: serializer.fromJson<int?>(json['balanceVersion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'businessId': serializer.toJson<String>(businessId),
      'customerId': serializer.toJson<String>(customerId),
      'locationId': serializer.toJson<String>(locationId),
      'kind': serializer.toJson<String>(kind),
      'reason': serializer.toJson<String?>(reason),
      'amountSantim': serializer.toJson<int>(amountSantim),
      'number': serializer.toJson<String?>(number),
      'totalSantim': serializer.toJson<int?>(totalSantim),
      'note': serializer.toJson<String?>(note),
      'actorUserId': serializer.toJson<String>(actorUserId),
      'actorName': serializer.toJson<String?>(actorName),
      'occurredAt': serializer.toJson<DateTime>(occurredAt),
      'status': serializer.toJson<String>(status),
      'balanceVersion': serializer.toJson<int?>(balanceVersion),
    };
  }

  CustomerEntryRow copyWith({
    String? id,
    String? businessId,
    String? customerId,
    String? locationId,
    String? kind,
    Value<String?> reason = const Value.absent(),
    int? amountSantim,
    Value<String?> number = const Value.absent(),
    Value<int?> totalSantim = const Value.absent(),
    Value<String?> note = const Value.absent(),
    String? actorUserId,
    Value<String?> actorName = const Value.absent(),
    DateTime? occurredAt,
    String? status,
    Value<int?> balanceVersion = const Value.absent(),
  }) => CustomerEntryRow(
    id: id ?? this.id,
    businessId: businessId ?? this.businessId,
    customerId: customerId ?? this.customerId,
    locationId: locationId ?? this.locationId,
    kind: kind ?? this.kind,
    reason: reason.present ? reason.value : this.reason,
    amountSantim: amountSantim ?? this.amountSantim,
    number: number.present ? number.value : this.number,
    totalSantim: totalSantim.present ? totalSantim.value : this.totalSantim,
    note: note.present ? note.value : this.note,
    actorUserId: actorUserId ?? this.actorUserId,
    actorName: actorName.present ? actorName.value : this.actorName,
    occurredAt: occurredAt ?? this.occurredAt,
    status: status ?? this.status,
    balanceVersion: balanceVersion.present
        ? balanceVersion.value
        : this.balanceVersion,
  );
  CustomerEntryRow copyWithCompanion(LocalCustomerEntriesCompanion data) {
    return CustomerEntryRow(
      id: data.id.present ? data.id.value : this.id,
      businessId: data.businessId.present
          ? data.businessId.value
          : this.businessId,
      customerId: data.customerId.present
          ? data.customerId.value
          : this.customerId,
      locationId: data.locationId.present
          ? data.locationId.value
          : this.locationId,
      kind: data.kind.present ? data.kind.value : this.kind,
      reason: data.reason.present ? data.reason.value : this.reason,
      amountSantim: data.amountSantim.present
          ? data.amountSantim.value
          : this.amountSantim,
      number: data.number.present ? data.number.value : this.number,
      totalSantim: data.totalSantim.present
          ? data.totalSantim.value
          : this.totalSantim,
      note: data.note.present ? data.note.value : this.note,
      actorUserId: data.actorUserId.present
          ? data.actorUserId.value
          : this.actorUserId,
      actorName: data.actorName.present ? data.actorName.value : this.actorName,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      status: data.status.present ? data.status.value : this.status,
      balanceVersion: data.balanceVersion.present
          ? data.balanceVersion.value
          : this.balanceVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomerEntryRow(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('customerId: $customerId, ')
          ..write('locationId: $locationId, ')
          ..write('kind: $kind, ')
          ..write('reason: $reason, ')
          ..write('amountSantim: $amountSantim, ')
          ..write('number: $number, ')
          ..write('totalSantim: $totalSantim, ')
          ..write('note: $note, ')
          ..write('actorUserId: $actorUserId, ')
          ..write('actorName: $actorName, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('status: $status, ')
          ..write('balanceVersion: $balanceVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    businessId,
    customerId,
    locationId,
    kind,
    reason,
    amountSantim,
    number,
    totalSantim,
    note,
    actorUserId,
    actorName,
    occurredAt,
    status,
    balanceVersion,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomerEntryRow &&
          other.id == this.id &&
          other.businessId == this.businessId &&
          other.customerId == this.customerId &&
          other.locationId == this.locationId &&
          other.kind == this.kind &&
          other.reason == this.reason &&
          other.amountSantim == this.amountSantim &&
          other.number == this.number &&
          other.totalSantim == this.totalSantim &&
          other.note == this.note &&
          other.actorUserId == this.actorUserId &&
          other.actorName == this.actorName &&
          other.occurredAt == this.occurredAt &&
          other.status == this.status &&
          other.balanceVersion == this.balanceVersion);
}

class LocalCustomerEntriesCompanion extends UpdateCompanion<CustomerEntryRow> {
  final Value<String> id;
  final Value<String> businessId;
  final Value<String> customerId;
  final Value<String> locationId;
  final Value<String> kind;
  final Value<String?> reason;
  final Value<int> amountSantim;
  final Value<String?> number;
  final Value<int?> totalSantim;
  final Value<String?> note;
  final Value<String> actorUserId;
  final Value<String?> actorName;
  final Value<DateTime> occurredAt;
  final Value<String> status;
  final Value<int?> balanceVersion;
  final Value<int> rowid;
  const LocalCustomerEntriesCompanion({
    this.id = const Value.absent(),
    this.businessId = const Value.absent(),
    this.customerId = const Value.absent(),
    this.locationId = const Value.absent(),
    this.kind = const Value.absent(),
    this.reason = const Value.absent(),
    this.amountSantim = const Value.absent(),
    this.number = const Value.absent(),
    this.totalSantim = const Value.absent(),
    this.note = const Value.absent(),
    this.actorUserId = const Value.absent(),
    this.actorName = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.status = const Value.absent(),
    this.balanceVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalCustomerEntriesCompanion.insert({
    required String id,
    required String businessId,
    required String customerId,
    required String locationId,
    required String kind,
    this.reason = const Value.absent(),
    required int amountSantim,
    this.number = const Value.absent(),
    this.totalSantim = const Value.absent(),
    this.note = const Value.absent(),
    required String actorUserId,
    this.actorName = const Value.absent(),
    required DateTime occurredAt,
    this.status = const Value.absent(),
    this.balanceVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       businessId = Value(businessId),
       customerId = Value(customerId),
       locationId = Value(locationId),
       kind = Value(kind),
       amountSantim = Value(amountSantim),
       actorUserId = Value(actorUserId),
       occurredAt = Value(occurredAt);
  static Insertable<CustomerEntryRow> custom({
    Expression<String>? id,
    Expression<String>? businessId,
    Expression<String>? customerId,
    Expression<String>? locationId,
    Expression<String>? kind,
    Expression<String>? reason,
    Expression<int>? amountSantim,
    Expression<String>? number,
    Expression<int>? totalSantim,
    Expression<String>? note,
    Expression<String>? actorUserId,
    Expression<String>? actorName,
    Expression<DateTime>? occurredAt,
    Expression<String>? status,
    Expression<int>? balanceVersion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (businessId != null) 'business_id': businessId,
      if (customerId != null) 'customer_id': customerId,
      if (locationId != null) 'location_id': locationId,
      if (kind != null) 'kind': kind,
      if (reason != null) 'reason': reason,
      if (amountSantim != null) 'amount_santim': amountSantim,
      if (number != null) 'number': number,
      if (totalSantim != null) 'total_santim': totalSantim,
      if (note != null) 'note': note,
      if (actorUserId != null) 'actor_user_id': actorUserId,
      if (actorName != null) 'actor_name': actorName,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (status != null) 'status': status,
      if (balanceVersion != null) 'balance_version': balanceVersion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalCustomerEntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? businessId,
    Value<String>? customerId,
    Value<String>? locationId,
    Value<String>? kind,
    Value<String?>? reason,
    Value<int>? amountSantim,
    Value<String?>? number,
    Value<int?>? totalSantim,
    Value<String?>? note,
    Value<String>? actorUserId,
    Value<String?>? actorName,
    Value<DateTime>? occurredAt,
    Value<String>? status,
    Value<int?>? balanceVersion,
    Value<int>? rowid,
  }) {
    return LocalCustomerEntriesCompanion(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      customerId: customerId ?? this.customerId,
      locationId: locationId ?? this.locationId,
      kind: kind ?? this.kind,
      reason: reason ?? this.reason,
      amountSantim: amountSantim ?? this.amountSantim,
      number: number ?? this.number,
      totalSantim: totalSantim ?? this.totalSantim,
      note: note ?? this.note,
      actorUserId: actorUserId ?? this.actorUserId,
      actorName: actorName ?? this.actorName,
      occurredAt: occurredAt ?? this.occurredAt,
      status: status ?? this.status,
      balanceVersion: balanceVersion ?? this.balanceVersion,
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
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (locationId.present) {
      map['location_id'] = Variable<String>(locationId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (amountSantim.present) {
      map['amount_santim'] = Variable<int>(amountSantim.value);
    }
    if (number.present) {
      map['number'] = Variable<String>(number.value);
    }
    if (totalSantim.present) {
      map['total_santim'] = Variable<int>(totalSantim.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (actorUserId.present) {
      map['actor_user_id'] = Variable<String>(actorUserId.value);
    }
    if (actorName.present) {
      map['actor_name'] = Variable<String>(actorName.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<DateTime>(occurredAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (balanceVersion.present) {
      map['balance_version'] = Variable<int>(balanceVersion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalCustomerEntriesCompanion(')
          ..write('id: $id, ')
          ..write('businessId: $businessId, ')
          ..write('customerId: $customerId, ')
          ..write('locationId: $locationId, ')
          ..write('kind: $kind, ')
          ..write('reason: $reason, ')
          ..write('amountSantim: $amountSantim, ')
          ..write('number: $number, ')
          ..write('totalSantim: $totalSantim, ')
          ..write('note: $note, ')
          ..write('actorUserId: $actorUserId, ')
          ..write('actorName: $actorName, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('status: $status, ')
          ..write('balanceVersion: $balanceVersion, ')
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
  late final $CachedStockBalancesTable cachedStockBalances =
      $CachedStockBalancesTable(this);
  late final $StockMovementsTable stockMovements = $StockMovementsTable(this);
  late final $CartsTable carts = $CartsTable(this);
  late final $CartLinesTable cartLines = $CartLinesTable(this);
  late final $SaleCountersTable saleCounters = $SaleCountersTable(this);
  late final $LocalSalesTable localSales = $LocalSalesTable(this);
  late final $LocalSaleLinesTable localSaleLines = $LocalSaleLinesTable(this);
  late final $LocalReturnsTable localReturns = $LocalReturnsTable(this);
  late final $LocalReturnLinesTable localReturnLines = $LocalReturnLinesTable(
    this,
  );
  late final $LocalCustomerPaymentsTable localCustomerPayments =
      $LocalCustomerPaymentsTable(this);
  late final $LocalPaymentsTable localPayments = $LocalPaymentsTable(this);
  late final $CachedCustomersTable cachedCustomers = $CachedCustomersTable(
    this,
  );
  late final $CachedCustomerBalancesTable cachedCustomerBalances =
      $CachedCustomerBalancesTable(this);
  late final $LocalCustomerEntriesTable localCustomerEntries =
      $LocalCustomerEntriesTable(this);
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
  late final Index stockMovementsProduct = Index(
    'stock_movements_product',
    'CREATE INDEX stock_movements_product ON stock_movements (location_id, product_id)',
  );
  late final Index cartLinesCart = Index(
    'cart_lines_cart',
    'CREATE INDEX cart_lines_cart ON cart_lines (cart_id)',
  );
  late final Index localSalesTime = Index(
    'local_sales_time',
    'CREATE INDEX local_sales_time ON local_sales (business_id, location_id, occurred_at)',
  );
  late final Index localSaleLinesSale = Index(
    'local_sale_lines_sale',
    'CREATE INDEX local_sale_lines_sale ON local_sale_lines (sale_id)',
  );
  late final Index localReturnsSale = Index(
    'local_returns_sale',
    'CREATE INDEX local_returns_sale ON local_returns (sale_id)',
  );
  late final Index localReturnLinesReturn = Index(
    'local_return_lines_return',
    'CREATE INDEX local_return_lines_return ON local_return_lines (return_id)',
  );
  late final Index localPaymentsSale = Index(
    'local_payments_sale',
    'CREATE INDEX local_payments_sale ON local_payments (sale_id)',
  );
  late final Index localPaymentsReturn = Index(
    'local_payments_return',
    'CREATE INDEX local_payments_return ON local_payments (return_id)',
  );
  late final Index localPaymentsCustomer = Index(
    'local_payments_customer',
    'CREATE INDEX local_payments_customer ON local_payments (customer_payment_id)',
  );
  late final Index cachedCustomersSearch = Index(
    'cached_customers_search',
    'CREATE INDEX cached_customers_search ON cached_customers (business_id, name_norm)',
  );
  late final Index localCustomerEntriesCustomer = Index(
    'local_customer_entries_customer',
    'CREATE INDEX local_customer_entries_customer ON local_customer_entries (customer_id)',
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
    cachedStockBalances,
    stockMovements,
    carts,
    cartLines,
    saleCounters,
    localSales,
    localSaleLines,
    localReturns,
    localReturnLines,
    localCustomerPayments,
    localPayments,
    cachedCustomers,
    cachedCustomerBalances,
    localCustomerEntries,
    cachedLocationsBusiness,
    cachedProductsSearch,
    cachedProductUnitsProduct,
    cachedPricesUnit,
    stockMovementsProduct,
    cartLinesCart,
    localSalesTime,
    localSaleLinesSale,
    localReturnsSale,
    localReturnLinesReturn,
    localPaymentsSale,
    localPaymentsReturn,
    localPaymentsCustomer,
    cachedCustomersSearch,
    localCustomerEntriesCustomer,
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
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cached_businesses',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('cached_stock_balances', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cached_businesses',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('stock_movements', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cached_businesses',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('carts', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'carts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('cart_lines', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cached_businesses',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('local_sales', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'local_sales',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('local_sale_lines', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cached_businesses',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('local_returns', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'local_returns',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('local_return_lines', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cached_businesses',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('local_customer_payments', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'local_sales',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('local_payments', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'local_returns',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('local_payments', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'local_customer_payments',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('local_payments', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cached_businesses',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('cached_customers', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cached_businesses',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('cached_customer_balances', kind: UpdateKind.delete),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cached_businesses',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('local_customer_entries', kind: UpdateKind.delete)],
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
      Value<String?> city,
      Value<String?> address,
      Value<String?> tin,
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
      Value<String?> city,
      Value<String?> address,
      Value<String?> tin,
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

  static MultiTypedResultKey<$CachedStockBalancesTable, List<StockBalanceRow>>
  _cachedStockBalancesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.cachedStockBalances,
        aliasName: $_aliasNameGenerator(
          db.cachedBusinesses.id,
          db.cachedStockBalances.businessId,
        ),
      );

  $$CachedStockBalancesTableProcessedTableManager get cachedStockBalancesRefs {
    final manager = $$CachedStockBalancesTableTableManager(
      $_db,
      $_db.cachedStockBalances,
    ).filter((f) => f.businessId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _cachedStockBalancesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$StockMovementsTable, List<StockMovementRow>>
  _stockMovementsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.stockMovements,
    aliasName: $_aliasNameGenerator(
      db.cachedBusinesses.id,
      db.stockMovements.businessId,
    ),
  );

  $$StockMovementsTableProcessedTableManager get stockMovementsRefs {
    final manager = $$StockMovementsTableTableManager(
      $_db,
      $_db.stockMovements,
    ).filter((f) => f.businessId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_stockMovementsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CartsTable, List<CartRow>> _cartsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.carts,
    aliasName: $_aliasNameGenerator(
      db.cachedBusinesses.id,
      db.carts.businessId,
    ),
  );

  $$CartsTableProcessedTableManager get cartsRefs {
    final manager = $$CartsTableTableManager(
      $_db,
      $_db.carts,
    ).filter((f) => f.businessId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_cartsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LocalSalesTable, List<LocalSaleRow>>
  _localSalesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.localSales,
    aliasName: $_aliasNameGenerator(
      db.cachedBusinesses.id,
      db.localSales.businessId,
    ),
  );

  $$LocalSalesTableProcessedTableManager get localSalesRefs {
    final manager = $$LocalSalesTableTableManager(
      $_db,
      $_db.localSales,
    ).filter((f) => f.businessId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_localSalesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LocalReturnsTable, List<LocalReturnRow>>
  _localReturnsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.localReturns,
    aliasName: $_aliasNameGenerator(
      db.cachedBusinesses.id,
      db.localReturns.businessId,
    ),
  );

  $$LocalReturnsTableProcessedTableManager get localReturnsRefs {
    final manager = $$LocalReturnsTableTableManager(
      $_db,
      $_db.localReturns,
    ).filter((f) => f.businessId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_localReturnsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $LocalCustomerPaymentsTable,
    List<LocalCustomerPaymentRow>
  >
  _localCustomerPaymentsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.localCustomerPayments,
        aliasName: $_aliasNameGenerator(
          db.cachedBusinesses.id,
          db.localCustomerPayments.businessId,
        ),
      );

  $$LocalCustomerPaymentsTableProcessedTableManager
  get localCustomerPaymentsRefs {
    final manager = $$LocalCustomerPaymentsTableTableManager(
      $_db,
      $_db.localCustomerPayments,
    ).filter((f) => f.businessId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _localCustomerPaymentsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CachedCustomersTable, List<CustomerRow>>
  _cachedCustomersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.cachedCustomers,
    aliasName: $_aliasNameGenerator(
      db.cachedBusinesses.id,
      db.cachedCustomers.businessId,
    ),
  );

  $$CachedCustomersTableProcessedTableManager get cachedCustomersRefs {
    final manager = $$CachedCustomersTableTableManager(
      $_db,
      $_db.cachedCustomers,
    ).filter((f) => f.businessId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _cachedCustomersRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $CachedCustomerBalancesTable,
    List<CustomerBalanceRow>
  >
  _cachedCustomerBalancesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.cachedCustomerBalances,
        aliasName: $_aliasNameGenerator(
          db.cachedBusinesses.id,
          db.cachedCustomerBalances.businessId,
        ),
      );

  $$CachedCustomerBalancesTableProcessedTableManager
  get cachedCustomerBalancesRefs {
    final manager = $$CachedCustomerBalancesTableTableManager(
      $_db,
      $_db.cachedCustomerBalances,
    ).filter((f) => f.businessId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _cachedCustomerBalancesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LocalCustomerEntriesTable, List<CustomerEntryRow>>
  _localCustomerEntriesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.localCustomerEntries,
        aliasName: $_aliasNameGenerator(
          db.cachedBusinesses.id,
          db.localCustomerEntries.businessId,
        ),
      );

  $$LocalCustomerEntriesTableProcessedTableManager
  get localCustomerEntriesRefs {
    final manager = $$LocalCustomerEntriesTableTableManager(
      $_db,
      $_db.localCustomerEntries,
    ).filter((f) => f.businessId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _localCustomerEntriesRefsTable($_db),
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

  ColumnFilters<String> get city => $composableBuilder(
    column: $table.city,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tin => $composableBuilder(
    column: $table.tin,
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

  Expression<bool> cachedStockBalancesRefs(
    Expression<bool> Function($$CachedStockBalancesTableFilterComposer f) f,
  ) {
    final $$CachedStockBalancesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cachedStockBalances,
      getReferencedColumn: (t) => t.businessId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CachedStockBalancesTableFilterComposer(
            $db: $db,
            $table: $db.cachedStockBalances,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> stockMovementsRefs(
    Expression<bool> Function($$StockMovementsTableFilterComposer f) f,
  ) {
    final $$StockMovementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockMovements,
      getReferencedColumn: (t) => t.businessId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockMovementsTableFilterComposer(
            $db: $db,
            $table: $db.stockMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> cartsRefs(
    Expression<bool> Function($$CartsTableFilterComposer f) f,
  ) {
    final $$CartsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.carts,
      getReferencedColumn: (t) => t.businessId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CartsTableFilterComposer(
            $db: $db,
            $table: $db.carts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> localSalesRefs(
    Expression<bool> Function($$LocalSalesTableFilterComposer f) f,
  ) {
    final $$LocalSalesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.localSales,
      getReferencedColumn: (t) => t.businessId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalSalesTableFilterComposer(
            $db: $db,
            $table: $db.localSales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> localReturnsRefs(
    Expression<bool> Function($$LocalReturnsTableFilterComposer f) f,
  ) {
    final $$LocalReturnsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.localReturns,
      getReferencedColumn: (t) => t.businessId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalReturnsTableFilterComposer(
            $db: $db,
            $table: $db.localReturns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> localCustomerPaymentsRefs(
    Expression<bool> Function($$LocalCustomerPaymentsTableFilterComposer f) f,
  ) {
    final $$LocalCustomerPaymentsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.localCustomerPayments,
          getReferencedColumn: (t) => t.businessId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$LocalCustomerPaymentsTableFilterComposer(
                $db: $db,
                $table: $db.localCustomerPayments,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> cachedCustomersRefs(
    Expression<bool> Function($$CachedCustomersTableFilterComposer f) f,
  ) {
    final $$CachedCustomersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cachedCustomers,
      getReferencedColumn: (t) => t.businessId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CachedCustomersTableFilterComposer(
            $db: $db,
            $table: $db.cachedCustomers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> cachedCustomerBalancesRefs(
    Expression<bool> Function($$CachedCustomerBalancesTableFilterComposer f) f,
  ) {
    final $$CachedCustomerBalancesTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.cachedCustomerBalances,
          getReferencedColumn: (t) => t.businessId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CachedCustomerBalancesTableFilterComposer(
                $db: $db,
                $table: $db.cachedCustomerBalances,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> localCustomerEntriesRefs(
    Expression<bool> Function($$LocalCustomerEntriesTableFilterComposer f) f,
  ) {
    final $$LocalCustomerEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.localCustomerEntries,
      getReferencedColumn: (t) => t.businessId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalCustomerEntriesTableFilterComposer(
            $db: $db,
            $table: $db.localCustomerEntries,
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

  ColumnOrderings<String> get city => $composableBuilder(
    column: $table.city,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tin => $composableBuilder(
    column: $table.tin,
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

  GeneratedColumn<String> get city =>
      $composableBuilder(column: $table.city, builder: (column) => column);

  GeneratedColumn<String> get address =>
      $composableBuilder(column: $table.address, builder: (column) => column);

  GeneratedColumn<String> get tin =>
      $composableBuilder(column: $table.tin, builder: (column) => column);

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

  Expression<T> cachedStockBalancesRefs<T extends Object>(
    Expression<T> Function($$CachedStockBalancesTableAnnotationComposer a) f,
  ) {
    final $$CachedStockBalancesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.cachedStockBalances,
          getReferencedColumn: (t) => t.businessId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CachedStockBalancesTableAnnotationComposer(
                $db: $db,
                $table: $db.cachedStockBalances,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> stockMovementsRefs<T extends Object>(
    Expression<T> Function($$StockMovementsTableAnnotationComposer a) f,
  ) {
    final $$StockMovementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockMovements,
      getReferencedColumn: (t) => t.businessId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockMovementsTableAnnotationComposer(
            $db: $db,
            $table: $db.stockMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> cartsRefs<T extends Object>(
    Expression<T> Function($$CartsTableAnnotationComposer a) f,
  ) {
    final $$CartsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.carts,
      getReferencedColumn: (t) => t.businessId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CartsTableAnnotationComposer(
            $db: $db,
            $table: $db.carts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> localSalesRefs<T extends Object>(
    Expression<T> Function($$LocalSalesTableAnnotationComposer a) f,
  ) {
    final $$LocalSalesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.localSales,
      getReferencedColumn: (t) => t.businessId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalSalesTableAnnotationComposer(
            $db: $db,
            $table: $db.localSales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> localReturnsRefs<T extends Object>(
    Expression<T> Function($$LocalReturnsTableAnnotationComposer a) f,
  ) {
    final $$LocalReturnsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.localReturns,
      getReferencedColumn: (t) => t.businessId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalReturnsTableAnnotationComposer(
            $db: $db,
            $table: $db.localReturns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> localCustomerPaymentsRefs<T extends Object>(
    Expression<T> Function($$LocalCustomerPaymentsTableAnnotationComposer a) f,
  ) {
    final $$LocalCustomerPaymentsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.localCustomerPayments,
          getReferencedColumn: (t) => t.businessId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$LocalCustomerPaymentsTableAnnotationComposer(
                $db: $db,
                $table: $db.localCustomerPayments,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> cachedCustomersRefs<T extends Object>(
    Expression<T> Function($$CachedCustomersTableAnnotationComposer a) f,
  ) {
    final $$CachedCustomersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cachedCustomers,
      getReferencedColumn: (t) => t.businessId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CachedCustomersTableAnnotationComposer(
            $db: $db,
            $table: $db.cachedCustomers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> cachedCustomerBalancesRefs<T extends Object>(
    Expression<T> Function($$CachedCustomerBalancesTableAnnotationComposer a) f,
  ) {
    final $$CachedCustomerBalancesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.cachedCustomerBalances,
          getReferencedColumn: (t) => t.businessId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CachedCustomerBalancesTableAnnotationComposer(
                $db: $db,
                $table: $db.cachedCustomerBalances,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> localCustomerEntriesRefs<T extends Object>(
    Expression<T> Function($$LocalCustomerEntriesTableAnnotationComposer a) f,
  ) {
    final $$LocalCustomerEntriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.localCustomerEntries,
          getReferencedColumn: (t) => t.businessId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$LocalCustomerEntriesTableAnnotationComposer(
                $db: $db,
                $table: $db.localCustomerEntries,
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
            bool cachedStockBalancesRefs,
            bool stockMovementsRefs,
            bool cartsRefs,
            bool localSalesRefs,
            bool localReturnsRefs,
            bool localCustomerPaymentsRefs,
            bool cachedCustomersRefs,
            bool cachedCustomerBalancesRefs,
            bool localCustomerEntriesRefs,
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
                Value<String?> city = const Value.absent(),
                Value<String?> address = const Value.absent(),
                Value<String?> tin = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedBusinessesCompanion(
                id: id,
                name: name,
                phone: phone,
                pricesPerLocation: pricesPerLocation,
                taxName: taxName,
                taxRateBp: taxRateBp,
                taxIncluded: taxIncluded,
                city: city,
                address: address,
                tin: tin,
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
                Value<String?> city = const Value.absent(),
                Value<String?> address = const Value.absent(),
                Value<String?> tin = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedBusinessesCompanion.insert(
                id: id,
                name: name,
                phone: phone,
                pricesPerLocation: pricesPerLocation,
                taxName: taxName,
                taxRateBp: taxRateBp,
                taxIncluded: taxIncluded,
                city: city,
                address: address,
                tin: tin,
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
                cachedStockBalancesRefs = false,
                stockMovementsRefs = false,
                cartsRefs = false,
                localSalesRefs = false,
                localReturnsRefs = false,
                localCustomerPaymentsRefs = false,
                cachedCustomersRefs = false,
                cachedCustomerBalancesRefs = false,
                localCustomerEntriesRefs = false,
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
                    if (cachedStockBalancesRefs) db.cachedStockBalances,
                    if (stockMovementsRefs) db.stockMovements,
                    if (cartsRefs) db.carts,
                    if (localSalesRefs) db.localSales,
                    if (localReturnsRefs) db.localReturns,
                    if (localCustomerPaymentsRefs) db.localCustomerPayments,
                    if (cachedCustomersRefs) db.cachedCustomers,
                    if (cachedCustomerBalancesRefs) db.cachedCustomerBalances,
                    if (localCustomerEntriesRefs) db.localCustomerEntries,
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
                      if (cachedStockBalancesRefs)
                        await $_getPrefetchedData<
                          BusinessRow,
                          $CachedBusinessesTable,
                          StockBalanceRow
                        >(
                          currentTable: table,
                          referencedTable: $$CachedBusinessesTableReferences
                              ._cachedStockBalancesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CachedBusinessesTableReferences(
                                db,
                                table,
                                p0,
                              ).cachedStockBalancesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.businessId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (stockMovementsRefs)
                        await $_getPrefetchedData<
                          BusinessRow,
                          $CachedBusinessesTable,
                          StockMovementRow
                        >(
                          currentTable: table,
                          referencedTable: $$CachedBusinessesTableReferences
                              ._stockMovementsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CachedBusinessesTableReferences(
                                db,
                                table,
                                p0,
                              ).stockMovementsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.businessId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (cartsRefs)
                        await $_getPrefetchedData<
                          BusinessRow,
                          $CachedBusinessesTable,
                          CartRow
                        >(
                          currentTable: table,
                          referencedTable: $$CachedBusinessesTableReferences
                              ._cartsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CachedBusinessesTableReferences(
                                db,
                                table,
                                p0,
                              ).cartsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.businessId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (localSalesRefs)
                        await $_getPrefetchedData<
                          BusinessRow,
                          $CachedBusinessesTable,
                          LocalSaleRow
                        >(
                          currentTable: table,
                          referencedTable: $$CachedBusinessesTableReferences
                              ._localSalesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CachedBusinessesTableReferences(
                                db,
                                table,
                                p0,
                              ).localSalesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.businessId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (localReturnsRefs)
                        await $_getPrefetchedData<
                          BusinessRow,
                          $CachedBusinessesTable,
                          LocalReturnRow
                        >(
                          currentTable: table,
                          referencedTable: $$CachedBusinessesTableReferences
                              ._localReturnsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CachedBusinessesTableReferences(
                                db,
                                table,
                                p0,
                              ).localReturnsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.businessId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (localCustomerPaymentsRefs)
                        await $_getPrefetchedData<
                          BusinessRow,
                          $CachedBusinessesTable,
                          LocalCustomerPaymentRow
                        >(
                          currentTable: table,
                          referencedTable: $$CachedBusinessesTableReferences
                              ._localCustomerPaymentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CachedBusinessesTableReferences(
                                db,
                                table,
                                p0,
                              ).localCustomerPaymentsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.businessId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (cachedCustomersRefs)
                        await $_getPrefetchedData<
                          BusinessRow,
                          $CachedBusinessesTable,
                          CustomerRow
                        >(
                          currentTable: table,
                          referencedTable: $$CachedBusinessesTableReferences
                              ._cachedCustomersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CachedBusinessesTableReferences(
                                db,
                                table,
                                p0,
                              ).cachedCustomersRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.businessId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (cachedCustomerBalancesRefs)
                        await $_getPrefetchedData<
                          BusinessRow,
                          $CachedBusinessesTable,
                          CustomerBalanceRow
                        >(
                          currentTable: table,
                          referencedTable: $$CachedBusinessesTableReferences
                              ._cachedCustomerBalancesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CachedBusinessesTableReferences(
                                db,
                                table,
                                p0,
                              ).cachedCustomerBalancesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.businessId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (localCustomerEntriesRefs)
                        await $_getPrefetchedData<
                          BusinessRow,
                          $CachedBusinessesTable,
                          CustomerEntryRow
                        >(
                          currentTable: table,
                          referencedTable: $$CachedBusinessesTableReferences
                              ._localCustomerEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CachedBusinessesTableReferences(
                                db,
                                table,
                                p0,
                              ).localCustomerEntriesRefs,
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
        bool cachedStockBalancesRefs,
        bool stockMovementsRefs,
        bool cartsRefs,
        bool localSalesRefs,
        bool localReturnsRefs,
        bool localCustomerPaymentsRefs,
        bool cachedCustomersRefs,
        bool cachedCustomerBalancesRefs,
        bool localCustomerEntriesRefs,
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
      Value<int?> lowStockMilli,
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
      Value<int?> lowStockMilli,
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

  ColumnFilters<int> get lowStockMilli => $composableBuilder(
    column: $table.lowStockMilli,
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

  ColumnOrderings<int> get lowStockMilli => $composableBuilder(
    column: $table.lowStockMilli,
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

  GeneratedColumn<int> get lowStockMilli => $composableBuilder(
    column: $table.lowStockMilli,
    builder: (column) => column,
  );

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
                Value<int?> lowStockMilli = const Value.absent(),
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
                lowStockMilli: lowStockMilli,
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
                Value<int?> lowStockMilli = const Value.absent(),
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
                lowStockMilli: lowStockMilli,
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
typedef $$CachedStockBalancesTableCreateCompanionBuilder =
    CachedStockBalancesCompanion Function({
      required String businessId,
      required String locationId,
      required String productId,
      required int quantityMilli,
      required int version,
      Value<bool> stale,
      Value<int> rowid,
    });
typedef $$CachedStockBalancesTableUpdateCompanionBuilder =
    CachedStockBalancesCompanion Function({
      Value<String> businessId,
      Value<String> locationId,
      Value<String> productId,
      Value<int> quantityMilli,
      Value<int> version,
      Value<bool> stale,
      Value<int> rowid,
    });

final class $$CachedStockBalancesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $CachedStockBalancesTable,
          StockBalanceRow
        > {
  $$CachedStockBalancesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CachedBusinessesTable _businessIdTable(_$AppDatabase db) =>
      db.cachedBusinesses.createAlias(
        $_aliasNameGenerator(
          db.cachedStockBalances.businessId,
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

class $$CachedStockBalancesTableFilterComposer
    extends Composer<_$AppDatabase, $CachedStockBalancesTable> {
  $$CachedStockBalancesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantityMilli => $composableBuilder(
    column: $table.quantityMilli,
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

class $$CachedStockBalancesTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedStockBalancesTable> {
  $$CachedStockBalancesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantityMilli => $composableBuilder(
    column: $table.quantityMilli,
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

class $$CachedStockBalancesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedStockBalancesTable> {
  $$CachedStockBalancesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => column);

  GeneratedColumn<int> get quantityMilli => $composableBuilder(
    column: $table.quantityMilli,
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

class $$CachedStockBalancesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedStockBalancesTable,
          StockBalanceRow,
          $$CachedStockBalancesTableFilterComposer,
          $$CachedStockBalancesTableOrderingComposer,
          $$CachedStockBalancesTableAnnotationComposer,
          $$CachedStockBalancesTableCreateCompanionBuilder,
          $$CachedStockBalancesTableUpdateCompanionBuilder,
          (StockBalanceRow, $$CachedStockBalancesTableReferences),
          StockBalanceRow,
          PrefetchHooks Function({bool businessId})
        > {
  $$CachedStockBalancesTableTableManager(
    _$AppDatabase db,
    $CachedStockBalancesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedStockBalancesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedStockBalancesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CachedStockBalancesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> businessId = const Value.absent(),
                Value<String> locationId = const Value.absent(),
                Value<String> productId = const Value.absent(),
                Value<int> quantityMilli = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<bool> stale = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedStockBalancesCompanion(
                businessId: businessId,
                locationId: locationId,
                productId: productId,
                quantityMilli: quantityMilli,
                version: version,
                stale: stale,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String businessId,
                required String locationId,
                required String productId,
                required int quantityMilli,
                required int version,
                Value<bool> stale = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedStockBalancesCompanion.insert(
                businessId: businessId,
                locationId: locationId,
                productId: productId,
                quantityMilli: quantityMilli,
                version: version,
                stale: stale,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$CachedStockBalancesTableReferences(db, table, e),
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
                                    $$CachedStockBalancesTableReferences
                                        ._businessIdTable(db),
                                referencedColumn:
                                    $$CachedStockBalancesTableReferences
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

typedef $$CachedStockBalancesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedStockBalancesTable,
      StockBalanceRow,
      $$CachedStockBalancesTableFilterComposer,
      $$CachedStockBalancesTableOrderingComposer,
      $$CachedStockBalancesTableAnnotationComposer,
      $$CachedStockBalancesTableCreateCompanionBuilder,
      $$CachedStockBalancesTableUpdateCompanionBuilder,
      (StockBalanceRow, $$CachedStockBalancesTableReferences),
      StockBalanceRow,
      PrefetchHooks Function({bool businessId})
    >;
typedef $$StockMovementsTableCreateCompanionBuilder =
    StockMovementsCompanion Function({
      required String id,
      required String businessId,
      required String locationId,
      required String productId,
      required String kind,
      Value<String?> reason,
      required int quantityMilli,
      required String productUnitId,
      required int factorMilli,
      required int enteredMilli,
      Value<int?> unitCostSantim,
      Value<String?> note,
      Value<String?> countId,
      required String actorUserId,
      required DateTime occurredAt,
      Value<String> status,
      Value<int?> balanceVersion,
      Value<int> rowid,
    });
typedef $$StockMovementsTableUpdateCompanionBuilder =
    StockMovementsCompanion Function({
      Value<String> id,
      Value<String> businessId,
      Value<String> locationId,
      Value<String> productId,
      Value<String> kind,
      Value<String?> reason,
      Value<int> quantityMilli,
      Value<String> productUnitId,
      Value<int> factorMilli,
      Value<int> enteredMilli,
      Value<int?> unitCostSantim,
      Value<String?> note,
      Value<String?> countId,
      Value<String> actorUserId,
      Value<DateTime> occurredAt,
      Value<String> status,
      Value<int?> balanceVersion,
      Value<int> rowid,
    });

final class $$StockMovementsTableReferences
    extends
        BaseReferences<_$AppDatabase, $StockMovementsTable, StockMovementRow> {
  $$StockMovementsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CachedBusinessesTable _businessIdTable(_$AppDatabase db) =>
      db.cachedBusinesses.createAlias(
        $_aliasNameGenerator(
          db.stockMovements.businessId,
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

class $$StockMovementsTableFilterComposer
    extends Composer<_$AppDatabase, $StockMovementsTable> {
  $$StockMovementsTableFilterComposer({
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

  ColumnFilters<String> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantityMilli => $composableBuilder(
    column: $table.quantityMilli,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productUnitId => $composableBuilder(
    column: $table.productUnitId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get factorMilli => $composableBuilder(
    column: $table.factorMilli,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get enteredMilli => $composableBuilder(
    column: $table.enteredMilli,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get unitCostSantim => $composableBuilder(
    column: $table.unitCostSantim,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get countId => $composableBuilder(
    column: $table.countId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get actorUserId => $composableBuilder(
    column: $table.actorUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get balanceVersion => $composableBuilder(
    column: $table.balanceVersion,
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

class $$StockMovementsTableOrderingComposer
    extends Composer<_$AppDatabase, $StockMovementsTable> {
  $$StockMovementsTableOrderingComposer({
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

  ColumnOrderings<String> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantityMilli => $composableBuilder(
    column: $table.quantityMilli,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productUnitId => $composableBuilder(
    column: $table.productUnitId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get factorMilli => $composableBuilder(
    column: $table.factorMilli,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get enteredMilli => $composableBuilder(
    column: $table.enteredMilli,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get unitCostSantim => $composableBuilder(
    column: $table.unitCostSantim,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get countId => $composableBuilder(
    column: $table.countId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actorUserId => $composableBuilder(
    column: $table.actorUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get balanceVersion => $composableBuilder(
    column: $table.balanceVersion,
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

class $$StockMovementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StockMovementsTable> {
  $$StockMovementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<int> get quantityMilli => $composableBuilder(
    column: $table.quantityMilli,
    builder: (column) => column,
  );

  GeneratedColumn<String> get productUnitId => $composableBuilder(
    column: $table.productUnitId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get factorMilli => $composableBuilder(
    column: $table.factorMilli,
    builder: (column) => column,
  );

  GeneratedColumn<int> get enteredMilli => $composableBuilder(
    column: $table.enteredMilli,
    builder: (column) => column,
  );

  GeneratedColumn<int> get unitCostSantim => $composableBuilder(
    column: $table.unitCostSantim,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get countId =>
      $composableBuilder(column: $table.countId, builder: (column) => column);

  GeneratedColumn<String> get actorUserId => $composableBuilder(
    column: $table.actorUserId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get balanceVersion => $composableBuilder(
    column: $table.balanceVersion,
    builder: (column) => column,
  );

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

class $$StockMovementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StockMovementsTable,
          StockMovementRow,
          $$StockMovementsTableFilterComposer,
          $$StockMovementsTableOrderingComposer,
          $$StockMovementsTableAnnotationComposer,
          $$StockMovementsTableCreateCompanionBuilder,
          $$StockMovementsTableUpdateCompanionBuilder,
          (StockMovementRow, $$StockMovementsTableReferences),
          StockMovementRow,
          PrefetchHooks Function({bool businessId})
        > {
  $$StockMovementsTableTableManager(
    _$AppDatabase db,
    $StockMovementsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StockMovementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StockMovementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StockMovementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> businessId = const Value.absent(),
                Value<String> locationId = const Value.absent(),
                Value<String> productId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<int> quantityMilli = const Value.absent(),
                Value<String> productUnitId = const Value.absent(),
                Value<int> factorMilli = const Value.absent(),
                Value<int> enteredMilli = const Value.absent(),
                Value<int?> unitCostSantim = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> countId = const Value.absent(),
                Value<String> actorUserId = const Value.absent(),
                Value<DateTime> occurredAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int?> balanceVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StockMovementsCompanion(
                id: id,
                businessId: businessId,
                locationId: locationId,
                productId: productId,
                kind: kind,
                reason: reason,
                quantityMilli: quantityMilli,
                productUnitId: productUnitId,
                factorMilli: factorMilli,
                enteredMilli: enteredMilli,
                unitCostSantim: unitCostSantim,
                note: note,
                countId: countId,
                actorUserId: actorUserId,
                occurredAt: occurredAt,
                status: status,
                balanceVersion: balanceVersion,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String businessId,
                required String locationId,
                required String productId,
                required String kind,
                Value<String?> reason = const Value.absent(),
                required int quantityMilli,
                required String productUnitId,
                required int factorMilli,
                required int enteredMilli,
                Value<int?> unitCostSantim = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> countId = const Value.absent(),
                required String actorUserId,
                required DateTime occurredAt,
                Value<String> status = const Value.absent(),
                Value<int?> balanceVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StockMovementsCompanion.insert(
                id: id,
                businessId: businessId,
                locationId: locationId,
                productId: productId,
                kind: kind,
                reason: reason,
                quantityMilli: quantityMilli,
                productUnitId: productUnitId,
                factorMilli: factorMilli,
                enteredMilli: enteredMilli,
                unitCostSantim: unitCostSantim,
                note: note,
                countId: countId,
                actorUserId: actorUserId,
                occurredAt: occurredAt,
                status: status,
                balanceVersion: balanceVersion,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$StockMovementsTableReferences(db, table, e),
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
                                referencedTable: $$StockMovementsTableReferences
                                    ._businessIdTable(db),
                                referencedColumn:
                                    $$StockMovementsTableReferences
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

typedef $$StockMovementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StockMovementsTable,
      StockMovementRow,
      $$StockMovementsTableFilterComposer,
      $$StockMovementsTableOrderingComposer,
      $$StockMovementsTableAnnotationComposer,
      $$StockMovementsTableCreateCompanionBuilder,
      $$StockMovementsTableUpdateCompanionBuilder,
      (StockMovementRow, $$StockMovementsTableReferences),
      StockMovementRow,
      PrefetchHooks Function({bool businessId})
    >;
typedef $$CartsTableCreateCompanionBuilder =
    CartsCompanion Function({
      required String id,
      required String businessId,
      required String locationId,
      required String userId,
      required String priceLevelId,
      Value<int> discountSantim,
      Value<String?> discountReason,
      Value<String?> customerId,
      Value<int> rowid,
    });
typedef $$CartsTableUpdateCompanionBuilder =
    CartsCompanion Function({
      Value<String> id,
      Value<String> businessId,
      Value<String> locationId,
      Value<String> userId,
      Value<String> priceLevelId,
      Value<int> discountSantim,
      Value<String?> discountReason,
      Value<String?> customerId,
      Value<int> rowid,
    });

final class $$CartsTableReferences
    extends BaseReferences<_$AppDatabase, $CartsTable, CartRow> {
  $$CartsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CachedBusinessesTable _businessIdTable(_$AppDatabase db) =>
      db.cachedBusinesses.createAlias(
        $_aliasNameGenerator(db.carts.businessId, db.cachedBusinesses.id),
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

  static MultiTypedResultKey<$CartLinesTable, List<CartLineRow>>
  _cartLinesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.cartLines,
    aliasName: $_aliasNameGenerator(db.carts.id, db.cartLines.cartId),
  );

  $$CartLinesTableProcessedTableManager get cartLinesRefs {
    final manager = $$CartLinesTableTableManager(
      $_db,
      $_db.cartLines,
    ).filter((f) => f.cartId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_cartLinesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CartsTableFilterComposer extends Composer<_$AppDatabase, $CartsTable> {
  $$CartsTableFilterComposer({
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

  ColumnFilters<String> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get priceLevelId => $composableBuilder(
    column: $table.priceLevelId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get discountSantim => $composableBuilder(
    column: $table.discountSantim,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get discountReason => $composableBuilder(
    column: $table.discountReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customerId => $composableBuilder(
    column: $table.customerId,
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

  Expression<bool> cartLinesRefs(
    Expression<bool> Function($$CartLinesTableFilterComposer f) f,
  ) {
    final $$CartLinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cartLines,
      getReferencedColumn: (t) => t.cartId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CartLinesTableFilterComposer(
            $db: $db,
            $table: $db.cartLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CartsTableOrderingComposer
    extends Composer<_$AppDatabase, $CartsTable> {
  $$CartsTableOrderingComposer({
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

  ColumnOrderings<String> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priceLevelId => $composableBuilder(
    column: $table.priceLevelId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get discountSantim => $composableBuilder(
    column: $table.discountSantim,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get discountReason => $composableBuilder(
    column: $table.discountReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customerId => $composableBuilder(
    column: $table.customerId,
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

class $$CartsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CartsTable> {
  $$CartsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get priceLevelId => $composableBuilder(
    column: $table.priceLevelId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get discountSantim => $composableBuilder(
    column: $table.discountSantim,
    builder: (column) => column,
  );

  GeneratedColumn<String> get discountReason => $composableBuilder(
    column: $table.discountReason,
    builder: (column) => column,
  );

  GeneratedColumn<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => column,
  );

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

  Expression<T> cartLinesRefs<T extends Object>(
    Expression<T> Function($$CartLinesTableAnnotationComposer a) f,
  ) {
    final $$CartLinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cartLines,
      getReferencedColumn: (t) => t.cartId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CartLinesTableAnnotationComposer(
            $db: $db,
            $table: $db.cartLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CartsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CartsTable,
          CartRow,
          $$CartsTableFilterComposer,
          $$CartsTableOrderingComposer,
          $$CartsTableAnnotationComposer,
          $$CartsTableCreateCompanionBuilder,
          $$CartsTableUpdateCompanionBuilder,
          (CartRow, $$CartsTableReferences),
          CartRow,
          PrefetchHooks Function({bool businessId, bool cartLinesRefs})
        > {
  $$CartsTableTableManager(_$AppDatabase db, $CartsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CartsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CartsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CartsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> businessId = const Value.absent(),
                Value<String> locationId = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> priceLevelId = const Value.absent(),
                Value<int> discountSantim = const Value.absent(),
                Value<String?> discountReason = const Value.absent(),
                Value<String?> customerId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CartsCompanion(
                id: id,
                businessId: businessId,
                locationId: locationId,
                userId: userId,
                priceLevelId: priceLevelId,
                discountSantim: discountSantim,
                discountReason: discountReason,
                customerId: customerId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String businessId,
                required String locationId,
                required String userId,
                required String priceLevelId,
                Value<int> discountSantim = const Value.absent(),
                Value<String?> discountReason = const Value.absent(),
                Value<String?> customerId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CartsCompanion.insert(
                id: id,
                businessId: businessId,
                locationId: locationId,
                userId: userId,
                priceLevelId: priceLevelId,
                discountSantim: discountSantim,
                discountReason: discountReason,
                customerId: customerId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$CartsTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback: ({businessId = false, cartLinesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (cartLinesRefs) db.cartLines],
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
                                referencedTable: $$CartsTableReferences
                                    ._businessIdTable(db),
                                referencedColumn: $$CartsTableReferences
                                    ._businessIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (cartLinesRefs)
                    await $_getPrefetchedData<
                      CartRow,
                      $CartsTable,
                      CartLineRow
                    >(
                      currentTable: table,
                      referencedTable: $$CartsTableReferences
                          ._cartLinesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$CartsTableReferences(db, table, p0).cartLinesRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.cartId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$CartsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CartsTable,
      CartRow,
      $$CartsTableFilterComposer,
      $$CartsTableOrderingComposer,
      $$CartsTableAnnotationComposer,
      $$CartsTableCreateCompanionBuilder,
      $$CartsTableUpdateCompanionBuilder,
      (CartRow, $$CartsTableReferences),
      CartRow,
      PrefetchHooks Function({bool businessId, bool cartLinesRefs})
    >;
typedef $$CartLinesTableCreateCompanionBuilder =
    CartLinesCompanion Function({
      required String id,
      required String cartId,
      required int position,
      required String productId,
      required String productUnitId,
      required int quantityMilli,
      Value<int?> priceSantim,
      Value<String?> priceReason,
      Value<int?> seenPriceSantim,
      Value<int> rowid,
    });
typedef $$CartLinesTableUpdateCompanionBuilder =
    CartLinesCompanion Function({
      Value<String> id,
      Value<String> cartId,
      Value<int> position,
      Value<String> productId,
      Value<String> productUnitId,
      Value<int> quantityMilli,
      Value<int?> priceSantim,
      Value<String?> priceReason,
      Value<int?> seenPriceSantim,
      Value<int> rowid,
    });

final class $$CartLinesTableReferences
    extends BaseReferences<_$AppDatabase, $CartLinesTable, CartLineRow> {
  $$CartLinesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CartsTable _cartIdTable(_$AppDatabase db) => db.carts.createAlias(
    $_aliasNameGenerator(db.cartLines.cartId, db.carts.id),
  );

  $$CartsTableProcessedTableManager get cartId {
    final $_column = $_itemColumn<String>('cart_id')!;

    final manager = $$CartsTableTableManager(
      $_db,
      $_db.carts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cartIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CartLinesTableFilterComposer
    extends Composer<_$AppDatabase, $CartLinesTable> {
  $$CartLinesTableFilterComposer({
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

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productUnitId => $composableBuilder(
    column: $table.productUnitId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantityMilli => $composableBuilder(
    column: $table.quantityMilli,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priceSantim => $composableBuilder(
    column: $table.priceSantim,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get priceReason => $composableBuilder(
    column: $table.priceReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seenPriceSantim => $composableBuilder(
    column: $table.seenPriceSantim,
    builder: (column) => ColumnFilters(column),
  );

  $$CartsTableFilterComposer get cartId {
    final $$CartsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cartId,
      referencedTable: $db.carts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CartsTableFilterComposer(
            $db: $db,
            $table: $db.carts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CartLinesTableOrderingComposer
    extends Composer<_$AppDatabase, $CartLinesTable> {
  $$CartLinesTableOrderingComposer({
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

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productUnitId => $composableBuilder(
    column: $table.productUnitId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantityMilli => $composableBuilder(
    column: $table.quantityMilli,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priceSantim => $composableBuilder(
    column: $table.priceSantim,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priceReason => $composableBuilder(
    column: $table.priceReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seenPriceSantim => $composableBuilder(
    column: $table.seenPriceSantim,
    builder: (column) => ColumnOrderings(column),
  );

  $$CartsTableOrderingComposer get cartId {
    final $$CartsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cartId,
      referencedTable: $db.carts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CartsTableOrderingComposer(
            $db: $db,
            $table: $db.carts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CartLinesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CartLinesTable> {
  $$CartLinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => column);

  GeneratedColumn<String> get productUnitId => $composableBuilder(
    column: $table.productUnitId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get quantityMilli => $composableBuilder(
    column: $table.quantityMilli,
    builder: (column) => column,
  );

  GeneratedColumn<int> get priceSantim => $composableBuilder(
    column: $table.priceSantim,
    builder: (column) => column,
  );

  GeneratedColumn<String> get priceReason => $composableBuilder(
    column: $table.priceReason,
    builder: (column) => column,
  );

  GeneratedColumn<int> get seenPriceSantim => $composableBuilder(
    column: $table.seenPriceSantim,
    builder: (column) => column,
  );

  $$CartsTableAnnotationComposer get cartId {
    final $$CartsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cartId,
      referencedTable: $db.carts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CartsTableAnnotationComposer(
            $db: $db,
            $table: $db.carts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CartLinesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CartLinesTable,
          CartLineRow,
          $$CartLinesTableFilterComposer,
          $$CartLinesTableOrderingComposer,
          $$CartLinesTableAnnotationComposer,
          $$CartLinesTableCreateCompanionBuilder,
          $$CartLinesTableUpdateCompanionBuilder,
          (CartLineRow, $$CartLinesTableReferences),
          CartLineRow,
          PrefetchHooks Function({bool cartId})
        > {
  $$CartLinesTableTableManager(_$AppDatabase db, $CartLinesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CartLinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CartLinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CartLinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> cartId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> productId = const Value.absent(),
                Value<String> productUnitId = const Value.absent(),
                Value<int> quantityMilli = const Value.absent(),
                Value<int?> priceSantim = const Value.absent(),
                Value<String?> priceReason = const Value.absent(),
                Value<int?> seenPriceSantim = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CartLinesCompanion(
                id: id,
                cartId: cartId,
                position: position,
                productId: productId,
                productUnitId: productUnitId,
                quantityMilli: quantityMilli,
                priceSantim: priceSantim,
                priceReason: priceReason,
                seenPriceSantim: seenPriceSantim,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String cartId,
                required int position,
                required String productId,
                required String productUnitId,
                required int quantityMilli,
                Value<int?> priceSantim = const Value.absent(),
                Value<String?> priceReason = const Value.absent(),
                Value<int?> seenPriceSantim = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CartLinesCompanion.insert(
                id: id,
                cartId: cartId,
                position: position,
                productId: productId,
                productUnitId: productUnitId,
                quantityMilli: quantityMilli,
                priceSantim: priceSantim,
                priceReason: priceReason,
                seenPriceSantim: seenPriceSantim,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$CartLinesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({cartId = false}) {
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
                    if (cartId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.cartId,
                                referencedTable: $$CartLinesTableReferences
                                    ._cartIdTable(db),
                                referencedColumn: $$CartLinesTableReferences
                                    ._cartIdTable(db)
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

typedef $$CartLinesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CartLinesTable,
      CartLineRow,
      $$CartLinesTableFilterComposer,
      $$CartLinesTableOrderingComposer,
      $$CartLinesTableAnnotationComposer,
      $$CartLinesTableCreateCompanionBuilder,
      $$CartLinesTableUpdateCompanionBuilder,
      (CartLineRow, $$CartLinesTableReferences),
      CartLineRow,
      PrefetchHooks Function({bool cartId})
    >;
typedef $$SaleCountersTableCreateCompanionBuilder =
    SaleCountersCompanion Function({
      required String businessId,
      required int lastNumber,
      Value<int> rowid,
    });
typedef $$SaleCountersTableUpdateCompanionBuilder =
    SaleCountersCompanion Function({
      Value<String> businessId,
      Value<int> lastNumber,
      Value<int> rowid,
    });

class $$SaleCountersTableFilterComposer
    extends Composer<_$AppDatabase, $SaleCountersTable> {
  $$SaleCountersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get businessId => $composableBuilder(
    column: $table.businessId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastNumber => $composableBuilder(
    column: $table.lastNumber,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SaleCountersTableOrderingComposer
    extends Composer<_$AppDatabase, $SaleCountersTable> {
  $$SaleCountersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get businessId => $composableBuilder(
    column: $table.businessId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastNumber => $composableBuilder(
    column: $table.lastNumber,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SaleCountersTableAnnotationComposer
    extends Composer<_$AppDatabase, $SaleCountersTable> {
  $$SaleCountersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get businessId => $composableBuilder(
    column: $table.businessId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastNumber => $composableBuilder(
    column: $table.lastNumber,
    builder: (column) => column,
  );
}

class $$SaleCountersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SaleCountersTable,
          SaleCounterRow,
          $$SaleCountersTableFilterComposer,
          $$SaleCountersTableOrderingComposer,
          $$SaleCountersTableAnnotationComposer,
          $$SaleCountersTableCreateCompanionBuilder,
          $$SaleCountersTableUpdateCompanionBuilder,
          (
            SaleCounterRow,
            BaseReferences<_$AppDatabase, $SaleCountersTable, SaleCounterRow>,
          ),
          SaleCounterRow,
          PrefetchHooks Function()
        > {
  $$SaleCountersTableTableManager(_$AppDatabase db, $SaleCountersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SaleCountersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SaleCountersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SaleCountersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> businessId = const Value.absent(),
                Value<int> lastNumber = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SaleCountersCompanion(
                businessId: businessId,
                lastNumber: lastNumber,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String businessId,
                required int lastNumber,
                Value<int> rowid = const Value.absent(),
              }) => SaleCountersCompanion.insert(
                businessId: businessId,
                lastNumber: lastNumber,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SaleCountersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SaleCountersTable,
      SaleCounterRow,
      $$SaleCountersTableFilterComposer,
      $$SaleCountersTableOrderingComposer,
      $$SaleCountersTableAnnotationComposer,
      $$SaleCountersTableCreateCompanionBuilder,
      $$SaleCountersTableUpdateCompanionBuilder,
      (
        SaleCounterRow,
        BaseReferences<_$AppDatabase, $SaleCountersTable, SaleCounterRow>,
      ),
      SaleCounterRow,
      PrefetchHooks Function()
    >;
typedef $$LocalSalesTableCreateCompanionBuilder =
    LocalSalesCompanion Function({
      required String id,
      required String businessId,
      required String locationId,
      required String number,
      required String priceLevelId,
      Value<String?> taxName,
      required bool taxIncluded,
      required int discountSantim,
      Value<String?> discountReason,
      required int taxSantim,
      required int totalSantim,
      required String actorUserId,
      Value<String?> actorName,
      required DateTime occurredAt,
      Value<String> status,
      Value<String?> customerId,
      Value<String?> customerName,
      Value<int> creditSantim,
      Value<int> rowid,
    });
typedef $$LocalSalesTableUpdateCompanionBuilder =
    LocalSalesCompanion Function({
      Value<String> id,
      Value<String> businessId,
      Value<String> locationId,
      Value<String> number,
      Value<String> priceLevelId,
      Value<String?> taxName,
      Value<bool> taxIncluded,
      Value<int> discountSantim,
      Value<String?> discountReason,
      Value<int> taxSantim,
      Value<int> totalSantim,
      Value<String> actorUserId,
      Value<String?> actorName,
      Value<DateTime> occurredAt,
      Value<String> status,
      Value<String?> customerId,
      Value<String?> customerName,
      Value<int> creditSantim,
      Value<int> rowid,
    });

final class $$LocalSalesTableReferences
    extends BaseReferences<_$AppDatabase, $LocalSalesTable, LocalSaleRow> {
  $$LocalSalesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CachedBusinessesTable _businessIdTable(_$AppDatabase db) =>
      db.cachedBusinesses.createAlias(
        $_aliasNameGenerator(db.localSales.businessId, db.cachedBusinesses.id),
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

  static MultiTypedResultKey<$LocalSaleLinesTable, List<LocalSaleLineRow>>
  _localSaleLinesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.localSaleLines,
    aliasName: $_aliasNameGenerator(db.localSales.id, db.localSaleLines.saleId),
  );

  $$LocalSaleLinesTableProcessedTableManager get localSaleLinesRefs {
    final manager = $$LocalSaleLinesTableTableManager(
      $_db,
      $_db.localSaleLines,
    ).filter((f) => f.saleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_localSaleLinesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LocalPaymentsTable, List<LocalPaymentRow>>
  _localPaymentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.localPayments,
    aliasName: $_aliasNameGenerator(db.localSales.id, db.localPayments.saleId),
  );

  $$LocalPaymentsTableProcessedTableManager get localPaymentsRefs {
    final manager = $$LocalPaymentsTableTableManager(
      $_db,
      $_db.localPayments,
    ).filter((f) => f.saleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_localPaymentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$LocalSalesTableFilterComposer
    extends Composer<_$AppDatabase, $LocalSalesTable> {
  $$LocalSalesTableFilterComposer({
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

  ColumnFilters<String> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get priceLevelId => $composableBuilder(
    column: $table.priceLevelId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get taxName => $composableBuilder(
    column: $table.taxName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get taxIncluded => $composableBuilder(
    column: $table.taxIncluded,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get discountSantim => $composableBuilder(
    column: $table.discountSantim,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get discountReason => $composableBuilder(
    column: $table.discountReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get taxSantim => $composableBuilder(
    column: $table.taxSantim,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalSantim => $composableBuilder(
    column: $table.totalSantim,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get actorUserId => $composableBuilder(
    column: $table.actorUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get actorName => $composableBuilder(
    column: $table.actorName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customerName => $composableBuilder(
    column: $table.customerName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get creditSantim => $composableBuilder(
    column: $table.creditSantim,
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

  Expression<bool> localSaleLinesRefs(
    Expression<bool> Function($$LocalSaleLinesTableFilterComposer f) f,
  ) {
    final $$LocalSaleLinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.localSaleLines,
      getReferencedColumn: (t) => t.saleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalSaleLinesTableFilterComposer(
            $db: $db,
            $table: $db.localSaleLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> localPaymentsRefs(
    Expression<bool> Function($$LocalPaymentsTableFilterComposer f) f,
  ) {
    final $$LocalPaymentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.localPayments,
      getReferencedColumn: (t) => t.saleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalPaymentsTableFilterComposer(
            $db: $db,
            $table: $db.localPayments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LocalSalesTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalSalesTable> {
  $$LocalSalesTableOrderingComposer({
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

  ColumnOrderings<String> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priceLevelId => $composableBuilder(
    column: $table.priceLevelId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get taxName => $composableBuilder(
    column: $table.taxName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get taxIncluded => $composableBuilder(
    column: $table.taxIncluded,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get discountSantim => $composableBuilder(
    column: $table.discountSantim,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get discountReason => $composableBuilder(
    column: $table.discountReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get taxSantim => $composableBuilder(
    column: $table.taxSantim,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalSantim => $composableBuilder(
    column: $table.totalSantim,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actorUserId => $composableBuilder(
    column: $table.actorUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actorName => $composableBuilder(
    column: $table.actorName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customerName => $composableBuilder(
    column: $table.customerName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get creditSantim => $composableBuilder(
    column: $table.creditSantim,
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

class $$LocalSalesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalSalesTable> {
  $$LocalSalesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<String> get priceLevelId => $composableBuilder(
    column: $table.priceLevelId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get taxName =>
      $composableBuilder(column: $table.taxName, builder: (column) => column);

  GeneratedColumn<bool> get taxIncluded => $composableBuilder(
    column: $table.taxIncluded,
    builder: (column) => column,
  );

  GeneratedColumn<int> get discountSantim => $composableBuilder(
    column: $table.discountSantim,
    builder: (column) => column,
  );

  GeneratedColumn<String> get discountReason => $composableBuilder(
    column: $table.discountReason,
    builder: (column) => column,
  );

  GeneratedColumn<int> get taxSantim =>
      $composableBuilder(column: $table.taxSantim, builder: (column) => column);

  GeneratedColumn<int> get totalSantim => $composableBuilder(
    column: $table.totalSantim,
    builder: (column) => column,
  );

  GeneratedColumn<String> get actorUserId => $composableBuilder(
    column: $table.actorUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get actorName =>
      $composableBuilder(column: $table.actorName, builder: (column) => column);

  GeneratedColumn<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get customerName => $composableBuilder(
    column: $table.customerName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get creditSantim => $composableBuilder(
    column: $table.creditSantim,
    builder: (column) => column,
  );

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

  Expression<T> localSaleLinesRefs<T extends Object>(
    Expression<T> Function($$LocalSaleLinesTableAnnotationComposer a) f,
  ) {
    final $$LocalSaleLinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.localSaleLines,
      getReferencedColumn: (t) => t.saleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalSaleLinesTableAnnotationComposer(
            $db: $db,
            $table: $db.localSaleLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> localPaymentsRefs<T extends Object>(
    Expression<T> Function($$LocalPaymentsTableAnnotationComposer a) f,
  ) {
    final $$LocalPaymentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.localPayments,
      getReferencedColumn: (t) => t.saleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalPaymentsTableAnnotationComposer(
            $db: $db,
            $table: $db.localPayments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LocalSalesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalSalesTable,
          LocalSaleRow,
          $$LocalSalesTableFilterComposer,
          $$LocalSalesTableOrderingComposer,
          $$LocalSalesTableAnnotationComposer,
          $$LocalSalesTableCreateCompanionBuilder,
          $$LocalSalesTableUpdateCompanionBuilder,
          (LocalSaleRow, $$LocalSalesTableReferences),
          LocalSaleRow,
          PrefetchHooks Function({
            bool businessId,
            bool localSaleLinesRefs,
            bool localPaymentsRefs,
          })
        > {
  $$LocalSalesTableTableManager(_$AppDatabase db, $LocalSalesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalSalesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalSalesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalSalesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> businessId = const Value.absent(),
                Value<String> locationId = const Value.absent(),
                Value<String> number = const Value.absent(),
                Value<String> priceLevelId = const Value.absent(),
                Value<String?> taxName = const Value.absent(),
                Value<bool> taxIncluded = const Value.absent(),
                Value<int> discountSantim = const Value.absent(),
                Value<String?> discountReason = const Value.absent(),
                Value<int> taxSantim = const Value.absent(),
                Value<int> totalSantim = const Value.absent(),
                Value<String> actorUserId = const Value.absent(),
                Value<String?> actorName = const Value.absent(),
                Value<DateTime> occurredAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> customerId = const Value.absent(),
                Value<String?> customerName = const Value.absent(),
                Value<int> creditSantim = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalSalesCompanion(
                id: id,
                businessId: businessId,
                locationId: locationId,
                number: number,
                priceLevelId: priceLevelId,
                taxName: taxName,
                taxIncluded: taxIncluded,
                discountSantim: discountSantim,
                discountReason: discountReason,
                taxSantim: taxSantim,
                totalSantim: totalSantim,
                actorUserId: actorUserId,
                actorName: actorName,
                occurredAt: occurredAt,
                status: status,
                customerId: customerId,
                customerName: customerName,
                creditSantim: creditSantim,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String businessId,
                required String locationId,
                required String number,
                required String priceLevelId,
                Value<String?> taxName = const Value.absent(),
                required bool taxIncluded,
                required int discountSantim,
                Value<String?> discountReason = const Value.absent(),
                required int taxSantim,
                required int totalSantim,
                required String actorUserId,
                Value<String?> actorName = const Value.absent(),
                required DateTime occurredAt,
                Value<String> status = const Value.absent(),
                Value<String?> customerId = const Value.absent(),
                Value<String?> customerName = const Value.absent(),
                Value<int> creditSantim = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalSalesCompanion.insert(
                id: id,
                businessId: businessId,
                locationId: locationId,
                number: number,
                priceLevelId: priceLevelId,
                taxName: taxName,
                taxIncluded: taxIncluded,
                discountSantim: discountSantim,
                discountReason: discountReason,
                taxSantim: taxSantim,
                totalSantim: totalSantim,
                actorUserId: actorUserId,
                actorName: actorName,
                occurredAt: occurredAt,
                status: status,
                customerId: customerId,
                customerName: customerName,
                creditSantim: creditSantim,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$LocalSalesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                businessId = false,
                localSaleLinesRefs = false,
                localPaymentsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (localSaleLinesRefs) db.localSaleLines,
                    if (localPaymentsRefs) db.localPayments,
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
                                    referencedTable: $$LocalSalesTableReferences
                                        ._businessIdTable(db),
                                    referencedColumn:
                                        $$LocalSalesTableReferences
                                            ._businessIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (localSaleLinesRefs)
                        await $_getPrefetchedData<
                          LocalSaleRow,
                          $LocalSalesTable,
                          LocalSaleLineRow
                        >(
                          currentTable: table,
                          referencedTable: $$LocalSalesTableReferences
                              ._localSaleLinesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LocalSalesTableReferences(
                                db,
                                table,
                                p0,
                              ).localSaleLinesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.saleId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (localPaymentsRefs)
                        await $_getPrefetchedData<
                          LocalSaleRow,
                          $LocalSalesTable,
                          LocalPaymentRow
                        >(
                          currentTable: table,
                          referencedTable: $$LocalSalesTableReferences
                              ._localPaymentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LocalSalesTableReferences(
                                db,
                                table,
                                p0,
                              ).localPaymentsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.saleId == item.id,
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

typedef $$LocalSalesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalSalesTable,
      LocalSaleRow,
      $$LocalSalesTableFilterComposer,
      $$LocalSalesTableOrderingComposer,
      $$LocalSalesTableAnnotationComposer,
      $$LocalSalesTableCreateCompanionBuilder,
      $$LocalSalesTableUpdateCompanionBuilder,
      (LocalSaleRow, $$LocalSalesTableReferences),
      LocalSaleRow,
      PrefetchHooks Function({
        bool businessId,
        bool localSaleLinesRefs,
        bool localPaymentsRefs,
      })
    >;
typedef $$LocalSaleLinesTableCreateCompanionBuilder =
    LocalSaleLinesCompanion Function({
      required String id,
      required String saleId,
      required int position,
      required String productId,
      required String productName,
      required String productUnitId,
      Value<String?> unitKey,
      Value<String?> unitName,
      required int factorMilli,
      required int quantityMilli,
      Value<int?> listPriceSantim,
      required int priceSantim,
      Value<String?> priceReason,
      required int amountSantim,
      required int discountSantim,
      required int taxRateBp,
      required int taxSantim,
      required int totalSantim,
      Value<int> rowid,
    });
typedef $$LocalSaleLinesTableUpdateCompanionBuilder =
    LocalSaleLinesCompanion Function({
      Value<String> id,
      Value<String> saleId,
      Value<int> position,
      Value<String> productId,
      Value<String> productName,
      Value<String> productUnitId,
      Value<String?> unitKey,
      Value<String?> unitName,
      Value<int> factorMilli,
      Value<int> quantityMilli,
      Value<int?> listPriceSantim,
      Value<int> priceSantim,
      Value<String?> priceReason,
      Value<int> amountSantim,
      Value<int> discountSantim,
      Value<int> taxRateBp,
      Value<int> taxSantim,
      Value<int> totalSantim,
      Value<int> rowid,
    });

final class $$LocalSaleLinesTableReferences
    extends
        BaseReferences<_$AppDatabase, $LocalSaleLinesTable, LocalSaleLineRow> {
  $$LocalSaleLinesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $LocalSalesTable _saleIdTable(_$AppDatabase db) =>
      db.localSales.createAlias(
        $_aliasNameGenerator(db.localSaleLines.saleId, db.localSales.id),
      );

  $$LocalSalesTableProcessedTableManager get saleId {
    final $_column = $_itemColumn<String>('sale_id')!;

    final manager = $$LocalSalesTableTableManager(
      $_db,
      $_db.localSales,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_saleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LocalSaleLinesTableFilterComposer
    extends Composer<_$AppDatabase, $LocalSaleLinesTable> {
  $$LocalSaleLinesTableFilterComposer({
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

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productUnitId => $composableBuilder(
    column: $table.productUnitId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitKey => $composableBuilder(
    column: $table.unitKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitName => $composableBuilder(
    column: $table.unitName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get factorMilli => $composableBuilder(
    column: $table.factorMilli,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantityMilli => $composableBuilder(
    column: $table.quantityMilli,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get listPriceSantim => $composableBuilder(
    column: $table.listPriceSantim,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priceSantim => $composableBuilder(
    column: $table.priceSantim,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get priceReason => $composableBuilder(
    column: $table.priceReason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountSantim => $composableBuilder(
    column: $table.amountSantim,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get discountSantim => $composableBuilder(
    column: $table.discountSantim,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get taxRateBp => $composableBuilder(
    column: $table.taxRateBp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get taxSantim => $composableBuilder(
    column: $table.taxSantim,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalSantim => $composableBuilder(
    column: $table.totalSantim,
    builder: (column) => ColumnFilters(column),
  );

  $$LocalSalesTableFilterComposer get saleId {
    final $$LocalSalesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.saleId,
      referencedTable: $db.localSales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalSalesTableFilterComposer(
            $db: $db,
            $table: $db.localSales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LocalSaleLinesTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalSaleLinesTable> {
  $$LocalSaleLinesTableOrderingComposer({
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

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productUnitId => $composableBuilder(
    column: $table.productUnitId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitKey => $composableBuilder(
    column: $table.unitKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitName => $composableBuilder(
    column: $table.unitName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get factorMilli => $composableBuilder(
    column: $table.factorMilli,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantityMilli => $composableBuilder(
    column: $table.quantityMilli,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get listPriceSantim => $composableBuilder(
    column: $table.listPriceSantim,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priceSantim => $composableBuilder(
    column: $table.priceSantim,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priceReason => $composableBuilder(
    column: $table.priceReason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountSantim => $composableBuilder(
    column: $table.amountSantim,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get discountSantim => $composableBuilder(
    column: $table.discountSantim,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get taxRateBp => $composableBuilder(
    column: $table.taxRateBp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get taxSantim => $composableBuilder(
    column: $table.taxSantim,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalSantim => $composableBuilder(
    column: $table.totalSantim,
    builder: (column) => ColumnOrderings(column),
  );

  $$LocalSalesTableOrderingComposer get saleId {
    final $$LocalSalesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.saleId,
      referencedTable: $db.localSales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalSalesTableOrderingComposer(
            $db: $db,
            $table: $db.localSales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LocalSaleLinesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalSaleLinesTable> {
  $$LocalSaleLinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => column);

  GeneratedColumn<String> get productName => $composableBuilder(
    column: $table.productName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get productUnitId => $composableBuilder(
    column: $table.productUnitId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get unitKey =>
      $composableBuilder(column: $table.unitKey, builder: (column) => column);

  GeneratedColumn<String> get unitName =>
      $composableBuilder(column: $table.unitName, builder: (column) => column);

  GeneratedColumn<int> get factorMilli => $composableBuilder(
    column: $table.factorMilli,
    builder: (column) => column,
  );

  GeneratedColumn<int> get quantityMilli => $composableBuilder(
    column: $table.quantityMilli,
    builder: (column) => column,
  );

  GeneratedColumn<int> get listPriceSantim => $composableBuilder(
    column: $table.listPriceSantim,
    builder: (column) => column,
  );

  GeneratedColumn<int> get priceSantim => $composableBuilder(
    column: $table.priceSantim,
    builder: (column) => column,
  );

  GeneratedColumn<String> get priceReason => $composableBuilder(
    column: $table.priceReason,
    builder: (column) => column,
  );

  GeneratedColumn<int> get amountSantim => $composableBuilder(
    column: $table.amountSantim,
    builder: (column) => column,
  );

  GeneratedColumn<int> get discountSantim => $composableBuilder(
    column: $table.discountSantim,
    builder: (column) => column,
  );

  GeneratedColumn<int> get taxRateBp =>
      $composableBuilder(column: $table.taxRateBp, builder: (column) => column);

  GeneratedColumn<int> get taxSantim =>
      $composableBuilder(column: $table.taxSantim, builder: (column) => column);

  GeneratedColumn<int> get totalSantim => $composableBuilder(
    column: $table.totalSantim,
    builder: (column) => column,
  );

  $$LocalSalesTableAnnotationComposer get saleId {
    final $$LocalSalesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.saleId,
      referencedTable: $db.localSales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalSalesTableAnnotationComposer(
            $db: $db,
            $table: $db.localSales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LocalSaleLinesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalSaleLinesTable,
          LocalSaleLineRow,
          $$LocalSaleLinesTableFilterComposer,
          $$LocalSaleLinesTableOrderingComposer,
          $$LocalSaleLinesTableAnnotationComposer,
          $$LocalSaleLinesTableCreateCompanionBuilder,
          $$LocalSaleLinesTableUpdateCompanionBuilder,
          (LocalSaleLineRow, $$LocalSaleLinesTableReferences),
          LocalSaleLineRow,
          PrefetchHooks Function({bool saleId})
        > {
  $$LocalSaleLinesTableTableManager(
    _$AppDatabase db,
    $LocalSaleLinesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalSaleLinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalSaleLinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalSaleLinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> saleId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> productId = const Value.absent(),
                Value<String> productName = const Value.absent(),
                Value<String> productUnitId = const Value.absent(),
                Value<String?> unitKey = const Value.absent(),
                Value<String?> unitName = const Value.absent(),
                Value<int> factorMilli = const Value.absent(),
                Value<int> quantityMilli = const Value.absent(),
                Value<int?> listPriceSantim = const Value.absent(),
                Value<int> priceSantim = const Value.absent(),
                Value<String?> priceReason = const Value.absent(),
                Value<int> amountSantim = const Value.absent(),
                Value<int> discountSantim = const Value.absent(),
                Value<int> taxRateBp = const Value.absent(),
                Value<int> taxSantim = const Value.absent(),
                Value<int> totalSantim = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalSaleLinesCompanion(
                id: id,
                saleId: saleId,
                position: position,
                productId: productId,
                productName: productName,
                productUnitId: productUnitId,
                unitKey: unitKey,
                unitName: unitName,
                factorMilli: factorMilli,
                quantityMilli: quantityMilli,
                listPriceSantim: listPriceSantim,
                priceSantim: priceSantim,
                priceReason: priceReason,
                amountSantim: amountSantim,
                discountSantim: discountSantim,
                taxRateBp: taxRateBp,
                taxSantim: taxSantim,
                totalSantim: totalSantim,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String saleId,
                required int position,
                required String productId,
                required String productName,
                required String productUnitId,
                Value<String?> unitKey = const Value.absent(),
                Value<String?> unitName = const Value.absent(),
                required int factorMilli,
                required int quantityMilli,
                Value<int?> listPriceSantim = const Value.absent(),
                required int priceSantim,
                Value<String?> priceReason = const Value.absent(),
                required int amountSantim,
                required int discountSantim,
                required int taxRateBp,
                required int taxSantim,
                required int totalSantim,
                Value<int> rowid = const Value.absent(),
              }) => LocalSaleLinesCompanion.insert(
                id: id,
                saleId: saleId,
                position: position,
                productId: productId,
                productName: productName,
                productUnitId: productUnitId,
                unitKey: unitKey,
                unitName: unitName,
                factorMilli: factorMilli,
                quantityMilli: quantityMilli,
                listPriceSantim: listPriceSantim,
                priceSantim: priceSantim,
                priceReason: priceReason,
                amountSantim: amountSantim,
                discountSantim: discountSantim,
                taxRateBp: taxRateBp,
                taxSantim: taxSantim,
                totalSantim: totalSantim,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$LocalSaleLinesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({saleId = false}) {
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
                    if (saleId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.saleId,
                                referencedTable: $$LocalSaleLinesTableReferences
                                    ._saleIdTable(db),
                                referencedColumn:
                                    $$LocalSaleLinesTableReferences
                                        ._saleIdTable(db)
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

typedef $$LocalSaleLinesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalSaleLinesTable,
      LocalSaleLineRow,
      $$LocalSaleLinesTableFilterComposer,
      $$LocalSaleLinesTableOrderingComposer,
      $$LocalSaleLinesTableAnnotationComposer,
      $$LocalSaleLinesTableCreateCompanionBuilder,
      $$LocalSaleLinesTableUpdateCompanionBuilder,
      (LocalSaleLineRow, $$LocalSaleLinesTableReferences),
      LocalSaleLineRow,
      PrefetchHooks Function({bool saleId})
    >;
typedef $$LocalReturnsTableCreateCompanionBuilder =
    LocalReturnsCompanion Function({
      required String id,
      required String businessId,
      required String saleId,
      required String locationId,
      required String number,
      required String reason,
      required int taxSantim,
      required int totalSantim,
      required String actorUserId,
      Value<String?> actorName,
      required DateTime occurredAt,
      Value<String> status,
      Value<int> creditSantim,
      Value<int> rowid,
    });
typedef $$LocalReturnsTableUpdateCompanionBuilder =
    LocalReturnsCompanion Function({
      Value<String> id,
      Value<String> businessId,
      Value<String> saleId,
      Value<String> locationId,
      Value<String> number,
      Value<String> reason,
      Value<int> taxSantim,
      Value<int> totalSantim,
      Value<String> actorUserId,
      Value<String?> actorName,
      Value<DateTime> occurredAt,
      Value<String> status,
      Value<int> creditSantim,
      Value<int> rowid,
    });

final class $$LocalReturnsTableReferences
    extends BaseReferences<_$AppDatabase, $LocalReturnsTable, LocalReturnRow> {
  $$LocalReturnsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CachedBusinessesTable _businessIdTable(_$AppDatabase db) =>
      db.cachedBusinesses.createAlias(
        $_aliasNameGenerator(
          db.localReturns.businessId,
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

  static MultiTypedResultKey<$LocalReturnLinesTable, List<LocalReturnLineRow>>
  _localReturnLinesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.localReturnLines,
    aliasName: $_aliasNameGenerator(
      db.localReturns.id,
      db.localReturnLines.returnId,
    ),
  );

  $$LocalReturnLinesTableProcessedTableManager get localReturnLinesRefs {
    final manager = $$LocalReturnLinesTableTableManager(
      $_db,
      $_db.localReturnLines,
    ).filter((f) => f.returnId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _localReturnLinesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LocalPaymentsTable, List<LocalPaymentRow>>
  _localPaymentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.localPayments,
    aliasName: $_aliasNameGenerator(
      db.localReturns.id,
      db.localPayments.returnId,
    ),
  );

  $$LocalPaymentsTableProcessedTableManager get localPaymentsRefs {
    final manager = $$LocalPaymentsTableTableManager(
      $_db,
      $_db.localPayments,
    ).filter((f) => f.returnId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_localPaymentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$LocalReturnsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalReturnsTable> {
  $$LocalReturnsTableFilterComposer({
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

  ColumnFilters<String> get saleId => $composableBuilder(
    column: $table.saleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get taxSantim => $composableBuilder(
    column: $table.taxSantim,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalSantim => $composableBuilder(
    column: $table.totalSantim,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get actorUserId => $composableBuilder(
    column: $table.actorUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get actorName => $composableBuilder(
    column: $table.actorName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get creditSantim => $composableBuilder(
    column: $table.creditSantim,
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

  Expression<bool> localReturnLinesRefs(
    Expression<bool> Function($$LocalReturnLinesTableFilterComposer f) f,
  ) {
    final $$LocalReturnLinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.localReturnLines,
      getReferencedColumn: (t) => t.returnId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalReturnLinesTableFilterComposer(
            $db: $db,
            $table: $db.localReturnLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> localPaymentsRefs(
    Expression<bool> Function($$LocalPaymentsTableFilterComposer f) f,
  ) {
    final $$LocalPaymentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.localPayments,
      getReferencedColumn: (t) => t.returnId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalPaymentsTableFilterComposer(
            $db: $db,
            $table: $db.localPayments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LocalReturnsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalReturnsTable> {
  $$LocalReturnsTableOrderingComposer({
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

  ColumnOrderings<String> get saleId => $composableBuilder(
    column: $table.saleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get taxSantim => $composableBuilder(
    column: $table.taxSantim,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalSantim => $composableBuilder(
    column: $table.totalSantim,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actorUserId => $composableBuilder(
    column: $table.actorUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actorName => $composableBuilder(
    column: $table.actorName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get creditSantim => $composableBuilder(
    column: $table.creditSantim,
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

class $$LocalReturnsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalReturnsTable> {
  $$LocalReturnsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get saleId =>
      $composableBuilder(column: $table.saleId, builder: (column) => column);

  GeneratedColumn<String> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<int> get taxSantim =>
      $composableBuilder(column: $table.taxSantim, builder: (column) => column);

  GeneratedColumn<int> get totalSantim => $composableBuilder(
    column: $table.totalSantim,
    builder: (column) => column,
  );

  GeneratedColumn<String> get actorUserId => $composableBuilder(
    column: $table.actorUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get actorName =>
      $composableBuilder(column: $table.actorName, builder: (column) => column);

  GeneratedColumn<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get creditSantim => $composableBuilder(
    column: $table.creditSantim,
    builder: (column) => column,
  );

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

  Expression<T> localReturnLinesRefs<T extends Object>(
    Expression<T> Function($$LocalReturnLinesTableAnnotationComposer a) f,
  ) {
    final $$LocalReturnLinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.localReturnLines,
      getReferencedColumn: (t) => t.returnId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalReturnLinesTableAnnotationComposer(
            $db: $db,
            $table: $db.localReturnLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> localPaymentsRefs<T extends Object>(
    Expression<T> Function($$LocalPaymentsTableAnnotationComposer a) f,
  ) {
    final $$LocalPaymentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.localPayments,
      getReferencedColumn: (t) => t.returnId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalPaymentsTableAnnotationComposer(
            $db: $db,
            $table: $db.localPayments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LocalReturnsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalReturnsTable,
          LocalReturnRow,
          $$LocalReturnsTableFilterComposer,
          $$LocalReturnsTableOrderingComposer,
          $$LocalReturnsTableAnnotationComposer,
          $$LocalReturnsTableCreateCompanionBuilder,
          $$LocalReturnsTableUpdateCompanionBuilder,
          (LocalReturnRow, $$LocalReturnsTableReferences),
          LocalReturnRow,
          PrefetchHooks Function({
            bool businessId,
            bool localReturnLinesRefs,
            bool localPaymentsRefs,
          })
        > {
  $$LocalReturnsTableTableManager(_$AppDatabase db, $LocalReturnsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalReturnsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalReturnsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalReturnsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> businessId = const Value.absent(),
                Value<String> saleId = const Value.absent(),
                Value<String> locationId = const Value.absent(),
                Value<String> number = const Value.absent(),
                Value<String> reason = const Value.absent(),
                Value<int> taxSantim = const Value.absent(),
                Value<int> totalSantim = const Value.absent(),
                Value<String> actorUserId = const Value.absent(),
                Value<String?> actorName = const Value.absent(),
                Value<DateTime> occurredAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> creditSantim = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalReturnsCompanion(
                id: id,
                businessId: businessId,
                saleId: saleId,
                locationId: locationId,
                number: number,
                reason: reason,
                taxSantim: taxSantim,
                totalSantim: totalSantim,
                actorUserId: actorUserId,
                actorName: actorName,
                occurredAt: occurredAt,
                status: status,
                creditSantim: creditSantim,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String businessId,
                required String saleId,
                required String locationId,
                required String number,
                required String reason,
                required int taxSantim,
                required int totalSantim,
                required String actorUserId,
                Value<String?> actorName = const Value.absent(),
                required DateTime occurredAt,
                Value<String> status = const Value.absent(),
                Value<int> creditSantim = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalReturnsCompanion.insert(
                id: id,
                businessId: businessId,
                saleId: saleId,
                locationId: locationId,
                number: number,
                reason: reason,
                taxSantim: taxSantim,
                totalSantim: totalSantim,
                actorUserId: actorUserId,
                actorName: actorName,
                occurredAt: occurredAt,
                status: status,
                creditSantim: creditSantim,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$LocalReturnsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                businessId = false,
                localReturnLinesRefs = false,
                localPaymentsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (localReturnLinesRefs) db.localReturnLines,
                    if (localPaymentsRefs) db.localPayments,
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
                                        $$LocalReturnsTableReferences
                                            ._businessIdTable(db),
                                    referencedColumn:
                                        $$LocalReturnsTableReferences
                                            ._businessIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (localReturnLinesRefs)
                        await $_getPrefetchedData<
                          LocalReturnRow,
                          $LocalReturnsTable,
                          LocalReturnLineRow
                        >(
                          currentTable: table,
                          referencedTable: $$LocalReturnsTableReferences
                              ._localReturnLinesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LocalReturnsTableReferences(
                                db,
                                table,
                                p0,
                              ).localReturnLinesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.returnId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (localPaymentsRefs)
                        await $_getPrefetchedData<
                          LocalReturnRow,
                          $LocalReturnsTable,
                          LocalPaymentRow
                        >(
                          currentTable: table,
                          referencedTable: $$LocalReturnsTableReferences
                              ._localPaymentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LocalReturnsTableReferences(
                                db,
                                table,
                                p0,
                              ).localPaymentsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.returnId == item.id,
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

typedef $$LocalReturnsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalReturnsTable,
      LocalReturnRow,
      $$LocalReturnsTableFilterComposer,
      $$LocalReturnsTableOrderingComposer,
      $$LocalReturnsTableAnnotationComposer,
      $$LocalReturnsTableCreateCompanionBuilder,
      $$LocalReturnsTableUpdateCompanionBuilder,
      (LocalReturnRow, $$LocalReturnsTableReferences),
      LocalReturnRow,
      PrefetchHooks Function({
        bool businessId,
        bool localReturnLinesRefs,
        bool localPaymentsRefs,
      })
    >;
typedef $$LocalReturnLinesTableCreateCompanionBuilder =
    LocalReturnLinesCompanion Function({
      required String id,
      required String returnId,
      required String saleLineId,
      required int quantityMilli,
      required bool restock,
      required int taxSantim,
      required int totalSantim,
      Value<int> rowid,
    });
typedef $$LocalReturnLinesTableUpdateCompanionBuilder =
    LocalReturnLinesCompanion Function({
      Value<String> id,
      Value<String> returnId,
      Value<String> saleLineId,
      Value<int> quantityMilli,
      Value<bool> restock,
      Value<int> taxSantim,
      Value<int> totalSantim,
      Value<int> rowid,
    });

final class $$LocalReturnLinesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $LocalReturnLinesTable,
          LocalReturnLineRow
        > {
  $$LocalReturnLinesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $LocalReturnsTable _returnIdTable(_$AppDatabase db) =>
      db.localReturns.createAlias(
        $_aliasNameGenerator(db.localReturnLines.returnId, db.localReturns.id),
      );

  $$LocalReturnsTableProcessedTableManager get returnId {
    final $_column = $_itemColumn<String>('return_id')!;

    final manager = $$LocalReturnsTableTableManager(
      $_db,
      $_db.localReturns,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_returnIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LocalReturnLinesTableFilterComposer
    extends Composer<_$AppDatabase, $LocalReturnLinesTable> {
  $$LocalReturnLinesTableFilterComposer({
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

  ColumnFilters<String> get saleLineId => $composableBuilder(
    column: $table.saleLineId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantityMilli => $composableBuilder(
    column: $table.quantityMilli,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get restock => $composableBuilder(
    column: $table.restock,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get taxSantim => $composableBuilder(
    column: $table.taxSantim,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalSantim => $composableBuilder(
    column: $table.totalSantim,
    builder: (column) => ColumnFilters(column),
  );

  $$LocalReturnsTableFilterComposer get returnId {
    final $$LocalReturnsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.returnId,
      referencedTable: $db.localReturns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalReturnsTableFilterComposer(
            $db: $db,
            $table: $db.localReturns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LocalReturnLinesTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalReturnLinesTable> {
  $$LocalReturnLinesTableOrderingComposer({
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

  ColumnOrderings<String> get saleLineId => $composableBuilder(
    column: $table.saleLineId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantityMilli => $composableBuilder(
    column: $table.quantityMilli,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get restock => $composableBuilder(
    column: $table.restock,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get taxSantim => $composableBuilder(
    column: $table.taxSantim,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalSantim => $composableBuilder(
    column: $table.totalSantim,
    builder: (column) => ColumnOrderings(column),
  );

  $$LocalReturnsTableOrderingComposer get returnId {
    final $$LocalReturnsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.returnId,
      referencedTable: $db.localReturns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalReturnsTableOrderingComposer(
            $db: $db,
            $table: $db.localReturns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LocalReturnLinesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalReturnLinesTable> {
  $$LocalReturnLinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get saleLineId => $composableBuilder(
    column: $table.saleLineId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get quantityMilli => $composableBuilder(
    column: $table.quantityMilli,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get restock =>
      $composableBuilder(column: $table.restock, builder: (column) => column);

  GeneratedColumn<int> get taxSantim =>
      $composableBuilder(column: $table.taxSantim, builder: (column) => column);

  GeneratedColumn<int> get totalSantim => $composableBuilder(
    column: $table.totalSantim,
    builder: (column) => column,
  );

  $$LocalReturnsTableAnnotationComposer get returnId {
    final $$LocalReturnsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.returnId,
      referencedTable: $db.localReturns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalReturnsTableAnnotationComposer(
            $db: $db,
            $table: $db.localReturns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LocalReturnLinesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalReturnLinesTable,
          LocalReturnLineRow,
          $$LocalReturnLinesTableFilterComposer,
          $$LocalReturnLinesTableOrderingComposer,
          $$LocalReturnLinesTableAnnotationComposer,
          $$LocalReturnLinesTableCreateCompanionBuilder,
          $$LocalReturnLinesTableUpdateCompanionBuilder,
          (LocalReturnLineRow, $$LocalReturnLinesTableReferences),
          LocalReturnLineRow,
          PrefetchHooks Function({bool returnId})
        > {
  $$LocalReturnLinesTableTableManager(
    _$AppDatabase db,
    $LocalReturnLinesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalReturnLinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalReturnLinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalReturnLinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> returnId = const Value.absent(),
                Value<String> saleLineId = const Value.absent(),
                Value<int> quantityMilli = const Value.absent(),
                Value<bool> restock = const Value.absent(),
                Value<int> taxSantim = const Value.absent(),
                Value<int> totalSantim = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalReturnLinesCompanion(
                id: id,
                returnId: returnId,
                saleLineId: saleLineId,
                quantityMilli: quantityMilli,
                restock: restock,
                taxSantim: taxSantim,
                totalSantim: totalSantim,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String returnId,
                required String saleLineId,
                required int quantityMilli,
                required bool restock,
                required int taxSantim,
                required int totalSantim,
                Value<int> rowid = const Value.absent(),
              }) => LocalReturnLinesCompanion.insert(
                id: id,
                returnId: returnId,
                saleLineId: saleLineId,
                quantityMilli: quantityMilli,
                restock: restock,
                taxSantim: taxSantim,
                totalSantim: totalSantim,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$LocalReturnLinesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({returnId = false}) {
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
                    if (returnId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.returnId,
                                referencedTable:
                                    $$LocalReturnLinesTableReferences
                                        ._returnIdTable(db),
                                referencedColumn:
                                    $$LocalReturnLinesTableReferences
                                        ._returnIdTable(db)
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

typedef $$LocalReturnLinesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalReturnLinesTable,
      LocalReturnLineRow,
      $$LocalReturnLinesTableFilterComposer,
      $$LocalReturnLinesTableOrderingComposer,
      $$LocalReturnLinesTableAnnotationComposer,
      $$LocalReturnLinesTableCreateCompanionBuilder,
      $$LocalReturnLinesTableUpdateCompanionBuilder,
      (LocalReturnLineRow, $$LocalReturnLinesTableReferences),
      LocalReturnLineRow,
      PrefetchHooks Function({bool returnId})
    >;
typedef $$LocalCustomerPaymentsTableCreateCompanionBuilder =
    LocalCustomerPaymentsCompanion Function({
      required String id,
      required String businessId,
      required String customerId,
      required String customerName,
      required String locationId,
      required String number,
      required int totalSantim,
      required int owedAfterSantim,
      required String actorUserId,
      Value<String?> actorName,
      required DateTime occurredAt,
      Value<String> status,
      Value<int> rowid,
    });
typedef $$LocalCustomerPaymentsTableUpdateCompanionBuilder =
    LocalCustomerPaymentsCompanion Function({
      Value<String> id,
      Value<String> businessId,
      Value<String> customerId,
      Value<String> customerName,
      Value<String> locationId,
      Value<String> number,
      Value<int> totalSantim,
      Value<int> owedAfterSantim,
      Value<String> actorUserId,
      Value<String?> actorName,
      Value<DateTime> occurredAt,
      Value<String> status,
      Value<int> rowid,
    });

final class $$LocalCustomerPaymentsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $LocalCustomerPaymentsTable,
          LocalCustomerPaymentRow
        > {
  $$LocalCustomerPaymentsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CachedBusinessesTable _businessIdTable(_$AppDatabase db) =>
      db.cachedBusinesses.createAlias(
        $_aliasNameGenerator(
          db.localCustomerPayments.businessId,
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

  static MultiTypedResultKey<$LocalPaymentsTable, List<LocalPaymentRow>>
  _localPaymentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.localPayments,
    aliasName: $_aliasNameGenerator(
      db.localCustomerPayments.id,
      db.localPayments.customerPaymentId,
    ),
  );

  $$LocalPaymentsTableProcessedTableManager get localPaymentsRefs {
    final manager = $$LocalPaymentsTableTableManager($_db, $_db.localPayments)
        .filter(
          (f) => f.customerPaymentId.id.sqlEquals($_itemColumn<String>('id')!),
        );

    final cache = $_typedResult.readTableOrNull(_localPaymentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$LocalCustomerPaymentsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalCustomerPaymentsTable> {
  $$LocalCustomerPaymentsTableFilterComposer({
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

  ColumnFilters<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customerName => $composableBuilder(
    column: $table.customerName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalSantim => $composableBuilder(
    column: $table.totalSantim,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get owedAfterSantim => $composableBuilder(
    column: $table.owedAfterSantim,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get actorUserId => $composableBuilder(
    column: $table.actorUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get actorName => $composableBuilder(
    column: $table.actorName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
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

  Expression<bool> localPaymentsRefs(
    Expression<bool> Function($$LocalPaymentsTableFilterComposer f) f,
  ) {
    final $$LocalPaymentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.localPayments,
      getReferencedColumn: (t) => t.customerPaymentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalPaymentsTableFilterComposer(
            $db: $db,
            $table: $db.localPayments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LocalCustomerPaymentsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalCustomerPaymentsTable> {
  $$LocalCustomerPaymentsTableOrderingComposer({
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

  ColumnOrderings<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customerName => $composableBuilder(
    column: $table.customerName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalSantim => $composableBuilder(
    column: $table.totalSantim,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get owedAfterSantim => $composableBuilder(
    column: $table.owedAfterSantim,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actorUserId => $composableBuilder(
    column: $table.actorUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actorName => $composableBuilder(
    column: $table.actorName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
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

class $$LocalCustomerPaymentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalCustomerPaymentsTable> {
  $$LocalCustomerPaymentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get customerName => $composableBuilder(
    column: $table.customerName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<int> get totalSantim => $composableBuilder(
    column: $table.totalSantim,
    builder: (column) => column,
  );

  GeneratedColumn<int> get owedAfterSantim => $composableBuilder(
    column: $table.owedAfterSantim,
    builder: (column) => column,
  );

  GeneratedColumn<String> get actorUserId => $composableBuilder(
    column: $table.actorUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get actorName =>
      $composableBuilder(column: $table.actorName, builder: (column) => column);

  GeneratedColumn<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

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

  Expression<T> localPaymentsRefs<T extends Object>(
    Expression<T> Function($$LocalPaymentsTableAnnotationComposer a) f,
  ) {
    final $$LocalPaymentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.localPayments,
      getReferencedColumn: (t) => t.customerPaymentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalPaymentsTableAnnotationComposer(
            $db: $db,
            $table: $db.localPayments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LocalCustomerPaymentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalCustomerPaymentsTable,
          LocalCustomerPaymentRow,
          $$LocalCustomerPaymentsTableFilterComposer,
          $$LocalCustomerPaymentsTableOrderingComposer,
          $$LocalCustomerPaymentsTableAnnotationComposer,
          $$LocalCustomerPaymentsTableCreateCompanionBuilder,
          $$LocalCustomerPaymentsTableUpdateCompanionBuilder,
          (LocalCustomerPaymentRow, $$LocalCustomerPaymentsTableReferences),
          LocalCustomerPaymentRow,
          PrefetchHooks Function({bool businessId, bool localPaymentsRefs})
        > {
  $$LocalCustomerPaymentsTableTableManager(
    _$AppDatabase db,
    $LocalCustomerPaymentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalCustomerPaymentsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$LocalCustomerPaymentsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$LocalCustomerPaymentsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> businessId = const Value.absent(),
                Value<String> customerId = const Value.absent(),
                Value<String> customerName = const Value.absent(),
                Value<String> locationId = const Value.absent(),
                Value<String> number = const Value.absent(),
                Value<int> totalSantim = const Value.absent(),
                Value<int> owedAfterSantim = const Value.absent(),
                Value<String> actorUserId = const Value.absent(),
                Value<String?> actorName = const Value.absent(),
                Value<DateTime> occurredAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalCustomerPaymentsCompanion(
                id: id,
                businessId: businessId,
                customerId: customerId,
                customerName: customerName,
                locationId: locationId,
                number: number,
                totalSantim: totalSantim,
                owedAfterSantim: owedAfterSantim,
                actorUserId: actorUserId,
                actorName: actorName,
                occurredAt: occurredAt,
                status: status,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String businessId,
                required String customerId,
                required String customerName,
                required String locationId,
                required String number,
                required int totalSantim,
                required int owedAfterSantim,
                required String actorUserId,
                Value<String?> actorName = const Value.absent(),
                required DateTime occurredAt,
                Value<String> status = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalCustomerPaymentsCompanion.insert(
                id: id,
                businessId: businessId,
                customerId: customerId,
                customerName: customerName,
                locationId: locationId,
                number: number,
                totalSantim: totalSantim,
                owedAfterSantim: owedAfterSantim,
                actorUserId: actorUserId,
                actorName: actorName,
                occurredAt: occurredAt,
                status: status,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$LocalCustomerPaymentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({businessId = false, localPaymentsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (localPaymentsRefs) db.localPayments,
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
                                        $$LocalCustomerPaymentsTableReferences
                                            ._businessIdTable(db),
                                    referencedColumn:
                                        $$LocalCustomerPaymentsTableReferences
                                            ._businessIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (localPaymentsRefs)
                        await $_getPrefetchedData<
                          LocalCustomerPaymentRow,
                          $LocalCustomerPaymentsTable,
                          LocalPaymentRow
                        >(
                          currentTable: table,
                          referencedTable:
                              $$LocalCustomerPaymentsTableReferences
                                  ._localPaymentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LocalCustomerPaymentsTableReferences(
                                db,
                                table,
                                p0,
                              ).localPaymentsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.customerPaymentId == item.id,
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

typedef $$LocalCustomerPaymentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalCustomerPaymentsTable,
      LocalCustomerPaymentRow,
      $$LocalCustomerPaymentsTableFilterComposer,
      $$LocalCustomerPaymentsTableOrderingComposer,
      $$LocalCustomerPaymentsTableAnnotationComposer,
      $$LocalCustomerPaymentsTableCreateCompanionBuilder,
      $$LocalCustomerPaymentsTableUpdateCompanionBuilder,
      (LocalCustomerPaymentRow, $$LocalCustomerPaymentsTableReferences),
      LocalCustomerPaymentRow,
      PrefetchHooks Function({bool businessId, bool localPaymentsRefs})
    >;
typedef $$LocalPaymentsTableCreateCompanionBuilder =
    LocalPaymentsCompanion Function({
      required String id,
      Value<String?> saleId,
      Value<String?> returnId,
      required int position,
      required String method,
      required int amountSantim,
      Value<int?> tenderedSantim,
      Value<String?> reference,
      Value<String?> customerPaymentId,
      Value<int> rowid,
    });
typedef $$LocalPaymentsTableUpdateCompanionBuilder =
    LocalPaymentsCompanion Function({
      Value<String> id,
      Value<String?> saleId,
      Value<String?> returnId,
      Value<int> position,
      Value<String> method,
      Value<int> amountSantim,
      Value<int?> tenderedSantim,
      Value<String?> reference,
      Value<String?> customerPaymentId,
      Value<int> rowid,
    });

final class $$LocalPaymentsTableReferences
    extends
        BaseReferences<_$AppDatabase, $LocalPaymentsTable, LocalPaymentRow> {
  $$LocalPaymentsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $LocalSalesTable _saleIdTable(_$AppDatabase db) =>
      db.localSales.createAlias(
        $_aliasNameGenerator(db.localPayments.saleId, db.localSales.id),
      );

  $$LocalSalesTableProcessedTableManager? get saleId {
    final $_column = $_itemColumn<String>('sale_id');
    if ($_column == null) return null;
    final manager = $$LocalSalesTableTableManager(
      $_db,
      $_db.localSales,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_saleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $LocalReturnsTable _returnIdTable(_$AppDatabase db) =>
      db.localReturns.createAlias(
        $_aliasNameGenerator(db.localPayments.returnId, db.localReturns.id),
      );

  $$LocalReturnsTableProcessedTableManager? get returnId {
    final $_column = $_itemColumn<String>('return_id');
    if ($_column == null) return null;
    final manager = $$LocalReturnsTableTableManager(
      $_db,
      $_db.localReturns,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_returnIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $LocalCustomerPaymentsTable _customerPaymentIdTable(
    _$AppDatabase db,
  ) => db.localCustomerPayments.createAlias(
    $_aliasNameGenerator(
      db.localPayments.customerPaymentId,
      db.localCustomerPayments.id,
    ),
  );

  $$LocalCustomerPaymentsTableProcessedTableManager? get customerPaymentId {
    final $_column = $_itemColumn<String>('customer_payment_id');
    if ($_column == null) return null;
    final manager = $$LocalCustomerPaymentsTableTableManager(
      $_db,
      $_db.localCustomerPayments,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_customerPaymentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LocalPaymentsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalPaymentsTable> {
  $$LocalPaymentsTableFilterComposer({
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

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountSantim => $composableBuilder(
    column: $table.amountSantim,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tenderedSantim => $composableBuilder(
    column: $table.tenderedSantim,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnFilters(column),
  );

  $$LocalSalesTableFilterComposer get saleId {
    final $$LocalSalesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.saleId,
      referencedTable: $db.localSales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalSalesTableFilterComposer(
            $db: $db,
            $table: $db.localSales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LocalReturnsTableFilterComposer get returnId {
    final $$LocalReturnsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.returnId,
      referencedTable: $db.localReturns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalReturnsTableFilterComposer(
            $db: $db,
            $table: $db.localReturns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LocalCustomerPaymentsTableFilterComposer get customerPaymentId {
    final $$LocalCustomerPaymentsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.customerPaymentId,
          referencedTable: $db.localCustomerPayments,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$LocalCustomerPaymentsTableFilterComposer(
                $db: $db,
                $table: $db.localCustomerPayments,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$LocalPaymentsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalPaymentsTable> {
  $$LocalPaymentsTableOrderingComposer({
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

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountSantim => $composableBuilder(
    column: $table.amountSantim,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tenderedSantim => $composableBuilder(
    column: $table.tenderedSantim,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnOrderings(column),
  );

  $$LocalSalesTableOrderingComposer get saleId {
    final $$LocalSalesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.saleId,
      referencedTable: $db.localSales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalSalesTableOrderingComposer(
            $db: $db,
            $table: $db.localSales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LocalReturnsTableOrderingComposer get returnId {
    final $$LocalReturnsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.returnId,
      referencedTable: $db.localReturns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalReturnsTableOrderingComposer(
            $db: $db,
            $table: $db.localReturns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LocalCustomerPaymentsTableOrderingComposer get customerPaymentId {
    final $$LocalCustomerPaymentsTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.customerPaymentId,
          referencedTable: $db.localCustomerPayments,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$LocalCustomerPaymentsTableOrderingComposer(
                $db: $db,
                $table: $db.localCustomerPayments,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$LocalPaymentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalPaymentsTable> {
  $$LocalPaymentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => column);

  GeneratedColumn<int> get amountSantim => $composableBuilder(
    column: $table.amountSantim,
    builder: (column) => column,
  );

  GeneratedColumn<int> get tenderedSantim => $composableBuilder(
    column: $table.tenderedSantim,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reference =>
      $composableBuilder(column: $table.reference, builder: (column) => column);

  $$LocalSalesTableAnnotationComposer get saleId {
    final $$LocalSalesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.saleId,
      referencedTable: $db.localSales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalSalesTableAnnotationComposer(
            $db: $db,
            $table: $db.localSales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LocalReturnsTableAnnotationComposer get returnId {
    final $$LocalReturnsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.returnId,
      referencedTable: $db.localReturns,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LocalReturnsTableAnnotationComposer(
            $db: $db,
            $table: $db.localReturns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LocalCustomerPaymentsTableAnnotationComposer get customerPaymentId {
    final $$LocalCustomerPaymentsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.customerPaymentId,
          referencedTable: $db.localCustomerPayments,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$LocalCustomerPaymentsTableAnnotationComposer(
                $db: $db,
                $table: $db.localCustomerPayments,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$LocalPaymentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalPaymentsTable,
          LocalPaymentRow,
          $$LocalPaymentsTableFilterComposer,
          $$LocalPaymentsTableOrderingComposer,
          $$LocalPaymentsTableAnnotationComposer,
          $$LocalPaymentsTableCreateCompanionBuilder,
          $$LocalPaymentsTableUpdateCompanionBuilder,
          (LocalPaymentRow, $$LocalPaymentsTableReferences),
          LocalPaymentRow,
          PrefetchHooks Function({
            bool saleId,
            bool returnId,
            bool customerPaymentId,
          })
        > {
  $$LocalPaymentsTableTableManager(_$AppDatabase db, $LocalPaymentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalPaymentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalPaymentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalPaymentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> saleId = const Value.absent(),
                Value<String?> returnId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> method = const Value.absent(),
                Value<int> amountSantim = const Value.absent(),
                Value<int?> tenderedSantim = const Value.absent(),
                Value<String?> reference = const Value.absent(),
                Value<String?> customerPaymentId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalPaymentsCompanion(
                id: id,
                saleId: saleId,
                returnId: returnId,
                position: position,
                method: method,
                amountSantim: amountSantim,
                tenderedSantim: tenderedSantim,
                reference: reference,
                customerPaymentId: customerPaymentId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> saleId = const Value.absent(),
                Value<String?> returnId = const Value.absent(),
                required int position,
                required String method,
                required int amountSantim,
                Value<int?> tenderedSantim = const Value.absent(),
                Value<String?> reference = const Value.absent(),
                Value<String?> customerPaymentId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalPaymentsCompanion.insert(
                id: id,
                saleId: saleId,
                returnId: returnId,
                position: position,
                method: method,
                amountSantim: amountSantim,
                tenderedSantim: tenderedSantim,
                reference: reference,
                customerPaymentId: customerPaymentId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$LocalPaymentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({saleId = false, returnId = false, customerPaymentId = false}) {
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
                        if (saleId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.saleId,
                                    referencedTable:
                                        $$LocalPaymentsTableReferences
                                            ._saleIdTable(db),
                                    referencedColumn:
                                        $$LocalPaymentsTableReferences
                                            ._saleIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (returnId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.returnId,
                                    referencedTable:
                                        $$LocalPaymentsTableReferences
                                            ._returnIdTable(db),
                                    referencedColumn:
                                        $$LocalPaymentsTableReferences
                                            ._returnIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (customerPaymentId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.customerPaymentId,
                                    referencedTable:
                                        $$LocalPaymentsTableReferences
                                            ._customerPaymentIdTable(db),
                                    referencedColumn:
                                        $$LocalPaymentsTableReferences
                                            ._customerPaymentIdTable(db)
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

typedef $$LocalPaymentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalPaymentsTable,
      LocalPaymentRow,
      $$LocalPaymentsTableFilterComposer,
      $$LocalPaymentsTableOrderingComposer,
      $$LocalPaymentsTableAnnotationComposer,
      $$LocalPaymentsTableCreateCompanionBuilder,
      $$LocalPaymentsTableUpdateCompanionBuilder,
      (LocalPaymentRow, $$LocalPaymentsTableReferences),
      LocalPaymentRow,
      PrefetchHooks Function({
        bool saleId,
        bool returnId,
        bool customerPaymentId,
      })
    >;
typedef $$CachedCustomersTableCreateCompanionBuilder =
    CachedCustomersCompanion Function({
      required String id,
      required String businessId,
      required String name,
      required String nameNorm,
      Value<String?> phone,
      Value<String> phoneDigits,
      Value<String?> note,
      Value<int?> creditLimitSantim,
      Value<bool> archived,
      required int version,
      Value<bool> stale,
      Value<int> rowid,
    });
typedef $$CachedCustomersTableUpdateCompanionBuilder =
    CachedCustomersCompanion Function({
      Value<String> id,
      Value<String> businessId,
      Value<String> name,
      Value<String> nameNorm,
      Value<String?> phone,
      Value<String> phoneDigits,
      Value<String?> note,
      Value<int?> creditLimitSantim,
      Value<bool> archived,
      Value<int> version,
      Value<bool> stale,
      Value<int> rowid,
    });

final class $$CachedCustomersTableReferences
    extends BaseReferences<_$AppDatabase, $CachedCustomersTable, CustomerRow> {
  $$CachedCustomersTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CachedBusinessesTable _businessIdTable(_$AppDatabase db) =>
      db.cachedBusinesses.createAlias(
        $_aliasNameGenerator(
          db.cachedCustomers.businessId,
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

class $$CachedCustomersTableFilterComposer
    extends Composer<_$AppDatabase, $CachedCustomersTable> {
  $$CachedCustomersTableFilterComposer({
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

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phoneDigits => $composableBuilder(
    column: $table.phoneDigits,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get creditLimitSantim => $composableBuilder(
    column: $table.creditLimitSantim,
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

class $$CachedCustomersTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedCustomersTable> {
  $$CachedCustomersTableOrderingComposer({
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

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phoneDigits => $composableBuilder(
    column: $table.phoneDigits,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get creditLimitSantim => $composableBuilder(
    column: $table.creditLimitSantim,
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

class $$CachedCustomersTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedCustomersTable> {
  $$CachedCustomersTableAnnotationComposer({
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

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get phoneDigits => $composableBuilder(
    column: $table.phoneDigits,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get creditLimitSantim => $composableBuilder(
    column: $table.creditLimitSantim,
    builder: (column) => column,
  );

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

class $$CachedCustomersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedCustomersTable,
          CustomerRow,
          $$CachedCustomersTableFilterComposer,
          $$CachedCustomersTableOrderingComposer,
          $$CachedCustomersTableAnnotationComposer,
          $$CachedCustomersTableCreateCompanionBuilder,
          $$CachedCustomersTableUpdateCompanionBuilder,
          (CustomerRow, $$CachedCustomersTableReferences),
          CustomerRow,
          PrefetchHooks Function({bool businessId})
        > {
  $$CachedCustomersTableTableManager(
    _$AppDatabase db,
    $CachedCustomersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedCustomersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedCustomersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedCustomersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> businessId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> nameNorm = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String> phoneDigits = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int?> creditLimitSantim = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<bool> stale = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedCustomersCompanion(
                id: id,
                businessId: businessId,
                name: name,
                nameNorm: nameNorm,
                phone: phone,
                phoneDigits: phoneDigits,
                note: note,
                creditLimitSantim: creditLimitSantim,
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
                Value<String?> phone = const Value.absent(),
                Value<String> phoneDigits = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int?> creditLimitSantim = const Value.absent(),
                Value<bool> archived = const Value.absent(),
                required int version,
                Value<bool> stale = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedCustomersCompanion.insert(
                id: id,
                businessId: businessId,
                name: name,
                nameNorm: nameNorm,
                phone: phone,
                phoneDigits: phoneDigits,
                note: note,
                creditLimitSantim: creditLimitSantim,
                archived: archived,
                version: version,
                stale: stale,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$CachedCustomersTableReferences(db, table, e),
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
                                    $$CachedCustomersTableReferences
                                        ._businessIdTable(db),
                                referencedColumn:
                                    $$CachedCustomersTableReferences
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

typedef $$CachedCustomersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedCustomersTable,
      CustomerRow,
      $$CachedCustomersTableFilterComposer,
      $$CachedCustomersTableOrderingComposer,
      $$CachedCustomersTableAnnotationComposer,
      $$CachedCustomersTableCreateCompanionBuilder,
      $$CachedCustomersTableUpdateCompanionBuilder,
      (CustomerRow, $$CachedCustomersTableReferences),
      CustomerRow,
      PrefetchHooks Function({bool businessId})
    >;
typedef $$CachedCustomerBalancesTableCreateCompanionBuilder =
    CachedCustomerBalancesCompanion Function({
      required String customerId,
      required String businessId,
      required int balanceSantim,
      required int version,
      Value<DateTime?> lastPaidAt,
      Value<bool> stale,
      Value<int> rowid,
    });
typedef $$CachedCustomerBalancesTableUpdateCompanionBuilder =
    CachedCustomerBalancesCompanion Function({
      Value<String> customerId,
      Value<String> businessId,
      Value<int> balanceSantim,
      Value<int> version,
      Value<DateTime?> lastPaidAt,
      Value<bool> stale,
      Value<int> rowid,
    });

final class $$CachedCustomerBalancesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $CachedCustomerBalancesTable,
          CustomerBalanceRow
        > {
  $$CachedCustomerBalancesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CachedBusinessesTable _businessIdTable(_$AppDatabase db) =>
      db.cachedBusinesses.createAlias(
        $_aliasNameGenerator(
          db.cachedCustomerBalances.businessId,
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

class $$CachedCustomerBalancesTableFilterComposer
    extends Composer<_$AppDatabase, $CachedCustomerBalancesTable> {
  $$CachedCustomerBalancesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get balanceSantim => $composableBuilder(
    column: $table.balanceSantim,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastPaidAt => $composableBuilder(
    column: $table.lastPaidAt,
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

class $$CachedCustomerBalancesTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedCustomerBalancesTable> {
  $$CachedCustomerBalancesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get balanceSantim => $composableBuilder(
    column: $table.balanceSantim,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastPaidAt => $composableBuilder(
    column: $table.lastPaidAt,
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

class $$CachedCustomerBalancesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedCustomerBalancesTable> {
  $$CachedCustomerBalancesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get balanceSantim => $composableBuilder(
    column: $table.balanceSantim,
    builder: (column) => column,
  );

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<DateTime> get lastPaidAt => $composableBuilder(
    column: $table.lastPaidAt,
    builder: (column) => column,
  );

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

class $$CachedCustomerBalancesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedCustomerBalancesTable,
          CustomerBalanceRow,
          $$CachedCustomerBalancesTableFilterComposer,
          $$CachedCustomerBalancesTableOrderingComposer,
          $$CachedCustomerBalancesTableAnnotationComposer,
          $$CachedCustomerBalancesTableCreateCompanionBuilder,
          $$CachedCustomerBalancesTableUpdateCompanionBuilder,
          (CustomerBalanceRow, $$CachedCustomerBalancesTableReferences),
          CustomerBalanceRow,
          PrefetchHooks Function({bool businessId})
        > {
  $$CachedCustomerBalancesTableTableManager(
    _$AppDatabase db,
    $CachedCustomerBalancesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedCustomerBalancesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$CachedCustomerBalancesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CachedCustomerBalancesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> customerId = const Value.absent(),
                Value<String> businessId = const Value.absent(),
                Value<int> balanceSantim = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<DateTime?> lastPaidAt = const Value.absent(),
                Value<bool> stale = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedCustomerBalancesCompanion(
                customerId: customerId,
                businessId: businessId,
                balanceSantim: balanceSantim,
                version: version,
                lastPaidAt: lastPaidAt,
                stale: stale,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String customerId,
                required String businessId,
                required int balanceSantim,
                required int version,
                Value<DateTime?> lastPaidAt = const Value.absent(),
                Value<bool> stale = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedCustomerBalancesCompanion.insert(
                customerId: customerId,
                businessId: businessId,
                balanceSantim: balanceSantim,
                version: version,
                lastPaidAt: lastPaidAt,
                stale: stale,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$CachedCustomerBalancesTableReferences(db, table, e),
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
                                    $$CachedCustomerBalancesTableReferences
                                        ._businessIdTable(db),
                                referencedColumn:
                                    $$CachedCustomerBalancesTableReferences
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

typedef $$CachedCustomerBalancesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedCustomerBalancesTable,
      CustomerBalanceRow,
      $$CachedCustomerBalancesTableFilterComposer,
      $$CachedCustomerBalancesTableOrderingComposer,
      $$CachedCustomerBalancesTableAnnotationComposer,
      $$CachedCustomerBalancesTableCreateCompanionBuilder,
      $$CachedCustomerBalancesTableUpdateCompanionBuilder,
      (CustomerBalanceRow, $$CachedCustomerBalancesTableReferences),
      CustomerBalanceRow,
      PrefetchHooks Function({bool businessId})
    >;
typedef $$LocalCustomerEntriesTableCreateCompanionBuilder =
    LocalCustomerEntriesCompanion Function({
      required String id,
      required String businessId,
      required String customerId,
      required String locationId,
      required String kind,
      Value<String?> reason,
      required int amountSantim,
      Value<String?> number,
      Value<int?> totalSantim,
      Value<String?> note,
      required String actorUserId,
      Value<String?> actorName,
      required DateTime occurredAt,
      Value<String> status,
      Value<int?> balanceVersion,
      Value<int> rowid,
    });
typedef $$LocalCustomerEntriesTableUpdateCompanionBuilder =
    LocalCustomerEntriesCompanion Function({
      Value<String> id,
      Value<String> businessId,
      Value<String> customerId,
      Value<String> locationId,
      Value<String> kind,
      Value<String?> reason,
      Value<int> amountSantim,
      Value<String?> number,
      Value<int?> totalSantim,
      Value<String?> note,
      Value<String> actorUserId,
      Value<String?> actorName,
      Value<DateTime> occurredAt,
      Value<String> status,
      Value<int?> balanceVersion,
      Value<int> rowid,
    });

final class $$LocalCustomerEntriesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $LocalCustomerEntriesTable,
          CustomerEntryRow
        > {
  $$LocalCustomerEntriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CachedBusinessesTable _businessIdTable(_$AppDatabase db) =>
      db.cachedBusinesses.createAlias(
        $_aliasNameGenerator(
          db.localCustomerEntries.businessId,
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

class $$LocalCustomerEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $LocalCustomerEntriesTable> {
  $$LocalCustomerEntriesTableFilterComposer({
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

  ColumnFilters<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountSantim => $composableBuilder(
    column: $table.amountSantim,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalSantim => $composableBuilder(
    column: $table.totalSantim,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get actorUserId => $composableBuilder(
    column: $table.actorUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get actorName => $composableBuilder(
    column: $table.actorName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get balanceVersion => $composableBuilder(
    column: $table.balanceVersion,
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

class $$LocalCustomerEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalCustomerEntriesTable> {
  $$LocalCustomerEntriesTableOrderingComposer({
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

  ColumnOrderings<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountSantim => $composableBuilder(
    column: $table.amountSantim,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalSantim => $composableBuilder(
    column: $table.totalSantim,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actorUserId => $composableBuilder(
    column: $table.actorUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actorName => $composableBuilder(
    column: $table.actorName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get balanceVersion => $composableBuilder(
    column: $table.balanceVersion,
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

class $$LocalCustomerEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalCustomerEntriesTable> {
  $$LocalCustomerEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get customerId => $composableBuilder(
    column: $table.customerId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get locationId => $composableBuilder(
    column: $table.locationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<int> get amountSantim => $composableBuilder(
    column: $table.amountSantim,
    builder: (column) => column,
  );

  GeneratedColumn<String> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<int> get totalSantim => $composableBuilder(
    column: $table.totalSantim,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get actorUserId => $composableBuilder(
    column: $table.actorUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get actorName =>
      $composableBuilder(column: $table.actorName, builder: (column) => column);

  GeneratedColumn<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get balanceVersion => $composableBuilder(
    column: $table.balanceVersion,
    builder: (column) => column,
  );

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

class $$LocalCustomerEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalCustomerEntriesTable,
          CustomerEntryRow,
          $$LocalCustomerEntriesTableFilterComposer,
          $$LocalCustomerEntriesTableOrderingComposer,
          $$LocalCustomerEntriesTableAnnotationComposer,
          $$LocalCustomerEntriesTableCreateCompanionBuilder,
          $$LocalCustomerEntriesTableUpdateCompanionBuilder,
          (CustomerEntryRow, $$LocalCustomerEntriesTableReferences),
          CustomerEntryRow,
          PrefetchHooks Function({bool businessId})
        > {
  $$LocalCustomerEntriesTableTableManager(
    _$AppDatabase db,
    $LocalCustomerEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalCustomerEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalCustomerEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$LocalCustomerEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> businessId = const Value.absent(),
                Value<String> customerId = const Value.absent(),
                Value<String> locationId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<int> amountSantim = const Value.absent(),
                Value<String?> number = const Value.absent(),
                Value<int?> totalSantim = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String> actorUserId = const Value.absent(),
                Value<String?> actorName = const Value.absent(),
                Value<DateTime> occurredAt = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int?> balanceVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalCustomerEntriesCompanion(
                id: id,
                businessId: businessId,
                customerId: customerId,
                locationId: locationId,
                kind: kind,
                reason: reason,
                amountSantim: amountSantim,
                number: number,
                totalSantim: totalSantim,
                note: note,
                actorUserId: actorUserId,
                actorName: actorName,
                occurredAt: occurredAt,
                status: status,
                balanceVersion: balanceVersion,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String businessId,
                required String customerId,
                required String locationId,
                required String kind,
                Value<String?> reason = const Value.absent(),
                required int amountSantim,
                Value<String?> number = const Value.absent(),
                Value<int?> totalSantim = const Value.absent(),
                Value<String?> note = const Value.absent(),
                required String actorUserId,
                Value<String?> actorName = const Value.absent(),
                required DateTime occurredAt,
                Value<String> status = const Value.absent(),
                Value<int?> balanceVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalCustomerEntriesCompanion.insert(
                id: id,
                businessId: businessId,
                customerId: customerId,
                locationId: locationId,
                kind: kind,
                reason: reason,
                amountSantim: amountSantim,
                number: number,
                totalSantim: totalSantim,
                note: note,
                actorUserId: actorUserId,
                actorName: actorName,
                occurredAt: occurredAt,
                status: status,
                balanceVersion: balanceVersion,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$LocalCustomerEntriesTableReferences(db, table, e),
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
                                    $$LocalCustomerEntriesTableReferences
                                        ._businessIdTable(db),
                                referencedColumn:
                                    $$LocalCustomerEntriesTableReferences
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

typedef $$LocalCustomerEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalCustomerEntriesTable,
      CustomerEntryRow,
      $$LocalCustomerEntriesTableFilterComposer,
      $$LocalCustomerEntriesTableOrderingComposer,
      $$LocalCustomerEntriesTableAnnotationComposer,
      $$LocalCustomerEntriesTableCreateCompanionBuilder,
      $$LocalCustomerEntriesTableUpdateCompanionBuilder,
      (CustomerEntryRow, $$LocalCustomerEntriesTableReferences),
      CustomerEntryRow,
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
  $$CachedStockBalancesTableTableManager get cachedStockBalances =>
      $$CachedStockBalancesTableTableManager(_db, _db.cachedStockBalances);
  $$StockMovementsTableTableManager get stockMovements =>
      $$StockMovementsTableTableManager(_db, _db.stockMovements);
  $$CartsTableTableManager get carts =>
      $$CartsTableTableManager(_db, _db.carts);
  $$CartLinesTableTableManager get cartLines =>
      $$CartLinesTableTableManager(_db, _db.cartLines);
  $$SaleCountersTableTableManager get saleCounters =>
      $$SaleCountersTableTableManager(_db, _db.saleCounters);
  $$LocalSalesTableTableManager get localSales =>
      $$LocalSalesTableTableManager(_db, _db.localSales);
  $$LocalSaleLinesTableTableManager get localSaleLines =>
      $$LocalSaleLinesTableTableManager(_db, _db.localSaleLines);
  $$LocalReturnsTableTableManager get localReturns =>
      $$LocalReturnsTableTableManager(_db, _db.localReturns);
  $$LocalReturnLinesTableTableManager get localReturnLines =>
      $$LocalReturnLinesTableTableManager(_db, _db.localReturnLines);
  $$LocalCustomerPaymentsTableTableManager get localCustomerPayments =>
      $$LocalCustomerPaymentsTableTableManager(_db, _db.localCustomerPayments);
  $$LocalPaymentsTableTableManager get localPayments =>
      $$LocalPaymentsTableTableManager(_db, _db.localPayments);
  $$CachedCustomersTableTableManager get cachedCustomers =>
      $$CachedCustomersTableTableManager(_db, _db.cachedCustomers);
  $$CachedCustomerBalancesTableTableManager get cachedCustomerBalances =>
      $$CachedCustomerBalancesTableTableManager(
        _db,
        _db.cachedCustomerBalances,
      );
  $$LocalCustomerEntriesTableTableManager get localCustomerEntries =>
      $$LocalCustomerEntriesTableTableManager(_db, _db.localCustomerEntries);
}
