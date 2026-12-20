// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $VehiclesTable extends Vehicles
    with TableInfo<$VehiclesTable, VehicleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VehiclesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _plateMeta = const VerificationMeta('plate');
  @override
  late final GeneratedColumn<String> plate = GeneratedColumn<String>(
    'plate',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _plateKeyMeta = const VerificationMeta(
    'plateKey',
  );
  @override
  late final GeneratedColumn<String> plateKey = GeneratedColumn<String>(
    'plate_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _plateFormatMeta = const VerificationMeta(
    'plateFormat',
  );
  @override
  late final GeneratedColumn<String> plateFormat = GeneratedColumn<String>(
    'plate_format',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nicknameMeta = const VerificationMeta(
    'nickname',
  );
  @override
  late final GeneratedColumn<String> nickname = GeneratedColumn<String>(
    'nickname',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _makeMeta = const VerificationMeta('make');
  @override
  late final GeneratedColumn<String> make = GeneratedColumn<String>(
    'make',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _modelMeta = const VerificationMeta('model');
  @override
  late final GeneratedColumn<String> model = GeneratedColumn<String>(
    'model',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<String> version = GeneratedColumn<String>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _fuelMeta = const VerificationMeta('fuel');
  @override
  late final GeneratedColumn<String> fuel = GeneratedColumn<String>(
    'fuel',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _firstRegistrationMeta = const VerificationMeta(
    'firstRegistration',
  );
  @override
  late final GeneratedColumn<String> firstRegistration =
      GeneratedColumn<String>(
        'first_registration',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _vinMeta = const VerificationMeta('vin');
  @override
  late final GeneratedColumn<String> vin = GeneratedColumn<String>(
    'vin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _mileageMeta = const VerificationMeta(
    'mileage',
  );
  @override
  late final GeneratedColumn<int> mileage = GeneratedColumn<int>(
    'mileage',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _remindRoadworthinessMeta =
      const VerificationMeta('remindRoadworthiness');
  @override
  late final GeneratedColumn<bool> remindRoadworthiness = GeneratedColumn<bool>(
    'remind_roadworthiness',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("remind_roadworthiness" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _roadworthinessRuleMeta =
      const VerificationMeta('roadworthinessRule');
  @override
  late final GeneratedColumn<String> roadworthinessRule =
      GeneratedColumn<String>(
        'roadworthiness_rule',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    plate,
    plateKey,
    plateFormat,
    nickname,
    make,
    model,
    version,
    fuel,
    firstRegistration,
    vin,
    mileage,
    remindRoadworthiness,
    roadworthinessRule,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vehicles';
  @override
  VerificationContext validateIntegrity(
    Insertable<VehicleRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('plate')) {
      context.handle(
        _plateMeta,
        plate.isAcceptableOrUnknown(data['plate']!, _plateMeta),
      );
    } else if (isInserting) {
      context.missing(_plateMeta);
    }
    if (data.containsKey('plate_key')) {
      context.handle(
        _plateKeyMeta,
        plateKey.isAcceptableOrUnknown(data['plate_key']!, _plateKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_plateKeyMeta);
    }
    if (data.containsKey('plate_format')) {
      context.handle(
        _plateFormatMeta,
        plateFormat.isAcceptableOrUnknown(
          data['plate_format']!,
          _plateFormatMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_plateFormatMeta);
    }
    if (data.containsKey('nickname')) {
      context.handle(
        _nicknameMeta,
        nickname.isAcceptableOrUnknown(data['nickname']!, _nicknameMeta),
      );
    }
    if (data.containsKey('make')) {
      context.handle(
        _makeMeta,
        make.isAcceptableOrUnknown(data['make']!, _makeMeta),
      );
    }
    if (data.containsKey('model')) {
      context.handle(
        _modelMeta,
        model.isAcceptableOrUnknown(data['model']!, _modelMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('fuel')) {
      context.handle(
        _fuelMeta,
        fuel.isAcceptableOrUnknown(data['fuel']!, _fuelMeta),
      );
    }
    if (data.containsKey('first_registration')) {
      context.handle(
        _firstRegistrationMeta,
        firstRegistration.isAcceptableOrUnknown(
          data['first_registration']!,
          _firstRegistrationMeta,
        ),
      );
    }
    if (data.containsKey('vin')) {
      context.handle(
        _vinMeta,
        vin.isAcceptableOrUnknown(data['vin']!, _vinMeta),
      );
    }
    if (data.containsKey('mileage')) {
      context.handle(
        _mileageMeta,
        mileage.isAcceptableOrUnknown(data['mileage']!, _mileageMeta),
      );
    } else if (isInserting) {
      context.missing(_mileageMeta);
    }
    if (data.containsKey('remind_roadworthiness')) {
      context.handle(
        _remindRoadworthinessMeta,
        remindRoadworthiness.isAcceptableOrUnknown(
          data['remind_roadworthiness']!,
          _remindRoadworthinessMeta,
        ),
      );
    }
    if (data.containsKey('roadworthiness_rule')) {
      context.handle(
        _roadworthinessRuleMeta,
        roadworthinessRule.isAcceptableOrUnknown(
          data['roadworthiness_rule']!,
          _roadworthinessRuleMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VehicleRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VehicleRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      plate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plate'],
      )!,
      plateKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plate_key'],
      )!,
      plateFormat: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plate_format'],
      )!,
      nickname: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nickname'],
      )!,
      make: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}make'],
      )!,
      model: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}version'],
      )!,
      fuel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fuel'],
      ),
      firstRegistration: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}first_registration'],
      ),
      vin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vin'],
      )!,
      mileage: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}mileage'],
      )!,
      remindRoadworthiness: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}remind_roadworthiness'],
      )!,
      roadworthinessRule: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}roadworthiness_rule'],
      ),
    );
  }

  @override
  $VehiclesTable createAlias(String alias) {
    return $VehiclesTable(attachedDatabase, alias);
  }
}

class VehicleRow extends DataClass implements Insertable<VehicleRow> {
  final String id;

  /// As shown: `AB-123-CD`.
  final String plate;

  /// Without spaces or dashes: two cars cannot share it.
  final String plateKey;
  final String plateFormat;
  final String nickname;
  final String make;
  final String model;
  final String version;
  final String? fuel;
  final String? firstRegistration;
  final String vin;
  final int mileage;

  /// Spec 0018, R6; schema 4.
  final bool remindRoadworthiness;

  /// The roadworthiness rule chosen, by its key, or null when not chosen
  /// (spec 0020); schema 6.
  final String? roadworthinessRule;
  const VehicleRow({
    required this.id,
    required this.plate,
    required this.plateKey,
    required this.plateFormat,
    required this.nickname,
    required this.make,
    required this.model,
    required this.version,
    this.fuel,
    this.firstRegistration,
    required this.vin,
    required this.mileage,
    required this.remindRoadworthiness,
    this.roadworthinessRule,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['plate'] = Variable<String>(plate);
    map['plate_key'] = Variable<String>(plateKey);
    map['plate_format'] = Variable<String>(plateFormat);
    map['nickname'] = Variable<String>(nickname);
    map['make'] = Variable<String>(make);
    map['model'] = Variable<String>(model);
    map['version'] = Variable<String>(version);
    if (!nullToAbsent || fuel != null) {
      map['fuel'] = Variable<String>(fuel);
    }
    if (!nullToAbsent || firstRegistration != null) {
      map['first_registration'] = Variable<String>(firstRegistration);
    }
    map['vin'] = Variable<String>(vin);
    map['mileage'] = Variable<int>(mileage);
    map['remind_roadworthiness'] = Variable<bool>(remindRoadworthiness);
    if (!nullToAbsent || roadworthinessRule != null) {
      map['roadworthiness_rule'] = Variable<String>(roadworthinessRule);
    }
    return map;
  }

  VehiclesCompanion toCompanion(bool nullToAbsent) {
    return VehiclesCompanion(
      id: Value(id),
      plate: Value(plate),
      plateKey: Value(plateKey),
      plateFormat: Value(plateFormat),
      nickname: Value(nickname),
      make: Value(make),
      model: Value(model),
      version: Value(version),
      fuel: fuel == null && nullToAbsent ? const Value.absent() : Value(fuel),
      firstRegistration: firstRegistration == null && nullToAbsent
          ? const Value.absent()
          : Value(firstRegistration),
      vin: Value(vin),
      mileage: Value(mileage),
      remindRoadworthiness: Value(remindRoadworthiness),
      roadworthinessRule: roadworthinessRule == null && nullToAbsent
          ? const Value.absent()
          : Value(roadworthinessRule),
    );
  }

  factory VehicleRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VehicleRow(
      id: serializer.fromJson<String>(json['id']),
      plate: serializer.fromJson<String>(json['plate']),
      plateKey: serializer.fromJson<String>(json['plateKey']),
      plateFormat: serializer.fromJson<String>(json['plateFormat']),
      nickname: serializer.fromJson<String>(json['nickname']),
      make: serializer.fromJson<String>(json['make']),
      model: serializer.fromJson<String>(json['model']),
      version: serializer.fromJson<String>(json['version']),
      fuel: serializer.fromJson<String?>(json['fuel']),
      firstRegistration: serializer.fromJson<String?>(
        json['firstRegistration'],
      ),
      vin: serializer.fromJson<String>(json['vin']),
      mileage: serializer.fromJson<int>(json['mileage']),
      remindRoadworthiness: serializer.fromJson<bool>(
        json['remindRoadworthiness'],
      ),
      roadworthinessRule: serializer.fromJson<String?>(
        json['roadworthinessRule'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'plate': serializer.toJson<String>(plate),
      'plateKey': serializer.toJson<String>(plateKey),
      'plateFormat': serializer.toJson<String>(plateFormat),
      'nickname': serializer.toJson<String>(nickname),
      'make': serializer.toJson<String>(make),
      'model': serializer.toJson<String>(model),
      'version': serializer.toJson<String>(version),
      'fuel': serializer.toJson<String?>(fuel),
      'firstRegistration': serializer.toJson<String?>(firstRegistration),
      'vin': serializer.toJson<String>(vin),
      'mileage': serializer.toJson<int>(mileage),
      'remindRoadworthiness': serializer.toJson<bool>(remindRoadworthiness),
      'roadworthinessRule': serializer.toJson<String?>(roadworthinessRule),
    };
  }

  VehicleRow copyWith({
    String? id,
    String? plate,
    String? plateKey,
    String? plateFormat,
    String? nickname,
    String? make,
    String? model,
    String? version,
    Value<String?> fuel = const Value.absent(),
    Value<String?> firstRegistration = const Value.absent(),
    String? vin,
    int? mileage,
    bool? remindRoadworthiness,
    Value<String?> roadworthinessRule = const Value.absent(),
  }) => VehicleRow(
    id: id ?? this.id,
    plate: plate ?? this.plate,
    plateKey: plateKey ?? this.plateKey,
    plateFormat: plateFormat ?? this.plateFormat,
    nickname: nickname ?? this.nickname,
    make: make ?? this.make,
    model: model ?? this.model,
    version: version ?? this.version,
    fuel: fuel.present ? fuel.value : this.fuel,
    firstRegistration: firstRegistration.present
        ? firstRegistration.value
        : this.firstRegistration,
    vin: vin ?? this.vin,
    mileage: mileage ?? this.mileage,
    remindRoadworthiness: remindRoadworthiness ?? this.remindRoadworthiness,
    roadworthinessRule: roadworthinessRule.present
        ? roadworthinessRule.value
        : this.roadworthinessRule,
  );
  VehicleRow copyWithCompanion(VehiclesCompanion data) {
    return VehicleRow(
      id: data.id.present ? data.id.value : this.id,
      plate: data.plate.present ? data.plate.value : this.plate,
      plateKey: data.plateKey.present ? data.plateKey.value : this.plateKey,
      plateFormat: data.plateFormat.present
          ? data.plateFormat.value
          : this.plateFormat,
      nickname: data.nickname.present ? data.nickname.value : this.nickname,
      make: data.make.present ? data.make.value : this.make,
      model: data.model.present ? data.model.value : this.model,
      version: data.version.present ? data.version.value : this.version,
      fuel: data.fuel.present ? data.fuel.value : this.fuel,
      firstRegistration: data.firstRegistration.present
          ? data.firstRegistration.value
          : this.firstRegistration,
      vin: data.vin.present ? data.vin.value : this.vin,
      mileage: data.mileage.present ? data.mileage.value : this.mileage,
      remindRoadworthiness: data.remindRoadworthiness.present
          ? data.remindRoadworthiness.value
          : this.remindRoadworthiness,
      roadworthinessRule: data.roadworthinessRule.present
          ? data.roadworthinessRule.value
          : this.roadworthinessRule,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VehicleRow(')
          ..write('id: $id, ')
          ..write('plate: $plate, ')
          ..write('plateKey: $plateKey, ')
          ..write('plateFormat: $plateFormat, ')
          ..write('nickname: $nickname, ')
          ..write('make: $make, ')
          ..write('model: $model, ')
          ..write('version: $version, ')
          ..write('fuel: $fuel, ')
          ..write('firstRegistration: $firstRegistration, ')
          ..write('vin: $vin, ')
          ..write('mileage: $mileage, ')
          ..write('remindRoadworthiness: $remindRoadworthiness, ')
          ..write('roadworthinessRule: $roadworthinessRule')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    plate,
    plateKey,
    plateFormat,
    nickname,
    make,
    model,
    version,
    fuel,
    firstRegistration,
    vin,
    mileage,
    remindRoadworthiness,
    roadworthinessRule,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VehicleRow &&
          other.id == this.id &&
          other.plate == this.plate &&
          other.plateKey == this.plateKey &&
          other.plateFormat == this.plateFormat &&
          other.nickname == this.nickname &&
          other.make == this.make &&
          other.model == this.model &&
          other.version == this.version &&
          other.fuel == this.fuel &&
          other.firstRegistration == this.firstRegistration &&
          other.vin == this.vin &&
          other.mileage == this.mileage &&
          other.remindRoadworthiness == this.remindRoadworthiness &&
          other.roadworthinessRule == this.roadworthinessRule);
}

class VehiclesCompanion extends UpdateCompanion<VehicleRow> {
  final Value<String> id;
  final Value<String> plate;
  final Value<String> plateKey;
  final Value<String> plateFormat;
  final Value<String> nickname;
  final Value<String> make;
  final Value<String> model;
  final Value<String> version;
  final Value<String?> fuel;
  final Value<String?> firstRegistration;
  final Value<String> vin;
  final Value<int> mileage;
  final Value<bool> remindRoadworthiness;
  final Value<String?> roadworthinessRule;
  final Value<int> rowid;
  const VehiclesCompanion({
    this.id = const Value.absent(),
    this.plate = const Value.absent(),
    this.plateKey = const Value.absent(),
    this.plateFormat = const Value.absent(),
    this.nickname = const Value.absent(),
    this.make = const Value.absent(),
    this.model = const Value.absent(),
    this.version = const Value.absent(),
    this.fuel = const Value.absent(),
    this.firstRegistration = const Value.absent(),
    this.vin = const Value.absent(),
    this.mileage = const Value.absent(),
    this.remindRoadworthiness = const Value.absent(),
    this.roadworthinessRule = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VehiclesCompanion.insert({
    required String id,
    required String plate,
    required String plateKey,
    required String plateFormat,
    this.nickname = const Value.absent(),
    this.make = const Value.absent(),
    this.model = const Value.absent(),
    this.version = const Value.absent(),
    this.fuel = const Value.absent(),
    this.firstRegistration = const Value.absent(),
    this.vin = const Value.absent(),
    required int mileage,
    this.remindRoadworthiness = const Value.absent(),
    this.roadworthinessRule = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       plate = Value(plate),
       plateKey = Value(plateKey),
       plateFormat = Value(plateFormat),
       mileage = Value(mileage);
  static Insertable<VehicleRow> custom({
    Expression<String>? id,
    Expression<String>? plate,
    Expression<String>? plateKey,
    Expression<String>? plateFormat,
    Expression<String>? nickname,
    Expression<String>? make,
    Expression<String>? model,
    Expression<String>? version,
    Expression<String>? fuel,
    Expression<String>? firstRegistration,
    Expression<String>? vin,
    Expression<int>? mileage,
    Expression<bool>? remindRoadworthiness,
    Expression<String>? roadworthinessRule,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (plate != null) 'plate': plate,
      if (plateKey != null) 'plate_key': plateKey,
      if (plateFormat != null) 'plate_format': plateFormat,
      if (nickname != null) 'nickname': nickname,
      if (make != null) 'make': make,
      if (model != null) 'model': model,
      if (version != null) 'version': version,
      if (fuel != null) 'fuel': fuel,
      if (firstRegistration != null) 'first_registration': firstRegistration,
      if (vin != null) 'vin': vin,
      if (mileage != null) 'mileage': mileage,
      if (remindRoadworthiness != null)
        'remind_roadworthiness': remindRoadworthiness,
      if (roadworthinessRule != null) 'roadworthiness_rule': roadworthinessRule,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VehiclesCompanion copyWith({
    Value<String>? id,
    Value<String>? plate,
    Value<String>? plateKey,
    Value<String>? plateFormat,
    Value<String>? nickname,
    Value<String>? make,
    Value<String>? model,
    Value<String>? version,
    Value<String?>? fuel,
    Value<String?>? firstRegistration,
    Value<String>? vin,
    Value<int>? mileage,
    Value<bool>? remindRoadworthiness,
    Value<String?>? roadworthinessRule,
    Value<int>? rowid,
  }) {
    return VehiclesCompanion(
      id: id ?? this.id,
      plate: plate ?? this.plate,
      plateKey: plateKey ?? this.plateKey,
      plateFormat: plateFormat ?? this.plateFormat,
      nickname: nickname ?? this.nickname,
      make: make ?? this.make,
      model: model ?? this.model,
      version: version ?? this.version,
      fuel: fuel ?? this.fuel,
      firstRegistration: firstRegistration ?? this.firstRegistration,
      vin: vin ?? this.vin,
      mileage: mileage ?? this.mileage,
      remindRoadworthiness: remindRoadworthiness ?? this.remindRoadworthiness,
      roadworthinessRule: roadworthinessRule ?? this.roadworthinessRule,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (plate.present) {
      map['plate'] = Variable<String>(plate.value);
    }
    if (plateKey.present) {
      map['plate_key'] = Variable<String>(plateKey.value);
    }
    if (plateFormat.present) {
      map['plate_format'] = Variable<String>(plateFormat.value);
    }
    if (nickname.present) {
      map['nickname'] = Variable<String>(nickname.value);
    }
    if (make.present) {
      map['make'] = Variable<String>(make.value);
    }
    if (model.present) {
      map['model'] = Variable<String>(model.value);
    }
    if (version.present) {
      map['version'] = Variable<String>(version.value);
    }
    if (fuel.present) {
      map['fuel'] = Variable<String>(fuel.value);
    }
    if (firstRegistration.present) {
      map['first_registration'] = Variable<String>(firstRegistration.value);
    }
    if (vin.present) {
      map['vin'] = Variable<String>(vin.value);
    }
    if (mileage.present) {
      map['mileage'] = Variable<int>(mileage.value);
    }
    if (remindRoadworthiness.present) {
      map['remind_roadworthiness'] = Variable<bool>(remindRoadworthiness.value);
    }
    if (roadworthinessRule.present) {
      map['roadworthiness_rule'] = Variable<String>(roadworthinessRule.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VehiclesCompanion(')
          ..write('id: $id, ')
          ..write('plate: $plate, ')
          ..write('plateKey: $plateKey, ')
          ..write('plateFormat: $plateFormat, ')
          ..write('nickname: $nickname, ')
          ..write('make: $make, ')
          ..write('model: $model, ')
          ..write('version: $version, ')
          ..write('fuel: $fuel, ')
          ..write('firstRegistration: $firstRegistration, ')
          ..write('vin: $vin, ')
          ..write('mileage: $mileage, ')
          ..write('remindRoadworthiness: $remindRoadworthiness, ')
          ..write('roadworthinessRule: $roadworthinessRule, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MaintenanceEntriesTable extends MaintenanceEntries
    with TableInfo<$MaintenanceEntriesTable, MaintenanceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MaintenanceEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<String> vehicleId = GeneratedColumn<String>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES vehicles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mileageMeta = const VerificationMeta(
    'mileage',
  );
  @override
  late final GeneratedColumn<int> mileage = GeneratedColumn<int>(
    'mileage',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _costCentsMeta = const VerificationMeta(
    'costCents',
  );
  @override
  late final GeneratedColumn<int> costCents = GeneratedColumn<int>(
    'cost_cents',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _performerMeta = const VerificationMeta(
    'performer',
  );
  @override
  late final GeneratedColumn<String> performer = GeneratedColumn<String>(
    'performer',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _garageNameMeta = const VerificationMeta(
    'garageName',
  );
  @override
  late final GeneratedColumn<String> garageName = GeneratedColumn<String>(
    'garage_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _testResultMeta = const VerificationMeta(
    'testResult',
  );
  @override
  late final GeneratedColumn<String> testResult = GeneratedColumn<String>(
    'test_result',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _remindEveryMonthsMeta = const VerificationMeta(
    'remindEveryMonths',
  );
  @override
  late final GeneratedColumn<int> remindEveryMonths = GeneratedColumn<int>(
    'remind_every_months',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _remindEveryKmMeta = const VerificationMeta(
    'remindEveryKm',
  );
  @override
  late final GeneratedColumn<int> remindEveryKm = GeneratedColumn<int>(
    'remind_every_km',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    vehicleId,
    date,
    mileage,
    description,
    costCents,
    performer,
    garageName,
    notes,
    testResult,
    remindEveryMonths,
    remindEveryKm,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'maintenance_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<MaintenanceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('mileage')) {
      context.handle(
        _mileageMeta,
        mileage.isAcceptableOrUnknown(data['mileage']!, _mileageMeta),
      );
    } else if (isInserting) {
      context.missing(_mileageMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('cost_cents')) {
      context.handle(
        _costCentsMeta,
        costCents.isAcceptableOrUnknown(data['cost_cents']!, _costCentsMeta),
      );
    }
    if (data.containsKey('performer')) {
      context.handle(
        _performerMeta,
        performer.isAcceptableOrUnknown(data['performer']!, _performerMeta),
      );
    } else if (isInserting) {
      context.missing(_performerMeta);
    }
    if (data.containsKey('garage_name')) {
      context.handle(
        _garageNameMeta,
        garageName.isAcceptableOrUnknown(data['garage_name']!, _garageNameMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('test_result')) {
      context.handle(
        _testResultMeta,
        testResult.isAcceptableOrUnknown(data['test_result']!, _testResultMeta),
      );
    }
    if (data.containsKey('remind_every_months')) {
      context.handle(
        _remindEveryMonthsMeta,
        remindEveryMonths.isAcceptableOrUnknown(
          data['remind_every_months']!,
          _remindEveryMonthsMeta,
        ),
      );
    }
    if (data.containsKey('remind_every_km')) {
      context.handle(
        _remindEveryKmMeta,
        remindEveryKm.isAcceptableOrUnknown(
          data['remind_every_km']!,
          _remindEveryKmMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MaintenanceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MaintenanceRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      mileage: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}mileage'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      costCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cost_cents'],
      ),
      performer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}performer'],
      )!,
      garageName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}garage_name'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      testResult: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}test_result'],
      ),
      remindEveryMonths: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}remind_every_months'],
      ),
      remindEveryKm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}remind_every_km'],
      ),
    );
  }

  @override
  $MaintenanceEntriesTable createAlias(String alias) {
    return $MaintenanceEntriesTable(attachedDatabase, alias);
  }
}

class MaintenanceRow extends DataClass implements Insertable<MaintenanceRow> {
  final String id;
  final String vehicleId;
  final String date;
  final int mileage;
  final String description;
  final int? costCents;
  final String performer;
  final String garageName;
  final String notes;

  /// The result of a roadworthiness test, by its key; schema 2 (spec 0016).
  final String? testResult;

  /// The reminder of the next one (spec 0018, R1); schema 4. Both null:
  /// none.
  final int? remindEveryMonths;
  final int? remindEveryKm;
  const MaintenanceRow({
    required this.id,
    required this.vehicleId,
    required this.date,
    required this.mileage,
    required this.description,
    this.costCents,
    required this.performer,
    required this.garageName,
    required this.notes,
    this.testResult,
    this.remindEveryMonths,
    this.remindEveryKm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['vehicle_id'] = Variable<String>(vehicleId);
    map['date'] = Variable<String>(date);
    map['mileage'] = Variable<int>(mileage);
    map['description'] = Variable<String>(description);
    if (!nullToAbsent || costCents != null) {
      map['cost_cents'] = Variable<int>(costCents);
    }
    map['performer'] = Variable<String>(performer);
    map['garage_name'] = Variable<String>(garageName);
    map['notes'] = Variable<String>(notes);
    if (!nullToAbsent || testResult != null) {
      map['test_result'] = Variable<String>(testResult);
    }
    if (!nullToAbsent || remindEveryMonths != null) {
      map['remind_every_months'] = Variable<int>(remindEveryMonths);
    }
    if (!nullToAbsent || remindEveryKm != null) {
      map['remind_every_km'] = Variable<int>(remindEveryKm);
    }
    return map;
  }

  MaintenanceEntriesCompanion toCompanion(bool nullToAbsent) {
    return MaintenanceEntriesCompanion(
      id: Value(id),
      vehicleId: Value(vehicleId),
      date: Value(date),
      mileage: Value(mileage),
      description: Value(description),
      costCents: costCents == null && nullToAbsent
          ? const Value.absent()
          : Value(costCents),
      performer: Value(performer),
      garageName: Value(garageName),
      notes: Value(notes),
      testResult: testResult == null && nullToAbsent
          ? const Value.absent()
          : Value(testResult),
      remindEveryMonths: remindEveryMonths == null && nullToAbsent
          ? const Value.absent()
          : Value(remindEveryMonths),
      remindEveryKm: remindEveryKm == null && nullToAbsent
          ? const Value.absent()
          : Value(remindEveryKm),
    );
  }

  factory MaintenanceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MaintenanceRow(
      id: serializer.fromJson<String>(json['id']),
      vehicleId: serializer.fromJson<String>(json['vehicleId']),
      date: serializer.fromJson<String>(json['date']),
      mileage: serializer.fromJson<int>(json['mileage']),
      description: serializer.fromJson<String>(json['description']),
      costCents: serializer.fromJson<int?>(json['costCents']),
      performer: serializer.fromJson<String>(json['performer']),
      garageName: serializer.fromJson<String>(json['garageName']),
      notes: serializer.fromJson<String>(json['notes']),
      testResult: serializer.fromJson<String?>(json['testResult']),
      remindEveryMonths: serializer.fromJson<int?>(json['remindEveryMonths']),
      remindEveryKm: serializer.fromJson<int?>(json['remindEveryKm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'vehicleId': serializer.toJson<String>(vehicleId),
      'date': serializer.toJson<String>(date),
      'mileage': serializer.toJson<int>(mileage),
      'description': serializer.toJson<String>(description),
      'costCents': serializer.toJson<int?>(costCents),
      'performer': serializer.toJson<String>(performer),
      'garageName': serializer.toJson<String>(garageName),
      'notes': serializer.toJson<String>(notes),
      'testResult': serializer.toJson<String?>(testResult),
      'remindEveryMonths': serializer.toJson<int?>(remindEveryMonths),
      'remindEveryKm': serializer.toJson<int?>(remindEveryKm),
    };
  }

  MaintenanceRow copyWith({
    String? id,
    String? vehicleId,
    String? date,
    int? mileage,
    String? description,
    Value<int?> costCents = const Value.absent(),
    String? performer,
    String? garageName,
    String? notes,
    Value<String?> testResult = const Value.absent(),
    Value<int?> remindEveryMonths = const Value.absent(),
    Value<int?> remindEveryKm = const Value.absent(),
  }) => MaintenanceRow(
    id: id ?? this.id,
    vehicleId: vehicleId ?? this.vehicleId,
    date: date ?? this.date,
    mileage: mileage ?? this.mileage,
    description: description ?? this.description,
    costCents: costCents.present ? costCents.value : this.costCents,
    performer: performer ?? this.performer,
    garageName: garageName ?? this.garageName,
    notes: notes ?? this.notes,
    testResult: testResult.present ? testResult.value : this.testResult,
    remindEveryMonths: remindEveryMonths.present
        ? remindEveryMonths.value
        : this.remindEveryMonths,
    remindEveryKm: remindEveryKm.present
        ? remindEveryKm.value
        : this.remindEveryKm,
  );
  MaintenanceRow copyWithCompanion(MaintenanceEntriesCompanion data) {
    return MaintenanceRow(
      id: data.id.present ? data.id.value : this.id,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      date: data.date.present ? data.date.value : this.date,
      mileage: data.mileage.present ? data.mileage.value : this.mileage,
      description: data.description.present
          ? data.description.value
          : this.description,
      costCents: data.costCents.present ? data.costCents.value : this.costCents,
      performer: data.performer.present ? data.performer.value : this.performer,
      garageName: data.garageName.present
          ? data.garageName.value
          : this.garageName,
      notes: data.notes.present ? data.notes.value : this.notes,
      testResult: data.testResult.present
          ? data.testResult.value
          : this.testResult,
      remindEveryMonths: data.remindEveryMonths.present
          ? data.remindEveryMonths.value
          : this.remindEveryMonths,
      remindEveryKm: data.remindEveryKm.present
          ? data.remindEveryKm.value
          : this.remindEveryKm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MaintenanceRow(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('date: $date, ')
          ..write('mileage: $mileage, ')
          ..write('description: $description, ')
          ..write('costCents: $costCents, ')
          ..write('performer: $performer, ')
          ..write('garageName: $garageName, ')
          ..write('notes: $notes, ')
          ..write('testResult: $testResult, ')
          ..write('remindEveryMonths: $remindEveryMonths, ')
          ..write('remindEveryKm: $remindEveryKm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    vehicleId,
    date,
    mileage,
    description,
    costCents,
    performer,
    garageName,
    notes,
    testResult,
    remindEveryMonths,
    remindEveryKm,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MaintenanceRow &&
          other.id == this.id &&
          other.vehicleId == this.vehicleId &&
          other.date == this.date &&
          other.mileage == this.mileage &&
          other.description == this.description &&
          other.costCents == this.costCents &&
          other.performer == this.performer &&
          other.garageName == this.garageName &&
          other.notes == this.notes &&
          other.testResult == this.testResult &&
          other.remindEveryMonths == this.remindEveryMonths &&
          other.remindEveryKm == this.remindEveryKm);
}

class MaintenanceEntriesCompanion extends UpdateCompanion<MaintenanceRow> {
  final Value<String> id;
  final Value<String> vehicleId;
  final Value<String> date;
  final Value<int> mileage;
  final Value<String> description;
  final Value<int?> costCents;
  final Value<String> performer;
  final Value<String> garageName;
  final Value<String> notes;
  final Value<String?> testResult;
  final Value<int?> remindEveryMonths;
  final Value<int?> remindEveryKm;
  final Value<int> rowid;
  const MaintenanceEntriesCompanion({
    this.id = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.date = const Value.absent(),
    this.mileage = const Value.absent(),
    this.description = const Value.absent(),
    this.costCents = const Value.absent(),
    this.performer = const Value.absent(),
    this.garageName = const Value.absent(),
    this.notes = const Value.absent(),
    this.testResult = const Value.absent(),
    this.remindEveryMonths = const Value.absent(),
    this.remindEveryKm = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MaintenanceEntriesCompanion.insert({
    required String id,
    required String vehicleId,
    required String date,
    required int mileage,
    this.description = const Value.absent(),
    this.costCents = const Value.absent(),
    required String performer,
    this.garageName = const Value.absent(),
    this.notes = const Value.absent(),
    this.testResult = const Value.absent(),
    this.remindEveryMonths = const Value.absent(),
    this.remindEveryKm = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       vehicleId = Value(vehicleId),
       date = Value(date),
       mileage = Value(mileage),
       performer = Value(performer);
  static Insertable<MaintenanceRow> custom({
    Expression<String>? id,
    Expression<String>? vehicleId,
    Expression<String>? date,
    Expression<int>? mileage,
    Expression<String>? description,
    Expression<int>? costCents,
    Expression<String>? performer,
    Expression<String>? garageName,
    Expression<String>? notes,
    Expression<String>? testResult,
    Expression<int>? remindEveryMonths,
    Expression<int>? remindEveryKm,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (date != null) 'date': date,
      if (mileage != null) 'mileage': mileage,
      if (description != null) 'description': description,
      if (costCents != null) 'cost_cents': costCents,
      if (performer != null) 'performer': performer,
      if (garageName != null) 'garage_name': garageName,
      if (notes != null) 'notes': notes,
      if (testResult != null) 'test_result': testResult,
      if (remindEveryMonths != null) 'remind_every_months': remindEveryMonths,
      if (remindEveryKm != null) 'remind_every_km': remindEveryKm,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MaintenanceEntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? vehicleId,
    Value<String>? date,
    Value<int>? mileage,
    Value<String>? description,
    Value<int?>? costCents,
    Value<String>? performer,
    Value<String>? garageName,
    Value<String>? notes,
    Value<String?>? testResult,
    Value<int?>? remindEveryMonths,
    Value<int?>? remindEveryKm,
    Value<int>? rowid,
  }) {
    return MaintenanceEntriesCompanion(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      date: date ?? this.date,
      mileage: mileage ?? this.mileage,
      description: description ?? this.description,
      costCents: costCents ?? this.costCents,
      performer: performer ?? this.performer,
      garageName: garageName ?? this.garageName,
      notes: notes ?? this.notes,
      testResult: testResult ?? this.testResult,
      remindEveryMonths: remindEveryMonths ?? this.remindEveryMonths,
      remindEveryKm: remindEveryKm ?? this.remindEveryKm,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<String>(vehicleId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (mileage.present) {
      map['mileage'] = Variable<int>(mileage.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (costCents.present) {
      map['cost_cents'] = Variable<int>(costCents.value);
    }
    if (performer.present) {
      map['performer'] = Variable<String>(performer.value);
    }
    if (garageName.present) {
      map['garage_name'] = Variable<String>(garageName.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (testResult.present) {
      map['test_result'] = Variable<String>(testResult.value);
    }
    if (remindEveryMonths.present) {
      map['remind_every_months'] = Variable<int>(remindEveryMonths.value);
    }
    if (remindEveryKm.present) {
      map['remind_every_km'] = Variable<int>(remindEveryKm.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MaintenanceEntriesCompanion(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('date: $date, ')
          ..write('mileage: $mileage, ')
          ..write('description: $description, ')
          ..write('costCents: $costCents, ')
          ..write('performer: $performer, ')
          ..write('garageName: $garageName, ')
          ..write('notes: $notes, ')
          ..write('testResult: $testResult, ')
          ..write('remindEveryMonths: $remindEveryMonths, ')
          ..write('remindEveryKm: $remindEveryKm, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MaintenanceOperationsTable extends MaintenanceOperations
    with TableInfo<$MaintenanceOperationsTable, OperationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MaintenanceOperationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _entryIdMeta = const VerificationMeta(
    'entryId',
  );
  @override
  late final GeneratedColumn<String> entryId = GeneratedColumn<String>(
    'entry_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES maintenance_entries (id) ON DELETE CASCADE',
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
  static const VerificationMeta _itemMeta = const VerificationMeta('item');
  @override
  late final GeneratedColumn<String> item = GeneratedColumn<String>(
    'item',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [entryId, position, item];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'maintenance_operations';
  @override
  VerificationContext validateIntegrity(
    Insertable<OperationRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('entry_id')) {
      context.handle(
        _entryIdMeta,
        entryId.isAcceptableOrUnknown(data['entry_id']!, _entryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entryIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('item')) {
      context.handle(
        _itemMeta,
        item.isAcceptableOrUnknown(data['item']!, _itemMeta),
      );
    } else if (isInserting) {
      context.missing(_itemMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {entryId, position};
  @override
  OperationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OperationRow(
      entryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      item: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item'],
      )!,
    );
  }

  @override
  $MaintenanceOperationsTable createAlias(String alias) {
    return $MaintenanceOperationsTable(attachedDatabase, alias);
  }
}

class OperationRow extends DataClass implements Insertable<OperationRow> {
  final String entryId;
  final int position;
  final String item;
  const OperationRow({
    required this.entryId,
    required this.position,
    required this.item,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['entry_id'] = Variable<String>(entryId);
    map['position'] = Variable<int>(position);
    map['item'] = Variable<String>(item);
    return map;
  }

  MaintenanceOperationsCompanion toCompanion(bool nullToAbsent) {
    return MaintenanceOperationsCompanion(
      entryId: Value(entryId),
      position: Value(position),
      item: Value(item),
    );
  }

  factory OperationRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OperationRow(
      entryId: serializer.fromJson<String>(json['entryId']),
      position: serializer.fromJson<int>(json['position']),
      item: serializer.fromJson<String>(json['item']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'entryId': serializer.toJson<String>(entryId),
      'position': serializer.toJson<int>(position),
      'item': serializer.toJson<String>(item),
    };
  }

  OperationRow copyWith({String? entryId, int? position, String? item}) =>
      OperationRow(
        entryId: entryId ?? this.entryId,
        position: position ?? this.position,
        item: item ?? this.item,
      );
  OperationRow copyWithCompanion(MaintenanceOperationsCompanion data) {
    return OperationRow(
      entryId: data.entryId.present ? data.entryId.value : this.entryId,
      position: data.position.present ? data.position.value : this.position,
      item: data.item.present ? data.item.value : this.item,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OperationRow(')
          ..write('entryId: $entryId, ')
          ..write('position: $position, ')
          ..write('item: $item')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(entryId, position, item);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OperationRow &&
          other.entryId == this.entryId &&
          other.position == this.position &&
          other.item == this.item);
}

class MaintenanceOperationsCompanion extends UpdateCompanion<OperationRow> {
  final Value<String> entryId;
  final Value<int> position;
  final Value<String> item;
  final Value<int> rowid;
  const MaintenanceOperationsCompanion({
    this.entryId = const Value.absent(),
    this.position = const Value.absent(),
    this.item = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MaintenanceOperationsCompanion.insert({
    required String entryId,
    required int position,
    required String item,
    this.rowid = const Value.absent(),
  }) : entryId = Value(entryId),
       position = Value(position),
       item = Value(item);
  static Insertable<OperationRow> custom({
    Expression<String>? entryId,
    Expression<int>? position,
    Expression<String>? item,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (entryId != null) 'entry_id': entryId,
      if (position != null) 'position': position,
      if (item != null) 'item': item,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MaintenanceOperationsCompanion copyWith({
    Value<String>? entryId,
    Value<int>? position,
    Value<String>? item,
    Value<int>? rowid,
  }) {
    return MaintenanceOperationsCompanion(
      entryId: entryId ?? this.entryId,
      position: position ?? this.position,
      item: item ?? this.item,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (entryId.present) {
      map['entry_id'] = Variable<String>(entryId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (item.present) {
      map['item'] = Variable<String>(item.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MaintenanceOperationsCompanion(')
          ..write('entryId: $entryId, ')
          ..write('position: $position, ')
          ..write('item: $item, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MaintenanceJobsTable extends MaintenanceJobs
    with TableInfo<$MaintenanceJobsTable, JobRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MaintenanceJobsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _entryIdMeta = const VerificationMeta(
    'entryId',
  );
  @override
  late final GeneratedColumn<String> entryId = GeneratedColumn<String>(
    'entry_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES maintenance_entries (id) ON DELETE CASCADE',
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
  static const VerificationMeta _operationMeta = const VerificationMeta(
    'operation',
  );
  @override
  late final GeneratedColumn<String> operation = GeneratedColumn<String>(
    'operation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jobMeta = const VerificationMeta('job');
  @override
  late final GeneratedColumn<String> job = GeneratedColumn<String>(
    'job',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _otherTextMeta = const VerificationMeta(
    'otherText',
  );
  @override
  late final GeneratedColumn<String> otherText = GeneratedColumn<String>(
    'other_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _remindEveryMonthsMeta = const VerificationMeta(
    'remindEveryMonths',
  );
  @override
  late final GeneratedColumn<int> remindEveryMonths = GeneratedColumn<int>(
    'remind_every_months',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _remindEveryKmMeta = const VerificationMeta(
    'remindEveryKm',
  );
  @override
  late final GeneratedColumn<int> remindEveryKm = GeneratedColumn<int>(
    'remind_every_km',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    entryId,
    position,
    operation,
    job,
    otherText,
    remindEveryMonths,
    remindEveryKm,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'maintenance_jobs';
  @override
  VerificationContext validateIntegrity(
    Insertable<JobRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('entry_id')) {
      context.handle(
        _entryIdMeta,
        entryId.isAcceptableOrUnknown(data['entry_id']!, _entryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entryIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('operation')) {
      context.handle(
        _operationMeta,
        operation.isAcceptableOrUnknown(data['operation']!, _operationMeta),
      );
    } else if (isInserting) {
      context.missing(_operationMeta);
    }
    if (data.containsKey('job')) {
      context.handle(
        _jobMeta,
        job.isAcceptableOrUnknown(data['job']!, _jobMeta),
      );
    } else if (isInserting) {
      context.missing(_jobMeta);
    }
    if (data.containsKey('other_text')) {
      context.handle(
        _otherTextMeta,
        otherText.isAcceptableOrUnknown(data['other_text']!, _otherTextMeta),
      );
    }
    if (data.containsKey('remind_every_months')) {
      context.handle(
        _remindEveryMonthsMeta,
        remindEveryMonths.isAcceptableOrUnknown(
          data['remind_every_months']!,
          _remindEveryMonthsMeta,
        ),
      );
    }
    if (data.containsKey('remind_every_km')) {
      context.handle(
        _remindEveryKmMeta,
        remindEveryKm.isAcceptableOrUnknown(
          data['remind_every_km']!,
          _remindEveryKmMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {entryId, position};
  @override
  JobRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return JobRow(
      entryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      operation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation'],
      )!,
      job: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}job'],
      )!,
      otherText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}other_text'],
      )!,
      remindEveryMonths: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}remind_every_months'],
      ),
      remindEveryKm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}remind_every_km'],
      ),
    );
  }

  @override
  $MaintenanceJobsTable createAlias(String alias) {
    return $MaintenanceJobsTable(attachedDatabase, alias);
  }
}

class JobRow extends DataClass implements Insertable<JobRow> {
  final String entryId;

  /// The order chosen.
  final int position;

  /// The operation's key.
  final String operation;

  /// The job's key, or `other`.
  final String job;

  /// The text of Other; empty for a job.
  final String otherText;

  /// The job's reminder (R6). Both null: none.
  final int? remindEveryMonths;
  final int? remindEveryKm;
  const JobRow({
    required this.entryId,
    required this.position,
    required this.operation,
    required this.job,
    required this.otherText,
    this.remindEveryMonths,
    this.remindEveryKm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['entry_id'] = Variable<String>(entryId);
    map['position'] = Variable<int>(position);
    map['operation'] = Variable<String>(operation);
    map['job'] = Variable<String>(job);
    map['other_text'] = Variable<String>(otherText);
    if (!nullToAbsent || remindEveryMonths != null) {
      map['remind_every_months'] = Variable<int>(remindEveryMonths);
    }
    if (!nullToAbsent || remindEveryKm != null) {
      map['remind_every_km'] = Variable<int>(remindEveryKm);
    }
    return map;
  }

  MaintenanceJobsCompanion toCompanion(bool nullToAbsent) {
    return MaintenanceJobsCompanion(
      entryId: Value(entryId),
      position: Value(position),
      operation: Value(operation),
      job: Value(job),
      otherText: Value(otherText),
      remindEveryMonths: remindEveryMonths == null && nullToAbsent
          ? const Value.absent()
          : Value(remindEveryMonths),
      remindEveryKm: remindEveryKm == null && nullToAbsent
          ? const Value.absent()
          : Value(remindEveryKm),
    );
  }

  factory JobRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return JobRow(
      entryId: serializer.fromJson<String>(json['entryId']),
      position: serializer.fromJson<int>(json['position']),
      operation: serializer.fromJson<String>(json['operation']),
      job: serializer.fromJson<String>(json['job']),
      otherText: serializer.fromJson<String>(json['otherText']),
      remindEveryMonths: serializer.fromJson<int?>(json['remindEveryMonths']),
      remindEveryKm: serializer.fromJson<int?>(json['remindEveryKm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'entryId': serializer.toJson<String>(entryId),
      'position': serializer.toJson<int>(position),
      'operation': serializer.toJson<String>(operation),
      'job': serializer.toJson<String>(job),
      'otherText': serializer.toJson<String>(otherText),
      'remindEveryMonths': serializer.toJson<int?>(remindEveryMonths),
      'remindEveryKm': serializer.toJson<int?>(remindEveryKm),
    };
  }

  JobRow copyWith({
    String? entryId,
    int? position,
    String? operation,
    String? job,
    String? otherText,
    Value<int?> remindEveryMonths = const Value.absent(),
    Value<int?> remindEveryKm = const Value.absent(),
  }) => JobRow(
    entryId: entryId ?? this.entryId,
    position: position ?? this.position,
    operation: operation ?? this.operation,
    job: job ?? this.job,
    otherText: otherText ?? this.otherText,
    remindEveryMonths: remindEveryMonths.present
        ? remindEveryMonths.value
        : this.remindEveryMonths,
    remindEveryKm: remindEveryKm.present
        ? remindEveryKm.value
        : this.remindEveryKm,
  );
  JobRow copyWithCompanion(MaintenanceJobsCompanion data) {
    return JobRow(
      entryId: data.entryId.present ? data.entryId.value : this.entryId,
      position: data.position.present ? data.position.value : this.position,
      operation: data.operation.present ? data.operation.value : this.operation,
      job: data.job.present ? data.job.value : this.job,
      otherText: data.otherText.present ? data.otherText.value : this.otherText,
      remindEveryMonths: data.remindEveryMonths.present
          ? data.remindEveryMonths.value
          : this.remindEveryMonths,
      remindEveryKm: data.remindEveryKm.present
          ? data.remindEveryKm.value
          : this.remindEveryKm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('JobRow(')
          ..write('entryId: $entryId, ')
          ..write('position: $position, ')
          ..write('operation: $operation, ')
          ..write('job: $job, ')
          ..write('otherText: $otherText, ')
          ..write('remindEveryMonths: $remindEveryMonths, ')
          ..write('remindEveryKm: $remindEveryKm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    entryId,
    position,
    operation,
    job,
    otherText,
    remindEveryMonths,
    remindEveryKm,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is JobRow &&
          other.entryId == this.entryId &&
          other.position == this.position &&
          other.operation == this.operation &&
          other.job == this.job &&
          other.otherText == this.otherText &&
          other.remindEveryMonths == this.remindEveryMonths &&
          other.remindEveryKm == this.remindEveryKm);
}

class MaintenanceJobsCompanion extends UpdateCompanion<JobRow> {
  final Value<String> entryId;
  final Value<int> position;
  final Value<String> operation;
  final Value<String> job;
  final Value<String> otherText;
  final Value<int?> remindEveryMonths;
  final Value<int?> remindEveryKm;
  final Value<int> rowid;
  const MaintenanceJobsCompanion({
    this.entryId = const Value.absent(),
    this.position = const Value.absent(),
    this.operation = const Value.absent(),
    this.job = const Value.absent(),
    this.otherText = const Value.absent(),
    this.remindEveryMonths = const Value.absent(),
    this.remindEveryKm = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MaintenanceJobsCompanion.insert({
    required String entryId,
    required int position,
    required String operation,
    required String job,
    this.otherText = const Value.absent(),
    this.remindEveryMonths = const Value.absent(),
    this.remindEveryKm = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : entryId = Value(entryId),
       position = Value(position),
       operation = Value(operation),
       job = Value(job);
  static Insertable<JobRow> custom({
    Expression<String>? entryId,
    Expression<int>? position,
    Expression<String>? operation,
    Expression<String>? job,
    Expression<String>? otherText,
    Expression<int>? remindEveryMonths,
    Expression<int>? remindEveryKm,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (entryId != null) 'entry_id': entryId,
      if (position != null) 'position': position,
      if (operation != null) 'operation': operation,
      if (job != null) 'job': job,
      if (otherText != null) 'other_text': otherText,
      if (remindEveryMonths != null) 'remind_every_months': remindEveryMonths,
      if (remindEveryKm != null) 'remind_every_km': remindEveryKm,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MaintenanceJobsCompanion copyWith({
    Value<String>? entryId,
    Value<int>? position,
    Value<String>? operation,
    Value<String>? job,
    Value<String>? otherText,
    Value<int?>? remindEveryMonths,
    Value<int?>? remindEveryKm,
    Value<int>? rowid,
  }) {
    return MaintenanceJobsCompanion(
      entryId: entryId ?? this.entryId,
      position: position ?? this.position,
      operation: operation ?? this.operation,
      job: job ?? this.job,
      otherText: otherText ?? this.otherText,
      remindEveryMonths: remindEveryMonths ?? this.remindEveryMonths,
      remindEveryKm: remindEveryKm ?? this.remindEveryKm,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (entryId.present) {
      map['entry_id'] = Variable<String>(entryId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (operation.present) {
      map['operation'] = Variable<String>(operation.value);
    }
    if (job.present) {
      map['job'] = Variable<String>(job.value);
    }
    if (otherText.present) {
      map['other_text'] = Variable<String>(otherText.value);
    }
    if (remindEveryMonths.present) {
      map['remind_every_months'] = Variable<int>(remindEveryMonths.value);
    }
    if (remindEveryKm.present) {
      map['remind_every_km'] = Variable<int>(remindEveryKm.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MaintenanceJobsCompanion(')
          ..write('entryId: $entryId, ')
          ..write('position: $position, ')
          ..write('operation: $operation, ')
          ..write('job: $job, ')
          ..write('otherText: $otherText, ')
          ..write('remindEveryMonths: $remindEveryMonths, ')
          ..write('remindEveryKm: $remindEveryKm, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PartReferencesTable extends PartReferences
    with TableInfo<$PartReferencesTable, PartRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PartReferencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<String> vehicleId = GeneratedColumn<String>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES vehicles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _brandMeta = const VerificationMeta('brand');
  @override
  late final GeneratedColumn<String> brand = GeneratedColumn<String>(
    'brand',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _tyreSizeMeta = const VerificationMeta(
    'tyreSize',
  );
  @override
  late final GeneratedColumn<String> tyreSize = GeneratedColumn<String>(
    'tyre_size',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _loadSpeedMeta = const VerificationMeta(
    'loadSpeed',
  );
  @override
  late final GeneratedColumn<String> loadSpeed = GeneratedColumn<String>(
    'load_speed',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _modelMeta = const VerificationMeta('model');
  @override
  late final GeneratedColumn<String> model = GeneratedColumn<String>(
    'model',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _seasonMeta = const VerificationMeta('season');
  @override
  late final GeneratedColumn<String> season = GeneratedColumn<String>(
    'season',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _productMeta = const VerificationMeta(
    'product',
  );
  @override
  late final GeneratedColumn<String> product = GeneratedColumn<String>(
    'product',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _viscosityMeta = const VerificationMeta(
    'viscosity',
  );
  @override
  late final GeneratedColumn<String> viscosity = GeneratedColumn<String>(
    'viscosity',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _oilStandardMeta = const VerificationMeta(
    'oilStandard',
  );
  @override
  late final GeneratedColumn<String> oilStandard = GeneratedColumn<String>(
    'oil_standard',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bulbTypeMeta = const VerificationMeta(
    'bulbType',
  );
  @override
  late final GeneratedColumn<String> bulbType = GeneratedColumn<String>(
    'bulb_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lengthMmMeta = const VerificationMeta(
    'lengthMm',
  );
  @override
  late final GeneratedColumn<int> lengthMm = GeneratedColumn<int>(
    'length_mm',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _secondLengthMmMeta = const VerificationMeta(
    'secondLengthMm',
  );
  @override
  late final GeneratedColumn<int> secondLengthMm = GeneratedColumn<int>(
    'second_length_mm',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _capacityAhMeta = const VerificationMeta(
    'capacityAh',
  );
  @override
  late final GeneratedColumn<int> capacityAh = GeneratedColumn<int>(
    'capacity_ah',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _coldCrankingAMeta = const VerificationMeta(
    'coldCrankingA',
  );
  @override
  late final GeneratedColumn<int> coldCrankingA = GeneratedColumn<int>(
    'cold_cranking_a',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    vehicleId,
    type,
    brand,
    reference,
    notes,
    tyreSize,
    loadSpeed,
    model,
    season,
    product,
    viscosity,
    oilStandard,
    bulbType,
    lengthMm,
    secondLengthMm,
    capacityAh,
    coldCrankingA,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'part_references';
  @override
  VerificationContext validateIntegrity(
    Insertable<PartRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('brand')) {
      context.handle(
        _brandMeta,
        brand.isAcceptableOrUnknown(data['brand']!, _brandMeta),
      );
    }
    if (data.containsKey('reference')) {
      context.handle(
        _referenceMeta,
        reference.isAcceptableOrUnknown(data['reference']!, _referenceMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('tyre_size')) {
      context.handle(
        _tyreSizeMeta,
        tyreSize.isAcceptableOrUnknown(data['tyre_size']!, _tyreSizeMeta),
      );
    }
    if (data.containsKey('load_speed')) {
      context.handle(
        _loadSpeedMeta,
        loadSpeed.isAcceptableOrUnknown(data['load_speed']!, _loadSpeedMeta),
      );
    }
    if (data.containsKey('model')) {
      context.handle(
        _modelMeta,
        model.isAcceptableOrUnknown(data['model']!, _modelMeta),
      );
    }
    if (data.containsKey('season')) {
      context.handle(
        _seasonMeta,
        season.isAcceptableOrUnknown(data['season']!, _seasonMeta),
      );
    }
    if (data.containsKey('product')) {
      context.handle(
        _productMeta,
        product.isAcceptableOrUnknown(data['product']!, _productMeta),
      );
    }
    if (data.containsKey('viscosity')) {
      context.handle(
        _viscosityMeta,
        viscosity.isAcceptableOrUnknown(data['viscosity']!, _viscosityMeta),
      );
    }
    if (data.containsKey('oil_standard')) {
      context.handle(
        _oilStandardMeta,
        oilStandard.isAcceptableOrUnknown(
          data['oil_standard']!,
          _oilStandardMeta,
        ),
      );
    }
    if (data.containsKey('bulb_type')) {
      context.handle(
        _bulbTypeMeta,
        bulbType.isAcceptableOrUnknown(data['bulb_type']!, _bulbTypeMeta),
      );
    }
    if (data.containsKey('length_mm')) {
      context.handle(
        _lengthMmMeta,
        lengthMm.isAcceptableOrUnknown(data['length_mm']!, _lengthMmMeta),
      );
    }
    if (data.containsKey('second_length_mm')) {
      context.handle(
        _secondLengthMmMeta,
        secondLengthMm.isAcceptableOrUnknown(
          data['second_length_mm']!,
          _secondLengthMmMeta,
        ),
      );
    }
    if (data.containsKey('capacity_ah')) {
      context.handle(
        _capacityAhMeta,
        capacityAh.isAcceptableOrUnknown(data['capacity_ah']!, _capacityAhMeta),
      );
    }
    if (data.containsKey('cold_cranking_a')) {
      context.handle(
        _coldCrankingAMeta,
        coldCrankingA.isAcceptableOrUnknown(
          data['cold_cranking_a']!,
          _coldCrankingAMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PartRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PartRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      brand: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}brand'],
      )!,
      reference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      tyreSize: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tyre_size'],
      ),
      loadSpeed: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}load_speed'],
      ),
      model: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model'],
      ),
      season: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}season'],
      ),
      product: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product'],
      ),
      viscosity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}viscosity'],
      ),
      oilStandard: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}oil_standard'],
      ),
      bulbType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bulb_type'],
      ),
      lengthMm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}length_mm'],
      ),
      secondLengthMm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}second_length_mm'],
      ),
      capacityAh: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}capacity_ah'],
      ),
      coldCrankingA: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cold_cranking_a'],
      ),
    );
  }

  @override
  $PartReferencesTable createAlias(String alias) {
    return $PartReferencesTable(attachedDatabase, alias);
  }
}

class PartRow extends DataClass implements Insertable<PartRow> {
  final String id;
  final String vehicleId;
  final String type;
  final String brand;

  /// Optional since schema 8: a tyre has none (spec 0025, R2).
  final String? reference;
  final String notes;
  final String? tyreSize;
  final String? loadSpeed;
  final String? model;

  /// `summer`, `winter` or `all_season`.
  final String? season;
  final String? product;
  final String? viscosity;
  final String? oilStandard;
  final String? bulbType;

  /// In mm.
  final int? lengthMm;
  final int? secondLengthMm;

  /// In Ah.
  final int? capacityAh;

  /// In A.
  final int? coldCrankingA;
  const PartRow({
    required this.id,
    required this.vehicleId,
    required this.type,
    required this.brand,
    this.reference,
    required this.notes,
    this.tyreSize,
    this.loadSpeed,
    this.model,
    this.season,
    this.product,
    this.viscosity,
    this.oilStandard,
    this.bulbType,
    this.lengthMm,
    this.secondLengthMm,
    this.capacityAh,
    this.coldCrankingA,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['vehicle_id'] = Variable<String>(vehicleId);
    map['type'] = Variable<String>(type);
    map['brand'] = Variable<String>(brand);
    if (!nullToAbsent || reference != null) {
      map['reference'] = Variable<String>(reference);
    }
    map['notes'] = Variable<String>(notes);
    if (!nullToAbsent || tyreSize != null) {
      map['tyre_size'] = Variable<String>(tyreSize);
    }
    if (!nullToAbsent || loadSpeed != null) {
      map['load_speed'] = Variable<String>(loadSpeed);
    }
    if (!nullToAbsent || model != null) {
      map['model'] = Variable<String>(model);
    }
    if (!nullToAbsent || season != null) {
      map['season'] = Variable<String>(season);
    }
    if (!nullToAbsent || product != null) {
      map['product'] = Variable<String>(product);
    }
    if (!nullToAbsent || viscosity != null) {
      map['viscosity'] = Variable<String>(viscosity);
    }
    if (!nullToAbsent || oilStandard != null) {
      map['oil_standard'] = Variable<String>(oilStandard);
    }
    if (!nullToAbsent || bulbType != null) {
      map['bulb_type'] = Variable<String>(bulbType);
    }
    if (!nullToAbsent || lengthMm != null) {
      map['length_mm'] = Variable<int>(lengthMm);
    }
    if (!nullToAbsent || secondLengthMm != null) {
      map['second_length_mm'] = Variable<int>(secondLengthMm);
    }
    if (!nullToAbsent || capacityAh != null) {
      map['capacity_ah'] = Variable<int>(capacityAh);
    }
    if (!nullToAbsent || coldCrankingA != null) {
      map['cold_cranking_a'] = Variable<int>(coldCrankingA);
    }
    return map;
  }

  PartReferencesCompanion toCompanion(bool nullToAbsent) {
    return PartReferencesCompanion(
      id: Value(id),
      vehicleId: Value(vehicleId),
      type: Value(type),
      brand: Value(brand),
      reference: reference == null && nullToAbsent
          ? const Value.absent()
          : Value(reference),
      notes: Value(notes),
      tyreSize: tyreSize == null && nullToAbsent
          ? const Value.absent()
          : Value(tyreSize),
      loadSpeed: loadSpeed == null && nullToAbsent
          ? const Value.absent()
          : Value(loadSpeed),
      model: model == null && nullToAbsent
          ? const Value.absent()
          : Value(model),
      season: season == null && nullToAbsent
          ? const Value.absent()
          : Value(season),
      product: product == null && nullToAbsent
          ? const Value.absent()
          : Value(product),
      viscosity: viscosity == null && nullToAbsent
          ? const Value.absent()
          : Value(viscosity),
      oilStandard: oilStandard == null && nullToAbsent
          ? const Value.absent()
          : Value(oilStandard),
      bulbType: bulbType == null && nullToAbsent
          ? const Value.absent()
          : Value(bulbType),
      lengthMm: lengthMm == null && nullToAbsent
          ? const Value.absent()
          : Value(lengthMm),
      secondLengthMm: secondLengthMm == null && nullToAbsent
          ? const Value.absent()
          : Value(secondLengthMm),
      capacityAh: capacityAh == null && nullToAbsent
          ? const Value.absent()
          : Value(capacityAh),
      coldCrankingA: coldCrankingA == null && nullToAbsent
          ? const Value.absent()
          : Value(coldCrankingA),
    );
  }

  factory PartRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PartRow(
      id: serializer.fromJson<String>(json['id']),
      vehicleId: serializer.fromJson<String>(json['vehicleId']),
      type: serializer.fromJson<String>(json['type']),
      brand: serializer.fromJson<String>(json['brand']),
      reference: serializer.fromJson<String?>(json['reference']),
      notes: serializer.fromJson<String>(json['notes']),
      tyreSize: serializer.fromJson<String?>(json['tyreSize']),
      loadSpeed: serializer.fromJson<String?>(json['loadSpeed']),
      model: serializer.fromJson<String?>(json['model']),
      season: serializer.fromJson<String?>(json['season']),
      product: serializer.fromJson<String?>(json['product']),
      viscosity: serializer.fromJson<String?>(json['viscosity']),
      oilStandard: serializer.fromJson<String?>(json['oilStandard']),
      bulbType: serializer.fromJson<String?>(json['bulbType']),
      lengthMm: serializer.fromJson<int?>(json['lengthMm']),
      secondLengthMm: serializer.fromJson<int?>(json['secondLengthMm']),
      capacityAh: serializer.fromJson<int?>(json['capacityAh']),
      coldCrankingA: serializer.fromJson<int?>(json['coldCrankingA']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'vehicleId': serializer.toJson<String>(vehicleId),
      'type': serializer.toJson<String>(type),
      'brand': serializer.toJson<String>(brand),
      'reference': serializer.toJson<String?>(reference),
      'notes': serializer.toJson<String>(notes),
      'tyreSize': serializer.toJson<String?>(tyreSize),
      'loadSpeed': serializer.toJson<String?>(loadSpeed),
      'model': serializer.toJson<String?>(model),
      'season': serializer.toJson<String?>(season),
      'product': serializer.toJson<String?>(product),
      'viscosity': serializer.toJson<String?>(viscosity),
      'oilStandard': serializer.toJson<String?>(oilStandard),
      'bulbType': serializer.toJson<String?>(bulbType),
      'lengthMm': serializer.toJson<int?>(lengthMm),
      'secondLengthMm': serializer.toJson<int?>(secondLengthMm),
      'capacityAh': serializer.toJson<int?>(capacityAh),
      'coldCrankingA': serializer.toJson<int?>(coldCrankingA),
    };
  }

  PartRow copyWith({
    String? id,
    String? vehicleId,
    String? type,
    String? brand,
    Value<String?> reference = const Value.absent(),
    String? notes,
    Value<String?> tyreSize = const Value.absent(),
    Value<String?> loadSpeed = const Value.absent(),
    Value<String?> model = const Value.absent(),
    Value<String?> season = const Value.absent(),
    Value<String?> product = const Value.absent(),
    Value<String?> viscosity = const Value.absent(),
    Value<String?> oilStandard = const Value.absent(),
    Value<String?> bulbType = const Value.absent(),
    Value<int?> lengthMm = const Value.absent(),
    Value<int?> secondLengthMm = const Value.absent(),
    Value<int?> capacityAh = const Value.absent(),
    Value<int?> coldCrankingA = const Value.absent(),
  }) => PartRow(
    id: id ?? this.id,
    vehicleId: vehicleId ?? this.vehicleId,
    type: type ?? this.type,
    brand: brand ?? this.brand,
    reference: reference.present ? reference.value : this.reference,
    notes: notes ?? this.notes,
    tyreSize: tyreSize.present ? tyreSize.value : this.tyreSize,
    loadSpeed: loadSpeed.present ? loadSpeed.value : this.loadSpeed,
    model: model.present ? model.value : this.model,
    season: season.present ? season.value : this.season,
    product: product.present ? product.value : this.product,
    viscosity: viscosity.present ? viscosity.value : this.viscosity,
    oilStandard: oilStandard.present ? oilStandard.value : this.oilStandard,
    bulbType: bulbType.present ? bulbType.value : this.bulbType,
    lengthMm: lengthMm.present ? lengthMm.value : this.lengthMm,
    secondLengthMm: secondLengthMm.present
        ? secondLengthMm.value
        : this.secondLengthMm,
    capacityAh: capacityAh.present ? capacityAh.value : this.capacityAh,
    coldCrankingA: coldCrankingA.present
        ? coldCrankingA.value
        : this.coldCrankingA,
  );
  PartRow copyWithCompanion(PartReferencesCompanion data) {
    return PartRow(
      id: data.id.present ? data.id.value : this.id,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      type: data.type.present ? data.type.value : this.type,
      brand: data.brand.present ? data.brand.value : this.brand,
      reference: data.reference.present ? data.reference.value : this.reference,
      notes: data.notes.present ? data.notes.value : this.notes,
      tyreSize: data.tyreSize.present ? data.tyreSize.value : this.tyreSize,
      loadSpeed: data.loadSpeed.present ? data.loadSpeed.value : this.loadSpeed,
      model: data.model.present ? data.model.value : this.model,
      season: data.season.present ? data.season.value : this.season,
      product: data.product.present ? data.product.value : this.product,
      viscosity: data.viscosity.present ? data.viscosity.value : this.viscosity,
      oilStandard: data.oilStandard.present
          ? data.oilStandard.value
          : this.oilStandard,
      bulbType: data.bulbType.present ? data.bulbType.value : this.bulbType,
      lengthMm: data.lengthMm.present ? data.lengthMm.value : this.lengthMm,
      secondLengthMm: data.secondLengthMm.present
          ? data.secondLengthMm.value
          : this.secondLengthMm,
      capacityAh: data.capacityAh.present
          ? data.capacityAh.value
          : this.capacityAh,
      coldCrankingA: data.coldCrankingA.present
          ? data.coldCrankingA.value
          : this.coldCrankingA,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PartRow(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('type: $type, ')
          ..write('brand: $brand, ')
          ..write('reference: $reference, ')
          ..write('notes: $notes, ')
          ..write('tyreSize: $tyreSize, ')
          ..write('loadSpeed: $loadSpeed, ')
          ..write('model: $model, ')
          ..write('season: $season, ')
          ..write('product: $product, ')
          ..write('viscosity: $viscosity, ')
          ..write('oilStandard: $oilStandard, ')
          ..write('bulbType: $bulbType, ')
          ..write('lengthMm: $lengthMm, ')
          ..write('secondLengthMm: $secondLengthMm, ')
          ..write('capacityAh: $capacityAh, ')
          ..write('coldCrankingA: $coldCrankingA')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    vehicleId,
    type,
    brand,
    reference,
    notes,
    tyreSize,
    loadSpeed,
    model,
    season,
    product,
    viscosity,
    oilStandard,
    bulbType,
    lengthMm,
    secondLengthMm,
    capacityAh,
    coldCrankingA,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PartRow &&
          other.id == this.id &&
          other.vehicleId == this.vehicleId &&
          other.type == this.type &&
          other.brand == this.brand &&
          other.reference == this.reference &&
          other.notes == this.notes &&
          other.tyreSize == this.tyreSize &&
          other.loadSpeed == this.loadSpeed &&
          other.model == this.model &&
          other.season == this.season &&
          other.product == this.product &&
          other.viscosity == this.viscosity &&
          other.oilStandard == this.oilStandard &&
          other.bulbType == this.bulbType &&
          other.lengthMm == this.lengthMm &&
          other.secondLengthMm == this.secondLengthMm &&
          other.capacityAh == this.capacityAh &&
          other.coldCrankingA == this.coldCrankingA);
}

class PartReferencesCompanion extends UpdateCompanion<PartRow> {
  final Value<String> id;
  final Value<String> vehicleId;
  final Value<String> type;
  final Value<String> brand;
  final Value<String?> reference;
  final Value<String> notes;
  final Value<String?> tyreSize;
  final Value<String?> loadSpeed;
  final Value<String?> model;
  final Value<String?> season;
  final Value<String?> product;
  final Value<String?> viscosity;
  final Value<String?> oilStandard;
  final Value<String?> bulbType;
  final Value<int?> lengthMm;
  final Value<int?> secondLengthMm;
  final Value<int?> capacityAh;
  final Value<int?> coldCrankingA;
  final Value<int> rowid;
  const PartReferencesCompanion({
    this.id = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.type = const Value.absent(),
    this.brand = const Value.absent(),
    this.reference = const Value.absent(),
    this.notes = const Value.absent(),
    this.tyreSize = const Value.absent(),
    this.loadSpeed = const Value.absent(),
    this.model = const Value.absent(),
    this.season = const Value.absent(),
    this.product = const Value.absent(),
    this.viscosity = const Value.absent(),
    this.oilStandard = const Value.absent(),
    this.bulbType = const Value.absent(),
    this.lengthMm = const Value.absent(),
    this.secondLengthMm = const Value.absent(),
    this.capacityAh = const Value.absent(),
    this.coldCrankingA = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PartReferencesCompanion.insert({
    required String id,
    required String vehicleId,
    required String type,
    this.brand = const Value.absent(),
    this.reference = const Value.absent(),
    this.notes = const Value.absent(),
    this.tyreSize = const Value.absent(),
    this.loadSpeed = const Value.absent(),
    this.model = const Value.absent(),
    this.season = const Value.absent(),
    this.product = const Value.absent(),
    this.viscosity = const Value.absent(),
    this.oilStandard = const Value.absent(),
    this.bulbType = const Value.absent(),
    this.lengthMm = const Value.absent(),
    this.secondLengthMm = const Value.absent(),
    this.capacityAh = const Value.absent(),
    this.coldCrankingA = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       vehicleId = Value(vehicleId),
       type = Value(type);
  static Insertable<PartRow> custom({
    Expression<String>? id,
    Expression<String>? vehicleId,
    Expression<String>? type,
    Expression<String>? brand,
    Expression<String>? reference,
    Expression<String>? notes,
    Expression<String>? tyreSize,
    Expression<String>? loadSpeed,
    Expression<String>? model,
    Expression<String>? season,
    Expression<String>? product,
    Expression<String>? viscosity,
    Expression<String>? oilStandard,
    Expression<String>? bulbType,
    Expression<int>? lengthMm,
    Expression<int>? secondLengthMm,
    Expression<int>? capacityAh,
    Expression<int>? coldCrankingA,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (type != null) 'type': type,
      if (brand != null) 'brand': brand,
      if (reference != null) 'reference': reference,
      if (notes != null) 'notes': notes,
      if (tyreSize != null) 'tyre_size': tyreSize,
      if (loadSpeed != null) 'load_speed': loadSpeed,
      if (model != null) 'model': model,
      if (season != null) 'season': season,
      if (product != null) 'product': product,
      if (viscosity != null) 'viscosity': viscosity,
      if (oilStandard != null) 'oil_standard': oilStandard,
      if (bulbType != null) 'bulb_type': bulbType,
      if (lengthMm != null) 'length_mm': lengthMm,
      if (secondLengthMm != null) 'second_length_mm': secondLengthMm,
      if (capacityAh != null) 'capacity_ah': capacityAh,
      if (coldCrankingA != null) 'cold_cranking_a': coldCrankingA,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PartReferencesCompanion copyWith({
    Value<String>? id,
    Value<String>? vehicleId,
    Value<String>? type,
    Value<String>? brand,
    Value<String?>? reference,
    Value<String>? notes,
    Value<String?>? tyreSize,
    Value<String?>? loadSpeed,
    Value<String?>? model,
    Value<String?>? season,
    Value<String?>? product,
    Value<String?>? viscosity,
    Value<String?>? oilStandard,
    Value<String?>? bulbType,
    Value<int?>? lengthMm,
    Value<int?>? secondLengthMm,
    Value<int?>? capacityAh,
    Value<int?>? coldCrankingA,
    Value<int>? rowid,
  }) {
    return PartReferencesCompanion(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      type: type ?? this.type,
      brand: brand ?? this.brand,
      reference: reference ?? this.reference,
      notes: notes ?? this.notes,
      tyreSize: tyreSize ?? this.tyreSize,
      loadSpeed: loadSpeed ?? this.loadSpeed,
      model: model ?? this.model,
      season: season ?? this.season,
      product: product ?? this.product,
      viscosity: viscosity ?? this.viscosity,
      oilStandard: oilStandard ?? this.oilStandard,
      bulbType: bulbType ?? this.bulbType,
      lengthMm: lengthMm ?? this.lengthMm,
      secondLengthMm: secondLengthMm ?? this.secondLengthMm,
      capacityAh: capacityAh ?? this.capacityAh,
      coldCrankingA: coldCrankingA ?? this.coldCrankingA,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<String>(vehicleId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (brand.present) {
      map['brand'] = Variable<String>(brand.value);
    }
    if (reference.present) {
      map['reference'] = Variable<String>(reference.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (tyreSize.present) {
      map['tyre_size'] = Variable<String>(tyreSize.value);
    }
    if (loadSpeed.present) {
      map['load_speed'] = Variable<String>(loadSpeed.value);
    }
    if (model.present) {
      map['model'] = Variable<String>(model.value);
    }
    if (season.present) {
      map['season'] = Variable<String>(season.value);
    }
    if (product.present) {
      map['product'] = Variable<String>(product.value);
    }
    if (viscosity.present) {
      map['viscosity'] = Variable<String>(viscosity.value);
    }
    if (oilStandard.present) {
      map['oil_standard'] = Variable<String>(oilStandard.value);
    }
    if (bulbType.present) {
      map['bulb_type'] = Variable<String>(bulbType.value);
    }
    if (lengthMm.present) {
      map['length_mm'] = Variable<int>(lengthMm.value);
    }
    if (secondLengthMm.present) {
      map['second_length_mm'] = Variable<int>(secondLengthMm.value);
    }
    if (capacityAh.present) {
      map['capacity_ah'] = Variable<int>(capacityAh.value);
    }
    if (coldCrankingA.present) {
      map['cold_cranking_a'] = Variable<int>(coldCrankingA.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PartReferencesCompanion(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('type: $type, ')
          ..write('brand: $brand, ')
          ..write('reference: $reference, ')
          ..write('notes: $notes, ')
          ..write('tyreSize: $tyreSize, ')
          ..write('loadSpeed: $loadSpeed, ')
          ..write('model: $model, ')
          ..write('season: $season, ')
          ..write('product: $product, ')
          ..write('viscosity: $viscosity, ')
          ..write('oilStandard: $oilStandard, ')
          ..write('bulbType: $bulbType, ')
          ..write('lengthMm: $lengthMm, ')
          ..write('secondLengthMm: $secondLengthMm, ')
          ..write('capacityAh: $capacityAh, ')
          ..write('coldCrankingA: $coldCrankingA, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PartsFittedTable extends PartsFitted
    with TableInfo<$PartsFittedTable, FittedRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PartsFittedTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _partIdMeta = const VerificationMeta('partId');
  @override
  late final GeneratedColumn<String> partId = GeneratedColumn<String>(
    'part_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES part_references (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _entryIdMeta = const VerificationMeta(
    'entryId',
  );
  @override
  late final GeneratedColumn<String> entryId = GeneratedColumn<String>(
    'entry_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES maintenance_entries (id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [partId, entryId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'parts_fitted';
  @override
  VerificationContext validateIntegrity(
    Insertable<FittedRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('part_id')) {
      context.handle(
        _partIdMeta,
        partId.isAcceptableOrUnknown(data['part_id']!, _partIdMeta),
      );
    } else if (isInserting) {
      context.missing(_partIdMeta);
    }
    if (data.containsKey('entry_id')) {
      context.handle(
        _entryIdMeta,
        entryId.isAcceptableOrUnknown(data['entry_id']!, _entryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entryIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {partId, entryId};
  @override
  FittedRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FittedRow(
      partId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}part_id'],
      )!,
      entryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_id'],
      )!,
    );
  }

  @override
  $PartsFittedTable createAlias(String alias) {
    return $PartsFittedTable(attachedDatabase, alias);
  }
}

class FittedRow extends DataClass implements Insertable<FittedRow> {
  final String partId;
  final String entryId;
  const FittedRow({required this.partId, required this.entryId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['part_id'] = Variable<String>(partId);
    map['entry_id'] = Variable<String>(entryId);
    return map;
  }

  PartsFittedCompanion toCompanion(bool nullToAbsent) {
    return PartsFittedCompanion(partId: Value(partId), entryId: Value(entryId));
  }

  factory FittedRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FittedRow(
      partId: serializer.fromJson<String>(json['partId']),
      entryId: serializer.fromJson<String>(json['entryId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'partId': serializer.toJson<String>(partId),
      'entryId': serializer.toJson<String>(entryId),
    };
  }

  FittedRow copyWith({String? partId, String? entryId}) => FittedRow(
    partId: partId ?? this.partId,
    entryId: entryId ?? this.entryId,
  );
  FittedRow copyWithCompanion(PartsFittedCompanion data) {
    return FittedRow(
      partId: data.partId.present ? data.partId.value : this.partId,
      entryId: data.entryId.present ? data.entryId.value : this.entryId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FittedRow(')
          ..write('partId: $partId, ')
          ..write('entryId: $entryId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(partId, entryId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FittedRow &&
          other.partId == this.partId &&
          other.entryId == this.entryId);
}

class PartsFittedCompanion extends UpdateCompanion<FittedRow> {
  final Value<String> partId;
  final Value<String> entryId;
  final Value<int> rowid;
  const PartsFittedCompanion({
    this.partId = const Value.absent(),
    this.entryId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PartsFittedCompanion.insert({
    required String partId,
    required String entryId,
    this.rowid = const Value.absent(),
  }) : partId = Value(partId),
       entryId = Value(entryId);
  static Insertable<FittedRow> custom({
    Expression<String>? partId,
    Expression<String>? entryId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (partId != null) 'part_id': partId,
      if (entryId != null) 'entry_id': entryId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PartsFittedCompanion copyWith({
    Value<String>? partId,
    Value<String>? entryId,
    Value<int>? rowid,
  }) {
    return PartsFittedCompanion(
      partId: partId ?? this.partId,
      entryId: entryId ?? this.entryId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (partId.present) {
      map['part_id'] = Variable<String>(partId.value);
    }
    if (entryId.present) {
      map['entry_id'] = Variable<String>(entryId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PartsFittedCompanion(')
          ..write('partId: $partId, ')
          ..write('entryId: $entryId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TestVisitsTable extends TestVisits
    with TableInfo<$TestVisitsTable, TestRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TestVisitsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _vehicleIdMeta = const VerificationMeta(
    'vehicleId',
  );
  @override
  late final GeneratedColumn<String> vehicleId = GeneratedColumn<String>(
    'vehicle_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES vehicles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mileageMeta = const VerificationMeta(
    'mileage',
  );
  @override
  late final GeneratedColumn<int> mileage = GeneratedColumn<int>(
    'mileage',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resultMeta = const VerificationMeta('result');
  @override
  late final GeneratedColumn<String> result = GeneratedColumn<String>(
    'result',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _centreMeta = const VerificationMeta('centre');
  @override
  late final GeneratedColumn<String> centre = GeneratedColumn<String>(
    'centre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _locationMeta = const VerificationMeta(
    'location',
  );
  @override
  late final GeneratedColumn<String> location = GeneratedColumn<String>(
    'location',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _costCentsMeta = const VerificationMeta(
    'costCents',
  );
  @override
  late final GeneratedColumn<int> costCents = GeneratedColumn<int>(
    'cost_cents',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _reinspectionOfMeta = const VerificationMeta(
    'reinspectionOf',
  );
  @override
  late final GeneratedColumn<String> reinspectionOf = GeneratedColumn<String>(
    'reinspection_of',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES roadworthiness_tests (id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    vehicleId,
    date,
    mileage,
    result,
    centre,
    location,
    costCents,
    notes,
    reinspectionOf,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'roadworthiness_tests';
  @override
  VerificationContext validateIntegrity(
    Insertable<TestRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('mileage')) {
      context.handle(
        _mileageMeta,
        mileage.isAcceptableOrUnknown(data['mileage']!, _mileageMeta),
      );
    } else if (isInserting) {
      context.missing(_mileageMeta);
    }
    if (data.containsKey('result')) {
      context.handle(
        _resultMeta,
        result.isAcceptableOrUnknown(data['result']!, _resultMeta),
      );
    } else if (isInserting) {
      context.missing(_resultMeta);
    }
    if (data.containsKey('centre')) {
      context.handle(
        _centreMeta,
        centre.isAcceptableOrUnknown(data['centre']!, _centreMeta),
      );
    }
    if (data.containsKey('location')) {
      context.handle(
        _locationMeta,
        location.isAcceptableOrUnknown(data['location']!, _locationMeta),
      );
    }
    if (data.containsKey('cost_cents')) {
      context.handle(
        _costCentsMeta,
        costCents.isAcceptableOrUnknown(data['cost_cents']!, _costCentsMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('reinspection_of')) {
      context.handle(
        _reinspectionOfMeta,
        reinspectionOf.isAcceptableOrUnknown(
          data['reinspection_of']!,
          _reinspectionOfMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TestRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TestRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      mileage: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}mileage'],
      )!,
      result: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}result'],
      )!,
      centre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}centre'],
      )!,
      location: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}location'],
      )!,
      costCents: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cost_cents'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      reinspectionOf: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reinspection_of'],
      ),
    );
  }

  @override
  $TestVisitsTable createAlias(String alias) {
    return $TestVisitsTable(attachedDatabase, alias);
  }
}

class TestRow extends DataClass implements Insertable<TestRow> {
  final String id;
  final String vehicleId;
  final String date;
  final int mileage;
  final String result;
  final String centre;
  final String location;
  final int? costCents;
  final String notes;

  /// The failed test this re-inspection belongs to; null for a test.
  final String? reinspectionOf;
  const TestRow({
    required this.id,
    required this.vehicleId,
    required this.date,
    required this.mileage,
    required this.result,
    required this.centre,
    required this.location,
    this.costCents,
    required this.notes,
    this.reinspectionOf,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['vehicle_id'] = Variable<String>(vehicleId);
    map['date'] = Variable<String>(date);
    map['mileage'] = Variable<int>(mileage);
    map['result'] = Variable<String>(result);
    map['centre'] = Variable<String>(centre);
    map['location'] = Variable<String>(location);
    if (!nullToAbsent || costCents != null) {
      map['cost_cents'] = Variable<int>(costCents);
    }
    map['notes'] = Variable<String>(notes);
    if (!nullToAbsent || reinspectionOf != null) {
      map['reinspection_of'] = Variable<String>(reinspectionOf);
    }
    return map;
  }

  TestVisitsCompanion toCompanion(bool nullToAbsent) {
    return TestVisitsCompanion(
      id: Value(id),
      vehicleId: Value(vehicleId),
      date: Value(date),
      mileage: Value(mileage),
      result: Value(result),
      centre: Value(centre),
      location: Value(location),
      costCents: costCents == null && nullToAbsent
          ? const Value.absent()
          : Value(costCents),
      notes: Value(notes),
      reinspectionOf: reinspectionOf == null && nullToAbsent
          ? const Value.absent()
          : Value(reinspectionOf),
    );
  }

  factory TestRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TestRow(
      id: serializer.fromJson<String>(json['id']),
      vehicleId: serializer.fromJson<String>(json['vehicleId']),
      date: serializer.fromJson<String>(json['date']),
      mileage: serializer.fromJson<int>(json['mileage']),
      result: serializer.fromJson<String>(json['result']),
      centre: serializer.fromJson<String>(json['centre']),
      location: serializer.fromJson<String>(json['location']),
      costCents: serializer.fromJson<int?>(json['costCents']),
      notes: serializer.fromJson<String>(json['notes']),
      reinspectionOf: serializer.fromJson<String?>(json['reinspectionOf']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'vehicleId': serializer.toJson<String>(vehicleId),
      'date': serializer.toJson<String>(date),
      'mileage': serializer.toJson<int>(mileage),
      'result': serializer.toJson<String>(result),
      'centre': serializer.toJson<String>(centre),
      'location': serializer.toJson<String>(location),
      'costCents': serializer.toJson<int?>(costCents),
      'notes': serializer.toJson<String>(notes),
      'reinspectionOf': serializer.toJson<String?>(reinspectionOf),
    };
  }

  TestRow copyWith({
    String? id,
    String? vehicleId,
    String? date,
    int? mileage,
    String? result,
    String? centre,
    String? location,
    Value<int?> costCents = const Value.absent(),
    String? notes,
    Value<String?> reinspectionOf = const Value.absent(),
  }) => TestRow(
    id: id ?? this.id,
    vehicleId: vehicleId ?? this.vehicleId,
    date: date ?? this.date,
    mileage: mileage ?? this.mileage,
    result: result ?? this.result,
    centre: centre ?? this.centre,
    location: location ?? this.location,
    costCents: costCents.present ? costCents.value : this.costCents,
    notes: notes ?? this.notes,
    reinspectionOf: reinspectionOf.present
        ? reinspectionOf.value
        : this.reinspectionOf,
  );
  TestRow copyWithCompanion(TestVisitsCompanion data) {
    return TestRow(
      id: data.id.present ? data.id.value : this.id,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      date: data.date.present ? data.date.value : this.date,
      mileage: data.mileage.present ? data.mileage.value : this.mileage,
      result: data.result.present ? data.result.value : this.result,
      centre: data.centre.present ? data.centre.value : this.centre,
      location: data.location.present ? data.location.value : this.location,
      costCents: data.costCents.present ? data.costCents.value : this.costCents,
      notes: data.notes.present ? data.notes.value : this.notes,
      reinspectionOf: data.reinspectionOf.present
          ? data.reinspectionOf.value
          : this.reinspectionOf,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TestRow(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('date: $date, ')
          ..write('mileage: $mileage, ')
          ..write('result: $result, ')
          ..write('centre: $centre, ')
          ..write('location: $location, ')
          ..write('costCents: $costCents, ')
          ..write('notes: $notes, ')
          ..write('reinspectionOf: $reinspectionOf')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    vehicleId,
    date,
    mileage,
    result,
    centre,
    location,
    costCents,
    notes,
    reinspectionOf,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TestRow &&
          other.id == this.id &&
          other.vehicleId == this.vehicleId &&
          other.date == this.date &&
          other.mileage == this.mileage &&
          other.result == this.result &&
          other.centre == this.centre &&
          other.location == this.location &&
          other.costCents == this.costCents &&
          other.notes == this.notes &&
          other.reinspectionOf == this.reinspectionOf);
}

class TestVisitsCompanion extends UpdateCompanion<TestRow> {
  final Value<String> id;
  final Value<String> vehicleId;
  final Value<String> date;
  final Value<int> mileage;
  final Value<String> result;
  final Value<String> centre;
  final Value<String> location;
  final Value<int?> costCents;
  final Value<String> notes;
  final Value<String?> reinspectionOf;
  final Value<int> rowid;
  const TestVisitsCompanion({
    this.id = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.date = const Value.absent(),
    this.mileage = const Value.absent(),
    this.result = const Value.absent(),
    this.centre = const Value.absent(),
    this.location = const Value.absent(),
    this.costCents = const Value.absent(),
    this.notes = const Value.absent(),
    this.reinspectionOf = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TestVisitsCompanion.insert({
    required String id,
    required String vehicleId,
    required String date,
    required int mileage,
    required String result,
    this.centre = const Value.absent(),
    this.location = const Value.absent(),
    this.costCents = const Value.absent(),
    this.notes = const Value.absent(),
    this.reinspectionOf = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       vehicleId = Value(vehicleId),
       date = Value(date),
       mileage = Value(mileage),
       result = Value(result);
  static Insertable<TestRow> custom({
    Expression<String>? id,
    Expression<String>? vehicleId,
    Expression<String>? date,
    Expression<int>? mileage,
    Expression<String>? result,
    Expression<String>? centre,
    Expression<String>? location,
    Expression<int>? costCents,
    Expression<String>? notes,
    Expression<String>? reinspectionOf,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (date != null) 'date': date,
      if (mileage != null) 'mileage': mileage,
      if (result != null) 'result': result,
      if (centre != null) 'centre': centre,
      if (location != null) 'location': location,
      if (costCents != null) 'cost_cents': costCents,
      if (notes != null) 'notes': notes,
      if (reinspectionOf != null) 'reinspection_of': reinspectionOf,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TestVisitsCompanion copyWith({
    Value<String>? id,
    Value<String>? vehicleId,
    Value<String>? date,
    Value<int>? mileage,
    Value<String>? result,
    Value<String>? centre,
    Value<String>? location,
    Value<int?>? costCents,
    Value<String>? notes,
    Value<String?>? reinspectionOf,
    Value<int>? rowid,
  }) {
    return TestVisitsCompanion(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      date: date ?? this.date,
      mileage: mileage ?? this.mileage,
      result: result ?? this.result,
      centre: centre ?? this.centre,
      location: location ?? this.location,
      costCents: costCents ?? this.costCents,
      notes: notes ?? this.notes,
      reinspectionOf: reinspectionOf ?? this.reinspectionOf,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<String>(vehicleId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (mileage.present) {
      map['mileage'] = Variable<int>(mileage.value);
    }
    if (result.present) {
      map['result'] = Variable<String>(result.value);
    }
    if (centre.present) {
      map['centre'] = Variable<String>(centre.value);
    }
    if (location.present) {
      map['location'] = Variable<String>(location.value);
    }
    if (costCents.present) {
      map['cost_cents'] = Variable<int>(costCents.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (reinspectionOf.present) {
      map['reinspection_of'] = Variable<String>(reinspectionOf.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TestVisitsCompanion(')
          ..write('id: $id, ')
          ..write('vehicleId: $vehicleId, ')
          ..write('date: $date, ')
          ..write('mileage: $mileage, ')
          ..write('result: $result, ')
          ..write('centre: $centre, ')
          ..write('location: $location, ')
          ..write('costCents: $costCents, ')
          ..write('notes: $notes, ')
          ..write('reinspectionOf: $reinspectionOf, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$RevizoDatabase extends GeneratedDatabase {
  _$RevizoDatabase(QueryExecutor e) : super(e);
  $RevizoDatabaseManager get managers => $RevizoDatabaseManager(this);
  late final $VehiclesTable vehicles = $VehiclesTable(this);
  late final $MaintenanceEntriesTable maintenanceEntries =
      $MaintenanceEntriesTable(this);
  late final $MaintenanceOperationsTable maintenanceOperations =
      $MaintenanceOperationsTable(this);
  late final $MaintenanceJobsTable maintenanceJobs = $MaintenanceJobsTable(
    this,
  );
  late final $PartReferencesTable partReferences = $PartReferencesTable(this);
  late final $PartsFittedTable partsFitted = $PartsFittedTable(this);
  late final $TestVisitsTable testVisits = $TestVisitsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    vehicles,
    maintenanceEntries,
    maintenanceOperations,
    maintenanceJobs,
    partReferences,
    partsFitted,
    testVisits,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'vehicles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('maintenance_entries', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'maintenance_entries',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('maintenance_operations', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'maintenance_entries',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('maintenance_jobs', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'vehicles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('part_references', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'part_references',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('parts_fitted', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'maintenance_entries',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('parts_fitted', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'vehicles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('roadworthiness_tests', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'roadworthiness_tests',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('roadworthiness_tests', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$VehiclesTableCreateCompanionBuilder = VehiclesCompanion Function({
  required String id,
  required String plate,
  required String plateKey,
  required String plateFormat,
  Value<String> nickname,
  Value<String> make,
  Value<String> model,
  Value<String> version,
  Value<String?> fuel,
  Value<String?> firstRegistration,
  Value<String> vin,
  required int mileage,
  Value<bool> remindRoadworthiness,
  Value<String?> roadworthinessRule,
  Value<int> rowid,
});
typedef $$VehiclesTableUpdateCompanionBuilder = VehiclesCompanion Function({
  Value<String> id,
  Value<String> plate,
  Value<String> plateKey,
  Value<String> plateFormat,
  Value<String> nickname,
  Value<String> make,
  Value<String> model,
  Value<String> version,
  Value<String?> fuel,
  Value<String?> firstRegistration,
  Value<String> vin,
  Value<int> mileage,
  Value<bool> remindRoadworthiness,
  Value<String?> roadworthinessRule,
  Value<int> rowid,
});

final class $$VehiclesTableReferences
    extends BaseReferences<_$RevizoDatabase, $VehiclesTable, VehicleRow> {
  $$VehiclesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$MaintenanceEntriesTable, List<MaintenanceRow>>
  _maintenanceEntriesRefsTable(_$RevizoDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.maintenanceEntries,
        aliasName: 'vehicles__id__maintenance_entries__vehicle_id',
      );

  $$MaintenanceEntriesTableProcessedTableManager get maintenanceEntriesRefs {
    final manager = $$MaintenanceEntriesTableTableManager(
      $_db,
      $_db.maintenanceEntries,
    ).filter((f) => f.vehicleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _maintenanceEntriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PartReferencesTable, List<PartRow>>
  _partReferencesRefsTable(_$RevizoDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.partReferences,
        aliasName: 'vehicles__id__part_references__vehicle_id',
      );

  $$PartReferencesTableProcessedTableManager get partReferencesRefs {
    final manager = $$PartReferencesTableTableManager(
      $_db,
      $_db.partReferences,
    ).filter((f) => f.vehicleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_partReferencesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TestVisitsTable, List<TestRow>>
  _testVisitsRefsTable(_$RevizoDatabase db) => MultiTypedResultKey.fromTable(
    db.testVisits,
    aliasName: 'vehicles__id__roadworthiness_tests__vehicle_id',
  );

  $$TestVisitsTableProcessedTableManager get testVisitsRefs {
    final manager = $$TestVisitsTableTableManager(
      $_db,
      $_db.testVisits,
    ).filter((f) => f.vehicleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_testVisitsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$VehiclesTableFilterComposer
    extends Composer<_$RevizoDatabase, $VehiclesTable> {
  $$VehiclesTableFilterComposer({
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

  ColumnFilters<String> get plate => $composableBuilder(
    column: $table.plate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get plateKey => $composableBuilder(
    column: $table.plateKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get plateFormat => $composableBuilder(
    column: $table.plateFormat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nickname => $composableBuilder(
    column: $table.nickname,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get make => $composableBuilder(
    column: $table.make,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fuel => $composableBuilder(
    column: $table.fuel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get firstRegistration => $composableBuilder(
    column: $table.firstRegistration,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get vin => $composableBuilder(
    column: $table.vin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get mileage => $composableBuilder(
    column: $table.mileage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get remindRoadworthiness => $composableBuilder(
    column: $table.remindRoadworthiness,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get roadworthinessRule => $composableBuilder(
    column: $table.roadworthinessRule,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> maintenanceEntriesRefs(
    Expression<bool> Function($$MaintenanceEntriesTableFilterComposer f) f,
  ) {
    final $$MaintenanceEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.maintenanceEntries,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MaintenanceEntriesTableFilterComposer(
            $db: $db,
            $table: $db.maintenanceEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> partReferencesRefs(
    Expression<bool> Function($$PartReferencesTableFilterComposer f) f,
  ) {
    final $$PartReferencesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.partReferences,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PartReferencesTableFilterComposer(
            $db: $db,
            $table: $db.partReferences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> testVisitsRefs(
    Expression<bool> Function($$TestVisitsTableFilterComposer f) f,
  ) {
    final $$TestVisitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.testVisits,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TestVisitsTableFilterComposer(
            $db: $db,
            $table: $db.testVisits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$VehiclesTableOrderingComposer
    extends Composer<_$RevizoDatabase, $VehiclesTable> {
  $$VehiclesTableOrderingComposer({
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

  ColumnOrderings<String> get plate => $composableBuilder(
    column: $table.plate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get plateKey => $composableBuilder(
    column: $table.plateKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get plateFormat => $composableBuilder(
    column: $table.plateFormat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nickname => $composableBuilder(
    column: $table.nickname,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get make => $composableBuilder(
    column: $table.make,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fuel => $composableBuilder(
    column: $table.fuel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get firstRegistration => $composableBuilder(
    column: $table.firstRegistration,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vin => $composableBuilder(
    column: $table.vin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get mileage => $composableBuilder(
    column: $table.mileage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get remindRoadworthiness => $composableBuilder(
    column: $table.remindRoadworthiness,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get roadworthinessRule => $composableBuilder(
    column: $table.roadworthinessRule,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VehiclesTableAnnotationComposer
    extends Composer<_$RevizoDatabase, $VehiclesTable> {
  $$VehiclesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get plate =>
      $composableBuilder(column: $table.plate, builder: (column) => column);

  GeneratedColumn<String> get plateKey =>
      $composableBuilder(column: $table.plateKey, builder: (column) => column);

  GeneratedColumn<String> get plateFormat => $composableBuilder(
    column: $table.plateFormat,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nickname =>
      $composableBuilder(column: $table.nickname, builder: (column) => column);

  GeneratedColumn<String> get make =>
      $composableBuilder(column: $table.make, builder: (column) => column);

  GeneratedColumn<String> get model =>
      $composableBuilder(column: $table.model, builder: (column) => column);

  GeneratedColumn<String> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get fuel =>
      $composableBuilder(column: $table.fuel, builder: (column) => column);

  GeneratedColumn<String> get firstRegistration => $composableBuilder(
    column: $table.firstRegistration,
    builder: (column) => column,
  );

  GeneratedColumn<String> get vin =>
      $composableBuilder(column: $table.vin, builder: (column) => column);

  GeneratedColumn<int> get mileage =>
      $composableBuilder(column: $table.mileage, builder: (column) => column);

  GeneratedColumn<bool> get remindRoadworthiness => $composableBuilder(
    column: $table.remindRoadworthiness,
    builder: (column) => column,
  );

  GeneratedColumn<String> get roadworthinessRule => $composableBuilder(
    column: $table.roadworthinessRule,
    builder: (column) => column,
  );

  Expression<T> maintenanceEntriesRefs<T extends Object>(
    Expression<T> Function($$MaintenanceEntriesTableAnnotationComposer a) f,
  ) {
    final $$MaintenanceEntriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.maintenanceEntries,
          getReferencedColumn: (t) => t.vehicleId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MaintenanceEntriesTableAnnotationComposer(
                $db: $db,
                $table: $db.maintenanceEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> partReferencesRefs<T extends Object>(
    Expression<T> Function($$PartReferencesTableAnnotationComposer a) f,
  ) {
    final $$PartReferencesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.partReferences,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PartReferencesTableAnnotationComposer(
            $db: $db,
            $table: $db.partReferences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> testVisitsRefs<T extends Object>(
    Expression<T> Function($$TestVisitsTableAnnotationComposer a) f,
  ) {
    final $$TestVisitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.testVisits,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TestVisitsTableAnnotationComposer(
            $db: $db,
            $table: $db.testVisits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$VehiclesTableTableManager
    extends
        RootTableManager<
          _$RevizoDatabase,
          $VehiclesTable,
          VehicleRow,
          $$VehiclesTableFilterComposer,
          $$VehiclesTableOrderingComposer,
          $$VehiclesTableAnnotationComposer,
          $$VehiclesTableCreateCompanionBuilder,
          $$VehiclesTableUpdateCompanionBuilder,
          (VehicleRow, $$VehiclesTableReferences),
          VehicleRow,
          PrefetchHooks Function({
            bool maintenanceEntriesRefs,
            bool partReferencesRefs,
            bool testVisitsRefs,
          })
        > {
  $$VehiclesTableTableManager(_$RevizoDatabase db, $VehiclesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VehiclesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VehiclesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VehiclesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> plate = const Value.absent(),
                Value<String> plateKey = const Value.absent(),
                Value<String> plateFormat = const Value.absent(),
                Value<String> nickname = const Value.absent(),
                Value<String> make = const Value.absent(),
                Value<String> model = const Value.absent(),
                Value<String> version = const Value.absent(),
                Value<String?> fuel = const Value.absent(),
                Value<String?> firstRegistration = const Value.absent(),
                Value<String> vin = const Value.absent(),
                Value<int> mileage = const Value.absent(),
                Value<bool> remindRoadworthiness = const Value.absent(),
                Value<String?> roadworthinessRule = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VehiclesCompanion(
                id: id,
                plate: plate,
                plateKey: plateKey,
                plateFormat: plateFormat,
                nickname: nickname,
                make: make,
                model: model,
                version: version,
                fuel: fuel,
                firstRegistration: firstRegistration,
                vin: vin,
                mileage: mileage,
                remindRoadworthiness: remindRoadworthiness,
                roadworthinessRule: roadworthinessRule,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String plate,
                required String plateKey,
                required String plateFormat,
                Value<String> nickname = const Value.absent(),
                Value<String> make = const Value.absent(),
                Value<String> model = const Value.absent(),
                Value<String> version = const Value.absent(),
                Value<String?> fuel = const Value.absent(),
                Value<String?> firstRegistration = const Value.absent(),
                Value<String> vin = const Value.absent(),
                required int mileage,
                Value<bool> remindRoadworthiness = const Value.absent(),
                Value<String?> roadworthinessRule = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VehiclesCompanion.insert(
                id: id,
                plate: plate,
                plateKey: plateKey,
                plateFormat: plateFormat,
                nickname: nickname,
                make: make,
                model: model,
                version: version,
                fuel: fuel,
                firstRegistration: firstRegistration,
                vin: vin,
                mileage: mileage,
                remindRoadworthiness: remindRoadworthiness,
                roadworthinessRule: roadworthinessRule,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VehiclesTable, VehicleRow>(table),
                  $$VehiclesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                maintenanceEntriesRefs = false,
                partReferencesRefs = false,
                testVisitsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (maintenanceEntriesRefs) db.maintenanceEntries,
                    if (partReferencesRefs) db.partReferences,
                    if (testVisitsRefs) db.testVisits,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (maintenanceEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          VehicleRow,
                          $VehiclesTable,
                          MaintenanceRow,
                          $MaintenanceEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$VehiclesTableReferences
                              ._maintenanceEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VehiclesTableReferences(
                                db,
                                table,
                                p0,
                              ).maintenanceEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'vehicle_id',
                          typedResults: items,
                        ),
                      if (partReferencesRefs)
                        await $_getPrefetchedDataByColumns<
                          VehicleRow,
                          $VehiclesTable,
                          PartRow,
                          $PartReferencesTable
                        >(
                          currentTable: table,
                          referencedTable: $$VehiclesTableReferences
                              ._partReferencesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VehiclesTableReferences(
                                db,
                                table,
                                p0,
                              ).partReferencesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'vehicle_id',
                          typedResults: items,
                        ),
                      if (testVisitsRefs)
                        await $_getPrefetchedDataByColumns<
                          VehicleRow,
                          $VehiclesTable,
                          TestRow,
                          $TestVisitsTable
                        >(
                          currentTable: table,
                          referencedTable: $$VehiclesTableReferences
                              ._testVisitsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VehiclesTableReferences(
                                db,
                                table,
                                p0,
                              ).testVisitsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'vehicle_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$VehiclesTableProcessedTableManager =
    ProcessedTableManager<
      _$RevizoDatabase,
      $VehiclesTable,
      VehicleRow,
      $$VehiclesTableFilterComposer,
      $$VehiclesTableOrderingComposer,
      $$VehiclesTableAnnotationComposer,
      $$VehiclesTableCreateCompanionBuilder,
      $$VehiclesTableUpdateCompanionBuilder,
      (VehicleRow, $$VehiclesTableReferences),
      VehicleRow,
      PrefetchHooks Function({
        bool maintenanceEntriesRefs,
        bool partReferencesRefs,
        bool testVisitsRefs,
      })
    >;
typedef $$MaintenanceEntriesTableCreateCompanionBuilder =
    MaintenanceEntriesCompanion Function({
      required String id,
      required String vehicleId,
      required String date,
      required int mileage,
      Value<String> description,
      Value<int?> costCents,
      required String performer,
      Value<String> garageName,
      Value<String> notes,
      Value<String?> testResult,
      Value<int?> remindEveryMonths,
      Value<int?> remindEveryKm,
      Value<int> rowid,
    });
typedef $$MaintenanceEntriesTableUpdateCompanionBuilder =
    MaintenanceEntriesCompanion Function({
      Value<String> id,
      Value<String> vehicleId,
      Value<String> date,
      Value<int> mileage,
      Value<String> description,
      Value<int?> costCents,
      Value<String> performer,
      Value<String> garageName,
      Value<String> notes,
      Value<String?> testResult,
      Value<int?> remindEveryMonths,
      Value<int?> remindEveryKm,
      Value<int> rowid,
    });

final class $$MaintenanceEntriesTableReferences
    extends
        BaseReferences<
          _$RevizoDatabase,
          $MaintenanceEntriesTable,
          MaintenanceRow
        > {
  $$MaintenanceEntriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $VehiclesTable _vehicleIdTable(_$RevizoDatabase db) =>
      db.vehicles.createAlias('maintenance_entries__vehicle_id__vehicles__id');

  $$VehiclesTableProcessedTableManager get vehicleId {
    final $_column = $_itemColumn<String>('vehicle_id')!;

    final manager = $$VehiclesTableTableManager(
      $_db,
      $_db.vehicles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_vehicleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$MaintenanceOperationsTable, List<OperationRow>>
  _maintenanceOperationsRefsTable(_$RevizoDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.maintenanceOperations,
        aliasName: 'maintenance_entries__id__maintenance_operations__entry_id',
      );

  $$MaintenanceOperationsTableProcessedTableManager
  get maintenanceOperationsRefs {
    final manager = $$MaintenanceOperationsTableTableManager(
      $_db,
      $_db.maintenanceOperations,
    ).filter((f) => f.entryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _maintenanceOperationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MaintenanceJobsTable, List<JobRow>>
  _maintenanceJobsRefsTable(_$RevizoDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.maintenanceJobs,
        aliasName: 'maintenance_entries__id__maintenance_jobs__entry_id',
      );

  $$MaintenanceJobsTableProcessedTableManager get maintenanceJobsRefs {
    final manager = $$MaintenanceJobsTableTableManager(
      $_db,
      $_db.maintenanceJobs,
    ).filter((f) => f.entryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _maintenanceJobsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PartsFittedTable, List<FittedRow>>
  _partsFittedRefsTable(_$RevizoDatabase db) => MultiTypedResultKey.fromTable(
    db.partsFitted,
    aliasName: 'maintenance_entries__id__parts_fitted__entry_id',
  );

  $$PartsFittedTableProcessedTableManager get partsFittedRefs {
    final manager = $$PartsFittedTableTableManager(
      $_db,
      $_db.partsFitted,
    ).filter((f) => f.entryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_partsFittedRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MaintenanceEntriesTableFilterComposer
    extends Composer<_$RevizoDatabase, $MaintenanceEntriesTable> {
  $$MaintenanceEntriesTableFilterComposer({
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

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get mileage => $composableBuilder(
    column: $table.mileage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get costCents => $composableBuilder(
    column: $table.costCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get performer => $composableBuilder(
    column: $table.performer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get garageName => $composableBuilder(
    column: $table.garageName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get testResult => $composableBuilder(
    column: $table.testResult,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get remindEveryMonths => $composableBuilder(
    column: $table.remindEveryMonths,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get remindEveryKm => $composableBuilder(
    column: $table.remindEveryKm,
    builder: (column) => ColumnFilters(column),
  );

  $$VehiclesTableFilterComposer get vehicleId {
    final $$VehiclesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableFilterComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> maintenanceOperationsRefs(
    Expression<bool> Function($$MaintenanceOperationsTableFilterComposer f) f,
  ) {
    final $$MaintenanceOperationsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.maintenanceOperations,
          getReferencedColumn: (t) => t.entryId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MaintenanceOperationsTableFilterComposer(
                $db: $db,
                $table: $db.maintenanceOperations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> maintenanceJobsRefs(
    Expression<bool> Function($$MaintenanceJobsTableFilterComposer f) f,
  ) {
    final $$MaintenanceJobsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.maintenanceJobs,
      getReferencedColumn: (t) => t.entryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MaintenanceJobsTableFilterComposer(
            $db: $db,
            $table: $db.maintenanceJobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> partsFittedRefs(
    Expression<bool> Function($$PartsFittedTableFilterComposer f) f,
  ) {
    final $$PartsFittedTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.partsFitted,
      getReferencedColumn: (t) => t.entryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PartsFittedTableFilterComposer(
            $db: $db,
            $table: $db.partsFitted,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MaintenanceEntriesTableOrderingComposer
    extends Composer<_$RevizoDatabase, $MaintenanceEntriesTable> {
  $$MaintenanceEntriesTableOrderingComposer({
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

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get mileage => $composableBuilder(
    column: $table.mileage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get costCents => $composableBuilder(
    column: $table.costCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get performer => $composableBuilder(
    column: $table.performer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get garageName => $composableBuilder(
    column: $table.garageName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get testResult => $composableBuilder(
    column: $table.testResult,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get remindEveryMonths => $composableBuilder(
    column: $table.remindEveryMonths,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get remindEveryKm => $composableBuilder(
    column: $table.remindEveryKm,
    builder: (column) => ColumnOrderings(column),
  );

  $$VehiclesTableOrderingComposer get vehicleId {
    final $$VehiclesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableOrderingComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MaintenanceEntriesTableAnnotationComposer
    extends Composer<_$RevizoDatabase, $MaintenanceEntriesTable> {
  $$MaintenanceEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get mileage =>
      $composableBuilder(column: $table.mileage, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<int> get costCents =>
      $composableBuilder(column: $table.costCents, builder: (column) => column);

  GeneratedColumn<String> get performer =>
      $composableBuilder(column: $table.performer, builder: (column) => column);

  GeneratedColumn<String> get garageName => $composableBuilder(
    column: $table.garageName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get testResult => $composableBuilder(
    column: $table.testResult,
    builder: (column) => column,
  );

  GeneratedColumn<int> get remindEveryMonths => $composableBuilder(
    column: $table.remindEveryMonths,
    builder: (column) => column,
  );

  GeneratedColumn<int> get remindEveryKm => $composableBuilder(
    column: $table.remindEveryKm,
    builder: (column) => column,
  );

  $$VehiclesTableAnnotationComposer get vehicleId {
    final $$VehiclesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableAnnotationComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> maintenanceOperationsRefs<T extends Object>(
    Expression<T> Function($$MaintenanceOperationsTableAnnotationComposer a) f,
  ) {
    final $$MaintenanceOperationsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.maintenanceOperations,
          getReferencedColumn: (t) => t.entryId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MaintenanceOperationsTableAnnotationComposer(
                $db: $db,
                $table: $db.maintenanceOperations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> maintenanceJobsRefs<T extends Object>(
    Expression<T> Function($$MaintenanceJobsTableAnnotationComposer a) f,
  ) {
    final $$MaintenanceJobsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.maintenanceJobs,
      getReferencedColumn: (t) => t.entryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MaintenanceJobsTableAnnotationComposer(
            $db: $db,
            $table: $db.maintenanceJobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> partsFittedRefs<T extends Object>(
    Expression<T> Function($$PartsFittedTableAnnotationComposer a) f,
  ) {
    final $$PartsFittedTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.partsFitted,
      getReferencedColumn: (t) => t.entryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PartsFittedTableAnnotationComposer(
            $db: $db,
            $table: $db.partsFitted,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MaintenanceEntriesTableTableManager
    extends
        RootTableManager<
          _$RevizoDatabase,
          $MaintenanceEntriesTable,
          MaintenanceRow,
          $$MaintenanceEntriesTableFilterComposer,
          $$MaintenanceEntriesTableOrderingComposer,
          $$MaintenanceEntriesTableAnnotationComposer,
          $$MaintenanceEntriesTableCreateCompanionBuilder,
          $$MaintenanceEntriesTableUpdateCompanionBuilder,
          (MaintenanceRow, $$MaintenanceEntriesTableReferences),
          MaintenanceRow,
          PrefetchHooks Function({
            bool vehicleId,
            bool maintenanceOperationsRefs,
            bool maintenanceJobsRefs,
            bool partsFittedRefs,
          })
        > {
  $$MaintenanceEntriesTableTableManager(
    _$RevizoDatabase db,
    $MaintenanceEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MaintenanceEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MaintenanceEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MaintenanceEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> vehicleId = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<int> mileage = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<int?> costCents = const Value.absent(),
                Value<String> performer = const Value.absent(),
                Value<String> garageName = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String?> testResult = const Value.absent(),
                Value<int?> remindEveryMonths = const Value.absent(),
                Value<int?> remindEveryKm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MaintenanceEntriesCompanion(
                id: id,
                vehicleId: vehicleId,
                date: date,
                mileage: mileage,
                description: description,
                costCents: costCents,
                performer: performer,
                garageName: garageName,
                notes: notes,
                testResult: testResult,
                remindEveryMonths: remindEveryMonths,
                remindEveryKm: remindEveryKm,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String vehicleId,
                required String date,
                required int mileage,
                Value<String> description = const Value.absent(),
                Value<int?> costCents = const Value.absent(),
                required String performer,
                Value<String> garageName = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String?> testResult = const Value.absent(),
                Value<int?> remindEveryMonths = const Value.absent(),
                Value<int?> remindEveryKm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MaintenanceEntriesCompanion.insert(
                id: id,
                vehicleId: vehicleId,
                date: date,
                mileage: mileage,
                description: description,
                costCents: costCents,
                performer: performer,
                garageName: garageName,
                notes: notes,
                testResult: testResult,
                remindEveryMonths: remindEveryMonths,
                remindEveryKm: remindEveryKm,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MaintenanceEntriesTable, MaintenanceRow>(table),
                  $$MaintenanceEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                vehicleId = false,
                maintenanceOperationsRefs = false,
                maintenanceJobsRefs = false,
                partsFittedRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (maintenanceOperationsRefs) db.maintenanceOperations,
                    if (maintenanceJobsRefs) db.maintenanceJobs,
                    if (partsFittedRefs) db.partsFitted,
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
                        if (vehicleId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.vehicleId,
                            referencedTable: $$MaintenanceEntriesTableReferences
                                ._vehicleIdTable(db),
                            referencedColumn:
                                $$MaintenanceEntriesTableReferences
                                    ._vehicleIdTable(db)
                                    .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (maintenanceOperationsRefs)
                        await $_getPrefetchedDataByColumns<
                          MaintenanceRow,
                          $MaintenanceEntriesTable,
                          OperationRow,
                          $MaintenanceOperationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MaintenanceEntriesTableReferences
                              ._maintenanceOperationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MaintenanceEntriesTableReferences(
                                db,
                                table,
                                p0,
                              ).maintenanceOperationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'entry_id',
                          typedResults: items,
                        ),
                      if (maintenanceJobsRefs)
                        await $_getPrefetchedDataByColumns<
                          MaintenanceRow,
                          $MaintenanceEntriesTable,
                          JobRow,
                          $MaintenanceJobsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MaintenanceEntriesTableReferences
                              ._maintenanceJobsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MaintenanceEntriesTableReferences(
                                db,
                                table,
                                p0,
                              ).maintenanceJobsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'entry_id',
                          typedResults: items,
                        ),
                      if (partsFittedRefs)
                        await $_getPrefetchedDataByColumns<
                          MaintenanceRow,
                          $MaintenanceEntriesTable,
                          FittedRow,
                          $PartsFittedTable
                        >(
                          currentTable: table,
                          referencedTable: $$MaintenanceEntriesTableReferences
                              ._partsFittedRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MaintenanceEntriesTableReferences(
                                db,
                                table,
                                p0,
                              ).partsFittedRefs,
                          currentColumn: 'id',
                          referencedColumn: 'entry_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$MaintenanceEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$RevizoDatabase,
      $MaintenanceEntriesTable,
      MaintenanceRow,
      $$MaintenanceEntriesTableFilterComposer,
      $$MaintenanceEntriesTableOrderingComposer,
      $$MaintenanceEntriesTableAnnotationComposer,
      $$MaintenanceEntriesTableCreateCompanionBuilder,
      $$MaintenanceEntriesTableUpdateCompanionBuilder,
      (MaintenanceRow, $$MaintenanceEntriesTableReferences),
      MaintenanceRow,
      PrefetchHooks Function({
        bool vehicleId,
        bool maintenanceOperationsRefs,
        bool maintenanceJobsRefs,
        bool partsFittedRefs,
      })
    >;
typedef $$MaintenanceOperationsTableCreateCompanionBuilder =
    MaintenanceOperationsCompanion Function({
      required String entryId,
      required int position,
      required String item,
      Value<int> rowid,
    });
typedef $$MaintenanceOperationsTableUpdateCompanionBuilder =
    MaintenanceOperationsCompanion Function({
      Value<String> entryId,
      Value<int> position,
      Value<String> item,
      Value<int> rowid,
    });

final class $$MaintenanceOperationsTableReferences
    extends
        BaseReferences<
          _$RevizoDatabase,
          $MaintenanceOperationsTable,
          OperationRow
        > {
  $$MaintenanceOperationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MaintenanceEntriesTable _entryIdTable(_$RevizoDatabase db) => db
      .maintenanceEntries
      .createAlias('maintenance_operations__entry_id__maintenance_entries__id');

  $$MaintenanceEntriesTableProcessedTableManager get entryId {
    final $_column = $_itemColumn<String>('entry_id')!;

    final manager = $$MaintenanceEntriesTableTableManager(
      $_db,
      $_db.maintenanceEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_entryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MaintenanceOperationsTableFilterComposer
    extends Composer<_$RevizoDatabase, $MaintenanceOperationsTable> {
  $$MaintenanceOperationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get item => $composableBuilder(
    column: $table.item,
    builder: (column) => ColumnFilters(column),
  );

  $$MaintenanceEntriesTableFilterComposer get entryId {
    final $$MaintenanceEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.maintenanceEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MaintenanceEntriesTableFilterComposer(
            $db: $db,
            $table: $db.maintenanceEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MaintenanceOperationsTableOrderingComposer
    extends Composer<_$RevizoDatabase, $MaintenanceOperationsTable> {
  $$MaintenanceOperationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get item => $composableBuilder(
    column: $table.item,
    builder: (column) => ColumnOrderings(column),
  );

  $$MaintenanceEntriesTableOrderingComposer get entryId {
    final $$MaintenanceEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.maintenanceEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MaintenanceEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.maintenanceEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MaintenanceOperationsTableAnnotationComposer
    extends Composer<_$RevizoDatabase, $MaintenanceOperationsTable> {
  $$MaintenanceOperationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get item =>
      $composableBuilder(column: $table.item, builder: (column) => column);

  $$MaintenanceEntriesTableAnnotationComposer get entryId {
    final $$MaintenanceEntriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.entryId,
          referencedTable: $db.maintenanceEntries,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MaintenanceEntriesTableAnnotationComposer(
                $db: $db,
                $table: $db.maintenanceEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$MaintenanceOperationsTableTableManager
    extends
        RootTableManager<
          _$RevizoDatabase,
          $MaintenanceOperationsTable,
          OperationRow,
          $$MaintenanceOperationsTableFilterComposer,
          $$MaintenanceOperationsTableOrderingComposer,
          $$MaintenanceOperationsTableAnnotationComposer,
          $$MaintenanceOperationsTableCreateCompanionBuilder,
          $$MaintenanceOperationsTableUpdateCompanionBuilder,
          (OperationRow, $$MaintenanceOperationsTableReferences),
          OperationRow,
          PrefetchHooks Function({bool entryId})
        > {
  $$MaintenanceOperationsTableTableManager(
    _$RevizoDatabase db,
    $MaintenanceOperationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MaintenanceOperationsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$MaintenanceOperationsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$MaintenanceOperationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> entryId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> item = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MaintenanceOperationsCompanion(
                entryId: entryId,
                position: position,
                item: item,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String entryId,
                required int position,
                required String item,
                Value<int> rowid = const Value.absent(),
              }) => MaintenanceOperationsCompanion.insert(
                entryId: entryId,
                position: position,
                item: item,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MaintenanceOperationsTable, OperationRow>(table),
                  $$MaintenanceOperationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({entryId = false}) {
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
                    if (entryId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.entryId,
                        referencedTable: $$MaintenanceOperationsTableReferences
                            ._entryIdTable(db),
                        referencedColumn: $$MaintenanceOperationsTableReferences
                            ._entryIdTable(db)
                            .id,
                      ) as T;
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

typedef $$MaintenanceOperationsTableProcessedTableManager =
    ProcessedTableManager<
      _$RevizoDatabase,
      $MaintenanceOperationsTable,
      OperationRow,
      $$MaintenanceOperationsTableFilterComposer,
      $$MaintenanceOperationsTableOrderingComposer,
      $$MaintenanceOperationsTableAnnotationComposer,
      $$MaintenanceOperationsTableCreateCompanionBuilder,
      $$MaintenanceOperationsTableUpdateCompanionBuilder,
      (OperationRow, $$MaintenanceOperationsTableReferences),
      OperationRow,
      PrefetchHooks Function({bool entryId})
    >;
typedef $$MaintenanceJobsTableCreateCompanionBuilder =
    MaintenanceJobsCompanion Function({
      required String entryId,
      required int position,
      required String operation,
      required String job,
      Value<String> otherText,
      Value<int?> remindEveryMonths,
      Value<int?> remindEveryKm,
      Value<int> rowid,
    });
typedef $$MaintenanceJobsTableUpdateCompanionBuilder =
    MaintenanceJobsCompanion Function({
      Value<String> entryId,
      Value<int> position,
      Value<String> operation,
      Value<String> job,
      Value<String> otherText,
      Value<int?> remindEveryMonths,
      Value<int?> remindEveryKm,
      Value<int> rowid,
    });

final class $$MaintenanceJobsTableReferences
    extends BaseReferences<_$RevizoDatabase, $MaintenanceJobsTable, JobRow> {
  $$MaintenanceJobsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MaintenanceEntriesTable _entryIdTable(_$RevizoDatabase db) => db
      .maintenanceEntries
      .createAlias('maintenance_jobs__entry_id__maintenance_entries__id');

  $$MaintenanceEntriesTableProcessedTableManager get entryId {
    final $_column = $_itemColumn<String>('entry_id')!;

    final manager = $$MaintenanceEntriesTableTableManager(
      $_db,
      $_db.maintenanceEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_entryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MaintenanceJobsTableFilterComposer
    extends Composer<_$RevizoDatabase, $MaintenanceJobsTable> {
  $$MaintenanceJobsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get job => $composableBuilder(
    column: $table.job,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get otherText => $composableBuilder(
    column: $table.otherText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get remindEveryMonths => $composableBuilder(
    column: $table.remindEveryMonths,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get remindEveryKm => $composableBuilder(
    column: $table.remindEveryKm,
    builder: (column) => ColumnFilters(column),
  );

  $$MaintenanceEntriesTableFilterComposer get entryId {
    final $$MaintenanceEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.maintenanceEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MaintenanceEntriesTableFilterComposer(
            $db: $db,
            $table: $db.maintenanceEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MaintenanceJobsTableOrderingComposer
    extends Composer<_$RevizoDatabase, $MaintenanceJobsTable> {
  $$MaintenanceJobsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operation => $composableBuilder(
    column: $table.operation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get job => $composableBuilder(
    column: $table.job,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get otherText => $composableBuilder(
    column: $table.otherText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get remindEveryMonths => $composableBuilder(
    column: $table.remindEveryMonths,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get remindEveryKm => $composableBuilder(
    column: $table.remindEveryKm,
    builder: (column) => ColumnOrderings(column),
  );

  $$MaintenanceEntriesTableOrderingComposer get entryId {
    final $$MaintenanceEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.maintenanceEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MaintenanceEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.maintenanceEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MaintenanceJobsTableAnnotationComposer
    extends Composer<_$RevizoDatabase, $MaintenanceJobsTable> {
  $$MaintenanceJobsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get operation =>
      $composableBuilder(column: $table.operation, builder: (column) => column);

  GeneratedColumn<String> get job =>
      $composableBuilder(column: $table.job, builder: (column) => column);

  GeneratedColumn<String> get otherText =>
      $composableBuilder(column: $table.otherText, builder: (column) => column);

  GeneratedColumn<int> get remindEveryMonths => $composableBuilder(
    column: $table.remindEveryMonths,
    builder: (column) => column,
  );

  GeneratedColumn<int> get remindEveryKm => $composableBuilder(
    column: $table.remindEveryKm,
    builder: (column) => column,
  );

  $$MaintenanceEntriesTableAnnotationComposer get entryId {
    final $$MaintenanceEntriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.entryId,
          referencedTable: $db.maintenanceEntries,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MaintenanceEntriesTableAnnotationComposer(
                $db: $db,
                $table: $db.maintenanceEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$MaintenanceJobsTableTableManager
    extends
        RootTableManager<
          _$RevizoDatabase,
          $MaintenanceJobsTable,
          JobRow,
          $$MaintenanceJobsTableFilterComposer,
          $$MaintenanceJobsTableOrderingComposer,
          $$MaintenanceJobsTableAnnotationComposer,
          $$MaintenanceJobsTableCreateCompanionBuilder,
          $$MaintenanceJobsTableUpdateCompanionBuilder,
          (JobRow, $$MaintenanceJobsTableReferences),
          JobRow,
          PrefetchHooks Function({bool entryId})
        > {
  $$MaintenanceJobsTableTableManager(
    _$RevizoDatabase db,
    $MaintenanceJobsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MaintenanceJobsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MaintenanceJobsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MaintenanceJobsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> entryId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> operation = const Value.absent(),
                Value<String> job = const Value.absent(),
                Value<String> otherText = const Value.absent(),
                Value<int?> remindEveryMonths = const Value.absent(),
                Value<int?> remindEveryKm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MaintenanceJobsCompanion(
                entryId: entryId,
                position: position,
                operation: operation,
                job: job,
                otherText: otherText,
                remindEveryMonths: remindEveryMonths,
                remindEveryKm: remindEveryKm,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String entryId,
                required int position,
                required String operation,
                required String job,
                Value<String> otherText = const Value.absent(),
                Value<int?> remindEveryMonths = const Value.absent(),
                Value<int?> remindEveryKm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MaintenanceJobsCompanion.insert(
                entryId: entryId,
                position: position,
                operation: operation,
                job: job,
                otherText: otherText,
                remindEveryMonths: remindEveryMonths,
                remindEveryKm: remindEveryKm,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MaintenanceJobsTable, JobRow>(table),
                  $$MaintenanceJobsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({entryId = false}) {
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
                    if (entryId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.entryId,
                        referencedTable: $$MaintenanceJobsTableReferences
                            ._entryIdTable(db),
                        referencedColumn: $$MaintenanceJobsTableReferences
                            ._entryIdTable(db)
                            .id,
                      ) as T;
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

typedef $$MaintenanceJobsTableProcessedTableManager =
    ProcessedTableManager<
      _$RevizoDatabase,
      $MaintenanceJobsTable,
      JobRow,
      $$MaintenanceJobsTableFilterComposer,
      $$MaintenanceJobsTableOrderingComposer,
      $$MaintenanceJobsTableAnnotationComposer,
      $$MaintenanceJobsTableCreateCompanionBuilder,
      $$MaintenanceJobsTableUpdateCompanionBuilder,
      (JobRow, $$MaintenanceJobsTableReferences),
      JobRow,
      PrefetchHooks Function({bool entryId})
    >;
typedef $$PartReferencesTableCreateCompanionBuilder =
    PartReferencesCompanion Function({
      required String id,
      required String vehicleId,
      required String type,
      Value<String> brand,
      Value<String?> reference,
      Value<String> notes,
      Value<String?> tyreSize,
      Value<String?> loadSpeed,
      Value<String?> model,
      Value<String?> season,
      Value<String?> product,
      Value<String?> viscosity,
      Value<String?> oilStandard,
      Value<String?> bulbType,
      Value<int?> lengthMm,
      Value<int?> secondLengthMm,
      Value<int?> capacityAh,
      Value<int?> coldCrankingA,
      Value<int> rowid,
    });
typedef $$PartReferencesTableUpdateCompanionBuilder =
    PartReferencesCompanion Function({
      Value<String> id,
      Value<String> vehicleId,
      Value<String> type,
      Value<String> brand,
      Value<String?> reference,
      Value<String> notes,
      Value<String?> tyreSize,
      Value<String?> loadSpeed,
      Value<String?> model,
      Value<String?> season,
      Value<String?> product,
      Value<String?> viscosity,
      Value<String?> oilStandard,
      Value<String?> bulbType,
      Value<int?> lengthMm,
      Value<int?> secondLengthMm,
      Value<int?> capacityAh,
      Value<int?> coldCrankingA,
      Value<int> rowid,
    });

final class $$PartReferencesTableReferences
    extends BaseReferences<_$RevizoDatabase, $PartReferencesTable, PartRow> {
  $$PartReferencesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $VehiclesTable _vehicleIdTable(_$RevizoDatabase db) =>
      db.vehicles.createAlias('part_references__vehicle_id__vehicles__id');

  $$VehiclesTableProcessedTableManager get vehicleId {
    final $_column = $_itemColumn<String>('vehicle_id')!;

    final manager = $$VehiclesTableTableManager(
      $_db,
      $_db.vehicles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_vehicleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$PartsFittedTable, List<FittedRow>>
  _partsFittedRefsTable(_$RevizoDatabase db) => MultiTypedResultKey.fromTable(
    db.partsFitted,
    aliasName: 'part_references__id__parts_fitted__part_id',
  );

  $$PartsFittedTableProcessedTableManager get partsFittedRefs {
    final manager = $$PartsFittedTableTableManager(
      $_db,
      $_db.partsFitted,
    ).filter((f) => f.partId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_partsFittedRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PartReferencesTableFilterComposer
    extends Composer<_$RevizoDatabase, $PartReferencesTable> {
  $$PartReferencesTableFilterComposer({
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

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tyreSize => $composableBuilder(
    column: $table.tyreSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get loadSpeed => $composableBuilder(
    column: $table.loadSpeed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get season => $composableBuilder(
    column: $table.season,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get product => $composableBuilder(
    column: $table.product,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get viscosity => $composableBuilder(
    column: $table.viscosity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get oilStandard => $composableBuilder(
    column: $table.oilStandard,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bulbType => $composableBuilder(
    column: $table.bulbType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lengthMm => $composableBuilder(
    column: $table.lengthMm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get secondLengthMm => $composableBuilder(
    column: $table.secondLengthMm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get capacityAh => $composableBuilder(
    column: $table.capacityAh,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get coldCrankingA => $composableBuilder(
    column: $table.coldCrankingA,
    builder: (column) => ColumnFilters(column),
  );

  $$VehiclesTableFilterComposer get vehicleId {
    final $$VehiclesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableFilterComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> partsFittedRefs(
    Expression<bool> Function($$PartsFittedTableFilterComposer f) f,
  ) {
    final $$PartsFittedTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.partsFitted,
      getReferencedColumn: (t) => t.partId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PartsFittedTableFilterComposer(
            $db: $db,
            $table: $db.partsFitted,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PartReferencesTableOrderingComposer
    extends Composer<_$RevizoDatabase, $PartReferencesTable> {
  $$PartReferencesTableOrderingComposer({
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

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tyreSize => $composableBuilder(
    column: $table.tyreSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get loadSpeed => $composableBuilder(
    column: $table.loadSpeed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get season => $composableBuilder(
    column: $table.season,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get product => $composableBuilder(
    column: $table.product,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get viscosity => $composableBuilder(
    column: $table.viscosity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get oilStandard => $composableBuilder(
    column: $table.oilStandard,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bulbType => $composableBuilder(
    column: $table.bulbType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lengthMm => $composableBuilder(
    column: $table.lengthMm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get secondLengthMm => $composableBuilder(
    column: $table.secondLengthMm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get capacityAh => $composableBuilder(
    column: $table.capacityAh,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get coldCrankingA => $composableBuilder(
    column: $table.coldCrankingA,
    builder: (column) => ColumnOrderings(column),
  );

  $$VehiclesTableOrderingComposer get vehicleId {
    final $$VehiclesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableOrderingComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PartReferencesTableAnnotationComposer
    extends Composer<_$RevizoDatabase, $PartReferencesTable> {
  $$PartReferencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get brand =>
      $composableBuilder(column: $table.brand, builder: (column) => column);

  GeneratedColumn<String> get reference =>
      $composableBuilder(column: $table.reference, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get tyreSize =>
      $composableBuilder(column: $table.tyreSize, builder: (column) => column);

  GeneratedColumn<String> get loadSpeed =>
      $composableBuilder(column: $table.loadSpeed, builder: (column) => column);

  GeneratedColumn<String> get model =>
      $composableBuilder(column: $table.model, builder: (column) => column);

  GeneratedColumn<String> get season =>
      $composableBuilder(column: $table.season, builder: (column) => column);

  GeneratedColumn<String> get product =>
      $composableBuilder(column: $table.product, builder: (column) => column);

  GeneratedColumn<String> get viscosity =>
      $composableBuilder(column: $table.viscosity, builder: (column) => column);

  GeneratedColumn<String> get oilStandard => $composableBuilder(
    column: $table.oilStandard,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bulbType =>
      $composableBuilder(column: $table.bulbType, builder: (column) => column);

  GeneratedColumn<int> get lengthMm =>
      $composableBuilder(column: $table.lengthMm, builder: (column) => column);

  GeneratedColumn<int> get secondLengthMm => $composableBuilder(
    column: $table.secondLengthMm,
    builder: (column) => column,
  );

  GeneratedColumn<int> get capacityAh => $composableBuilder(
    column: $table.capacityAh,
    builder: (column) => column,
  );

  GeneratedColumn<int> get coldCrankingA => $composableBuilder(
    column: $table.coldCrankingA,
    builder: (column) => column,
  );

  $$VehiclesTableAnnotationComposer get vehicleId {
    final $$VehiclesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableAnnotationComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> partsFittedRefs<T extends Object>(
    Expression<T> Function($$PartsFittedTableAnnotationComposer a) f,
  ) {
    final $$PartsFittedTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.partsFitted,
      getReferencedColumn: (t) => t.partId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PartsFittedTableAnnotationComposer(
            $db: $db,
            $table: $db.partsFitted,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PartReferencesTableTableManager
    extends
        RootTableManager<
          _$RevizoDatabase,
          $PartReferencesTable,
          PartRow,
          $$PartReferencesTableFilterComposer,
          $$PartReferencesTableOrderingComposer,
          $$PartReferencesTableAnnotationComposer,
          $$PartReferencesTableCreateCompanionBuilder,
          $$PartReferencesTableUpdateCompanionBuilder,
          (PartRow, $$PartReferencesTableReferences),
          PartRow,
          PrefetchHooks Function({bool vehicleId, bool partsFittedRefs})
        > {
  $$PartReferencesTableTableManager(
    _$RevizoDatabase db,
    $PartReferencesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PartReferencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PartReferencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PartReferencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> vehicleId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> brand = const Value.absent(),
                Value<String?> reference = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String?> tyreSize = const Value.absent(),
                Value<String?> loadSpeed = const Value.absent(),
                Value<String?> model = const Value.absent(),
                Value<String?> season = const Value.absent(),
                Value<String?> product = const Value.absent(),
                Value<String?> viscosity = const Value.absent(),
                Value<String?> oilStandard = const Value.absent(),
                Value<String?> bulbType = const Value.absent(),
                Value<int?> lengthMm = const Value.absent(),
                Value<int?> secondLengthMm = const Value.absent(),
                Value<int?> capacityAh = const Value.absent(),
                Value<int?> coldCrankingA = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PartReferencesCompanion(
                id: id,
                vehicleId: vehicleId,
                type: type,
                brand: brand,
                reference: reference,
                notes: notes,
                tyreSize: tyreSize,
                loadSpeed: loadSpeed,
                model: model,
                season: season,
                product: product,
                viscosity: viscosity,
                oilStandard: oilStandard,
                bulbType: bulbType,
                lengthMm: lengthMm,
                secondLengthMm: secondLengthMm,
                capacityAh: capacityAh,
                coldCrankingA: coldCrankingA,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String vehicleId,
                required String type,
                Value<String> brand = const Value.absent(),
                Value<String?> reference = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String?> tyreSize = const Value.absent(),
                Value<String?> loadSpeed = const Value.absent(),
                Value<String?> model = const Value.absent(),
                Value<String?> season = const Value.absent(),
                Value<String?> product = const Value.absent(),
                Value<String?> viscosity = const Value.absent(),
                Value<String?> oilStandard = const Value.absent(),
                Value<String?> bulbType = const Value.absent(),
                Value<int?> lengthMm = const Value.absent(),
                Value<int?> secondLengthMm = const Value.absent(),
                Value<int?> capacityAh = const Value.absent(),
                Value<int?> coldCrankingA = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PartReferencesCompanion.insert(
                id: id,
                vehicleId: vehicleId,
                type: type,
                brand: brand,
                reference: reference,
                notes: notes,
                tyreSize: tyreSize,
                loadSpeed: loadSpeed,
                model: model,
                season: season,
                product: product,
                viscosity: viscosity,
                oilStandard: oilStandard,
                bulbType: bulbType,
                lengthMm: lengthMm,
                secondLengthMm: secondLengthMm,
                capacityAh: capacityAh,
                coldCrankingA: coldCrankingA,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PartReferencesTable, PartRow>(table),
                  $$PartReferencesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({vehicleId = false, partsFittedRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (partsFittedRefs) db.partsFitted,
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
                        if (vehicleId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.vehicleId,
                            referencedTable: $$PartReferencesTableReferences
                                ._vehicleIdTable(db),
                            referencedColumn: $$PartReferencesTableReferences
                                ._vehicleIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (partsFittedRefs)
                        await $_getPrefetchedDataByColumns<
                          PartRow,
                          $PartReferencesTable,
                          FittedRow,
                          $PartsFittedTable
                        >(
                          currentTable: table,
                          referencedTable: $$PartReferencesTableReferences
                              ._partsFittedRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PartReferencesTableReferences(
                                db,
                                table,
                                p0,
                              ).partsFittedRefs,
                          currentColumn: 'id',
                          referencedColumn: 'part_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PartReferencesTableProcessedTableManager =
    ProcessedTableManager<
      _$RevizoDatabase,
      $PartReferencesTable,
      PartRow,
      $$PartReferencesTableFilterComposer,
      $$PartReferencesTableOrderingComposer,
      $$PartReferencesTableAnnotationComposer,
      $$PartReferencesTableCreateCompanionBuilder,
      $$PartReferencesTableUpdateCompanionBuilder,
      (PartRow, $$PartReferencesTableReferences),
      PartRow,
      PrefetchHooks Function({bool vehicleId, bool partsFittedRefs})
    >;
typedef $$PartsFittedTableCreateCompanionBuilder =
    PartsFittedCompanion Function({
      required String partId,
      required String entryId,
      Value<int> rowid,
    });
typedef $$PartsFittedTableUpdateCompanionBuilder =
    PartsFittedCompanion Function({
      Value<String> partId,
      Value<String> entryId,
      Value<int> rowid,
    });

final class $$PartsFittedTableReferences
    extends BaseReferences<_$RevizoDatabase, $PartsFittedTable, FittedRow> {
  $$PartsFittedTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PartReferencesTable _partIdTable(_$RevizoDatabase db) => db
      .partReferences
      .createAlias('parts_fitted__part_id__part_references__id');

  $$PartReferencesTableProcessedTableManager get partId {
    final $_column = $_itemColumn<String>('part_id')!;

    final manager = $$PartReferencesTableTableManager(
      $_db,
      $_db.partReferences,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_partIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $MaintenanceEntriesTable _entryIdTable(_$RevizoDatabase db) => db
      .maintenanceEntries
      .createAlias('parts_fitted__entry_id__maintenance_entries__id');

  $$MaintenanceEntriesTableProcessedTableManager get entryId {
    final $_column = $_itemColumn<String>('entry_id')!;

    final manager = $$MaintenanceEntriesTableTableManager(
      $_db,
      $_db.maintenanceEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_entryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PartsFittedTableFilterComposer
    extends Composer<_$RevizoDatabase, $PartsFittedTable> {
  $$PartsFittedTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$PartReferencesTableFilterComposer get partId {
    final $$PartReferencesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.partId,
      referencedTable: $db.partReferences,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PartReferencesTableFilterComposer(
            $db: $db,
            $table: $db.partReferences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MaintenanceEntriesTableFilterComposer get entryId {
    final $$MaintenanceEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.maintenanceEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MaintenanceEntriesTableFilterComposer(
            $db: $db,
            $table: $db.maintenanceEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PartsFittedTableOrderingComposer
    extends Composer<_$RevizoDatabase, $PartsFittedTable> {
  $$PartsFittedTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$PartReferencesTableOrderingComposer get partId {
    final $$PartReferencesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.partId,
      referencedTable: $db.partReferences,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PartReferencesTableOrderingComposer(
            $db: $db,
            $table: $db.partReferences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MaintenanceEntriesTableOrderingComposer get entryId {
    final $$MaintenanceEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.maintenanceEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MaintenanceEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.maintenanceEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PartsFittedTableAnnotationComposer
    extends Composer<_$RevizoDatabase, $PartsFittedTable> {
  $$PartsFittedTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$PartReferencesTableAnnotationComposer get partId {
    final $$PartReferencesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.partId,
      referencedTable: $db.partReferences,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PartReferencesTableAnnotationComposer(
            $db: $db,
            $table: $db.partReferences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MaintenanceEntriesTableAnnotationComposer get entryId {
    final $$MaintenanceEntriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.entryId,
          referencedTable: $db.maintenanceEntries,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MaintenanceEntriesTableAnnotationComposer(
                $db: $db,
                $table: $db.maintenanceEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$PartsFittedTableTableManager
    extends
        RootTableManager<
          _$RevizoDatabase,
          $PartsFittedTable,
          FittedRow,
          $$PartsFittedTableFilterComposer,
          $$PartsFittedTableOrderingComposer,
          $$PartsFittedTableAnnotationComposer,
          $$PartsFittedTableCreateCompanionBuilder,
          $$PartsFittedTableUpdateCompanionBuilder,
          (FittedRow, $$PartsFittedTableReferences),
          FittedRow,
          PrefetchHooks Function({bool partId, bool entryId})
        > {
  $$PartsFittedTableTableManager(_$RevizoDatabase db, $PartsFittedTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PartsFittedTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PartsFittedTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PartsFittedTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> partId = const Value.absent(),
                Value<String> entryId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PartsFittedCompanion(
                partId: partId,
                entryId: entryId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String partId,
                required String entryId,
                Value<int> rowid = const Value.absent(),
              }) => PartsFittedCompanion.insert(
                partId: partId,
                entryId: entryId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PartsFittedTable, FittedRow>(table),
                  $$PartsFittedTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({partId = false, entryId = false}) {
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
                    if (partId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.partId,
                        referencedTable: $$PartsFittedTableReferences
                            ._partIdTable(db),
                        referencedColumn: $$PartsFittedTableReferences
                            ._partIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (entryId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.entryId,
                        referencedTable: $$PartsFittedTableReferences
                            ._entryIdTable(db),
                        referencedColumn: $$PartsFittedTableReferences
                            ._entryIdTable(db)
                            .id,
                      ) as T;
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

typedef $$PartsFittedTableProcessedTableManager =
    ProcessedTableManager<
      _$RevizoDatabase,
      $PartsFittedTable,
      FittedRow,
      $$PartsFittedTableFilterComposer,
      $$PartsFittedTableOrderingComposer,
      $$PartsFittedTableAnnotationComposer,
      $$PartsFittedTableCreateCompanionBuilder,
      $$PartsFittedTableUpdateCompanionBuilder,
      (FittedRow, $$PartsFittedTableReferences),
      FittedRow,
      PrefetchHooks Function({bool partId, bool entryId})
    >;
typedef $$TestVisitsTableCreateCompanionBuilder = TestVisitsCompanion Function({
  required String id,
  required String vehicleId,
  required String date,
  required int mileage,
  required String result,
  Value<String> centre,
  Value<String> location,
  Value<int?> costCents,
  Value<String> notes,
  Value<String?> reinspectionOf,
  Value<int> rowid,
});
typedef $$TestVisitsTableUpdateCompanionBuilder = TestVisitsCompanion Function({
  Value<String> id,
  Value<String> vehicleId,
  Value<String> date,
  Value<int> mileage,
  Value<String> result,
  Value<String> centre,
  Value<String> location,
  Value<int?> costCents,
  Value<String> notes,
  Value<String?> reinspectionOf,
  Value<int> rowid,
});

final class $$TestVisitsTableReferences
    extends BaseReferences<_$RevizoDatabase, $TestVisitsTable, TestRow> {
  $$TestVisitsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $VehiclesTable _vehicleIdTable(_$RevizoDatabase db) =>
      db.vehicles.createAlias('roadworthiness_tests__vehicle_id__vehicles__id');

  $$VehiclesTableProcessedTableManager get vehicleId {
    final $_column = $_itemColumn<String>('vehicle_id')!;

    final manager = $$VehiclesTableTableManager(
      $_db,
      $_db.vehicles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_vehicleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TestVisitsTable _reinspectionOfTable(_$RevizoDatabase db) =>
      db.testVisits.createAlias(
        'roadworthiness_tests__reinspection_of__roadworthiness_tests__id',
      );

  $$TestVisitsTableProcessedTableManager? get reinspectionOf {
    final $_column = $_itemColumn<String>('reinspection_of');
    if ($_column == null) return null;
    final manager = $$TestVisitsTableTableManager(
      $_db,
      $_db.testVisits,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_reinspectionOfTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TestVisitsTableFilterComposer
    extends Composer<_$RevizoDatabase, $TestVisitsTable> {
  $$TestVisitsTableFilterComposer({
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

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get mileage => $composableBuilder(
    column: $table.mileage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get result => $composableBuilder(
    column: $table.result,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get centre => $composableBuilder(
    column: $table.centre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get costCents => $composableBuilder(
    column: $table.costCents,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  $$VehiclesTableFilterComposer get vehicleId {
    final $$VehiclesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableFilterComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TestVisitsTableFilterComposer get reinspectionOf {
    final $$TestVisitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reinspectionOf,
      referencedTable: $db.testVisits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TestVisitsTableFilterComposer(
            $db: $db,
            $table: $db.testVisits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TestVisitsTableOrderingComposer
    extends Composer<_$RevizoDatabase, $TestVisitsTable> {
  $$TestVisitsTableOrderingComposer({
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

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get mileage => $composableBuilder(
    column: $table.mileage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get result => $composableBuilder(
    column: $table.result,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get centre => $composableBuilder(
    column: $table.centre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get location => $composableBuilder(
    column: $table.location,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get costCents => $composableBuilder(
    column: $table.costCents,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  $$VehiclesTableOrderingComposer get vehicleId {
    final $$VehiclesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableOrderingComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TestVisitsTableOrderingComposer get reinspectionOf {
    final $$TestVisitsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reinspectionOf,
      referencedTable: $db.testVisits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TestVisitsTableOrderingComposer(
            $db: $db,
            $table: $db.testVisits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TestVisitsTableAnnotationComposer
    extends Composer<_$RevizoDatabase, $TestVisitsTable> {
  $$TestVisitsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get mileage =>
      $composableBuilder(column: $table.mileage, builder: (column) => column);

  GeneratedColumn<String> get result =>
      $composableBuilder(column: $table.result, builder: (column) => column);

  GeneratedColumn<String> get centre =>
      $composableBuilder(column: $table.centre, builder: (column) => column);

  GeneratedColumn<String> get location =>
      $composableBuilder(column: $table.location, builder: (column) => column);

  GeneratedColumn<int> get costCents =>
      $composableBuilder(column: $table.costCents, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  $$VehiclesTableAnnotationComposer get vehicleId {
    final $$VehiclesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.vehicleId,
      referencedTable: $db.vehicles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VehiclesTableAnnotationComposer(
            $db: $db,
            $table: $db.vehicles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TestVisitsTableAnnotationComposer get reinspectionOf {
    final $$TestVisitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reinspectionOf,
      referencedTable: $db.testVisits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TestVisitsTableAnnotationComposer(
            $db: $db,
            $table: $db.testVisits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TestVisitsTableTableManager
    extends
        RootTableManager<
          _$RevizoDatabase,
          $TestVisitsTable,
          TestRow,
          $$TestVisitsTableFilterComposer,
          $$TestVisitsTableOrderingComposer,
          $$TestVisitsTableAnnotationComposer,
          $$TestVisitsTableCreateCompanionBuilder,
          $$TestVisitsTableUpdateCompanionBuilder,
          (TestRow, $$TestVisitsTableReferences),
          TestRow,
          PrefetchHooks Function({bool vehicleId, bool reinspectionOf})
        > {
  $$TestVisitsTableTableManager(_$RevizoDatabase db, $TestVisitsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TestVisitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TestVisitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TestVisitsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> vehicleId = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<int> mileage = const Value.absent(),
                Value<String> result = const Value.absent(),
                Value<String> centre = const Value.absent(),
                Value<String> location = const Value.absent(),
                Value<int?> costCents = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String?> reinspectionOf = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TestVisitsCompanion(
                id: id,
                vehicleId: vehicleId,
                date: date,
                mileage: mileage,
                result: result,
                centre: centre,
                location: location,
                costCents: costCents,
                notes: notes,
                reinspectionOf: reinspectionOf,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String vehicleId,
                required String date,
                required int mileage,
                required String result,
                Value<String> centre = const Value.absent(),
                Value<String> location = const Value.absent(),
                Value<int?> costCents = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String?> reinspectionOf = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TestVisitsCompanion.insert(
                id: id,
                vehicleId: vehicleId,
                date: date,
                mileage: mileage,
                result: result,
                centre: centre,
                location: location,
                costCents: costCents,
                notes: notes,
                reinspectionOf: reinspectionOf,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TestVisitsTable, TestRow>(table),
                  $$TestVisitsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({vehicleId = false, reinspectionOf = false}) {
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
                    if (vehicleId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.vehicleId,
                        referencedTable: $$TestVisitsTableReferences
                            ._vehicleIdTable(db),
                        referencedColumn: $$TestVisitsTableReferences
                            ._vehicleIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (reinspectionOf) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.reinspectionOf,
                        referencedTable: $$TestVisitsTableReferences
                            ._reinspectionOfTable(db),
                        referencedColumn: $$TestVisitsTableReferences
                            ._reinspectionOfTable(db)
                            .id,
                      ) as T;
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

typedef $$TestVisitsTableProcessedTableManager =
    ProcessedTableManager<
      _$RevizoDatabase,
      $TestVisitsTable,
      TestRow,
      $$TestVisitsTableFilterComposer,
      $$TestVisitsTableOrderingComposer,
      $$TestVisitsTableAnnotationComposer,
      $$TestVisitsTableCreateCompanionBuilder,
      $$TestVisitsTableUpdateCompanionBuilder,
      (TestRow, $$TestVisitsTableReferences),
      TestRow,
      PrefetchHooks Function({bool vehicleId, bool reinspectionOf})
    >;

class $RevizoDatabaseManager {
  final _$RevizoDatabase _db;
  $RevizoDatabaseManager(this._db);
  $$VehiclesTableTableManager get vehicles =>
      $$VehiclesTableTableManager(_db, _db.vehicles);
  $$MaintenanceEntriesTableTableManager get maintenanceEntries =>
      $$MaintenanceEntriesTableTableManager(_db, _db.maintenanceEntries);
  $$MaintenanceOperationsTableTableManager get maintenanceOperations =>
      $$MaintenanceOperationsTableTableManager(_db, _db.maintenanceOperations);
  $$MaintenanceJobsTableTableManager get maintenanceJobs =>
      $$MaintenanceJobsTableTableManager(_db, _db.maintenanceJobs);
  $$PartReferencesTableTableManager get partReferences =>
      $$PartReferencesTableTableManager(_db, _db.partReferences);
  $$PartsFittedTableTableManager get partsFitted =>
      $$PartsFittedTableTableManager(_db, _db.partsFitted);
  $$TestVisitsTableTableManager get testVisits =>
      $$TestVisitsTableTableManager(_db, _db.testVisits);
}
