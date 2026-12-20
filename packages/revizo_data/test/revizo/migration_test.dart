// dart format width=80
// ignore_for_file: unused_local_variable, unused_import
import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:revizo_core/revizo_core.dart';
import 'package:revizo_data/revizo_data.dart';
import 'package:test/test.dart';

import 'generated/schema.dart';

import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v2.dart' as v2;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  group('simple database migrations', () {
    // These simple tests verify all possible schema updates with a simple (no
    // data) migration. This is a quick way to ensure that written database
    // migrations properly alter the schema.
    const versions = GeneratedHelper.versions;
    for (final (i, fromVersion) in versions.indexed) {
      group('from $fromVersion', () {
        for (final toVersion in versions.skip(i + 1)) {
          test('to $toVersion', () async {
            final schema = await verifier.schemaAt(fromVersion);
            final db = RevizoDatabase(schema.newConnection());
            await verifier.migrateAndValidate(db, toVersion);
            await db.close();
          });
        }
      });
    }
  });

  // Spec 0016: a roadworthiness test logged with v0.3 keeps everything,
  // and has no result.
  test('migration from v1 to v2 does not corrupt data', () async {
    const vehicle = (
      id: '0190a1b2-0000-7000-8000-000000000001',
      plate: 'AB-123-CD',
      plateKey: 'AB123CD',
    );
    final oldVehiclesData = [
      v1.VehiclesData(
        id: vehicle.id,
        plate: vehicle.plate,
        plateKey: vehicle.plateKey,
        plateFormat: 'french',
        nickname: 'Clio',
        make: 'Renault',
        model: 'Clio IV',
        version: 'dCi 90 ch',
        fuel: 'diesel',
        firstRegistration: '2019-03-02',
        vin: '',
        mileage: 84200,
      ),
    ];
    final expectedNewVehiclesData = [
      v2.VehiclesData(
        id: vehicle.id,
        plate: vehicle.plate,
        plateKey: vehicle.plateKey,
        plateFormat: 'french',
        nickname: 'Clio',
        make: 'Renault',
        model: 'Clio IV',
        version: 'dCi 90 ch',
        fuel: 'diesel',
        firstRegistration: '2019-03-02',
        vin: '',
        mileage: 84200,
      ),
    ];

    const entry = '0190a1b2-0000-7000-8000-000000000002';
    final oldMaintenanceEntriesData = [
      v1.MaintenanceEntriesData(
        id: entry,
        vehicleId: vehicle.id,
        date: '2025-05-14',
        mileage: 80000,
        description: '',
        costCents: 7900,
        performer: 'garage',
        garageName: 'Autosur',
        notes: 'Minor defect: wiper',
      ),
    ];
    final expectedNewMaintenanceEntriesData = [
      v2.MaintenanceEntriesData(
        id: entry,
        vehicleId: vehicle.id,
        date: '2025-05-14',
        mileage: 80000,
        description: '',
        costCents: 7900,
        performer: 'garage',
        garageName: 'Autosur',
        notes: 'Minor defect: wiper',
      ),
    ];

    final oldMaintenanceOperationsData = [
      v1.MaintenanceOperationsData(
        entryId: entry,
        position: 0,
        item: 'roadworthiness_test',
      ),
    ];
    final expectedNewMaintenanceOperationsData = [
      v2.MaintenanceOperationsData(
        entryId: entry,
        position: 0,
        item: 'roadworthiness_test',
      ),
    ];

    final oldPartReferencesData = <v1.PartReferencesData>[];
    final expectedNewPartReferencesData = <v2.PartReferencesData>[];

    await verifier.testWithDataIntegrity(
      oldVersion: 1,
      newVersion: 2,
      createOld: v1.DatabaseAtV1.new,
      createNew: v2.DatabaseAtV2.new,
      openTestedDatabase: RevizoDatabase.new,
      createItems: (batch, oldDb) {
        batch.insertAll(oldDb.vehicles, oldVehiclesData);
        batch.insertAll(oldDb.maintenanceEntries, oldMaintenanceEntriesData);
        batch.insertAll(
          oldDb.maintenanceOperations,
          oldMaintenanceOperationsData,
        );
        batch.insertAll(oldDb.partReferences, oldPartReferencesData);
      },
      validateItems: (newDb) async {
        expect(
          expectedNewVehiclesData,
          await newDb.select(newDb.vehicles).get(),
        );
        expect(
          expectedNewMaintenanceEntriesData,
          await newDb.select(newDb.maintenanceEntries).get(),
        );
        expect(
          expectedNewMaintenanceOperationsData,
          await newDb.select(newDb.maintenanceOperations).get(),
        );
        expect(
          expectedNewPartReferencesData,
          await newDb.select(newDb.partReferences).get(),
        );
      },
    );
  });

  // Spec 0018, R11: v0.4.0's intervals become reminders, then the table
  // goes.
  test('migration from v3 to v4 turns intervals into reminders', () async {
    final schema = await verifier.schemaAt(3);
    void run(String sql) => schema.rawDatabase.execute(sql);
    run(
      "INSERT INTO vehicles (id, plate, plate_key, plate_format, mileage) "
      "VALUES ('v1', 'AB-123-CD', 'AB123CD', 'french', 84200)",
    );
    for (final (id, date, mileage, item) in [
      ('old', '2025-03-02', 71000, 'oil_change'),
      ('oil', '2026-03-02', 84200, 'oil_change'),
      ('belt', '2024-05-14', 61000, 'timing_belt'),
    ]) {
      run(
        'INSERT INTO maintenance_entries (id, vehicle_id, date, mileage, '
        "performer) VALUES ('$id', 'v1', '$date', $mileage, 'garage')",
      );
      run(
        'INSERT INTO maintenance_operations (entry_id, position, item) '
        "VALUES ('$id', 0, '$item')",
      );
    }
    run(
      'INSERT INTO service_intervals (vehicle_id, item, every_km, '
      "every_months, enabled) VALUES ('v1', 'oil_change', 20000, 18, 1), "
      "('v1', 'timing_belt', NULL, NULL, 0), ('v1', 'clutch', 30000, NULL, 1)",
    );

    final db = RevizoDatabase(schema.newConnection());
    await verifier.migrateAndValidate(db, 4);
    final rows = await db
        .customSelect(
          'SELECT id, remind_every_km, remind_every_months '
          'FROM maintenance_entries ORDER BY id',
        )
        .get();
    expect(
      [
        for (final row in rows)
          (
            row.read<String>('id'),
            row.read<int?>('remind_every_km'),
            row.read<int?>('remind_every_months'),
          ),
      ],
      [('belt', null, null), ('oil', 20000, 18), ('old', null, null)],
    );
    final vehicle = await db
        .customSelect('SELECT remind_roadworthiness FROM vehicles')
        .getSingle();
    expect(vehicle.read<bool>('remind_roadworthiness'), isFalse);
    await db.close();
  });

  // Spec 0019, R7: tests become their own record.
  test('migration from v4 to v5 moves the tests apart', () async {
    final schema = await verifier.schemaAt(4);
    void run(String sql) => schema.rawDatabase.execute(sql);
    run(
      "INSERT INTO vehicles (id, plate, plate_key, plate_format, mileage) "
      "VALUES ('v1', 'AB-123-CD', 'AB123CD', 'french', 84200)",
    );
    for (final (id, date, mileage, cost, garage, result, items) in [
      (
        'ct',
        '2026-05-14',
        80000,
        'NULL',
        'Autosur',
        "'failedMajor'",
        ['roadworthiness_test'],
      ),
      ('ct2', '2026-07-01', 80500, 'NULL', '', 'NULL', ['roadworthiness_test']),
      (
        'mixed',
        '2025-05-14',
        76000,
        '9500',
        'Autosur',
        'NULL',
        ['roadworthiness_test', 'wipers'],
      ),
      ('oil', '2026-03-02', 84200, '8900', '', 'NULL', ['oil_change']),
    ]) {
      run(
        'INSERT INTO maintenance_entries (id, vehicle_id, date, mileage, '
        'cost_cents, performer, garage_name, test_result) VALUES '
        "('$id', 'v1', '$date', $mileage, $cost, "
        "'${garage.isEmpty ? 'myself' : 'garage'}', '$garage', $result)",
      );
      for (final (position, item) in items.indexed) {
        run(
          'INSERT INTO maintenance_operations (entry_id, position, item) '
          "VALUES ('$id', $position, '$item')",
        );
      }
    }
    run(
      'INSERT INTO part_references (id, vehicle_id, type, reference, '
      "maintenance_id) VALUES ('p1', 'v1', 'wipers', 'A123', 'ct')",
    );

    final db = RevizoDatabase(schema.newConnection());
    await verifier.migrateAndValidate(db, 5);
    final tests = await db
        .customSelect(
          'SELECT id, result, centre, cost_cents, reinspection_of '
          'FROM roadworthiness_tests ORDER BY id',
        )
        .get();
    expect(
      [
        for (final row in tests)
          (
            row.read<String>('id'),
            row.read<String>('result'),
            row.read<String>('centre'),
            row.read<int?>('cost_cents'),
            row.read<String?>('reinspection_of'),
          ),
      ],
      [
        ('ct', 'failedMajor', 'Autosur', null, null),
        ('ct2', 'passed', '', null, 'ct'),
        ('mixed', 'passed', 'Autosur', 9500, null),
      ],
    );
    final entries = await db
        .customSelect(
          'SELECT id, cost_cents FROM maintenance_entries ORDER BY id',
        )
        .get();
    expect(
      [
        for (final row in entries)
          (row.read<String>('id'), row.read<int?>('cost_cents')),
      ],
      [('mixed', null), ('oil', 8900)],
    );
    final operations = await db
        .customSelect(
          "SELECT item FROM maintenance_operations WHERE entry_id = 'mixed'",
        )
        .get();
    expect(
      [for (final row in operations) row.read<String>('item')],
      ['wipers'],
    );
    final part = await db
        .customSelect('SELECT maintenance_id FROM part_references')
        .getSingle();
    expect(part.read<String?>('maintenance_id'), equals(null));
    await db.close();
  });

  // Spec 0020, AC2: every car stays, with no rule chosen.
  test('migration from v5 to v6 keeps the cars, rule not chosen', () async {
    final schema = await verifier.schemaAt(5);
    void run(String sql) => schema.rawDatabase.execute(sql);
    run(
      'INSERT INTO vehicles (id, plate, plate_key, plate_format, mileage, '
      "remind_roadworthiness) VALUES ('v1', 'AB-123-CD', 'AB123CD', 'fr', "
      "84200, 1), ('v2', '123 ABC 75', '123ABC75', 'other', 152000, 0)",
    );

    final db = RevizoDatabase(schema.newConnection());
    await verifier.migrateAndValidate(db, 6);
    final rows = await db
        .customSelect(
          'SELECT id, mileage, remind_roadworthiness, roadworthiness_rule '
          'FROM vehicles ORDER BY id',
        )
        .get();
    expect(
      [
        for (final row in rows)
          (
            row.read<String>('id'),
            row.read<int>('mileage'),
            row.read<int>('remind_roadworthiness'),
            row.read<String?>('roadworthiness_rule'),
          ),
      ],
      [('v1', 84200, 1, null), ('v2', 152000, 0, null)],
    );
    await db.close();
  });

  // Spec 0023, AC6: a 0.5.0 database opens with its maintenances,
  // references and reminders as they were; nothing is converted (R13,
  // R14).
  test('migration from v6 to v7 converts nothing', () async {
    final schema = await verifier.schemaAt(6);
    void run(String sql) => schema.rawDatabase.execute(sql);
    run(
      'INSERT INTO vehicles (id, plate, plate_key, plate_format, mileage, '
      "remind_roadworthiness) VALUES ('v1', 'AB-123-CD', 'AB123CD', "
      "'french', 84200, 0)",
    );
    run(
      'INSERT INTO maintenance_entries (id, vehicle_id, date, mileage, '
      'description, performer, remind_every_months, remind_every_km) '
      "VALUES ('oil', 'v1', '2026-03-02', 84200, 'Front pads', 'garage', "
      '12, 15000)',
    );
    run(
      'INSERT INTO maintenance_operations (entry_id, position, item) VALUES '
      "('oil', 0, 'oil_change'), ('oil', 1, 'oil_filter'), "
      "('oil', 2, 'brake_pads')",
    );
    run(
      'INSERT INTO part_references (id, vehicle_id, type, reference, '
      "maintenance_id) VALUES ('p1', 'v1', 'oil_filter', 'OC 90', 'oil'), "
      "('p2', 'v1', 'brake_pads', '0 986 494 096', NULL)",
    );

    final db = RevizoDatabase(schema.newConnection());
    await verifier.migrateAndValidate(db, 7);
    // Read with today's tables: on to schema 8 first.
    await db.close();
    final latest = RevizoDatabase(schema.newConnection());
    await verifier.migrateAndValidate(latest, 8);
    final garage = await GarageRepository(latest).loadGarage();
    final entry = garage.entry('oil')!;
    expect(entry.jobs, isEmpty);
    expect(entry.legacyOperations, [
      CatalogueItem.oilChange,
      CatalogueItem.oilFilter,
      CatalogueItem.brakePads,
    ]);
    expect(entry.operations, [Operation.oilChange, Operation.brakes]);
    expect(entry.done.first.jobs.single.job, Job.oilFilter);
    expect(entry.description, 'Front pads');
    expect(entry.reminder, const ServiceInterval(km: 15000, months: 12));
    expect(garage.part('p1')!.type, const PartType.job(Job.oilFilter));
    expect(garage.part('p2')!.type.key, 'brake_pads');
    expect(garage.part('p2')!.type.operation, Operation.brakes);
    final jobs = await latest
        .customSelect('SELECT COUNT(*) AS n FROM maintenance_jobs')
        .getSingle();
    expect(jobs.read<int>('n'), 0);
    await latest.close();
  });

  // Spec 0024, AC5, R9: a 0.6.0 database keeps its links; spec 0025:
  // the references keep their brand and reference, the new fields empty.
  test('migration from v7 to v8 makes links of the parts fitted', () async {
    final schema = await verifier.schemaAt(7);
    void run(String sql) => schema.rawDatabase.execute(sql);
    run(
      'INSERT INTO vehicles (id, plate, plate_key, plate_format, mileage, '
      "remind_roadworthiness) VALUES ('v1', 'AB-123-CD', 'AB123CD', "
      "'french', 84200, 0)",
    );
    run(
      'INSERT INTO maintenance_entries (id, vehicle_id, date, mileage, '
      "performer) VALUES ('oil', 'v1', '2026-03-02', 84200, 'garage')",
    );
    run(
      'INSERT INTO maintenance_jobs (entry_id, position, operation, job) '
      "VALUES ('oil', 0, 'oil_change', 'oil_filter')",
    );
    run(
      'INSERT INTO part_references (id, vehicle_id, type, brand, reference, '
      "notes, maintenance_id) VALUES ('p1', 'v1', 'oil_filter', 'Mahle', "
      "'OC 90', 'From 03/2019', 'oil'), "
      "('p2', 'v1', 'front_brake_pads', 'Bosch', '0 986 494 096', '', NULL), "
      "('p3', 'v1', 'front_tyres', 'Michelin', 'Primacy 4', '', 'gone')",
    );

    final db = RevizoDatabase(schema.newConnection());
    await verifier.migrateAndValidate(db, 8);
    final garage = await GarageRepository(db).loadGarage();
    expect(garage.entry('oil')!.partIds, ['p1']);
    expect(garage.fittedDuring('p1').single.id, 'oil');
    expect(garage.fittedDuring('p2'), isEmpty);
    expect(garage.fittedDuring('p3'), isEmpty);
    final filter = garage.part('p1')!;
    expect(
      (filter.brand, filter.reference, filter.notes),
      ('Mahle', 'OC 90', 'From 03/2019'),
    );
    expect(filter.tyreSize, isEmpty);
    expect(filter.capacity, equals(null));
    // R7 of 0025: an old tyre reads as before.
    expect(garage.part('p3')!.reference, 'Primacy 4');
    await db.close();
  });
}
