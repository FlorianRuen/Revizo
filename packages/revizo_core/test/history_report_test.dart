import 'package:revizo_core/revizo_core.dart';
import 'package:test/test.dart';

// Spec 0022: the example of the spec, a Renault Clio with an oil change,
// a fitted oil filter and a passed test.
final clio = Vehicle(
  id: 'clio',
  plate: Plate.parse('AB-123-CD', PlateFormat.french).plate!,
  mileage: 84200,
  make: 'Renault',
  model: 'Clio',
  version: '1.5 dCi 90',
);

Money eur(int cents) => Money(cents, Currency.eur);

final oilChange = MaintenanceEntry(
  id: 'oil',
  vehicleId: 'clio',
  date: CalendarDate(2026, 3, 12),
  mileage: 84200,
  jobs: [JobDone(Job.engineOil), JobDone(Job.oilFilter)],
  garageName: 'Garage du Centre',
  cost: eur(8900),
  notes: 'Paid cash, ask for Marc',
);

final pads = MaintenanceEntry(
  id: 'pads',
  vehicleId: 'clio',
  date: CalendarDate(2026, 9, 4),
  mileage: 86000,
  legacyOperations: const [CatalogueItem.brakePads],
  description: '  Front pads  ',
  performer: Performer.myself,
  garageName: 'Ignored',
  cost: eur(6490),
);

final older = MaintenanceEntry(
  id: 'tyres',
  vehicleId: 'clio',
  date: CalendarDate(2025, 11, 20),
  mileage: 80000,
  legacyOperations: const [CatalogueItem.tyres],
);

final otherCar = MaintenanceEntry(
  id: 'other',
  vehicleId: '308',
  date: CalendarDate(2026, 1, 1),
  mileage: 1000,
  cost: eur(100),
);

final passed = RoadworthinessTest(
  id: 't1',
  vehicleId: 'clio',
  date: CalendarDate(2026, 5, 14),
  mileage: 84900,
  centre: 'Contrôle Auto Sud',
  location: 'Lyon',
  cost: eur(7800),
  notes: 'Private',
);

final failed = RoadworthinessTest(
  id: 't0',
  vehicleId: 'clio',
  date: CalendarDate(2024, 5, 2),
  mileage: 70000,
  result: RoadworthinessResult.failedMajor,
  cost: eur(7800),
);

final reinspection2 = RoadworthinessTest(
  id: 'r2',
  vehicleId: 'clio',
  date: CalendarDate(2024, 6, 20),
  mileage: 70400,
  reinspectionOf: 't0',
  cost: eur(2500),
);

final reinspection1 = RoadworthinessTest(
  id: 'r1',
  vehicleId: 'clio',
  date: CalendarDate(2024, 5, 30),
  mileage: 70300,
  result: RoadworthinessResult.failedMajor,
  reinspectionOf: 't0',
);

const filter = PartReference(
  id: 'p1',
  vehicleId: 'clio',
  type: PartType.job(Job.oilFilter),
  brand: 'Purflux',
  reference: 'L358A',
  notes: 'Fitted note',
  maintenanceId: 'oil',
);

// A reference logged before v0.6.0: Wipers, now an operation (spec 0023,
// R14).
final wipers = PartReference(
  id: 'p2',
  vehicleId: 'clio',
  type: PartType.fromKey('wipers'),
  brand: 'Bosch',
  reference: 'A 297 S',
  notes: 'From 03/2019',
);

const orphan = PartReference(
  id: 'p3',
  vehicleId: 'clio',
  type: PartType.job(Job.airFilter),
  brand: 'Mann',
  reference: 'C 2433',
  maintenanceId: 'deleted',
);

HistoryReport report({required bool costs}) => HistoryReport.of(
  vehicle: clio,
  entries: [older, oilChange, otherCar, pads],
  tests: [reinspection2, passed, failed, reinspection1],
  parts: [orphan, filter, wipers],
  includeCosts: costs,
);

void main() {
  group('AC1: content and order', () {
    final content = report(costs: true);

    test('the car', () {
      expect(content.vehicle, same(clio));
      expect(content.includesCosts, isTrue);
    });

    test('the maintenance of the car, newest first', () {
      expect(content.maintenance.map((m) => m.date), [
        CalendarDate(2026, 9, 4),
        CalendarDate(2026, 3, 12),
        CalendarDate(2025, 11, 20),
      ]);
      final oil = content.maintenance[1];
      expect(oil.mileage, 84200);
      // Spec 0023, R11: one line per operation, with its jobs.
      expect(oil.operations, hasLength(1));
      expect(oil.operations.single.operation, Operation.oilChange);
      expect(oil.operations.single.jobs.map((j) => j.job), [
        Job.engineOil,
        Job.oilFilter,
      ]);
      expect(oil.performer, Performer.garage);
      expect(oil.garageName, 'Garage du Centre');
      expect(oil.cost, eur(8900));
      expect(oil.partsFitted, hasLength(1));
      expect(oil.partsFitted.single.type, const PartType.job(Job.oilFilter));
      expect(oil.partsFitted.single.brand, 'Purflux');
      expect(oil.partsFitted.single.reference, 'L358A');
      // Only type, brand and reference for a fitted part.
      expect(oil.partsFitted.single.notes, isEmpty);
    });

    test('the description trimmed, no garage name when done oneself', () {
      final mine = content.maintenance.first;
      expect(mine.description, 'Front pads');
      // Spec 0023, R13: the old Brake pads are Brakes, with no job.
      expect(mine.operations.single.operation, Operation.brakes);
      expect(mine.operations.single.jobs, isEmpty);
      expect(mine.performer, Performer.myself);
      expect(mine.garageName, isEmpty);
      expect(mine.partsFitted, isEmpty);
    });

    test('tests newest first, re-inspections under their test', () {
      expect(content.tests.map((t) => t.date), [
        CalendarDate(2026, 5, 14),
        CalendarDate(2024, 5, 2),
      ]);
      final first = content.tests.first;
      expect(first.result, RoadworthinessResult.passed);
      expect(first.centre, 'Contrôle Auto Sud');
      expect(first.location, 'Lyon');
      expect(first.mileage, 84900);
      expect(first.cost, eur(7800));
      expect(first.reinspections, isEmpty);
      final second = content.tests[1];
      expect(second.result, RoadworthinessResult.failedMajor);
      expect(second.reinspections.map((r) => r.date), [
        CalendarDate(2024, 5, 30),
        CalendarDate(2024, 6, 20),
      ]);
      expect(second.reinspections.last.cost, eur(2500));
    });

    test('a re-inspection whose test is gone stands alone', () {
      final content = HistoryReport.of(
        vehicle: clio,
        entries: const [],
        tests: [reinspection1],
        includeCosts: false,
      );
      expect(content.tests.single.date, reinspection1.date);
    });

    test('the parts not linked to one of its maintenances', () {
      expect(
        content.parts.map((p) => p.reference),
        // Catalogue order: air filter before wipers.
        ['C 2433', 'A 297 S'],
      );
      expect(content.parts.last.notes, 'From 03/2019');
    });

    test('nothing when the car has nothing logged', () {
      final empty = HistoryReport.of(
        vehicle: clio,
        entries: [otherCar],
        includeCosts: true,
      );
      expect(empty.maintenance, isEmpty);
      expect(empty.tests, isEmpty);
      expect(empty.parts, isEmpty);
    });
  });

  test('AC2: without costs, no amount anywhere', () {
    final content = report(costs: false);
    expect(content.includesCosts, isFalse);
    expect(content.costs, isNull);
    expect(content.maintenance, hasLength(3));
    expect([for (final m in content.maintenance) ?m.cost], isEmpty);
    final tests = [
      for (final test in content.tests) ...[test, ...test.reinspections],
    ];
    expect(tests, hasLength(4));
    expect([for (final t in tests) ?t.cost], isEmpty);
  });

  test('R4: with costs, the costs per year of spec 0021, this car only', () {
    final costs = report(costs: true).costs!;
    // 89.00 + 64.90 + 78.00 + 78.00 + 25.00; the other car's 1.00 is not.
    expect(costs.total, eur(33490));
    expect(costs.firstYear, 2024);
    expect(costs.years.map((y) => y.year), [2026, 2024]);
    expect(costs.years.first.maintenance, eur(15390));
    expect(costs.years.first.tests, eur(7800));
    expect(costs.years.last.maintenance, isNull);
    expect(costs.years.last.tests, eur(10300));
    // The tyres of 2025 have no cost.
    expect(costs.withoutCost, 1);
  });

  test('R4: no costs block when no cost was entered', () {
    final content = HistoryReport.of(
      vehicle: clio,
      entries: [older],
      includeCosts: true,
    );
    expect(content.costs, isNull);
  });

  group('R2: file name', () {
    final today = CalendarDate(2026, 12, 20);

    test('the plate, without spaces or dashes, lower case', () {
      expect(
        HistoryReport.fileName(clio, today),
        'revizo-ab123cd-2026-12-20.pdf',
      );
      final dutch = Vehicle(
        id: 'nl',
        plate: Plate.parse('52-xkl 7', PlateFormat.other).plate!,
        mileage: 0,
      );
      expect(
        HistoryReport.fileName(dutch, today),
        'revizo-52xkl7-2026-12-20.pdf',
      );
    });

    test('the display name when there is no plate', () {
      final noPlate = Vehicle(
        id: 'x',
        plate: Plate.stored('', PlateFormat.other),
        mileage: 0,
        nickname: 'Ma "Clio" / bleue',
      );
      expect(
        HistoryReport.fileName(noPlate, today),
        'revizo-ma-clio-bleue-2026-12-20.pdf',
      );
    });
  });
}
