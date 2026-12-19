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
          ..write('mileage: $mileage')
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
          other.mileage == this.mileage);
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
          ..write('testResult: $testResult')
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
          other.testResult == this.testResult);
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
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _maintenanceIdMeta = const VerificationMeta(
    'maintenanceId',
  );
  @override
  late final GeneratedColumn<String> maintenanceId = GeneratedColumn<String>(
    'maintenance_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES maintenance_entries (id) ON DELETE SET NULL',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    vehicleId,
    type,
    brand,
    reference,
    notes,
    maintenanceId,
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
    } else if (isInserting) {
      context.missing(_referenceMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('maintenance_id')) {
      context.handle(
        _maintenanceIdMeta,
        maintenanceId.isAcceptableOrUnknown(
          data['maintenance_id']!,
          _maintenanceIdMeta,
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
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      maintenanceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}maintenance_id'],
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
  final String reference;
  final String notes;
  final String? maintenanceId;
  const PartRow({
    required this.id,
    required this.vehicleId,
    required this.type,
    required this.brand,
    required this.reference,
    required this.notes,
    this.maintenanceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['vehicle_id'] = Variable<String>(vehicleId);
    map['type'] = Variable<String>(type);
    map['brand'] = Variable<String>(brand);
    map['reference'] = Variable<String>(reference);
    map['notes'] = Variable<String>(notes);
    if (!nullToAbsent || maintenanceId != null) {
      map['maintenance_id'] = Variable<String>(maintenanceId);
    }
    return map;
  }

  PartReferencesCompanion toCompanion(bool nullToAbsent) {
    return PartReferencesCompanion(
      id: Value(id),
      vehicleId: Value(vehicleId),
      type: Value(type),
      brand: Value(brand),
      reference: Value(reference),
      notes: Value(notes),
      maintenanceId: maintenanceId == null && nullToAbsent
          ? const Value.absent()
          : Value(maintenanceId),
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
      reference: serializer.fromJson<String>(json['reference']),
      notes: serializer.fromJson<String>(json['notes']),
      maintenanceId: serializer.fromJson<String?>(json['maintenanceId']),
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
      'reference': serializer.toJson<String>(reference),
      'notes': serializer.toJson<String>(notes),
      'maintenanceId': serializer.toJson<String?>(maintenanceId),
    };
  }

  PartRow copyWith({
    String? id,
    String? vehicleId,
    String? type,
    String? brand,
    String? reference,
    String? notes,
    Value<String?> maintenanceId = const Value.absent(),
  }) => PartRow(
    id: id ?? this.id,
    vehicleId: vehicleId ?? this.vehicleId,
    type: type ?? this.type,
    brand: brand ?? this.brand,
    reference: reference ?? this.reference,
    notes: notes ?? this.notes,
    maintenanceId: maintenanceId.present
        ? maintenanceId.value
        : this.maintenanceId,
  );
  PartRow copyWithCompanion(PartReferencesCompanion data) {
    return PartRow(
      id: data.id.present ? data.id.value : this.id,
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      type: data.type.present ? data.type.value : this.type,
      brand: data.brand.present ? data.brand.value : this.brand,
      reference: data.reference.present ? data.reference.value : this.reference,
      notes: data.notes.present ? data.notes.value : this.notes,
      maintenanceId: data.maintenanceId.present
          ? data.maintenanceId.value
          : this.maintenanceId,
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
          ..write('maintenanceId: $maintenanceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, vehicleId, type, brand, reference, notes, maintenanceId);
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
          other.maintenanceId == this.maintenanceId);
}

class PartReferencesCompanion extends UpdateCompanion<PartRow> {
  final Value<String> id;
  final Value<String> vehicleId;
  final Value<String> type;
  final Value<String> brand;
  final Value<String> reference;
  final Value<String> notes;
  final Value<String?> maintenanceId;
  final Value<int> rowid;
  const PartReferencesCompanion({
    this.id = const Value.absent(),
    this.vehicleId = const Value.absent(),
    this.type = const Value.absent(),
    this.brand = const Value.absent(),
    this.reference = const Value.absent(),
    this.notes = const Value.absent(),
    this.maintenanceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PartReferencesCompanion.insert({
    required String id,
    required String vehicleId,
    required String type,
    this.brand = const Value.absent(),
    required String reference,
    this.notes = const Value.absent(),
    this.maintenanceId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       vehicleId = Value(vehicleId),
       type = Value(type),
       reference = Value(reference);
  static Insertable<PartRow> custom({
    Expression<String>? id,
    Expression<String>? vehicleId,
    Expression<String>? type,
    Expression<String>? brand,
    Expression<String>? reference,
    Expression<String>? notes,
    Expression<String>? maintenanceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (type != null) 'type': type,
      if (brand != null) 'brand': brand,
      if (reference != null) 'reference': reference,
      if (notes != null) 'notes': notes,
      if (maintenanceId != null) 'maintenance_id': maintenanceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PartReferencesCompanion copyWith({
    Value<String>? id,
    Value<String>? vehicleId,
    Value<String>? type,
    Value<String>? brand,
    Value<String>? reference,
    Value<String>? notes,
    Value<String?>? maintenanceId,
    Value<int>? rowid,
  }) {
    return PartReferencesCompanion(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      type: type ?? this.type,
      brand: brand ?? this.brand,
      reference: reference ?? this.reference,
      notes: notes ?? this.notes,
      maintenanceId: maintenanceId ?? this.maintenanceId,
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
    if (maintenanceId.present) {
      map['maintenance_id'] = Variable<String>(maintenanceId.value);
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
          ..write('maintenanceId: $maintenanceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ServiceIntervalsTable extends ServiceIntervals
    with TableInfo<$ServiceIntervalsTable, IntervalRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ServiceIntervalsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _itemMeta = const VerificationMeta('item');
  @override
  late final GeneratedColumn<String> item = GeneratedColumn<String>(
    'item',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _everyKmMeta = const VerificationMeta(
    'everyKm',
  );
  @override
  late final GeneratedColumn<int> everyKm = GeneratedColumn<int>(
    'every_km',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _everyMonthsMeta = const VerificationMeta(
    'everyMonths',
  );
  @override
  late final GeneratedColumn<int> everyMonths = GeneratedColumn<int>(
    'every_months',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    vehicleId,
    item,
    everyKm,
    everyMonths,
    enabled,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'service_intervals';
  @override
  VerificationContext validateIntegrity(
    Insertable<IntervalRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('vehicle_id')) {
      context.handle(
        _vehicleIdMeta,
        vehicleId.isAcceptableOrUnknown(data['vehicle_id']!, _vehicleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_vehicleIdMeta);
    }
    if (data.containsKey('item')) {
      context.handle(
        _itemMeta,
        item.isAcceptableOrUnknown(data['item']!, _itemMeta),
      );
    } else if (isInserting) {
      context.missing(_itemMeta);
    }
    if (data.containsKey('every_km')) {
      context.handle(
        _everyKmMeta,
        everyKm.isAcceptableOrUnknown(data['every_km']!, _everyKmMeta),
      );
    }
    if (data.containsKey('every_months')) {
      context.handle(
        _everyMonthsMeta,
        everyMonths.isAcceptableOrUnknown(
          data['every_months']!,
          _everyMonthsMeta,
        ),
      );
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {vehicleId, item};
  @override
  IntervalRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return IntervalRow(
      vehicleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vehicle_id'],
      )!,
      item: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item'],
      )!,
      everyKm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}every_km'],
      ),
      everyMonths: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}every_months'],
      ),
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
    );
  }

  @override
  $ServiceIntervalsTable createAlias(String alias) {
    return $ServiceIntervalsTable(attachedDatabase, alias);
  }
}

class IntervalRow extends DataClass implements Insertable<IntervalRow> {
  final String vehicleId;
  final String item;
  final int? everyKm;
  final int? everyMonths;
  final bool enabled;
  const IntervalRow({
    required this.vehicleId,
    required this.item,
    this.everyKm,
    this.everyMonths,
    required this.enabled,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['vehicle_id'] = Variable<String>(vehicleId);
    map['item'] = Variable<String>(item);
    if (!nullToAbsent || everyKm != null) {
      map['every_km'] = Variable<int>(everyKm);
    }
    if (!nullToAbsent || everyMonths != null) {
      map['every_months'] = Variable<int>(everyMonths);
    }
    map['enabled'] = Variable<bool>(enabled);
    return map;
  }

  ServiceIntervalsCompanion toCompanion(bool nullToAbsent) {
    return ServiceIntervalsCompanion(
      vehicleId: Value(vehicleId),
      item: Value(item),
      everyKm: everyKm == null && nullToAbsent
          ? const Value.absent()
          : Value(everyKm),
      everyMonths: everyMonths == null && nullToAbsent
          ? const Value.absent()
          : Value(everyMonths),
      enabled: Value(enabled),
    );
  }

  factory IntervalRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return IntervalRow(
      vehicleId: serializer.fromJson<String>(json['vehicleId']),
      item: serializer.fromJson<String>(json['item']),
      everyKm: serializer.fromJson<int?>(json['everyKm']),
      everyMonths: serializer.fromJson<int?>(json['everyMonths']),
      enabled: serializer.fromJson<bool>(json['enabled']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'vehicleId': serializer.toJson<String>(vehicleId),
      'item': serializer.toJson<String>(item),
      'everyKm': serializer.toJson<int?>(everyKm),
      'everyMonths': serializer.toJson<int?>(everyMonths),
      'enabled': serializer.toJson<bool>(enabled),
    };
  }

  IntervalRow copyWith({
    String? vehicleId,
    String? item,
    Value<int?> everyKm = const Value.absent(),
    Value<int?> everyMonths = const Value.absent(),
    bool? enabled,
  }) => IntervalRow(
    vehicleId: vehicleId ?? this.vehicleId,
    item: item ?? this.item,
    everyKm: everyKm.present ? everyKm.value : this.everyKm,
    everyMonths: everyMonths.present ? everyMonths.value : this.everyMonths,
    enabled: enabled ?? this.enabled,
  );
  IntervalRow copyWithCompanion(ServiceIntervalsCompanion data) {
    return IntervalRow(
      vehicleId: data.vehicleId.present ? data.vehicleId.value : this.vehicleId,
      item: data.item.present ? data.item.value : this.item,
      everyKm: data.everyKm.present ? data.everyKm.value : this.everyKm,
      everyMonths: data.everyMonths.present
          ? data.everyMonths.value
          : this.everyMonths,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
    );
  }

  @override
  String toString() {
    return (StringBuffer('IntervalRow(')
          ..write('vehicleId: $vehicleId, ')
          ..write('item: $item, ')
          ..write('everyKm: $everyKm, ')
          ..write('everyMonths: $everyMonths, ')
          ..write('enabled: $enabled')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(vehicleId, item, everyKm, everyMonths, enabled);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is IntervalRow &&
          other.vehicleId == this.vehicleId &&
          other.item == this.item &&
          other.everyKm == this.everyKm &&
          other.everyMonths == this.everyMonths &&
          other.enabled == this.enabled);
}

class ServiceIntervalsCompanion extends UpdateCompanion<IntervalRow> {
  final Value<String> vehicleId;
  final Value<String> item;
  final Value<int?> everyKm;
  final Value<int?> everyMonths;
  final Value<bool> enabled;
  final Value<int> rowid;
  const ServiceIntervalsCompanion({
    this.vehicleId = const Value.absent(),
    this.item = const Value.absent(),
    this.everyKm = const Value.absent(),
    this.everyMonths = const Value.absent(),
    this.enabled = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ServiceIntervalsCompanion.insert({
    required String vehicleId,
    required String item,
    this.everyKm = const Value.absent(),
    this.everyMonths = const Value.absent(),
    this.enabled = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : vehicleId = Value(vehicleId),
       item = Value(item);
  static Insertable<IntervalRow> custom({
    Expression<String>? vehicleId,
    Expression<String>? item,
    Expression<int>? everyKm,
    Expression<int>? everyMonths,
    Expression<bool>? enabled,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (vehicleId != null) 'vehicle_id': vehicleId,
      if (item != null) 'item': item,
      if (everyKm != null) 'every_km': everyKm,
      if (everyMonths != null) 'every_months': everyMonths,
      if (enabled != null) 'enabled': enabled,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ServiceIntervalsCompanion copyWith({
    Value<String>? vehicleId,
    Value<String>? item,
    Value<int?>? everyKm,
    Value<int?>? everyMonths,
    Value<bool>? enabled,
    Value<int>? rowid,
  }) {
    return ServiceIntervalsCompanion(
      vehicleId: vehicleId ?? this.vehicleId,
      item: item ?? this.item,
      everyKm: everyKm ?? this.everyKm,
      everyMonths: everyMonths ?? this.everyMonths,
      enabled: enabled ?? this.enabled,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (vehicleId.present) {
      map['vehicle_id'] = Variable<String>(vehicleId.value);
    }
    if (item.present) {
      map['item'] = Variable<String>(item.value);
    }
    if (everyKm.present) {
      map['every_km'] = Variable<int>(everyKm.value);
    }
    if (everyMonths.present) {
      map['every_months'] = Variable<int>(everyMonths.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ServiceIntervalsCompanion(')
          ..write('vehicleId: $vehicleId, ')
          ..write('item: $item, ')
          ..write('everyKm: $everyKm, ')
          ..write('everyMonths: $everyMonths, ')
          ..write('enabled: $enabled, ')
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
  late final $PartReferencesTable partReferences = $PartReferencesTable(this);
  late final $ServiceIntervalsTable serviceIntervals = $ServiceIntervalsTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    vehicles,
    maintenanceEntries,
    maintenanceOperations,
    partReferences,
    serviceIntervals,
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
        'vehicles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('part_references', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'maintenance_entries',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('part_references', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'vehicles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('service_intervals', kind: UpdateKind.delete)],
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

  static MultiTypedResultKey<$ServiceIntervalsTable, List<IntervalRow>>
  _serviceIntervalsRefsTable(_$RevizoDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.serviceIntervals,
        aliasName: 'vehicles__id__service_intervals__vehicle_id',
      );

  $$ServiceIntervalsTableProcessedTableManager get serviceIntervalsRefs {
    final manager = $$ServiceIntervalsTableTableManager(
      $_db,
      $_db.serviceIntervals,
    ).filter((f) => f.vehicleId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _serviceIntervalsRefsTable($_db),
    );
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

  Expression<bool> serviceIntervalsRefs(
    Expression<bool> Function($$ServiceIntervalsTableFilterComposer f) f,
  ) {
    final $$ServiceIntervalsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.serviceIntervals,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServiceIntervalsTableFilterComposer(
            $db: $db,
            $table: $db.serviceIntervals,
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

  Expression<T> serviceIntervalsRefs<T extends Object>(
    Expression<T> Function($$ServiceIntervalsTableAnnotationComposer a) f,
  ) {
    final $$ServiceIntervalsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.serviceIntervals,
      getReferencedColumn: (t) => t.vehicleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ServiceIntervalsTableAnnotationComposer(
            $db: $db,
            $table: $db.serviceIntervals,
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
            bool serviceIntervalsRefs,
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
                serviceIntervalsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (maintenanceEntriesRefs) db.maintenanceEntries,
                    if (partReferencesRefs) db.partReferences,
                    if (serviceIntervalsRefs) db.serviceIntervals,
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
                      if (serviceIntervalsRefs)
                        await $_getPrefetchedDataByColumns<
                          VehicleRow,
                          $VehiclesTable,
                          IntervalRow,
                          $ServiceIntervalsTable
                        >(
                          currentTable: table,
                          referencedTable: $$VehiclesTableReferences
                              ._serviceIntervalsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VehiclesTableReferences(
                                db,
                                table,
                                p0,
                              ).serviceIntervalsRefs,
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
        bool serviceIntervalsRefs,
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

  static MultiTypedResultKey<$PartReferencesTable, List<PartRow>>
  _partReferencesRefsTable(_$RevizoDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.partReferences,
        aliasName: 'maintenance_entries__id__part_references__maintenance_id',
      );

  $$PartReferencesTableProcessedTableManager get partReferencesRefs {
    final manager = $$PartReferencesTableTableManager(
      $_db,
      $_db.partReferences,
    ).filter((f) => f.maintenanceId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_partReferencesRefsTable($_db));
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

  Expression<bool> partReferencesRefs(
    Expression<bool> Function($$PartReferencesTableFilterComposer f) f,
  ) {
    final $$PartReferencesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.partReferences,
      getReferencedColumn: (t) => t.maintenanceId,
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

  Expression<T> partReferencesRefs<T extends Object>(
    Expression<T> Function($$PartReferencesTableAnnotationComposer a) f,
  ) {
    final $$PartReferencesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.partReferences,
      getReferencedColumn: (t) => t.maintenanceId,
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
            bool partReferencesRefs,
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
                partReferencesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (maintenanceOperationsRefs) db.maintenanceOperations,
                    if (partReferencesRefs) db.partReferences,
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
                      if (partReferencesRefs)
                        await $_getPrefetchedDataByColumns<
                          MaintenanceRow,
                          $MaintenanceEntriesTable,
                          PartRow,
                          $PartReferencesTable
                        >(
                          currentTable: table,
                          referencedTable: $$MaintenanceEntriesTableReferences
                              ._partReferencesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MaintenanceEntriesTableReferences(
                                db,
                                table,
                                p0,
                              ).partReferencesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'maintenance_id',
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
        bool partReferencesRefs,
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
typedef $$PartReferencesTableCreateCompanionBuilder =
    PartReferencesCompanion Function({
      required String id,
      required String vehicleId,
      required String type,
      Value<String> brand,
      required String reference,
      Value<String> notes,
      Value<String?> maintenanceId,
      Value<int> rowid,
    });
typedef $$PartReferencesTableUpdateCompanionBuilder =
    PartReferencesCompanion Function({
      Value<String> id,
      Value<String> vehicleId,
      Value<String> type,
      Value<String> brand,
      Value<String> reference,
      Value<String> notes,
      Value<String?> maintenanceId,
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

  static $MaintenanceEntriesTable _maintenanceIdTable(_$RevizoDatabase db) => db
      .maintenanceEntries
      .createAlias('part_references__maintenance_id__maintenance_entries__id');

  $$MaintenanceEntriesTableProcessedTableManager? get maintenanceId {
    final $_column = $_itemColumn<String>('maintenance_id');
    if ($_column == null) return null;
    final manager = $$MaintenanceEntriesTableTableManager(
      $_db,
      $_db.maintenanceEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_maintenanceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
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

  $$MaintenanceEntriesTableFilterComposer get maintenanceId {
    final $$MaintenanceEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.maintenanceId,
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

  $$MaintenanceEntriesTableOrderingComposer get maintenanceId {
    final $$MaintenanceEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.maintenanceId,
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

  $$MaintenanceEntriesTableAnnotationComposer get maintenanceId {
    final $$MaintenanceEntriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.maintenanceId,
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
          PrefetchHooks Function({bool vehicleId, bool maintenanceId})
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
                Value<String> reference = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String?> maintenanceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PartReferencesCompanion(
                id: id,
                vehicleId: vehicleId,
                type: type,
                brand: brand,
                reference: reference,
                notes: notes,
                maintenanceId: maintenanceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String vehicleId,
                required String type,
                Value<String> brand = const Value.absent(),
                required String reference,
                Value<String> notes = const Value.absent(),
                Value<String?> maintenanceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PartReferencesCompanion.insert(
                id: id,
                vehicleId: vehicleId,
                type: type,
                brand: brand,
                reference: reference,
                notes: notes,
                maintenanceId: maintenanceId,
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
          prefetchHooksCallback: ({vehicleId = false, maintenanceId = false}) {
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
                        referencedTable: $$PartReferencesTableReferences
                            ._vehicleIdTable(db),
                        referencedColumn: $$PartReferencesTableReferences
                            ._vehicleIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (maintenanceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.maintenanceId,
                        referencedTable: $$PartReferencesTableReferences
                            ._maintenanceIdTable(db),
                        referencedColumn: $$PartReferencesTableReferences
                            ._maintenanceIdTable(db)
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
      PrefetchHooks Function({bool vehicleId, bool maintenanceId})
    >;
typedef $$ServiceIntervalsTableCreateCompanionBuilder =
    ServiceIntervalsCompanion Function({
      required String vehicleId,
      required String item,
      Value<int?> everyKm,
      Value<int?> everyMonths,
      Value<bool> enabled,
      Value<int> rowid,
    });
typedef $$ServiceIntervalsTableUpdateCompanionBuilder =
    ServiceIntervalsCompanion Function({
      Value<String> vehicleId,
      Value<String> item,
      Value<int?> everyKm,
      Value<int?> everyMonths,
      Value<bool> enabled,
      Value<int> rowid,
    });

final class $$ServiceIntervalsTableReferences
    extends
        BaseReferences<_$RevizoDatabase, $ServiceIntervalsTable, IntervalRow> {
  $$ServiceIntervalsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $VehiclesTable _vehicleIdTable(_$RevizoDatabase db) =>
      db.vehicles.createAlias('service_intervals__vehicle_id__vehicles__id');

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
}

class $$ServiceIntervalsTableFilterComposer
    extends Composer<_$RevizoDatabase, $ServiceIntervalsTable> {
  $$ServiceIntervalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get item => $composableBuilder(
    column: $table.item,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get everyKm => $composableBuilder(
    column: $table.everyKm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get everyMonths => $composableBuilder(
    column: $table.everyMonths,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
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
}

class $$ServiceIntervalsTableOrderingComposer
    extends Composer<_$RevizoDatabase, $ServiceIntervalsTable> {
  $$ServiceIntervalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get item => $composableBuilder(
    column: $table.item,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get everyKm => $composableBuilder(
    column: $table.everyKm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get everyMonths => $composableBuilder(
    column: $table.everyMonths,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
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

class $$ServiceIntervalsTableAnnotationComposer
    extends Composer<_$RevizoDatabase, $ServiceIntervalsTable> {
  $$ServiceIntervalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get item =>
      $composableBuilder(column: $table.item, builder: (column) => column);

  GeneratedColumn<int> get everyKm =>
      $composableBuilder(column: $table.everyKm, builder: (column) => column);

  GeneratedColumn<int> get everyMonths => $composableBuilder(
    column: $table.everyMonths,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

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
}

class $$ServiceIntervalsTableTableManager
    extends
        RootTableManager<
          _$RevizoDatabase,
          $ServiceIntervalsTable,
          IntervalRow,
          $$ServiceIntervalsTableFilterComposer,
          $$ServiceIntervalsTableOrderingComposer,
          $$ServiceIntervalsTableAnnotationComposer,
          $$ServiceIntervalsTableCreateCompanionBuilder,
          $$ServiceIntervalsTableUpdateCompanionBuilder,
          (IntervalRow, $$ServiceIntervalsTableReferences),
          IntervalRow,
          PrefetchHooks Function({bool vehicleId})
        > {
  $$ServiceIntervalsTableTableManager(
    _$RevizoDatabase db,
    $ServiceIntervalsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ServiceIntervalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ServiceIntervalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ServiceIntervalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> vehicleId = const Value.absent(),
                Value<String> item = const Value.absent(),
                Value<int?> everyKm = const Value.absent(),
                Value<int?> everyMonths = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ServiceIntervalsCompanion(
                vehicleId: vehicleId,
                item: item,
                everyKm: everyKm,
                everyMonths: everyMonths,
                enabled: enabled,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String vehicleId,
                required String item,
                Value<int?> everyKm = const Value.absent(),
                Value<int?> everyMonths = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ServiceIntervalsCompanion.insert(
                vehicleId: vehicleId,
                item: item,
                everyKm: everyKm,
                everyMonths: everyMonths,
                enabled: enabled,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ServiceIntervalsTable, IntervalRow>(table),
                  $$ServiceIntervalsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({vehicleId = false}) {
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
                        referencedTable: $$ServiceIntervalsTableReferences
                            ._vehicleIdTable(db),
                        referencedColumn: $$ServiceIntervalsTableReferences
                            ._vehicleIdTable(db)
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

typedef $$ServiceIntervalsTableProcessedTableManager =
    ProcessedTableManager<
      _$RevizoDatabase,
      $ServiceIntervalsTable,
      IntervalRow,
      $$ServiceIntervalsTableFilterComposer,
      $$ServiceIntervalsTableOrderingComposer,
      $$ServiceIntervalsTableAnnotationComposer,
      $$ServiceIntervalsTableCreateCompanionBuilder,
      $$ServiceIntervalsTableUpdateCompanionBuilder,
      (IntervalRow, $$ServiceIntervalsTableReferences),
      IntervalRow,
      PrefetchHooks Function({bool vehicleId})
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
  $$PartReferencesTableTableManager get partReferences =>
      $$PartReferencesTableTableManager(_db, _db.partReferences);
  $$ServiceIntervalsTableTableManager get serviceIntervals =>
      $$ServiceIntervalsTableTableManager(_db, _db.serviceIntervals);
}
