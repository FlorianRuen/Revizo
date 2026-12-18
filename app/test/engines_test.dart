import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo_core/revizo_core.dart';
import 'package:revizo_data/revizo_data.dart';

import 'helpers.dart';

// Spec 0015, R8 to R10: the engines of a generation.
void main() {
  Vehicle car({String model = 'Clio IV', String version = ''}) => Vehicle(
    id: 'v1',
    plate: french('AB-123-CD'),
    mileage: 80000,
    nickname: 'Clio',
    make: 'Renault',
    model: model,
    version: version,
  );

  Future<({Outside outside, GarageRepository repository})> openEditor(
    WidgetTester tester,
    Vehicle vehicle,
  ) async {
    final app = await pumpRevizo(tester, seed: (r) => r.saveVehicle(vehicle));
    await tapIn(tester, find.text('Clio'));
    await tapIn(tester, find.byTooltip('Edit'));
    return (outside: app.outside, repository: app.repository);
  }

  testWidgets('R8, R10: choosing an engine fills the fuel', (tester) async {
    final app = await openEditor(tester, car());
    await tapIn(tester, find.byKey(const Key('version')));
    // Grouped by fuel, with a search.
    expect(find.text('DIESEL'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('pickerSearch')), 'dci 90');
    await settle(tester);
    await tapIn(tester, find.byKey(const Key('pick-dCi 90 ch')));
    expect(find.text('dCi 90 ch'), findsOneWidget);
    expect(find.text('Diesel'), findsOneWidget);

    await tapIn(tester, find.byKey(const Key('saveVehicle')));
    final garage = await tester.runAsync(app.repository.loadGarage);
    final saved = garage!.vehicles.single;
    expect((saved.version, saved.fuel), ('dCi 90 ch', Fuel.diesel));
  });

  testWidgets('R9: Other types any version; a missing one is asked for', (
    tester,
  ) async {
    final app = await openEditor(tester, car());
    await tapIn(tester, find.byKey(const Key('version')));
    await tapIn(tester, find.byKey(const Key('missingEngine')));
    expect(
      app.outside.opened.single.queryParameters['title'],
      'Missing engine: Renault Clio IV ',
    );
    await tapIn(tester, find.byKey(const Key('versionOther')));
    await tester.enterText(find.byKey(const Key('otherVersion')), 'RS 220 EDC');
    await tapIn(tester, find.byKey(const Key('otherVersionOk')));
    expect(find.text('RS 220 EDC'), findsOneWidget);
  });

  testWidgets('R11: a typed version is kept; no engines, a text field', (
    tester,
  ) async {
    await openEditor(tester, car(version: '1.5 dCi 90'));
    expect(find.text('1.5 dCi 90'), findsOneWidget);
    expect(find.byKey(const Key('version')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('version')),
        matching: find.byType(EditableText),
      ),
      findsNothing,
    );
  });

  testWidgets('R8: a generation with no engines keeps the text field', (
    tester,
  ) async {
    await openEditor(tester, car(model: 'Clio I'));
    expect(
      find.descendant(
        of: find.byKey(const Key('version')),
        matching: find.byType(EditableText),
      ),
      findsOneWidget,
    );
  });
}
