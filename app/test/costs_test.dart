import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo_core/revizo_core.dart';
import 'package:revizo_data/revizo_data.dart';

import 'helpers.dart';

// Spec 0021: what a car costs, per year. Today is 2026-12-17.
void main() {
  MaintenanceEntry maintenance(String id, CalendarDate date, {int? cents}) =>
      MaintenanceEntry(
        id: id,
        vehicleId: 'v1',
        date: date,
        mileage: 80000,
        legacyOperations: const [CatalogueItem.oilChange],
        cost: cents == null ? null : Money(cents, Currency.eur),
      );

  RoadworthinessTest visit(
    String id,
    CalendarDate date, {
    int? cents,
    String? of,
  }) => RoadworthinessTest(
    id: id,
    vehicleId: 'v1',
    date: date,
    mileage: 80000,
    result: of == null
        ? RoadworthinessResult.failedMajor
        : RoadworthinessResult.passed,
    cost: cents == null ? null : Money(cents, Currency.eur),
    reinspectionOf: of,
  );

  Future<void> seed(
    GarageRepository repository, {
    List<MaintenanceEntry> entries = const [],
    List<RoadworthinessTest> tests = const [],
  }) async {
    await repository.saveVehicle(clio(mileage: 90000));
    for (final entry in entries) {
      await repository.saveEntry(entry);
    }
    for (final test in tests) {
      await repository.saveTest(test);
    }
  }

  Finder inSection(Finder finder) => find.descendant(
    of: find.byKey(const Key('costsSection')),
    matching: finder,
  );

  testWidgets("AC1, AC3: the spec's example, per year, with the note", (
    tester,
  ) async {
    await pumpRevizo(
      tester,
      seed: (r) => seed(
        r,
        entries: [
          maintenance('oil', CalendarDate(2026, 3, 12), cents: 8900),
          maintenance('pads', CalendarDate(2026, 9, 4), cents: 6490),
          maintenance('tyres', CalendarDate(2025, 11, 20), cents: 41200),
          maintenance('filter', CalendarDate(2025, 6, 3)),
        ],
        tests: [
          visit('ct', CalendarDate(2026, 5, 14), cents: 7800),
          visit('cv', CalendarDate(2026, 5, 27), cents: 2500, of: 'ct'),
        ],
      ),
    );
    await tapIn(tester, find.text('Clio'));
    await tester.scrollUntilVisible(find.byKey(const Key('costsNote')), 200);

    expect(inSection(find.text('COSTS')), findsOneWidget);
    expect(inSection(find.text('Total: €668.90')), findsOneWidget);
    expect(inSection(find.text('since 2025')), findsOneWidget);

    final y2026 = find.byKey(const Key('costsYear-2026'));
    final y2025 = find.byKey(const Key('costsYear-2025'));
    expect(tester.getTopLeft(y2026).dy, lessThan(tester.getTopLeft(y2025).dy));
    Finder within(Finder year, String text) =>
        find.descendant(of: year, matching: find.text(text));
    expect(within(y2026, '€256.90'), findsOneWidget);
    expect(within(y2026, '€153.90'), findsOneWidget);
    expect(within(y2026, '€103.00'), findsOneWidget);
    expect(within(y2026, 'Roadworthiness tests'), findsOneWidget);
    expect(within(y2025, '€412.00'), findsNWidgets(2));
    expect(within(y2025, 'Maintenance'), findsOneWidget);
    expect(within(y2025, 'Roadworthiness tests'), findsNothing);

    expect(
      find.text(
        'Only the costs you entered are counted, so work you did yourself '
        'is counted without your time. 1 maintenance without a cost is not '
        'counted.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('AC2: no section without a cost, then it appears with one', (
    tester,
  ) async {
    final app = await pumpRevizo(
      tester,
      seed: (r) => seed(
        r,
        entries: [
          maintenance('a', CalendarDate(2026, 3, 12)),
          maintenance('b', CalendarDate(2026, 4, 12)),
        ],
        tests: [visit('ct', CalendarDate(2026, 5, 14))],
      ),
    );
    await tapIn(tester, find.text('Clio'));
    await tester.scrollUntilVisible(find.byKey(const Key('partsRow')), 200);
    expect(find.byKey(const Key('costsSection')), findsNothing);

    // Only a test has a cost; 0 € counts as entered.
    await tester.runAsync(
      () => app.repository.saveTest(
        visit('ct', CalendarDate(2026, 5, 14), cents: 0),
      ),
    );
    await settle(tester);
    await tester.scrollUntilVisible(find.byKey(const Key('costsNote')), 200);
    expect(inSection(find.text('Total: €0.00')), findsOneWidget);
    expect(inSection(find.text('since 2026')), findsOneWidget);
    expect(inSection(find.text('Roadworthiness tests')), findsOneWidget);
    expect(inSection(find.text('Maintenance')), findsNothing);
    expect(
      inSection(
        find.textContaining('2 maintenances without a cost are not counted.'),
      ),
      findsOneWidget,
    );
  });
}
