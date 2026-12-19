import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo_core/revizo_core.dart';
import 'package:revizo_data/revizo_data.dart';

import 'helpers.dart';

// Spec 0016: the roadworthiness tests of a car. Today is 2026-12-17.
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

  MaintenanceEntry inspection(
    String id,
    CalendarDate date,
    RoadworthinessResult? result,
  ) => MaintenanceEntry(
    id: id,
    vehicleId: 'v1',
    date: date,
    mileage: 80000,
    operations: const [CatalogueItem.roadworthinessTest],
    testResult: result,
  );

  Future<void> seed(
    GarageRepository repository,
    List<MaintenanceEntry> tests,
  ) async {
    await repository.saveVehicle(car);
    for (final test in tests) {
      await repository.saveEntry(test);
    }
  }

  testWidgets('R1: the tests, newest first, with their result', (tester) async {
    await pumpRevizo(
      tester,
      seed: (r) => seed(r, [
        inspection('e1', CalendarDate(2023, 4, 20), null),
        inspection(
          'e2',
          CalendarDate(2025, 5, 14),
          RoadworthinessResult.passed,
        ),
      ]),
    );
    await tapIn(tester, find.text('Clio'));
    final newest = find.byKey(const Key('test-e2'));
    final oldest = find.byKey(const Key('test-e1'));
    await tester.scrollUntilVisible(oldest, 200);
    expect(
      tester.getTopLeft(newest).dy,
      lessThan(tester.getTopLeft(oldest).dy),
    );
    expect(
      find.descendant(of: newest, matching: find.textContaining('Passed')),
      findsOneWidget,
    );
    await tapIn(tester, newest);
    expect(find.byKey(const Key('entryTestResult')), findsOneWidget);
  });

  testWidgets('R2, R3: Log a test saves a passed test', (tester) async {
    final app = await pumpRevizo(tester, seed: (r) => seed(r, []));
    await tapIn(tester, find.text('Clio'));
    await tester.scrollUntilVisible(find.byKey(const Key('testsLog')), 200);
    expect(find.text('No test logged yet.'), findsOneWidget);
    await tapIn(tester, find.byKey(const Key('testsLog')));
    expect(find.text('Passed'), findsOneWidget);
    await tapIn(tester, find.byKey(const Key('saveEntry')));
    final garage = await tester.runAsync(app.repository.loadGarage);
    final saved = garage!.entries.single;
    expect(saved.operations, [CatalogueItem.roadworthinessTest]);
    expect(saved.testResult, RoadworthinessResult.passed);
  });

  testWidgets('R3: Failed: major defects is saved from the field', (
    tester,
  ) async {
    final app = await pumpRevizo(tester, seed: (r) => seed(r, []));
    await tapIn(tester, find.text('Clio'));
    await tester.scrollUntilVisible(find.byKey(const Key('testsLog')), 200);
    await tapIn(tester, find.byKey(const Key('testsLog')));
    await tapIn(tester, find.byKey(const Key('testResult')));
    await tapIn(tester, find.text('Failed: major defects').last);
    await tapIn(tester, find.byKey(const Key('saveEntry')));
    final garage = await tester.runAsync(app.repository.loadGarage);
    expect(garage!.entries.single.testResult, RoadworthinessResult.failedMajor);
  });

  testWidgets('R4, R6: a critical failure shows the re-inspection', (
    tester,
  ) async {
    await pumpRevizo(
      tester,
      seed: (r) => seed(r, [
        inspection(
          'e1',
          CalendarDate(2026, 11, 2),
          RoadworthinessResult.failedCritical,
        ),
      ]),
    );
    await tapIn(tester, find.text('Clio'));
    expect(find.textContaining('Re-inspection by'), findsOneWidget);
    expect(
      find.text('Critical defects: do not drive until repaired'),
      findsOneWidget,
    );
  });
}
