import 'package:drift/drift.dart';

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

@DataClassName('PartRow')
class PartReferences extends Table {
  TextColumn get id => text()();
  TextColumn get vehicleId =>
      text().references(Vehicles, #id, onDelete: KeyAction.cascade)();
  TextColumn get type => text()();
  TextColumn get brand => text().withDefault(const Constant(''))();
  TextColumn get reference => text()();
  TextColumn get notes => text().withDefault(const Constant(''))();
  TextColumn get maintenanceId => text().nullable().references(
    MaintenanceEntries,
    #id,
    onDelete: KeyAction.setNull,
  )();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(
  tables: [Vehicles, MaintenanceEntries, MaintenanceOperations, PartReferences],
)
class RevizoDatabase extends _$RevizoDatabase {
  RevizoDatabase(super.executor);

  @override
  int get schemaVersion => 4;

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
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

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
}
