import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo_core/revizo_core.dart';

import 'helpers.dart';

// Spec 0014. Dates are relative to today, so that the tests stay true.
void main() {
  final today = CalendarDate.today();

  Vehicle car({Plate? plate, CalendarDate? registered}) => Vehicle(
    id: 'v1',
    plate: plate ?? french('AB-123-CD'),
    mileage: 80000,
    nickname: 'Clio',
    make: 'Renault',
    model: 'Clio',
    firstRegistration: registered,
  );

  MaintenanceEntry inspection(CalendarDate date) => MaintenanceEntry(
    id: 'e1',
    vehicleId: 'v1',
    date: date,
    mileage: 78000,
    operations: const [CatalogueItem.roadworthinessTest],
  );

  Future<void> openCar(
    WidgetTester tester, {
    Plate? plate,
    CalendarDate? registered,
    CalendarDate? tested,
  }) async {
    await pumpRevizo(
      tester,
      seed: (r) async {
        await r.saveVehicle(car(plate: plate, registered: registered));
        if (tested != null) await r.saveEntry(inspection(tested));
      },
    );
    await tapIn(tester, find.text('Clio'));
  }

  Color? colorOf(WidgetTester tester, String start) =>
      tester.widget<Text>(find.textContaining(start)).style?.color;

  ColorScheme scheme(WidgetTester tester) =>
      Theme.of(tester.element(find.byKey(const Key('roadworthiness'))))
          .colorScheme;

  testWidgets('AC2: the next test, in the normal colour', (tester) async {
    await openCar(tester, tested: today.addMonths(-6));
    expect(find.textContaining('Next roadworthiness test by'), findsOneWidget);
    expect(
      colorOf(tester, 'Next roadworthiness'),
      scheme(tester).onSurfaceVariant,
    );
  });

  testWidgets('AC2: in amber within 2 months', (tester) async {
    await openCar(tester, tested: today.addMonths(-23));
    expect(colorOf(tester, 'Next roadworthiness'), scheme(tester).tertiary);
  });

  testWidgets('AC2: in red when late', (tester) async {
    await openCar(tester, tested: today.addMonths(-25));
    expect(
      find.textContaining('Roadworthiness test overdue: due by'),
      findsOneWidget,
    );
    expect(
      colorOf(tester, 'Roadworthiness test overdue'),
      scheme(tester).error,
    );
  });

  testWidgets('R1: the first test, from the first registration', (
    tester,
  ) async {
    await openCar(tester, registered: today.addMonths(-12));
    expect(find.textContaining('First roadworthiness test by'), findsOneWidget);
  });

  testWidgets('AC3: over 4 years with no test, asks for the last one', (
    tester,
  ) async {
    await openCar(tester, registered: today.addMonths(-60));
    expect(
      find.text(
        'Log your last roadworthiness test to know when the next one is due',
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('roadworthinessHint')), findsNothing);
  });

  testWidgets('AC3: no dates: a hint in Details opens the editor', (
    tester,
  ) async {
    await openCar(tester);
    expect(find.byKey(const Key('roadworthiness')), findsNothing);
    await tapIn(tester, find.byKey(const Key('roadworthinessHint')));
    expect(find.byKey(const Key('saveVehicle')), findsOneWidget);
  });

  testWidgets('AC4: nothing for a foreign plate', (tester) async {
    await openCar(
      tester,
      plate: Plate.parse('B-AB 1234', PlateFormat.other).plate!,
      tested: today.addMonths(-6),
    );
    expect(find.byKey(const Key('roadworthiness')), findsNothing);
    expect(find.byKey(const Key('roadworthinessHint')), findsNothing);
  });
}
