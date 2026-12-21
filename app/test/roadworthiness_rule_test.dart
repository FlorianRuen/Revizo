import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo_core/revizo_core.dart';
import 'package:revizo_data/revizo_data.dart';

import 'helpers.dart';

// Spec 0020: which roadworthiness rule applies to a car. Today is
// 17 December 2026 (helpers).
void main() {
  final old = Plate.parse('123 ABC 75', PlateFormat.other).plate!;

  Vehicle car({
    Plate? plate,
    CalendarDate? registered,
    RoadworthinessRule? rule,
    bool remind = false,
    String make = 'Renault',
    String model = 'Clio',
  }) => Vehicle(
    id: 'v1',
    plate: plate ?? french('AB-123-CD'),
    mileage: 84200,
    nickname: 'Clio',
    make: make,
    model: model,
    firstRegistration: registered,
    remindRoadworthiness: remind,
    roadworthinessRule: rule,
  );

  final tested = RoadworthinessTest(
    id: 't1',
    vehicleId: 'v1',
    date: CalendarDate(2025, 5, 14),
    mileage: 76000,
  );

  Future<({GarageRepository repository})> openEditor(
    WidgetTester tester,
    Vehicle vehicle,
  ) async {
    final app = await pumpRevizo(
      tester,
      seed: (r) async {
        await r.saveVehicle(vehicle);
        await r.saveTest(tested);
      },
    );
    await tapIn(tester, find.text('Clio'));
    await tapIn(tester, find.byTooltip('Edit'));
    await tester.ensureVisible(find.byKey(const Key('roadworthinessRule')));
    await settle(tester);
    return (repository: app.repository);
  }

  Finder shown(String text) => find.descendant(
    of: find.byKey(const Key('roadworthinessRule')),
    matching: find.text(text),
  );

  Future<void> choose(WidgetTester tester, String option) async {
    await tester.tap(find.byKey(const Key('roadworthinessRule')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(option).last);
    await tester.pumpAndSettle();
  }

  Future<Vehicle> saved(WidgetTester tester, GarageRepository r) async {
    await tester.ensureVisible(find.byKey(const Key('saveVehicle')));
    await tapIn(tester, find.byKey(const Key('saveVehicle')));
    await settle(tester);
    final garage = await tester.runAsync(r.loadGarage);
    return garage!.vehicle('v1')!;
  }

  testWidgets('AC4: a pre-2009 plate shows Don\'t show, with no reminder '
      'switch', (tester) async {
    await openEditor(
      tester,
      car(plate: old, registered: CalendarDate(2005, 6, 12)),
    );
    expect(shown("Don't show"), findsOneWidget);
    expect(find.byKey(const Key('remindTest')), findsNothing);
  });

  testWidgets('AC4, AC5: an old plate set to the French rule shows its due '
      'date', (tester) async {
    final app = await openEditor(
      tester,
      car(plate: old, registered: CalendarDate(2005, 6, 12)),
    );
    await choose(tester, 'French rule: 4 years, then every 2 years');
    expect(find.byKey(const Key('remindTest')), findsOneWidget);
    final vehicle = await saved(tester, app.repository);
    expect(vehicle.roadworthinessRule, RoadworthinessRule.french);
    expect(
      find.textContaining('Next roadworthiness test by May 13, 2027'),
      findsOneWidget,
    );
  });

  testWidgets('R2: before 1960, the default is Collection car, not stored', (
    tester,
  ) async {
    final app = await openEditor(
      tester,
      car(registered: CalendarDate(1958, 9, 8)),
    );
    expect(shown('Collection car: every 5 years'), findsOneWidget);
    final vehicle = await saved(tester, app.repository);
    expect(vehicle.roadworthinessRule, isNull);
    // Exempt: nothing shows.
    expect(find.byKey(const Key('roadworthiness')), findsNothing);
  });

  testWidgets('R2: a French plate defaults to the French rule', (tester) async {
    await openEditor(tester, car(registered: CalendarDate(2019, 3, 2)));
    expect(shown('French rule: 4 years, then every 2 years'), findsOneWidget);
    expect(find.byKey(const Key('remindTest')), findsOneWidget);
  });

  testWidgets('AC5: a collection car is due 5 years after its test', (
    tester,
  ) async {
    await pumpRevizo(
      tester,
      seed: (r) async {
        await r.saveVehicle(
          car(
            registered: CalendarDate(1972, 4, 3),
            rule: RoadworthinessRule.collection,
          ),
        );
        await r.saveTest(tested);
      },
    );
    await tapIn(tester, find.text('Clio'));
    expect(
      find.textContaining('Next roadworthiness test by May 13, 2030'),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('testsLog'), skipOffstage: false),
      findsOneWidget,
    );
  });

  testWidgets('R6: Don\'t show hides the section and the switch, keeps the '
      'reminder\'s value', (tester) async {
    final app = await openEditor(
      tester,
      car(registered: CalendarDate(2019, 3, 2), remind: true),
    );
    expect(find.byKey(const Key('remindTest')), findsOneWidget);
    await choose(tester, "Don't show");
    expect(find.byKey(const Key('remindTest')), findsNothing);
    final vehicle = await saved(tester, app.repository);
    expect(vehicle.roadworthinessRule, RoadworthinessRule.none);
    expect(vehicle.remindRoadworthiness, isTrue);
    expect(find.byKey(const Key('roadworthiness')), findsNothing);
    expect(
      find.byKey(const Key('testsLog'), skipOffstage: false),
      findsNothing,
    );
    expect(find.text('Roadworthiness test', skipOffstage: false), findsNothing);
  });

  // Spec 0028, AC3: a licence-free car.
  testWidgets('spec 0028, AC3: an Aixam defaults to Licence-free car, due '
      '3 years after its test', (tester) async {
    final app = await openEditor(
      tester,
      car(make: 'Aixam', model: 'City', registered: CalendarDate(2019, 1, 10)),
    );
    expect(
      shown('Licence-free car: 5 years, then every 3 years'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('remindTest')), findsOneWidget);
    final vehicle = await saved(tester, app.repository);
    expect(vehicle.roadworthinessRule, isNull);
    expect(
      find.textContaining('Next roadworthiness test by May 13, 2028'),
      findsOneWidget,
    );
  });

  testWidgets('spec 0028, AC3: another rule chosen for an Aixam is saved', (
    tester,
  ) async {
    final app = await openEditor(
      tester,
      car(make: 'Aixam', model: 'City', registered: CalendarDate(2019, 1, 10)),
    );
    await choose(tester, 'French rule: 4 years, then every 2 years');
    final vehicle = await saved(tester, app.repository);
    expect(vehicle.roadworthinessRule, RoadworthinessRule.french);
    expect(
      find.textContaining('Next roadworthiness test by May 13, 2027'),
      findsOneWidget,
    );
  });

  testWidgets('spec 0028, R1: the four options, licence-free after '
      'collection', (tester) async {
    await openEditor(tester, car(registered: CalendarDate(2019, 3, 2)));
    await tester.tap(find.byKey(const Key('roadworthinessRule')));
    await tester.pumpAndSettle();
    final y = [
      for (final text in [
        'French rule: 4 years, then every 2 years',
        'Collection car: every 5 years',
        'Licence-free car: 5 years, then every 3 years',
        "Don't show",
      ])
        tester.getTopLeft(find.text(text).last).dy,
    ];
    expect([...y]..sort(), y);
  });
}
