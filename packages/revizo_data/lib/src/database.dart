import 'package:drift/drift.dart';
import 'package:revizo_core/revizo_core.dart';

part 'database.g.dart';

// Storage conventions (docs/adr/0003-data-model.md):
// - ids are UUID text (v7, ordered by creation), never auto-increments;
// - dates are ISO text (`YYYY-MM-DD`), costs integer cents, mileage whole
//   kilometres;
// - catalogue items, fuels, plate formats and performers are stored by
//   their stable keys from revizo_core;
// - foreign keys are on: deleting a car deletes its entries and parts,
//   deleting an entry unlinks the parts fitted then.

@DataClassName('VehicleRow')
class Vehicles extends Table {
  TextColumn get id => text()();

  /// As shown: `AB-123-CD`.
  TextColumn get plate => text()();

  /// Without spaces or dashes: two cars cannot share it.
  TextColumn get plateKey => text().unique()();
  TextColumn get plateFormat => text()();
  TextColumn get nickname => text().withDefault(const Constant(''))();
  TextColumn get make => text().withDefault(const Constant(''))();
  TextColumn get model => text().withDefault(const Constant(''))();
  TextColumn get version => text().withDefault(const Constant(''))();
  TextColumn get fuel => text().nullable()();
  TextColumn get firstRegistration => text().nullable()();
  TextColumn get vin => text().withDefault(const Constant(''))();
  IntColumn get mileage => integer()();

  /// Spec 0018, R6; schema 4.
  BoolColumn get remindRoadworthiness =>
      boolean().withDefault(const Constant(false))();

  /// The roadworthiness rule chosen, by its key, or null when not chosen
  /// (spec 0020); schema 6.
  TextColumn get roadworthinessRule => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('MaintenanceRow')
class MaintenanceEntries extends Table {
  TextColumn get id => text()();
  TextColumn get vehicleId =>
      text().references(Vehicles, #id, onDelete: KeyAction.cascade)();
  TextColumn get date => text()();
  IntColumn get mileage => integer()();
  TextColumn get description => text().withDefault(const Constant(''))();
  IntColumn get costCents => integer().nullable()();
  TextColumn get performer => text()();
  TextColumn get garageName => text().withDefault(const Constant(''))();
  TextColumn get notes => text().withDefault(const Constant(''))();

  /// The result of a roadworthiness test, by its key; schema 2 (spec 0016).
  TextColumn get testResult => text().nullable()();

  /// The reminder of the next one (spec 0018, R1); schema 4. Both null:
  /// none.
  IntColumn get remindEveryMonths => integer().nullable()();
  IntColumn get remindEveryKm => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('OperationRow')
class MaintenanceOperations extends Table {
  TextColumn get entryId =>
      text().references(MaintenanceEntries, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  TextColumn get item => text()();

  @override
  Set<Column<Object>> get primaryKey => {entryId, position};
}

/// What was done during a maintenance (spec 0023); schema 7. The
/// operation rows above are those of the maintenances logged before.
@DataClassName('JobRow')
class MaintenanceJobs extends Table {
  TextColumn get entryId =>
      text().references(MaintenanceEntries, #id, onDelete: KeyAction.cascade)();

  /// The order chosen.
  IntColumn get position => integer()();

  /// The operation's key.
  TextColumn get operation => text()();

  /// The job's key, or `other`.
  TextColumn get job => text()();

  /// The text of Other; empty for a job.
  TextColumn get otherText => text().withDefault(const Constant(''))();

  /// The job's reminder (R6). Both null: none.
  IntColumn get remindEveryMonths => integer().nullable()();
  IntColumn get remindEveryKm => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {entryId, position};
}

@DataClassName('PartRow')
class PartReferences extends Table {
  TextColumn get id => text()();
  TextColumn get vehicleId =>
      text().references(Vehicles, #id, onDelete: KeyAction.cascade)();
  TextColumn get type => text()();
  TextColumn get brand => text().withDefault(const Constant(''))();

  /// Optional since schema 8: a tyre has none (spec 0025, R2).
  TextColumn get reference => text().nullable()();
  TextColumn get notes => text().withDefault(const Constant(''))();

  // The fields of each kind of part (spec 0025, R2); schema 8.
  TextColumn get tyreSize => text().nullable()();
  TextColumn get loadSpeed => text().nullable()();
  TextColumn get model => text().nullable()();

  /// `summer`, `winter` or `all_season`.
  TextColumn get season => text().nullable()();
  TextColumn get product => text().nullable()();
  TextColumn get viscosity => text().nullable()();
  TextColumn get oilStandard => text().nullable()();
  TextColumn get bulbType => text().nullable()();

  /// In mm.
  IntColumn get lengthMm => integer().nullable()();
  IntColumn get secondLengthMm => integer().nullable()();

  /// In Ah.
  IntColumn get capacityAh => integer().nullable()();

  /// In A.
  IntColumn get coldCrankingA => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// The parts fitted during a maintenance (spec 0024, R1); schema 8.
@DataClassName('FittedRow')
class PartsFitted extends Table {
  TextColumn get partId =>
      text().references(PartReferences, #id, onDelete: KeyAction.cascade)();
  TextColumn get entryId =>
      text().references(MaintenanceEntries, #id, onDelete: KeyAction.cascade)();

  @override
  Set<Column<Object>> get primaryKey => {partId, entryId};
}

/// A roadworthiness test or a re-inspection (spec 0019); schema 5.
@DataClassName('TestRow')
class TestVisits extends Table {
  @override
  String get tableName => 'roadworthiness_tests';

  TextColumn get id => text()();
  TextColumn get vehicleId =>
      text().references(Vehicles, #id, onDelete: KeyAction.cascade)();
  TextColumn get date => text()();
  IntColumn get mileage => integer()();
  TextColumn get result => text()();
  TextColumn get centre => text().withDefault(const Constant(''))();
  TextColumn get location => text().withDefault(const Constant(''))();
  IntColumn get costCents => integer().nullable()();
  TextColumn get notes => text().withDefault(const Constant(''))();

  /// The failed test this re-inspection belongs to; null for a test.
  TextColumn get reinspectionOf => text().nullable().references(
    TestVisits,
    #id,
    onDelete: KeyAction.cascade,
  )();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(
  tables: [
    Vehicles,
    MaintenanceEntries,
    MaintenanceOperations,
    MaintenanceJobs,
    PartReferences,
    PartsFitted,
    TestVisits,
  ],
)
class RevizoDatabase extends _$RevizoDatabase {
  RevizoDatabase(super.executor);

  @override
  int get schemaVersion => 8;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) => migrator.createAll(),
    onUpgrade: (migrator, from, to) async {
      // 1 to 2 (v0.4.0, spec 0016): the result of a roadworthiness test,
      // empty for the tests logged before.
      if (from < 2 && to >= 2) {
        await migrator.addColumn(
          maintenanceEntries,
          maintenanceEntries.testResult,
        );
      }
      // 2 to 3 (v0.4.0, spec 0017): the intervals changed for a car. The
      // table is no longer in the schema (4 replaces it): created as it
      // was.
      if (from < 3 && to >= 3) {
        await customStatement(
          'CREATE TABLE "service_intervals" ('
          '"vehicle_id" TEXT NOT NULL REFERENCES vehicles(id) '
          'ON DELETE CASCADE, "item" TEXT NOT NULL, '
          '"every_km" INTEGER NULL, "every_months" INTEGER NULL, '
          '"enabled" INTEGER NOT NULL DEFAULT 1 CHECK (enabled IN (0, 1)), '
          'PRIMARY KEY (vehicle_id, item))',
        );
      }
      // 3 to 4 (v0.5.0, spec 0018): reminders on entries and cars; the
      // intervals become reminders (R11), and their table goes.
      if (from < 4 && to >= 4) {
        await migrator.addColumn(vehicles, vehicles.remindRoadworthiness);
        await migrator.addColumn(
          maintenanceEntries,
          maintenanceEntries.remindEveryMonths,
        );
        await migrator.addColumn(
          maintenanceEntries,
          maintenanceEntries.remindEveryKm,
        );
        await _intervalsToReminders();
      }
      // 4 to 5 (v0.5.0, spec 0019): the tests, their own record (R7).
      if (from < 5 && to >= 5) {
        await migrator.createTable(testVisits);
        await _entriesToTests();
      }
      // 5 to 6 (v0.5.0, spec 0020): the roadworthiness rule, not chosen
      // for every car.
      if (from < 6 && to >= 6) {
        await migrator.addColumn(vehicles, vehicles.roadworthinessRule);
      }
      // 6 to 7 (v0.6.0, spec 0023): what was done, per job. Nothing is
      // converted: the maintenances logged before keep their operation
      // rows, their text and their reminder (R13).
      if (from < 7 && to >= 7) {
        await migrator.createTable(maintenanceJobs);
      }
      // 7 to 8 (v0.7.0, specs 0024 and 0025): the part fitted during a
      // maintenance becomes a link (R9 of 0024); the reference becomes
      // optional and each kind of part gets its fields (0025).
      if (from < 8 && to >= 8) {
        await _partsToLinks(migrator);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Spec 0024, R9: each part's `maintenance_id` becomes a link; then the
  /// table is rebuilt without it, with the reference optional and the
  /// fields of spec 0025.
  Future<void> _partsToLinks(Migrator migrator) async {
    // Read before the table is rebuilt: dropping it could take the links
    // with it if foreign keys were on.
    final links = await customSelect(
      'SELECT id, maintenance_id FROM part_references '
      'WHERE maintenance_id IN (SELECT id FROM maintenance_entries)',
    ).get();
    await migrator.alterTable(
      TableMigration(
        partReferences,
        newColumns: [
          partReferences.tyreSize,
          partReferences.loadSpeed,
          partReferences.model,
          partReferences.season,
          partReferences.product,
          partReferences.viscosity,
          partReferences.oilStandard,
          partReferences.bulbType,
          partReferences.lengthMm,
          partReferences.secondLengthMm,
          partReferences.capacityAh,
          partReferences.coldCrankingA,
        ],
      ),
    );
    await migrator.createTable(partsFitted);
    for (final row in links) {
      await customStatement(
        'INSERT INTO parts_fitted (part_id, entry_id) VALUES (?, ?)',
        [row.read<String>('id'), row.read<String>('maintenance_id')],
      );
    }
  }

  /// Spec 0018, R11: each interval changed by hand becomes a reminder on
  /// the car's latest maintenance with that operation (history order),
  /// unless it has one; then the table goes.
  Future<void> _intervalsToReminders() async {
    final rows = await customSelect(
      'SELECT vehicle_id, item, every_km, every_months FROM service_intervals '
      'WHERE enabled = 1 AND (every_km IS NOT NULL OR every_months IS NOT NULL) '
      'ORDER BY vehicle_id, item',
    ).get();
    for (final row in rows) {
      final latest = await customSelect(
        'SELECT e.id, e.remind_every_km, e.remind_every_months '
        'FROM maintenance_entries e '
        'JOIN maintenance_operations o ON o.entry_id = e.id '
        'WHERE e.vehicle_id = ? AND o.item = ? '
        'ORDER BY e.date DESC, e.mileage DESC, e.id DESC LIMIT 1',
        variables: [
          Variable.withString(row.read<String>('vehicle_id')),
          Variable.withString(row.read<String>('item')),
        ],
      ).getSingleOrNull();
      if (latest == null ||
          latest.read<int?>('remind_every_km') != null ||
          latest.read<int?>('remind_every_months') != null) {
        continue;
      }
      await customUpdate(
        'UPDATE maintenance_entries '
        'SET remind_every_km = ?, remind_every_months = ? WHERE id = ?',
        variables: [
          Variable<int>(row.read<int?>('every_km')),
          Variable<int>(row.read<int?>('every_months')),
          Variable.withString(latest.read<String>('id')),
        ],
        updates: {maintenanceEntries},
      );
    }
    await customStatement('DROP TABLE service_intervals');
  }

  /// Spec 0019, R7: each maintenance with the "Roadworthiness test"
  /// operation becomes a test; it stays a maintenance, without the test
  /// and its cost, when it had other operations.
  Future<void> _entriesToTests() async {
    final rows = await customSelect(
      'SELECT e.id, e.vehicle_id, e.date, e.mileage, e.description, '
      'e.cost_cents, e.performer, e.garage_name, e.notes, e.test_result '
      'FROM maintenance_entries e WHERE e.id IN (SELECT entry_id FROM '
      "maintenance_operations WHERE item = 'roadworthiness_test')",
    ).get();
    if (rows.isEmpty) return;
    final operations = await customSelect(
      'SELECT entry_id, item FROM maintenance_operations WHERE entry_id IN '
      "(SELECT entry_id FROM maintenance_operations WHERE item = "
      "'roadworthiness_test') ORDER BY entry_id, position",
    ).get();
    final byEntry = <String, List<CatalogueItem>>{};
    for (final row in operations) {
      byEntry
          .putIfAbsent(row.read<String>('entry_id'), () => [])
          .add(CatalogueItem.fromKey(row.read<String>('item')));
    }
    final entries = [
      for (final row in rows)
        MaintenanceEntry(
          id: row.read<String>('id'),
          vehicleId: row.read<String>('vehicle_id'),
          date: CalendarDate.parse(row.read<String>('date')),
          mileage: row.read<int>('mileage'),
          legacyOperations: byEntry[row.read<String>('id')] ?? const [],
          description: row.read<String>('description'),
          cost: switch (row.read<int?>('cost_cents')) {
            null => null,
            final cents => Money(cents, Currency.eur),
          },
          performer: Performer.fromKey(row.read<String>('performer')),
          garageName: row.read<String>('garage_name'),
          notes: row.read<String>('notes'),
          testResult: RoadworthinessResult.fromKey(
            row.read<String?>('test_result'),
          ),
        ),
    ];
    final split = RoadworthinessTests.fromEntries(entries);
    // Tests first, then their re-inspections, for the link.
    for (final test in [
      ...split.tests.where((test) => !test.isReinspection),
      ...split.tests.where((test) => test.isReinspection),
    ]) {
      await into(testVisits).insert(TestRowCodec.row(test));
    }
    final kept = {for (final entry in split.entries) entry.id};
    for (final entry in entries) {
      final id = Variable.withString(entry.id);
      if (kept.contains(entry.id)) {
        await customUpdate(
          'DELETE FROM maintenance_operations '
          "WHERE entry_id = ? AND item = 'roadworthiness_test'",
          variables: [id],
          updates: {maintenanceOperations},
          updateKind: UpdateKind.delete,
        );
        await customUpdate(
          'UPDATE maintenance_entries '
          'SET cost_cents = NULL, test_result = NULL WHERE id = ?',
          variables: [id],
          updates: {maintenanceEntries},
        );
        continue;
      }
      // Foreign keys may be off while migrating: unlink by hand.
      await customUpdate(
        'UPDATE part_references SET maintenance_id = NULL '
        'WHERE maintenance_id = ?',
        variables: [id],
        updates: {partReferences},
      );
      await customUpdate(
        'DELETE FROM maintenance_operations WHERE entry_id = ?',
        variables: [id],
        updates: {maintenanceOperations},
        updateKind: UpdateKind.delete,
      );
      await customUpdate(
        'DELETE FROM maintenance_entries WHERE id = ?',
        variables: [id],
        updates: {maintenanceEntries},
        updateKind: UpdateKind.delete,
      );
    }
  }
}

/// Between [RoadworthinessTest] and its row.
abstract final class TestRowCodec {
  static RoadworthinessTest test(TestRow row) => RoadworthinessTest(
    id: row.id,
    vehicleId: row.vehicleId,
    date: CalendarDate.parse(row.date),
    mileage: row.mileage,
    result:
        RoadworthinessResult.fromKey(row.result) ?? RoadworthinessResult.passed,
    centre: row.centre,
    location: row.location,
    cost: row.costCents == null ? null : Money(row.costCents!, Currency.eur),
    notes: row.notes,
    reinspectionOf: row.reinspectionOf,
  );

  static TestVisitsCompanion row(RoadworthinessTest test) =>
      TestVisitsCompanion.insert(
        id: test.id,
        vehicleId: test.vehicleId,
        date: test.date.toString(),
        mileage: test.mileage,
        result: test.result.key,
        centre: Value(test.centre.trim()),
        location: Value(test.location.trim()),
        costCents: Value(test.cost?.minor),
        notes: Value(test.notes.trim()),
        reinspectionOf: Value(test.reinspectionOf),
      );
}
