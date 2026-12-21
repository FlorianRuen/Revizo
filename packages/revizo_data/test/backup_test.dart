import 'dart:convert';

import 'package:revizo_core/revizo_core.dart';
import 'package:revizo_data/revizo_data.dart';
import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  final garage = Garage(
    vehicles: [clio()],
    entries: [
      oilChange(partIds: const ['p1']),
      legacyOilChange(),
    ],
    parts: [
      oilFilter(),
      PartReference(
        id: 'p2',
        vehicleId: 'v1',
        type: PartType.fromKey('brake_pads'),
        reference: '0 986 494 096',
      ),
    ],
  );
  final today = CalendarDate(2026, 12, 17);

  test('round-trips every field', () {
    final text = BackupCodec.encode(garage, exportedAt: today);
    final read = BackupCodec.decode(text);
    expect(BackupCodec.encode(read, exportedAt: today), text);
    final json = jsonDecode(text) as Map<String, Object?>;
    expect(json['format'], 'revizo-backup');
    expect(json['version'], 8);
    expect(json['exportedAt'], '2026-12-17');
  });

  // Spec 0019: version 4 carries the tests apart.
  final inspection = MaintenanceEntry(
    id: 'e2',
    vehicleId: 'v1',
    date: CalendarDate(2026, 5, 14),
    mileage: 84200,
    legacyOperations: const [CatalogueItem.roadworthinessTest],
    garageName: 'Autosur',
    testResult: RoadworthinessResult.failedMajor,
  );
  final tests = [
    RoadworthinessTest(
      id: 't1',
      vehicleId: 'v1',
      date: CalendarDate(2026, 5, 14),
      mileage: 84200,
      result: RoadworthinessResult.failedMajor,
      centre: 'Autosur',
      location: 'Lyon 3e',
      cost: Money(7800, Currency.eur),
      notes: 'Wiper',
    ),
    RoadworthinessTest(
      id: 't2',
      vehicleId: 'v1',
      date: CalendarDate(2026, 6, 20),
      mileage: 84900,
      reinspectionOf: 't1',
    ),
  ];

  test('spec 0019: tests and re-inspections round-trip', () {
    final text = BackupCodec.encode(
      Garage(vehicles: [clio()], entries: [oilChange()], tests: tests),
      exportedAt: today,
    );
    final read = BackupCodec.decode(text);
    expect(BackupCodec.encode(read, exportedAt: today), text);
    final first = read.test('t1')!;
    expect(
      (first.result, first.centre, first.location, first.cost, first.notes),
      (
        RoadworthinessResult.failedMajor,
        'Autosur',
        'Lyon 3e',
        Money(7800, Currency.eur),
        'Wiper',
      ),
    );
    expect(read.test('t2')!.reinspectionOf, 't1');
  });

  test('spec 0019: a re-inspection of an unknown test is refused', () {
    final text = BackupCodec.encode(
      Garage(vehicles: [clio()], tests: [tests.last]),
      exportedAt: today,
    );
    expect(
      () => BackupCodec.decode(text),
      throwsA(
        isA<BackupException>().having(
          (e) => e.error,
          'error',
          BackupError.invalid,
        ),
      ),
    );
  });

  test('spec 0019, R7: a version 3 file converts its tests', () {
    final text = BackupCodec.encode(
      Garage(
        vehicles: [clio()],
        entries: [inspection],
        parts: [
          PartReference(
            id: 'p1',
            vehicleId: 'v1',
            type: PartType.fromKey('wipers'),
            reference: 'A123',
          ),
        ],
      ),
      exportedAt: today,
    );
    final data = jsonDecode(text) as Map<String, Object?>;
    data['version'] = 3;
    ((data['parts']! as List<Object?>).single!
            as Map<String, Object?>)['maintenanceId'] =
        'e2';
    data.remove('tests');
    final entry = (data['maintenance']! as List<Object?>).single!;
    (entry as Map<String, Object?>)['testResult'] = 'failedMajor';
    final read = BackupCodec.decode(jsonEncode(data));
    expect(read.entries, isEmpty);
    final test = read.tests.single;
    expect(
      (test.id, test.result, test.centre),
      ('e2', RoadworthinessResult.failedMajor, 'Autosur'),
    );
    expect(read.parts.single.id, 'p1');
  });

  test('spec 0018: reminders round-trip; a version 2 file converts its '
      'intervals', () {
    final oil = MaintenanceEntry(
      id: 'oil',
      vehicleId: 'v1',
      date: CalendarDate(2026, 3, 2),
      mileage: 84200,
      legacyOperations: const [CatalogueItem.oilChange],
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
    expect(errorOf(json()..['version'] = 9), BackupError.newerVersion);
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

    // Spec 0024: a part fitted that is not the car's.
    final stranger = json();
    ((stranger['maintenance']! as List<Object?>).first!
        as Map<String, Object?>)['parts'] = [
      'missing',
    ];
    expect(errorOf(stranger), BackupError.invalid);
    final season = json();
    ((season['parts']! as List<Object?>).first!
            as Map<String, Object?>)['season'] =
        'spring';
    expect(errorOf(season), BackupError.invalid);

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
    expect(read.entries.first.legacyOperations, [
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
    expect(restored.entry('e1')!.jobs, oilChange().jobs);
    expect(restored.entry('old')!.legacyOperations, hasLength(3));
    expect(restored.entry('e1')!.partIds, ['p1']);
    expect(restored.fittedDuring('p1').single.id, 'e1');
    await db.close();
  });

  // Spec 0020, AC3: version 5 keeps the rule; older files load not chosen.
  test('spec 0020: the roadworthiness rule of a car', () {
    final text = BackupCodec.encode(
      Garage(
        vehicles: [
          clio(roadworthinessRule: RoadworthinessRule.collection),
          Vehicle(
            id: 'v2',
            plate: Plate.parse('123 ABC 75', PlateFormat.other).plate!,
            mileage: 152000,
          ),
        ],
      ),
      exportedAt: today,
    );
    final read = BackupCodec.decode(text);
    expect(BackupCodec.encode(read, exportedAt: today), text);
    expect(
      [for (final vehicle in read.vehicles) vehicle.roadworthinessRule],
      [RoadworthinessRule.collection, null],
    );

    final old = jsonDecode(text) as Map<String, Object?>;
    old['version'] = 4;
    for (final vehicle
        in (old['vehicles']! as List<Object?>).cast<Map<String, Object?>>()) {
      vehicle.remove('roadworthinessRule');
    }
    expect(
      [
        for (final vehicle in BackupCodec.decode(jsonEncode(old)).vehicles)
          vehicle.roadworthinessRule,
      ],
      [null, null],
    );

    final broken = jsonDecode(text) as Map<String, Object?>;
    ((broken['vehicles']! as List<Object?>).first!
            as Map<String, Object?>)['roadworthinessRule'] =
        'weekly';
    expect(
      () => BackupCodec.decode(jsonEncode(broken)),
      throwsA(isA<BackupException>()),
    );
  });

  // Spec 0028, AC2: version 8 keeps a licence-free car; version 7 files
  // restore as before.
  test('spec 0028: a licence-free car', () {
    final text = BackupCodec.encode(
      Garage(
        vehicles: [clio(roadworthinessRule: RoadworthinessRule.licenceFree)],
      ),
      exportedAt: today,
    );
    final json = jsonDecode(text) as Map<String, Object?>;
    expect(json['version'], 8);
    expect(
      ((json['vehicles']! as List<Object?>).single!
          as Map<String, Object?>)['roadworthinessRule'],
      'licence_free',
    );
    expect(
      BackupCodec.decode(text).vehicles.single.roadworthinessRule,
      RoadworthinessRule.licenceFree,
    );

    final seven = jsonDecode(
      BackupCodec.encode(
        Garage(vehicles: [clio(roadworthinessRule: RoadworthinessRule.french)]),
        exportedAt: today,
      ),
    ) as Map<String, Object?>;
    seven['version'] = 7;
    expect(
      BackupCodec.decode(jsonEncode(seven)).vehicles.single.roadworthinessRule,
      RoadworthinessRule.french,
    );
  });

  group('spec 0023', () {
    test('jobs round-trip, with Other and their reminders', () {
      final read = BackupCodec.decode(
        BackupCodec.encode(garage, exportedAt: today),
      );
      expect(read.entry('e1')!.jobs, oilChange().jobs);
      final old = read.entry('old')!;
      expect(old.legacyOperations, legacyOilChange().legacyOperations);
      expect(old.description, 'Front pads');
      expect(old.reminder, legacyOilChange().reminder);
      expect(read.part('p2')!.type.key, 'brake_pads');
    });

    test('AC6: a version 5 backup restores as R13 and R14', () {
      final v5 = {
        'format': 'revizo-backup',
        'version': 5,
        'exportedAt': '2026-12-19',
        'vehicles': [
          {
            'id': 'v1',
            'plate': 'AB-123-CD',
            'plateFormat': 'french',
            'mileage': 84200,
          },
        ],
        'maintenance': [
          {
            'id': 'oil',
            'vehicleId': 'v1',
            'date': '2026-03-02',
            'mileage': 84200,
            'operations': ['oil_change', 'oil_filter', 'spark_plugs'],
            'description': 'And the wipers',
            'performer': 'garage',
            'remindEveryMonths': 12,
            'remindEveryKm': 15000,
          },
        ],
        'tests': <Object?>[],
        'parts': [
          {
            'id': 'p1',
            'vehicleId': 'v1',
            'type': 'spark_plugs',
            'reference': 'BKR6E',
            'maintenanceId': 'oil',
          },
          {
            'id': 'p2',
            'vehicleId': 'v1',
            'type': 'shock_absorbers',
            'reference': '334834',
          },
        ],
      };
      final read = BackupCodec.decode(jsonEncode(v5));
      final entry = read.entries.single;
      // Spec 0024, R9: the old link is kept.
      expect(entry.partIds, ['p1']);
      expect(entry.jobs, isEmpty);
      expect(entry.operations, [Operation.oilChange, Operation.ignition]);
      expect(entry.done.map((d) => d.jobs.single.job), [
        Job.oilFilter,
        Job.sparkPlugs,
      ]);
      expect(entry.description, 'And the wipers');
      expect(entry.reminder, const ServiceInterval(km: 15000, months: 12));
      expect(read.part('p1')!.type, const PartType.job(Job.sparkPlugs));
      expect(read.part('p2')!.type.operation, Operation.suspension);
      expect(read.part('p2')!.type.key, 'shock_absorbers');
    });

    test('a job of another operation, or an unknown one, is refused', () {
      Map<String, Object?> withJob(Map<String, Object?> job) {
        final data = jsonDecode(
          BackupCodec.encode(garage, exportedAt: today),
        ) as Map<String, Object?>;
        ((data['maintenance']! as List<Object?>).first!
            as Map<String, Object?>)['jobs'] = [
          job,
        ];
        return data;
      }

      for (final job in [
        {'operation': 'brakes', 'job': 'oil_filter'},
        {'operation': 'brakes', 'job': 'flux_capacitor'},
        {'operation': 'warp_drive', 'job': 'other'},
        {'operation': 'brakes', 'job': 'brake_fluid', 'remindEveryKm': 0},
      ]) {
        expect(
          () => BackupCodec.decode(jsonEncode(withJob(job))),
          throwsA(isA<BackupException>()),
          reason: '$job',
        );
      }
      final other = BackupCodec.decode(
        jsonEncode(
          withJob({'operation': 'other', 'job': 'other', 'other': 'Car wash'}),
        ),
      );
      expect(
        other.entry('e1')!.jobs.single,
        const JobDone.other(Operation.other, 'Car wash'),
      );
    });
  });

  group('specs 0024 and 0025', () {
    const tyre = PartReference(
      id: 'p3',
      vehicleId: 'v1',
      type: PartType.job(Job.frontTyres),
      brand: 'Michelin',
      model: 'CrossClimate 2',
      tyreSize: '205/55 R16',
      loadSpeed: '91V',
      season: TyreSeason.allSeason,
    );
    const oil = PartReference(
      id: 'p4',
      vehicleId: 'v1',
      type: PartType.job(Job.engineOil),
      brand: 'Total',
      product: 'Quartz Ineo ECS',
      viscosity: '5W-30',
      oilStandard: 'ACEA C3',
      bulbType: 'H7',
      length: 600,
      secondLength: 400,
      capacity: 70,
      coldCranking: 640,
    );

    test('one reference fitted during two maintenances round-trips', () {
      final text = BackupCodec.encode(
        Garage(
          vehicles: [clio()],
          entries: [
            oilChange(partIds: const ['p1', 'p3']),
            oilChange(id: 'e2', mileage: 98400, partIds: const ['p1']),
          ],
          parts: [oilFilter(), tyre, oil],
        ),
        exportedAt: today,
      );
      final read = BackupCodec.decode(text);
      expect(BackupCodec.encode(read, exportedAt: today), text);
      expect(read.fittedDuring('p1').map((e) => e.id), ['e2', 'e1']);
      final restoredTyre = read.part('p3')!;
      expect(restoredTyre.reference, isEmpty);
      expect(restoredTyre.tyreSize, '205/55 R16');
      expect(restoredTyre.season, TyreSeason.allSeason);
      final restoredOil = read.part('p4')!;
      expect(
        (
          restoredOil.product,
          restoredOil.viscosity,
          restoredOil.oilStandard,
          restoredOil.bulbType,
          restoredOil.length,
          restoredOil.secondLength,
          restoredOil.capacity,
          restoredOil.coldCranking,
        ),
        ('Quartz Ineo ECS', '5W-30', 'ACEA C3', 'H7', 600, 400, 70, 640),
      );
    });

    // AC5 of 0024, R9; R7 of 0025.
    test('a version 6 backup keeps its links and references', () async {
      final data = jsonDecode(
        BackupCodec.encode(garage, exportedAt: today),
      ) as Map<String, Object?>;
      data['version'] = 6;
      for (final entry in data['maintenance']! as List<Object?>) {
        (entry! as Map<String, Object?>).remove('parts');
      }
      for (final part in data['parts']! as List<Object?>) {
        final map = part! as Map<String, Object?>;
        for (final key in [
          'tyreSize',
          'loadSpeed',
          'model',
          'season',
          'product',
          'viscosity',
          'oilStandard',
          'bulbType',
          'lengthMm',
          'secondLengthMm',
          'capacityAh',
          'coldCrankingA',
        ]) {
          map.remove(key);
        }
        map['maintenanceId'] = map['id'] == 'p1' ? 'e1' : null;
      }
      final read = BackupCodec.decode(jsonEncode(data));
      expect(read.entry('e1')!.partIds, ['p1']);
      expect(read.entry('old')!.partIds, isEmpty);
      expect(read.part('p1')!.reference, 'OC 90');
      expect(read.part('p1')!.brand, 'Mahle');

      final db = memoryDatabase();
      final repository = GarageRepository(db);
      await repository.replaceAll(read);
      final restored = await repository.loadGarage();
      expect(restored.fittedDuring('p1').single.id, 'e1');
      expect(restored.part('p2')!.reference, '0 986 494 096');
      await db.close();
    });
  });
}
