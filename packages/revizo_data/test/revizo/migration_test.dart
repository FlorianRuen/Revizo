// dart format width=80
// ignore_for_file: unused_local_variable, unused_import
import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:revizo_data/src/database.dart';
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
}
