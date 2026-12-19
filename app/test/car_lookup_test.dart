import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo_core/revizo_core.dart';

import 'helpers.dart';

void main() {
  Vehicle car({
    String make = 'Renault',
    String model = 'Clio',
    CalendarDate? registered,
  }) => Vehicle(
    id: 'v1',
    plate: french('AB-123-CD'),
    mileage: 80000,
    nickname: 'Clio',
    make: make,
    model: model,
    firstRegistration: registered,
  );

  Future<void> openSheet(WidgetTester tester) async {
    await tapIn(tester, find.text('Clio'));
    await tapIn(tester, find.byKey(const Key('lookupOnline')));
  }

  testWidgets('spec 0013: See it online opens HistoVec and L\'argus', (
    tester,
  ) async {
    final app = await pumpRevizo(tester, seed: (r) => r.saveVehicle(car()));
    await openSheet(tester);

    // AC1, AC2: one row, then a sheet with three choices and the note.
    expect(find.text('HistoVec'), findsOneWidget);
    expect(
      find.text('Engines and specifications of your Renault Clio'),
      findsOneWidget,
    );
    expect(find.text('Value of your Renault Clio'), findsOneWidget);
    expect(find.textContaining('never your plate'), findsOneWidget);

    // AC3: the model's page, in the browser.
    await tapIn(tester, find.byKey(const Key('lookup-argusSheet')));
    expect(
      app.outside.opened.single.toString(),
      'https://www.largus.fr/fiche-technique/Renault/Clio.html',
    );
    expect(find.byKey(const Key('lookup-argusSheet')), findsNothing);

    await tapIn(tester, find.byKey(const Key('lookupOnline')));
    await tapIn(tester, find.byKey(const Key('lookup-histovec')));
    expect(app.outside.opened.last, CarLookup.histovec);
  });

  testWidgets('spec 0013, R4: a model not in the list opens the make', (
    tester,
  ) async {
    final app = await pumpRevizo(
      tester,
      seed: (r) => r.saveVehicle(car(make: 'Peugeot', model: '308 SW')),
    );
    await openSheet(tester);
    expect(
      find.text('Engines and specifications of your Peugeot'),
      findsOneWidget,
    );
    expect(find.text('Car values'), findsOneWidget);
    await tapIn(tester, find.byKey(const Key('lookup-argusSheet')));
    expect(
      app.outside.opened.single.toString(),
      'https://www.largus.fr/fiche-technique/Peugeot.html',
    );
  });

  testWidgets('spec 0013, AC1: a car with only a plate still has the row', (
    tester,
  ) async {
    await pumpRevizo(
      tester,
      seed: (r) => r.saveVehicle(car(make: '', model: '')),
    );
    await openSheet(tester);
    expect(find.text('Engines and specifications'), findsOneWidget);
    expect(find.text('Car values'), findsOneWidget);
  });

  testWidgets('spec 0013, AC6: a link that cannot open says so', (
    tester,
  ) async {
    final app = await pumpRevizo(tester, seed: (r) => r.saveVehicle(car()));
    app.outside.canOpen = false;
    await openSheet(tester);
    await tapIn(tester, find.byKey(const Key('lookup-histovec')));
    expect(find.text('No app could open the link.'), findsOneWidget);
  });

  testWidgets('spec 0013, R7: no L\'argus for a car over 15 years old', (
    tester,
  ) async {
    // Today is 2026-12-17 in tests.
    final app = await pumpRevizo(
      tester,
      seed: (r) => r.saveVehicle(
        car(model: 'Clio II', registered: CalendarDate(2009, 3, 2)),
      ),
    );
    await tapIn(tester, find.text('Clio'));
    final row = find.byKey(const Key('lookupOnline'));
    await tester.scrollUntilVisible(row, 200);
    await settle(tester);
    expect(
      find.descendant(of: row, matching: find.text('HistoVec')),
      findsOneWidget,
    );
    await tapIn(tester, row);
    expect(find.byKey(const Key('lookup-argusSheet')), findsNothing);
    expect(find.byKey(const Key('lookup-argusPrice')), findsNothing);
    expect(
      find.text(
        "L'argus covers cars up to 15 years old: yours was first registered in 2009.",
      ),
      findsOneWidget,
    );
    await tapIn(tester, find.byKey(const Key('lookup-histovec')));
    expect(app.outside.opened.single, CarLookup.histovec);
  });

  testWidgets('spec 0013, R7: 15 years old to the day, L\'argus stays', (
    tester,
  ) async {
    await pumpRevizo(
      tester,
      seed: (r) => r.saveVehicle(car(registered: CalendarDate(2011, 12, 17))),
    );
    await openSheet(tester);
    expect(find.byKey(const Key('lookup-argusPrice')), findsOneWidget);
    expect(find.byKey(const Key('lookup-argusTooOld')), findsNothing);
  });
}
