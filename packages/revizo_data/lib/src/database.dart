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

/// A service interval changed for a car (spec 0017, R6); schema 3. No row:
/// the default.
@DataClassName('IntervalRow')
class ServiceIntervals extends Table {
  TextColumn get vehicleId =>
      text().references(Vehicles, #id, onDelete: KeyAction.cascade)();
  TextColumn get item => text()();
  IntColumn get everyKm => integer().nullable()();
  IntColumn get everyMonths => integer().nullable()();
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();

  @override
  Set<Column<Object>> get primaryKey => {vehicleId, item};
}

@DriftDatabase(
  tables: [
    Vehicles,
    MaintenanceEntries,
    MaintenanceOperations,
    PartReferences,
    ServiceIntervals,
  ],
)
class RevizoDatabase extends _$RevizoDatabase {
  RevizoDatabase(super.executor);

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) => migrator.createAll(),
    onUpgrade: (migrator, from, to) async {
      // 1 to 2 (v0.4.0, spec 0016): the result of a roadworthiness test,
      // empty for the tests logged before.
      if (from < 2) {
        await migrator.addColumn(
          maintenanceEntries,
          maintenanceEntries.testResult,
        );
      }
      // 2 to 3 (v0.4.0, spec 0017): the intervals changed for a car.
      if (from < 3) await migrator.createTable(serviceIntervals);
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
