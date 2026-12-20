import 'package:revizo_core/revizo_core.dart';
import 'package:test/test.dart';

// Spec 0019: the test, its own record.
void main() {
  final clio = Vehicle(
    id: 'v1',
    plate: Plate.parse('AB-123-CD', PlateFormat.french).plate!,
    mileage: 84200,
    firstRegistration: CalendarDate(2019, 3, 2),
  );

  RoadworthinessTest visit(
    String id,
    CalendarDate date, {
    RoadworthinessResult result = RoadworthinessResult.passed,
    String? of,
    int mileage = 80000,
  }) => RoadworthinessTest(
    id: id,
    vehicleId: 'v1',
    date: date,
    mileage: mileage,
    result: result,
    reinspectionOf: of,
  );

  RoadworthinessDate dueOn(
    List<RoadworthinessTest> tests,
    CalendarDate today,
  ) => RoadworthinessDue.of(clio, tests, today) as RoadworthinessDate;

  test('R5: passed, 2 years from it', () {
    final due = dueOn([
      visit('a', CalendarDate(2025, 5, 14)),
    ], CalendarDate(2026, 12, 19));
    expect(due.date, CalendarDate(2027, 5, 13));
    expect(due.reinspection, isFalse);
  });

  test('R5: failed, the re-inspection by the day before 2 months', () {
    final due = dueOn([
      visit(
        'a',
        CalendarDate(2026, 5, 14),
        result: RoadworthinessResult.failedMajor,
      ),
    ], CalendarDate(2026, 5, 20));
    expect(due.date, CalendarDate(2026, 7, 13));
    expect(
      (due.reinspection, due.critical, due.state),
      (true, false, RoadworthinessState.soon),
    );
  });

  test('R5: a re-inspection passed: 2 years from the failed test', () {
    final tests = [
      visit(
        'a',
        CalendarDate(2026, 6, 5),
        result: RoadworthinessResult.failedMajor,
      ),
      visit('b', CalendarDate(2026, 7, 4), of: 'a'),
    ];
    expect(
      dueOn(tests, CalendarDate(2026, 12, 19)).date,
      CalendarDate(2028, 6, 4),
    );
    // A re-inspection never counts as the last test.
    expect(RoadworthinessDue.lastTest(tests)?.id, 'a');
    expect(
      RoadworthinessDue.reinspectionsOf(tests.first, tests).single.id,
      'b',
    );
  });

  test('R5: critical until a re-inspection passes; a failed one keeps the '
      'date', () {
    final tests = [
      visit(
        'a',
        CalendarDate(2026, 5, 14),
        result: RoadworthinessResult.failedCritical,
      ),
      visit(
        'b',
        CalendarDate(2026, 6, 1),
        of: 'a',
        result: RoadworthinessResult.failedMajor,
      ),
    ];
    final due = dueOn(tests, CalendarDate(2026, 6, 2));
    expect(due.date, CalendarDate(2026, 7, 13));
    // The latest visit found major defects only.
    expect(due.critical, isFalse);
    expect(dueOn([tests.first], CalendarDate(2026, 5, 15)).critical, isTrue);
  });

  test('R4: tests are mileage readings', () {
    final entries = [
      MaintenanceEntry(
        id: 'e',
        vehicleId: 'v1',
        date: CalendarDate(2024, 3, 2),
        mileage: 58418,
        legacyOperations: const [CatalogueItem.oilChange],
      ),
    ];
    final tests = [visit('a', CalendarDate(2026, 3, 2), mileage: 84200)];
    expect(History.kmPerYear(entries), isNull);
    expect(History.kmPerYear(entries, tests: tests), 12900);
    expect(History.latestReading(entries, tests: tests)?.mileage, 84200);
  });

  test('R7: entries with the test operation become tests', () {
    final only = MaintenanceEntry(
      id: 'ct',
      vehicleId: 'v1',
      date: CalendarDate(2026, 5, 14),
      mileage: 80000,
      legacyOperations: const [CatalogueItem.roadworthinessTest],
      garageName: 'Autosur',
      testResult: RoadworthinessResult.failedMajor,
      notes: 'Wiper',
    );
    final again = MaintenanceEntry(
      id: 'ct2',
      vehicleId: 'v1',
      date: CalendarDate(2026, 7, 1),
      mileage: 80500,
      legacyOperations: const [CatalogueItem.roadworthinessTest],
    );
    final mixed = MaintenanceEntry(
      id: 'mixed',
      vehicleId: 'v1',
      date: CalendarDate(2025, 5, 14),
      mileage: 76000,
      legacyOperations: const [
        CatalogueItem.roadworthinessTest,
        CatalogueItem.wipers,
      ],
      cost: Money(9500, Currency.eur),
      garageName: 'Autosur',
    );
    final oil = MaintenanceEntry(
      id: 'oil',
      vehicleId: 'v1',
      date: CalendarDate(2026, 3, 2),
      mileage: 84200,
      legacyOperations: const [CatalogueItem.oilChange],
    );
    final split = RoadworthinessTests.fromEntries([only, again, mixed, oil]);
    final byId = {for (final t in split.tests) t.id: t};
    expect(byId.keys, unorderedEquals(['ct', 'ct2', 'mixed']));
    expect(byId['ct']!.result, RoadworthinessResult.failedMajor);
    expect((byId['ct']!.centre, byId['ct']!.notes), ('Autosur', 'Wiper'));
    // In the 2 months after a converted test: its re-inspection, passed.
    expect(byId['ct2']!.reinspectionOf, 'ct');
    expect(byId['ct2']!.result, RoadworthinessResult.passed);
    expect(byId['mixed']!.cost, Money(9500, Currency.eur));
    expect(split.entries.map((e) => e.id), ['mixed', 'oil']);
    final wipers = split.entries.first;
    expect(wipers.legacyOperations, [CatalogueItem.wipers]);
    expect(wipers.cost, isNull);
    expect(wipers.isRoadworthinessTest, isFalse);
  });
}
