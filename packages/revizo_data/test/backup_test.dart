import 'dart:convert';

import 'package:revizo_core/revizo_core.dart';
import 'package:revizo_data/revizo_data.dart';
import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  final garage = Garage(
    vehicles: [clio()],
    entries: [oilChange()],
    parts: [oilFilter()],
  );
  final today = CalendarDate(2026, 12, 17);

  test('round-trips every field', () {
    final text = BackupCodec.encode(garage, exportedAt: today);
    final read = BackupCodec.decode(text);
    expect(BackupCodec.encode(read, exportedAt: today), text);
    final json = jsonDecode(text) as Map<String, Object?>;
    expect(json['format'], 'revizo-backup');
    expect(json['version'], 3);
    expect(json['exportedAt'], '2026-12-17');
  });

  // Spec 0016: version 2 carries the result of a roadworthiness test.
  final inspection = MaintenanceEntry(
    id: 'e2',
    vehicleId: 'v1',
    date: CalendarDate(2026, 5, 14),
    mileage: 84200,
    operations: const [CatalogueItem.roadworthinessTest],
    garageName: 'Autosur',
    testResult: RoadworthinessResult.failedMajor,
  );

  test('spec 0016: a test result round-trips; none for other entries', () {
    final text = BackupCodec.encode(
      Garage(vehicles: [clio()], entries: [oilChange(), inspection]),
      exportedAt: today,
    );
    final read = BackupCodec.decode(text);
    expect(
      read.entries.map((e) => e.testResult),
      containsAll([null, RoadworthinessResult.failedMajor]),
    );
    final entries =
        (jsonDecode(text) as Map<String, Object?>)['maintenance']!
            as List<Object?>;
    expect([
      for (final e in entries) (e! as Map<String, Object?>)['testResult'],
    ], containsAll([null, 'failedMajor']));
  });

  test('spec 0016: a version 1 file restores, with no result', () {
    final text = BackupCodec.encode(
      Garage(vehicles: [clio()], entries: [inspection]),
      exportedAt: today,
    );
    final data = jsonDecode(text) as Map<String, Object?>;
    data['version'] = 1;
    for (final e in data['maintenance']! as List<Object?>) {
      (e! as Map<String, Object?>).remove('testResult');
    }
    final read = BackupCodec.decode(jsonEncode(data));
    expect(read.entries.single.testResult, isNull);
    expect(read.entries.single.garageName, 'Autosur');
  });

  test('spec 0018: reminders round-trip; a version 2 file converts its '
      'intervals', () {
    final oil = MaintenanceEntry(
      id: 'oil',
      vehicleId: 'v1',
      date: CalendarDate(2026, 3, 2),
      mileage: 84200,
      operations: const [CatalogueItem.oilChange],
    );
    final text = BackupCodec.encode(
      Garage(
        vehicles: [clio().copyWith(remindRoadworthiness: true)],
        entries: [oil.withReminder(const ServiceInterval(km: 20000))],
      ),
      exportedAt: today,
    );
    final read = BackupCodec.decode(text);
    expect(BackupCodec.encode(read, exportedAt: today), text);
    expect(read.entries.single.reminder, const ServiceInterval(km: 20000));
    expect(read.vehicles.single.remindRoadworthiness, isTrue);

    // R11: a version 2 file, with v0.4.0's intervals.
    final old = jsonDecode(
      BackupCodec.encode(
        Garage(vehicles: [clio()], entries: [oil]),
        exportedAt: today,
      ),
    ) as Map<String, Object?>;
    old['version'] = 2;
    (old['vehicles']! as List<Object?>)
        .cast<Map<String, Object?>>()
        .single
        .remove('remindRoadworthiness');
    old['intervals'] = [
      {
        'vehicleId': 'v1',
        'item': 'oil_change',
        'everyKm': 20000,
        'everyMonths': 18,
        'enabled': true,
      },
      {'vehicleId': 'v1', 'item': 'coolant', 'enabled': false},
    ];
    final converted = BackupCodec.decode(jsonEncode(old));
    expect(
      converted.entries.single.reminder,
      const ServiceInterval(km: 20000, months: 18),
    );
    expect(converted.vehicles.single.remindRoadworthiness, isFalse);

    final broken = jsonDecode(text) as Map<String, Object?>;
    ((broken['maintenance']! as List<Object?>).single!
            as Map<String, Object?>)['remindEveryKm'] =
        0;
    expect(
      () => BackupCodec.decode(jsonEncode(broken)),
      throwsA(
        isA<BackupException>().having(
          (e) => e.error,
          'error',
          BackupError.invalid,
        ),
      ),
    );
  });

  test('suggests a dated file name', () {
    expect(BackupCodec.fileName(today), 'revizo-backup-2026-12-17.json');
  });

  Map<String, Object?> json() =>
      jsonDecode(BackupCodec.encode(garage, exportedAt: today))
          as Map<String, Object?>;

  BackupError? errorOf(Object? value) {
    try {
      BackupCodec.decode(value is String ? value : jsonEncode(value));
      return null;
    } on BackupException catch (e) {
      return e.error;
    }
  }

  test('refuses what is not a Revizo backup', () {
    expect(errorOf('not json'), BackupError.notABackup);
    expect(errorOf({'format': 'envelo-backup'}), BackupError.notABackup);
    expect(errorOf([1, 2]), BackupError.notABackup);
  });

  test('refuses a newer version', () {
    expect(errorOf(json()..['version'] = 4), BackupError.newerVersion);
  });

  test('refuses invalid records and broken links', () {
    Map<String, Object?> withVehicle(Map<String, Object?> changes) {
      final data = json();
      final vehicles = data['vehicles']! as List<Object?>;
      (vehicles.first! as Map<String, Object?>).addAll(changes);
      return data;
    }

    expect(errorOf(withVehicle({'plate': 'AB-000-CD'})), BackupError.invalid);
    expect(errorOf(withVehicle({'mileage': -1})), BackupError.invalid);
    expect(errorOf(withVehicle({'vin': 'short'})), BackupError.invalid);
    expect(
      errorOf(withVehicle({'firstRegistration': '2026-02-30'})),
      BackupError.invalid,
    );

    final orphan = json();
    ((orphan['parts']! as List<Object?>).first!
            as Map<String, Object?>)['maintenanceId'] =
        'missing';
    expect(errorOf(orphan), BackupError.invalid);

    final duplicate = json();
    final vehicles = duplicate['vehicles']! as List<Object?>;
    vehicles.add({...(vehicles.first! as Map<String, Object?>), 'id': 'v2'});
    expect(errorOf(duplicate), BackupError.invalid);
  });

  test('unknown catalogue keys from a newer catalogue read as other', () {
    final data = json();
    ((data['maintenance']! as List<Object?>).first!
        as Map<String, Object?>)['operations'] = [
      'oil_change',
      'hydrogen_cell',
    ];
    final read = BackupCodec.decode(jsonEncode(data));
    expect(read.entries.single.operations, [
      CatalogueItem.oilChange,
      CatalogueItem.other,
    ]);
  });

  test('restoring replaces everything', () async {
    final db = memoryDatabase();
    final repository = GarageRepository(db);
    await repository.saveVehicle(
      Vehicle(id: 'old', plate: french('ZZ-999-ZZ'), mileage: 1),
    );
    await repository.replaceAll(
      BackupCodec.decode(BackupCodec.encode(garage, exportedAt: today)),
    );
    final restored = await repository.loadGarage();
    expect(restored.vehicles.map((v) => v.id), ['v1']);
    expect(restored.entries.single.operations, hasLength(2));
    expect(restored.parts.single.maintenanceId, 'e1');
    await db.close();
  });
}
