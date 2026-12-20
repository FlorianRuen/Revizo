import 'package:revizo_core/revizo_core.dart';
import 'package:test/test.dart';

MaintenanceEntry entry(
  String id,
  String date,
  int mileage, {
  List<CatalogueItem> legacyOperations = const [],
  int? cents,
}) => MaintenanceEntry(
  id: id,
  vehicleId: 'clio',
  date: CalendarDate.parse(date),
  mileage: mileage,
  legacyOperations: legacyOperations,
  cost: cents == null ? null : Money(cents, Currency.eur),
);

void main() {
  final entries = [
    entry(
      'a',
      '2025-03-02',
      72000,
      legacyOperations: [CatalogueItem.oilChange],
      cents: 8900,
    ),
    entry(
      'b',
      '2026-11-20',
      84200,
      legacyOperations: [CatalogueItem.brakePads],
    ),
    entry(
      'c',
      '2026-03-02',
      80100,
      legacyOperations: [CatalogueItem.oilChange, CatalogueItem.oilFilter],
      cents: 12050,
    ),
    entry('d', '2026-03-02', 80000, legacyOperations: [CatalogueItem.tyres]),
  ];

  test('timeline is newest first, then by mileage', () {
    expect(History.timeline(entries).map((e) => e.id), ['b', 'c', 'd', 'a']);
  });

  test('lastDoneLegacy finds the newest entry with the old operation', () {
    expect(History.lastDoneLegacy(entries, CatalogueItem.oilChange)!.id, 'c');
    expect(History.lastDoneLegacy(entries, CatalogueItem.clutch), isNull);
  });

  test('spec 0023: lastDone finds the newest entry with the job, old '
      'operations read as R13', () {
    final withJobs = [
      ...entries,
      MaintenanceEntry(
        id: 'e',
        vehicleId: 'clio',
        date: CalendarDate.parse('2026-01-10'),
        mileage: 79000,
        jobs: [JobDone(Job.oilFilter), JobDone(Job.frontPads)],
      ),
    ];
    // 'c' has the old Oil filter, which is now the job.
    expect(History.lastDone(withJobs, JobDone(Job.oilFilter))!.id, 'c');
    expect(History.lastDone(withJobs, JobDone(Job.frontPads))!.id, 'e');
    // Brake pads, before v0.6.0, are Brakes with no job.
    expect(History.lastDone(withJobs, JobDone(Job.rearPads)), isNull);
  });

  test('totalCost sums the known costs', () {
    expect(History.totalCost(entries), Money(20950, Currency.eur));
    expect(History.totalCost([entries[1]]), isNull);
  });

  test('byYear groups newest year first', () {
    final years = History.byYear(entries);
    expect(years.map((g) => g.year), [2026, 2025]);
    expect(years.first.entries.map((e) => e.id), ['b', 'c', 'd']);
  });

  test('a vehicle is named by nickname, then make and model, then plate', () {
    final plate = Plate.parse('AB-123-CD', PlateFormat.french).plate!;
    expect(
      Vehicle(
        id: '1',
        plate: plate,
        mileage: 0,
        nickname: 'Titine',
      ).displayName,
      'Titine',
    );
    expect(
      Vehicle(
        id: '1',
        plate: plate,
        mileage: 0,
        make: 'Renault',
        model: 'Clio',
      ).displayName,
      'Renault Clio',
    );
    expect(Vehicle(id: '1', plate: plate, mileage: 0).displayName, 'AB-123-CD');
  });
}
