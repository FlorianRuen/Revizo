import 'package:drift/drift.dart';
import 'package:revizo_core/revizo_core.dart';

import 'database.dart';
import 'garage.dart';

/// Another car already has this plate.
final class DuplicatePlateException implements Exception {
  const DuplicatePlateException(this.plate);
  final Plate plate;

  @override
  String toString() => 'DuplicatePlateException: $plate';
}

/// Reads and writes the garage. Rules come from revizo_core.
class GarageRepository {
  GarageRepository(this._db);

  final RevizoDatabase _db;

  /// The whole garage, again after every change.
  Stream<Garage> watchGarage() => _db
      .customSelect(
        'SELECT 1',
        readsFrom: {
          _db.vehicles,
          _db.maintenanceEntries,
          _db.maintenanceOperations,
          _db.maintenanceJobs,
          _db.partReferences,
          _db.testVisits,
        },
      )
      .watch()
      .asyncMap((_) => loadGarage());

  Future<Garage> loadGarage() => _db.transaction(() async {
    final vehicles = await (_db.select(
      _db.vehicles,
    )..orderBy([(table) => OrderingTerm.asc(table.id)])).get();
    final entries = await _db.select(_db.maintenanceEntries).get();
    final operations =
        await (_db.select(_db.maintenanceOperations)..orderBy([
              (table) => OrderingTerm.asc(table.entryId),
              (table) => OrderingTerm.asc(table.position),
            ]))
            .get();
    final jobs =
        await (_db.select(_db.maintenanceJobs)..orderBy([
              (table) => OrderingTerm.asc(table.entryId),
              (table) => OrderingTerm.asc(table.position),
            ]))
            .get();
    final parts = await _db.select(_db.partReferences).get();
    final tests = await _db.select(_db.testVisits).get();
    final byEntry = <String, List<CatalogueItem>>{};
    for (final row in operations) {
      byEntry
          .putIfAbsent(row.entryId, () => [])
          .add(CatalogueItem.fromKey(row.item));
    }
    final jobsByEntry = <String, List<JobDone>>{};
    for (final row in jobs) {
      if (_job(row) case final job?) {
        jobsByEntry.putIfAbsent(row.entryId, () => []).add(job);
      }
    }
    return Garage(
      vehicles: [for (final row in vehicles) _vehicle(row)],
      entries: [
        for (final row in entries)
          _entry(
            row,
            byEntry[row.id] ?? const [],
            jobsByEntry[row.id] ?? const [],
          ),
      ],
      parts: [for (final row in parts) _part(row)],
      tests: [for (final row in tests) TestRowCodec.test(row)],
    );
  });

  /// Adds or updates [vehicle]. Throws [DuplicatePlateException] when
  /// another car has the same plate.
  Future<void> saveVehicle(Vehicle vehicle) => _db.transaction(() async {
    final same =
        await (_db.select(_db.vehicles)..where(
              (table) =>
                  table.plateKey.equals(vehicle.plate.comparable) &
                  table.id.equals(vehicle.id).not(),
            ))
            .getSingleOrNull();
    if (same != null) throw DuplicatePlateException(vehicle.plate);
    await _db.into(_db.vehicles).insertOnConflictUpdate(_vehicleRow(vehicle));
  });

  /// Deletes a car, its maintenance and its part references.
  Future<void> deleteVehicle(String id) =>
      (_db.delete(_db.vehicles)..where((table) => table.id.equals(id))).go();

  /// Adds or updates [entry], and raises its car's mileage when the entry's
  /// is higher (ADR 0003).
  Future<void> saveEntry(MaintenanceEntry entry) => _db.transaction(() async {
    await _db
        .into(_db.maintenanceEntries)
        .insertOnConflictUpdate(_entryRow(entry));
    await (_db.delete(
      _db.maintenanceOperations,
    )..where((table) => table.entryId.equals(entry.id))).go();
    await (_db.delete(
      _db.maintenanceJobs,
    )..where((table) => table.entryId.equals(entry.id))).go();
    for (final row in _operationRows(entry)) {
      await _db.into(_db.maintenanceOperations).insert(row);
    }
    for (final row in _jobRows(entry)) {
      await _db.into(_db.maintenanceJobs).insert(row);
    }
    await _raiseMileage(entry.vehicleId, entry.mileage);
  });

  Future<void> _raiseMileage(String vehicleId, int mileage) async {
    final vehicle = await (_db.select(
      _db.vehicles,
    )..where((table) => table.id.equals(vehicleId))).getSingle();
    final raised = Mileage.raised(vehicle.mileage, mileage);
    if (raised != vehicle.mileage) {
      await (_db.update(_db.vehicles)
            ..where((table) => table.id.equals(vehicle.id)))
          .write(VehiclesCompanion(mileage: Value(raised)));
    }
  }

  /// Adds or updates a roadworthiness test or re-inspection, and raises
  /// its car's mileage when the test's is higher (spec 0019, R4).
  Future<void> saveTest(RoadworthinessTest test) => _db.transaction(() async {
    await _db
        .into(_db.testVisits)
        .insertOnConflictUpdate(TestRowCodec.row(test));
    await _raiseMileage(test.vehicleId, test.mileage);
  });

  /// Deletes a test and its re-inspections (spec 0019, R3).
  Future<void> deleteTest(String id) => _db.transaction(() async {
    await (_db.delete(
      _db.testVisits,
    )..where((table) => table.reinspectionOf.equals(id))).go();
    await (_db.delete(
      _db.testVisits,
    )..where((table) => table.id.equals(id))).go();
  });

  /// Deletes an entry. Parts fitted then stay, without the link; the car's
  /// mileage does not change.
  Future<void> deleteEntry(String id) => (_db.delete(
    _db.maintenanceEntries,
  )..where((table) => table.id.equals(id))).go();

  Future<void> savePart(PartReference part) =>
      _db.into(_db.partReferences).insertOnConflictUpdate(_partRow(part));

  Future<void> deletePart(String id) => (_db.delete(
    _db.partReferences,
  )..where((table) => table.id.equals(id))).go();

  /// Replaces everything with [garage], in one transaction (ADR 0007).
  Future<void> replaceAll(Garage garage) => _db.transaction(() async {
    await _eraseTables();
    await _db.batch((batch) {
      batch.insertAll(_db.vehicles, [
        for (final vehicle in garage.vehicles) _vehicleRow(vehicle),
      ]);
      batch.insertAll(_db.maintenanceEntries, [
        for (final entry in garage.entries) _entryRow(entry),
      ]);
      batch.insertAll(_db.maintenanceOperations, [
        for (final entry in garage.entries) ..._operationRows(entry),
      ]);
      batch.insertAll(_db.maintenanceJobs, [
        for (final entry in garage.entries) ..._jobRows(entry),
      ]);
      batch.insertAll(_db.partReferences, [
        for (final part in garage.parts) _partRow(part),
      ]);
      // Tests first, then their re-inspections, for the link.
      batch.insertAll(_db.testVisits, [
        for (final test in garage.tests)
          if (!test.isReinspection) TestRowCodec.row(test),
        for (final test in garage.tests)
          if (test.isReinspection) TestRowCodec.row(test),
      ]);
    });
  });

  /// Deletes every car, entry and part.
  Future<void> eraseEverything() => _db.transaction(_eraseTables);

  Future<void> _eraseTables() async {
    await _db.delete(_db.testVisits).go();
    await _db.delete(_db.partReferences).go();
    await _db.delete(_db.maintenanceOperations).go();
    await _db.delete(_db.maintenanceJobs).go();
    await _db.delete(_db.maintenanceEntries).go();
    await _db.delete(_db.vehicles).go();
  }

  static Vehicle _vehicle(VehicleRow row) => Vehicle(
    id: row.id,
    plate: Plate.stored(row.plate, PlateFormat.fromKey(row.plateFormat)),
    mileage: row.mileage,
    nickname: row.nickname,
    make: row.make,
    model: row.model,
    version: row.version,
    fuel: Fuel.fromKey(row.fuel),
    firstRegistration: row.firstRegistration == null
        ? null
        : CalendarDate.parse(row.firstRegistration!),
    vin: row.vin,
    remindRoadworthiness: row.remindRoadworthiness,
    roadworthinessRule: RoadworthinessRule.fromKey(row.roadworthinessRule),
  );

  static VehiclesCompanion _vehicleRow(Vehicle vehicle) =>
      VehiclesCompanion.insert(
        id: vehicle.id,
        plate: vehicle.plate.value,
        plateKey: vehicle.plate.comparable,
        plateFormat: vehicle.plate.format.key,
        nickname: Value(vehicle.nickname.trim()),
        make: Value(vehicle.make.trim()),
        model: Value(vehicle.model.trim()),
        version: Value(vehicle.version.trim()),
        fuel: Value(vehicle.fuel?.key),
        firstRegistration: Value(vehicle.firstRegistration?.toString()),
        vin: Value(vehicle.vin),
        mileage: vehicle.mileage,
        remindRoadworthiness: Value(vehicle.remindRoadworthiness),
        roadworthinessRule: Value(vehicle.roadworthinessRule?.key),
      );

  /// The old operations of an entry logged before v0.6.0 (spec 0023,
  /// R13), each once.
  static List<MaintenanceOperationsCompanion> _operationRows(
    MaintenanceEntry entry,
  ) => [
    for (final (position, item) in {...entry.legacyOperations}.indexed)
      MaintenanceOperationsCompanion.insert(
        entryId: entry.id,
        position: position,
        item: item.key,
      ),
  ];

  /// What was done, in order (spec 0023, Data).
  static List<MaintenanceJobsCompanion> _jobRows(MaintenanceEntry entry) => [
    for (final (position, job) in entry.jobs.indexed)
      MaintenanceJobsCompanion.insert(
        entryId: entry.id,
        position: position,
        operation: job.operation.key,
        job: job.key,
        otherText: Value(job.isOther ? job.other.trim() : ''),
        remindEveryMonths: Value(job.reminder?.months),
        remindEveryKm: Value(job.reminder?.km),
      ),
  ];

  /// A job row, or `null` when its operation or job is unknown.
  static JobDone? _job(JobRow row) {
    final operation = Operation.fromKey(row.operation);
    if (operation == null) return null;
    final reminder = row.remindEveryKm == null && row.remindEveryMonths == null
        ? null
        : ServiceInterval(km: row.remindEveryKm, months: row.remindEveryMonths);
    if (row.job == JobDone.otherKey) {
      return JobDone.other(operation, row.otherText, reminder: reminder);
    }
    final job = Job.fromKey(row.job);
    if (job == null || job.operation != operation) return null;
    return JobDone(job, reminder: reminder);
  }

  static MaintenanceEntry _entry(
    MaintenanceRow row,
    List<CatalogueItem> operations,
    List<JobDone> jobs,
  ) => MaintenanceEntry(
    id: row.id,
    vehicleId: row.vehicleId,
    date: CalendarDate.parse(row.date),
    mileage: row.mileage,
    jobs: jobs,
    legacyOperations: operations,
    description: row.description,
    cost: row.costCents == null ? null : Money(row.costCents!, Currency.eur),
    performer: Performer.fromKey(row.performer),
    garageName: row.garageName,
    notes: row.notes,
    testResult: RoadworthinessResult.fromKey(row.testResult),
    reminder: row.remindEveryKm == null && row.remindEveryMonths == null
        ? null
        : ServiceInterval(km: row.remindEveryKm, months: row.remindEveryMonths),
  );

  static MaintenanceEntriesCompanion _entryRow(MaintenanceEntry entry) =>
      MaintenanceEntriesCompanion.insert(
        id: entry.id,
        vehicleId: entry.vehicleId,
        date: entry.date.toString(),
        mileage: entry.mileage,
        description: Value(entry.description.trim()),
        costCents: Value(entry.cost?.minor),
        performer: entry.performer.key,
        garageName: Value(
          entry.performer == Performer.garage ? entry.garageName.trim() : '',
        ),
        notes: Value(entry.notes.trim()),
        // Spec 0019: tests are their own record; the column stays, unused.
        testResult: const Value(null),
        remindEveryMonths: Value(entry.reminder?.months),
        remindEveryKm: Value(entry.reminder?.km),
      );

  static PartReference _part(PartRow row) => PartReference(
    id: row.id,
    vehicleId: row.vehicleId,
    type: PartType.fromKey(row.type),
    reference: row.reference,
    brand: row.brand,
    notes: row.notes,
    maintenanceId: row.maintenanceId,
  );

  static PartReferencesCompanion _partRow(PartReference part) =>
      PartReferencesCompanion.insert(
        id: part.id,
        vehicleId: part.vehicleId,
        type: part.type.key,
        brand: Value(part.brand.trim()),
        reference: part.reference.trim(),
        notes: Value(part.notes.trim()),
        maintenanceId: Value(part.maintenanceId),
      );
}
