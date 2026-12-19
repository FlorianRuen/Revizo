import 'dart:convert';

import 'package:revizo_core/revizo_core.dart';

import 'garage.dart';

/// Why a backup file was refused (ADR 0007).
enum BackupError {
  /// Not JSON, or not a Revizo backup.
  notABackup,

  /// Made by a newer Revizo: update the app first.
  newerVersion,

  /// A Revizo backup with missing or wrong values.
  invalid,
}

final class BackupException implements Exception {
  const BackupException(this.error, [this.detail = '']);

  final BackupError error;

  /// What was wrong, for developers: "vehicles[2].plate".
  final String detail;

  @override
  String toString() => 'BackupException(${error.name}: $detail)';
}

/// Writes and reads backup files: one JSON document (ADR 0007).
abstract final class BackupCodec {
  static const format = 'revizo-backup';

  /// 2 since v0.4.0: `testResult` on maintenance entries (spec 0016) and
  /// `intervals` (spec 0017). 3 since v0.5.0 (spec 0018): no `intervals`,
  /// `remindEveryMonths` and `remindEveryKm` on entries,
  /// `remindRoadworthiness` on cars.
  static const version = 3;

  /// The suggested file name for a backup made on [date].
  static String fileName(CalendarDate date) => 'revizo-backup-$date.json';

  static String encode(Garage garage, {required CalendarDate exportedAt}) =>
      const JsonEncoder.withIndent('  ').convert({
        'format': format,
        'version': version,
        'exportedAt': exportedAt.toString(),
        'vehicles': [
          for (final vehicle in garage.vehicles)
            {
              'id': vehicle.id,
              'plate': vehicle.plate.value,
              'plateFormat': vehicle.plate.format.key,
              'nickname': vehicle.nickname,
              'make': vehicle.make,
              'model': vehicle.model,
              'version': vehicle.version,
              'fuel': vehicle.fuel?.key,
              'firstRegistration': vehicle.firstRegistration?.toString(),
              'vin': vehicle.vin,
              'mileage': vehicle.mileage,
              'remindRoadworthiness': vehicle.remindRoadworthiness,
            },
        ],
        'maintenance': [
          for (final entry in garage.entries)
            {
              'id': entry.id,
              'vehicleId': entry.vehicleId,
              'date': entry.date.toString(),
              'mileage': entry.mileage,
              'operations': [for (final item in entry.operations) item.key],
              'description': entry.description,
              'costCents': entry.cost?.minor,
              'performer': entry.performer.key,
              'garageName': entry.garageName,
              'notes': entry.notes,
              'testResult': entry.isRoadworthinessTest
                  ? entry.testResult?.key
                  : null,
              'remindEveryMonths': entry.isRoadworthinessTest
                  ? null
                  : entry.reminder?.months,
              'remindEveryKm': entry.isRoadworthinessTest
                  ? null
                  : entry.reminder?.km,
            },
        ],
        'parts': [
          for (final part in garage.parts)
            {
              'id': part.id,
              'vehicleId': part.vehicleId,
              'type': part.type.key,
              'brand': part.brand,
              'reference': part.reference,
              'notes': part.notes,
              'maintenanceId': part.maintenanceId,
            },
        ],
      });

  /// Reads a whole backup, or throws [BackupException]. Nothing is
  /// returned unless every record is valid and every link resolves.
  static Garage decode(String text) {
    final Object? json;
    try {
      json = jsonDecode(text);
    } on FormatException {
      throw const BackupException(BackupError.notABackup, 'not JSON');
    }
    if (json is! Map<String, Object?> || json['format'] != format) {
      throw const BackupException(BackupError.notABackup, 'format');
    }
    final fileVersion = json['version'];
    if (fileVersion is! int || fileVersion < 1) {
      throw const BackupException(BackupError.invalid, 'version');
    }
    if (fileVersion > version) {
      throw BackupException(BackupError.newerVersion, '$fileVersion');
    }
    final reader = _Reader();
    final vehicles = [
      for (final (i, item) in reader.list(json, 'vehicles').indexed)
        reader.vehicle(item, 'vehicles[$i]'),
    ];
    final vehicleIds = reader.unique(vehicles.map((v) => v.id), 'vehicles');
    reader.unique(vehicles.map((v) => v.plate.comparable), 'vehicles.plate');
    final entries = [
      for (final (i, item) in reader.list(json, 'maintenance').indexed)
        reader.entry(item, 'maintenance[$i]', vehicleIds),
    ];
    final entryIds = reader.unique(entries.map((e) => e.id), 'maintenance');
    final parts = [
      for (final (i, item) in reader.list(json, 'parts').indexed)
        reader.part(item, 'parts[$i]', vehicleIds, entryIds),
    ];
    reader.unique(parts.map((p) => p.id), 'parts');
    // Spec 0017: version 2 files only; spec 0018, R11: they become
    // reminders.
    final intervals = [
      if (json['intervals'] != null)
        for (final (i, item) in reader.list(json, 'intervals').indexed)
          reader.interval(item, 'intervals[$i]', vehicleIds),
    ];
    reader.unique(
      intervals.map((row) => '${row.vehicleId}|${row.item.key}'),
      'intervals',
    );
    final converted = VehicleInterval.toReminders(intervals, entries);
    return Garage(
      vehicles: vehicles,
      entries: [
        for (final entry in entries)
          if (converted[entry.id] case final reminder?)
            entry.withReminder(reminder)
          else
            entry,
      ],
      parts: parts,
    );
  }
}

class _Reader {
  Never _fail(String where) =>
      throw BackupException(BackupError.invalid, where);

  List<Object?> list(Map<String, Object?> json, String key) {
    final value = json[key];
    if (value is! List<Object?>) _fail(key);
    return value;
  }

  Set<String> unique(Iterable<String> values, String where) {
    final seen = <String>{};
    for (final value in values) {
      if (!seen.add(value)) _fail('$where: duplicate $value');
    }
    return seen;
  }

  Map<String, Object?> _map(Object? item, String where) =>
      item is Map<String, Object?> ? item : _fail(where);

  String _text(Map<String, Object?> map, String key, String where) {
    final value = map[key] ?? '';
    return value is String ? value : _fail('$where.$key');
  }

  String _id(Map<String, Object?> map, String key, String where) {
    final value = map[key];
    return value is String && value.isNotEmpty ? value : _fail('$where.$key');
  }

  int _mileage(Map<String, Object?> map, String where) {
    final value = map['mileage'];
    if (value is! int || value < 0 || value > Mileage.max) {
      _fail('$where.mileage');
    }
    return value;
  }

  CalendarDate? _date(Map<String, Object?> map, String key, String where) {
    final value = map[key];
    if (value == null) return null;
    if (value is! String) _fail('$where.$key');
    try {
      return CalendarDate.parse(value);
    } on Object {
      _fail('$where.$key');
    }
  }

  Vehicle vehicle(Object? item, String where) {
    final map = _map(item, where);
    final format = PlateFormat.fromKey(_text(map, 'plateFormat', where));
    final plate = Plate.parse(_text(map, 'plate', where), format).plate;
    if (plate == null) _fail('$where.plate');
    final vin = Vin.normalize(_text(map, 'vin', where));
    if (!Vin.isValidOrEmpty(vin)) _fail('$where.vin');
    final fuel = map['fuel'];
    if (fuel != null && fuel is! String) _fail('$where.fuel');
    return Vehicle(
      id: _id(map, 'id', where),
      plate: plate,
      mileage: _mileage(map, where),
      nickname: _text(map, 'nickname', where),
      make: _text(map, 'make', where),
      model: _text(map, 'model', where),
      version: _text(map, 'version', where),
      fuel: Fuel.fromKey(fuel as String?),
      firstRegistration: _date(map, 'firstRegistration', where),
      vin: vin,
      // Spec 0018: absent before version 3.
      remindRoadworthiness: switch (map['remindRoadworthiness']) {
        null => false,
        final bool value => value,
        _ => _fail('$where.remindRoadworthiness'),
      },
    );
  }

  MaintenanceEntry entry(Object? item, String where, Set<String> vehicles) {
    final map = _map(item, where);
    final vehicleId = _id(map, 'vehicleId', where);
    if (!vehicles.contains(vehicleId)) _fail('$where.vehicleId');
    final operations = map['operations'] ?? const <Object?>[];
    if (operations is! List<Object?> || operations.any((o) => o is! String)) {
      _fail('$where.operations');
    }
    final cost = map['costCents'];
    if (cost != null && (cost is! int || cost < 0)) _fail('$where.costCents');
    // Spec 0016: absent from version 1 files.
    final result = map['testResult'];
    if (result != null && result is! String) _fail('$where.testResult');
    // Spec 0018: absent before version 3.
    int? positive(String key) {
      final value = map[key];
      if (value == null) return null;
      return value is int && value > 0 ? value : _fail('$where.$key');
    }

    final everyMonths = positive('remindEveryMonths');
    final everyKm = positive('remindEveryKm');
    return MaintenanceEntry(
      id: _id(map, 'id', where),
      vehicleId: vehicleId,
      date: _date(map, 'date', where) ?? _fail('$where.date'),
      mileage: _mileage(map, where),
      operations: [
        for (final key in {...operations.cast<String>()})
          CatalogueItem.fromKey(key),
      ],
      description: _text(map, 'description', where),
      cost: cost == null ? null : Money(cost as int, Currency.eur),
      performer: Performer.fromKey(_text(map, 'performer', where)),
      garageName: _text(map, 'garageName', where),
      notes: _text(map, 'notes', where),
      testResult: RoadworthinessResult.fromKey(result as String?),
      reminder: everyMonths == null && everyKm == null
          ? null
          : ServiceInterval(km: everyKm, months: everyMonths),
    );
  }

  VehicleInterval interval(Object? item, String where, Set<String> vehicles) {
    final map = _map(item, where);
    final vehicleId = _id(map, 'vehicleId', where);
    if (!vehicles.contains(vehicleId)) _fail('$where.vehicleId');
    int? positive(String key) {
      final value = map[key];
      if (value == null) return null;
      return value is int && value > 0 ? value : _fail('$where.$key');
    }

    final km = positive('everyKm');
    final months = positive('everyMonths');
    final enabled = map['enabled'] ?? true;
    if (enabled is! bool) _fail('$where.enabled');
    if (enabled && km == null && months == null) _fail('$where.everyKm');
    return VehicleInterval(
      vehicleId: vehicleId,
      item: CatalogueItem.fromKey(_text(map, 'item', where)),
      enabled: enabled,
      interval: enabled ? ServiceInterval(km: km, months: months) : null,
    );
  }

  PartReference part(
    Object? item,
    String where,
    Set<String> vehicles,
    Set<String> entries,
  ) {
    final map = _map(item, where);
    final vehicleId = _id(map, 'vehicleId', where);
    if (!vehicles.contains(vehicleId)) _fail('$where.vehicleId');
    final reference = _text(map, 'reference', where).trim();
    if (reference.isEmpty) _fail('$where.reference');
    final maintenanceId = map['maintenanceId'];
    if (maintenanceId != null &&
        (maintenanceId is! String || !entries.contains(maintenanceId))) {
      _fail('$where.maintenanceId');
    }
    return PartReference(
      id: _id(map, 'id', where),
      vehicleId: vehicleId,
      type: CatalogueItem.fromKey(_text(map, 'type', where)),
      reference: reference,
      brand: _text(map, 'brand', where),
      notes: _text(map, 'notes', where),
      maintenanceId: maintenanceId as String?,
    );
  }
}
