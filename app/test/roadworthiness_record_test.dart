import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo_core/revizo_core.dart';
import 'package:revizo_data/revizo_data.dart';

import 'helpers.dart';

// Spec 0019: the roadworthiness test, its own record. Today is 2026-12-17.
void main() {
  final car = Vehicle(
    id: 'v1',
    plate: french('AB-123-CD'),
    mileage: 84200,
    nickname: 'Clio',
    make: 'Renault',
    model: 'Clio IV',
    firstRegistration: CalendarDate(2019, 3, 2),
  );

  RoadworthinessTest visit(
    String id,
    CalendarDate date, {
    RoadworthinessResult result = RoadworthinessResult.passed,
    String centre = '',
    String? of,
  }) => RoadworthinessTest(
    id: id,
    vehicleId: 'v1',
    date: date,
    mileage: 80000,
    result: result,
    centre: centre,
    reinspectionOf: of,
  );

  Future<void> seed(
    GarageRepository repository,
    List<RoadworthinessTest> tests,
  ) async {
    await repository.saveVehicle(car);
    for (final test in tests) {
      await repository.saveTest(test);
    }
  }

  Future<void> openSection(WidgetTester tester) async {
    await tapIn(tester, find.text('Clio'));
    await tester.scrollUntilVisible(find.byKey(const Key('testsLog')), 200);
  }

  testWidgets('R2: the tests, newest first, with result and centre', (
    tester,
  ) async {
    await pumpRevizo(
      tester,
      seed: (r) => seed(r, [
        visit('t1', CalendarDate(2023, 4, 20)),
        visit('t2', CalendarDate(2025, 5, 14), centre: 'Autosur'),
      ]),
    );
    await openSection(tester);
    final newest = find.byKey(const Key('test-t2'));
    final oldest = find.byKey(const Key('test-t1'));
    expect(
      tester.getTopLeft(newest).dy,
      lessThan(tester.getTopLeft(oldest).dy),
    );
    expect(
      find.descendant(of: newest, matching: find.text('Passed · Autosur')),
      findsOneWidget,
    );
  });

  testWidgets('R3, R4: Log a test saves it and raises the car\'s mileage', (
    tester,
  ) async {
    final app = await pumpRevizo(tester, seed: (r) => seed(r, []));
    await openSection(tester);
    expect(find.text('No test logged yet.'), findsOneWidget);
    await tapIn(tester, find.byKey(const Key('testsLog')));
    expect(find.text('New roadworthiness test'), findsOneWidget);
    // No maintenance fields: no operations, no parts.
    expect(find.byKey(const Key('op-oil_change')), findsNothing);
    await tester.enterText(find.byKey(const Key('testMileage')), '85000');
    await tapIn(tester, find.byKey(const Key('testResult-failedMajor')));
    await tester.enterText(find.byKey(const Key('testCentre')), 'Autosur');
    await tester.enterText(find.byKey(const Key('testLocation')), 'Lyon 3e');
    await tester.ensureVisible(find.byKey(const Key('remindTest')));
    await tapIn(tester, find.byKey(const Key('remindTest')));
    await tester.ensureVisible(find.byKey(const Key('saveTest')));
    await tapIn(tester, find.byKey(const Key('saveTest')));
    final garage = await tester.runAsync(app.repository.loadGarage);
    final saved = garage!.tests.single;
    expect(
      (saved.result, saved.centre, saved.location, saved.mileage),
      (RoadworthinessResult.failedMajor, 'Autosur', 'Lyon 3e', 85000),
    );
    expect(garage.vehicle('v1')!.mileage, 85000);
    expect(garage.vehicle('v1')!.remindRoadworthiness, isTrue);
    // R6: not a maintenance.
    expect(garage.entries, isEmpty);
  });

  testWidgets('R2, R3: a failed test offers its re-inspection, prefilled', (
    tester,
  ) async {
    final app = await pumpRevizo(
      tester,
      seed: (r) => seed(r, [
        visit(
          't1',
          CalendarDate(2026, 11, 2),
          result: RoadworthinessResult.failedCritical,
          centre: 'Autosur',
        ),
      ]),
    );
    await openSection(tester);
    expect(
      find.descendant(
        of: find.byKey(const Key('reinspectionDue-t1')),
        matching: find.text('Re-inspection by Jan 1, 2027'),
      ),
      findsOneWidget,
    );
    expect(
      find.text('Critical defects: do not drive until repaired'),
      findsWidgets,
    );
    await tapIn(tester, find.byKey(const Key('reinspectionLog-t1')));
    expect(find.text('Re-inspection'), findsOneWidget);
    final centre = tester.widget<TextField>(
      find.descendant(
        of: find.byKey(const Key('testCentre')),
        matching: find.byType(TextField),
      ),
    );
    expect(centre.controller!.text, 'Autosur');
    await tester.ensureVisible(find.byKey(const Key('saveTest')));
    await tapIn(tester, find.byKey(const Key('saveTest')));
    final garage = await tester.runAsync(app.repository.loadGarage);
    expect(garage!.tests.where((t) => t.reinspectionOf == 't1'), hasLength(1));
    await tester.scrollUntilVisible(find.byKey(const Key('testsLog')), 200);
    expect(find.byKey(const Key('reinspectionPassed-t1')), findsOneWidget);
    expect(find.byKey(const Key('reinspectionLog-t1')), findsNothing);
  });

  testWidgets('R3: deleting a test deletes its re-inspections', (tester) async {
    final app = await pumpRevizo(
      tester,
      seed: (r) => seed(r, [
        visit(
          't1',
          CalendarDate(2026, 11, 2),
          result: RoadworthinessResult.failedMajor,
        ),
        visit('t2', CalendarDate(2026, 11, 20), of: 't1'),
      ]),
    );
    await openSection(tester);
    await tapIn(tester, find.byKey(const Key('test-t1')));
    expect(find.text('Roadworthiness test'), findsOneWidget);
    await tapIn(tester, find.byKey(const Key('testMenu')));
    await tapIn(tester, find.byKey(const Key('testDelete')));
    expect(
      find.text('Delete this test and its re-inspections?'),
      findsOneWidget,
    );
    await tapIn(tester, find.text('Delete').last);
    final garage = await tester.runAsync(app.repository.loadGarage);
    expect(garage!.tests, isEmpty);
  });
}
