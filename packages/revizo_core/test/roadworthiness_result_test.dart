import 'package:revizo_core/revizo_core.dart';
import 'package:test/test.dart';

// Spec 0016. The dates come from service-public.gouv.fr (F33354, checked
// on 1 January 2026): tested on 14 May 2026, re-inspection by 13 July;
// failed on 5 June 2026, re-inspected on 4 July, valid until 4 June 2028.
void main() {
  final car = Vehicle(
    id: 'v1',
    plate: Plate.parse('AB-123-CD', PlateFormat.french).plate!,
    mileage: 84200,
    firstRegistration: CalendarDate(2019, 3, 2),
  );
  const passed = RoadworthinessResult.passed;
  const major = RoadworthinessResult.failedMajor;
  const critical = RoadworthinessResult.failedCritical;

  var count = 0;
  MaintenanceEntry inspection(
    int y,
    int m,
    int d, [
    RoadworthinessResult? result,
  ]) => MaintenanceEntry(
    id: 'e${count++}',
    vehicleId: 'v1',
    date: CalendarDate(y, m, d),
    mileage: 80000,
    legacyOperations: const [CatalogueItem.roadworthinessTest],
    testResult: result,
  );

  RoadworthinessDate due(List<MaintenanceEntry> tests, CalendarDate today) =>
      _dueOf(car, tests, today) as RoadworthinessDate;

  void expectDue(
    RoadworthinessDate due,
    CalendarDate date, {
    required RoadworthinessState state,
    bool reinspection = false,
    bool critical = false,
  }) {
    expect(due.date, date);
    expect(due.state, state);
    expect(due.reinspection, reinspection);
    expect(due.critical, critical);
  }

  test('a passed test: 2 years, as spec 0014', () {
    expectDue(
      due([inspection(2025, 5, 14, passed)], CalendarDate(2026, 12, 18)),
      CalendarDate(2027, 5, 13),
      state: RoadworthinessState.ok,
    );
  });

  test('R4: a failed test: the re-inspection within 2 months', () {
    final failed = [inspection(2026, 5, 14, major)];
    expectDue(
      due(failed, CalendarDate(2026, 5, 20)),
      CalendarDate(2026, 7, 13),
      state: RoadworthinessState.soon,
      reinspection: true,
    );
    expectDue(
      due(failed, CalendarDate(2026, 7, 13)),
      CalendarDate(2026, 7, 13),
      state: RoadworthinessState.soon,
      reinspection: true,
    );
    expectDue(
      due(failed, CalendarDate(2026, 7, 14)),
      CalendarDate(2026, 7, 13),
      state: RoadworthinessState.late,
      reinspection: true,
    );
  });

  test('R4: a passed re-inspection: 2 years from the failed test', () {
    expectDue(
      due([
        inspection(2026, 6, 5, major),
        inspection(2026, 7, 4, passed),
      ], CalendarDate(2026, 12, 18)),
      CalendarDate(2028, 6, 4),
      state: RoadworthinessState.ok,
    );
  });

  test('R6: critical defects, until a re-inspection passes', () {
    expectDue(
      due([inspection(2026, 5, 14, critical)], CalendarDate(2026, 5, 15)),
      CalendarDate(2026, 7, 13),
      state: RoadworthinessState.soon,
      reinspection: true,
      critical: true,
    );
    // Repaired, re-inspected with a major defect left: no longer critical.
    expectDue(
      due([
        inspection(2026, 5, 14, critical),
        inspection(2026, 6, 1, major),
      ], CalendarDate(2026, 6, 2)),
      CalendarDate(2026, 7, 13),
      state: RoadworthinessState.soon,
      reinspection: true,
    );
  });

  test('R5: a failed re-inspection keeps the first deadline', () {
    expectDue(
      due([
        inspection(2026, 5, 14, major),
        inspection(2026, 6, 1, major),
      ], CalendarDate(2026, 6, 2)),
      CalendarDate(2026, 7, 13),
      state: RoadworthinessState.soon,
      reinspection: true,
    );
  });

  test('R5: a test after the 2 months is a new test', () {
    final tests = [
      inspection(2026, 5, 14, major),
      inspection(2026, 7, 20, passed),
    ];
    expectDue(
      due(tests, CalendarDate(2026, 12, 18)),
      CalendarDate(2028, 7, 19),
      state: RoadworthinessState.ok,
    );
    // Between the deadline and that test: late.
    expectDue(
      due([tests.first], CalendarDate(2026, 7, 16)),
      CalendarDate(2026, 7, 13),
      state: RoadworthinessState.late,
      reinspection: true,
    );
  });

  test('R7: a test with no result counts as passed', () {
    expectDue(
      due([inspection(2025, 5, 14)], CalendarDate(2026, 12, 18)),
      CalendarDate(2027, 5, 13),
      state: RoadworthinessState.ok,
    );
    // A re-inspection with no result closes the failed test.
    expectDue(
      due([
        inspection(2026, 6, 5, major),
        inspection(2026, 7, 4),
      ], CalendarDate(2026, 12, 18)),
      CalendarDate(2028, 6, 4),
      state: RoadworthinessState.ok,
    );
  });

  test('results have stable keys', () {
    expect(
      [for (final r in RoadworthinessResult.values) r.key],
      ['passed', 'failedMajor', 'failedCritical'],
    );
    expect(RoadworthinessResult.fromKey('failedMajor'), major);
    expect(RoadworthinessResult.fromKey(null), isNull);
    expect(RoadworthinessResult.fromKey('x'), isNull);
  });
}

/// The tests logged as maintenance before v0.5.0, converted as spec 0019,
/// R7, then computed.
RoadworthinessDue _dueOf(
  Vehicle vehicle,
  List<MaintenanceEntry> entries,
  CalendarDate today,
) => RoadworthinessDue.of(
  vehicle,
  RoadworthinessTests.fromEntries(entries).tests,
  today,
);
