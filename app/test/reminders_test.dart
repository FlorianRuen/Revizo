import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo/src/notifications/reminder_scheduler.dart';
import 'package:revizo/src/widgets/common.dart';
import 'package:revizo_core/revizo_core.dart';
import 'package:revizo_data/revizo_data.dart';

import 'helpers.dart';

// Spec 0017. Today is 2026-12-17 in tests, 8:00.
void main() {
  setUp(() => ReminderScheduler.clock = () => DateTime(2026, 12, 17, 8));

  final car = Vehicle(
    id: 'v1',
    plate: french('AB-123-CD'),
    mileage: 84200,
    nickname: 'Clio',
    make: 'Renault',
    model: 'Clio IV',
    firstRegistration: CalendarDate(2019, 3, 2),
  );

  Future<void> seed(GarageRepository repository) async {
    await repository.saveVehicle(car);
    await repository.saveEntry(
      MaintenanceEntry(
        id: 'oil',
        vehicleId: 'v1',
        date: CalendarDate(2026, 3, 2),
        mileage: 84200,
        operations: const [CatalogueItem.oilChange, CatalogueItem.brakePads],
      ),
    );
    await repository.saveEntry(
      MaintenanceEntry(
        id: 'ct',
        vehicleId: 'v1',
        date: CalendarDate(2025, 5, 14),
        mileage: 76000,
        operations: const [CatalogueItem.roadworthinessTest],
      ),
    );
  }

  Future<void> openCard(WidgetTester tester) async {
    await tapIn(tester, find.text('Clio'));
    await tester.scrollUntilVisible(
      find.byKey(const Key('due-oil_change')),
      200,
    );
    await settle(tester);
  }

  String subtitleOf(WidgetTester tester, String key) {
    final tile = tester.widget<ListTile>(find.byKey(Key(key)));
    return (tile.subtitle! as Text).data!;
  }

  testWidgets('R5: the next maintenance of the car', (tester) async {
    await pumpRevizo(tester, seed: seed);
    await openCard(tester);
    expect(
      subtitleOf(tester, 'due-oil_change'),
      'By Mar 2, 2027 or 99,200\u00A0km',
    );
    // Brake pads have no default: not listed, but can get one.
    expect(find.byKey(const Key('due-brake_pads')), findsNothing);
    expect(find.byKey(const Key('intervalAdd')), findsOneWidget);
  });

  testWidgets('R6: change, set back to default, turn off', (tester) async {
    final app = await pumpRevizo(tester, seed: seed);
    await openCard(tester);
    await tapIn(tester, find.byKey(const Key('due-oil_change')));
    await tester.enterText(find.byKey(const Key('intervalKm')), '20000');
    await tester.enterText(find.byKey(const Key('intervalMonths')), '');
    await tapIn(tester, find.byKey(const Key('intervalOk')));
    await settle(tester);
    expect(subtitleOf(tester, 'due-oil_change'), 'At 104,200\u00A0km');

    await tapIn(tester, find.byKey(const Key('due-oil_change')));
    await tapIn(tester, find.byKey(const Key('intervalDefault')));
    await settle(tester);
    expect(
      subtitleOf(tester, 'due-oil_change'),
      'By Mar 2, 2027 or 99,200\u00A0km',
    );

    await tapIn(tester, find.byKey(const Key('due-oil_change')));
    await tapIn(tester, find.byKey(const Key('intervalOff')));
    await settle(tester);
    expect(find.byKey(const Key('due-oil_change')), findsNothing);
    final garage = await tester.runAsync(app.repository.loadGarage);
    expect(garage!.intervals.single.enabled, isFalse);
  });

  testWidgets('R6: both fields empty are refused; a wear part gets one', (
    tester,
  ) async {
    await pumpRevizo(tester, seed: seed);
    await openCard(tester);
    await tester.scrollUntilVisible(find.byKey(const Key('intervalAdd')), 200);
    await tapIn(tester, find.byKey(const Key('intervalAdd')));
    await tapIn(tester, find.byKey(const Key('addInterval-brake_pads')));
    await tapIn(tester, find.byKey(const Key('intervalOk')));
    expect(find.text('Enter a distance or a number of months'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('intervalKm')), '40000');
    await tapIn(tester, find.byKey(const Key('intervalOk')));
    await settle(tester);
    expect(subtitleOf(tester, 'due-brake_pads'), 'At 124,200\u00A0km');
  });

  testWidgets('R7, R8, R10: on, the reminders are scheduled at 9:00', (
    tester,
  ) async {
    final app = await pumpRevizo(tester, seed: seed);
    final notifications = app.outside.notifications;
    await tapIn(tester, find.byTooltip('Settings'));
    expect(find.text('Off'), findsOneWidget);
    await tapIn(tester, find.byKey(const Key('reminders')));
    expect(notifications.scheduled, isEmpty);
    await tapIn(tester, find.byKey(const Key('remindersSwitch')));
    await settle(tester);
    expect(notifications.asked, 1);
    expect(notifications.channel, 'Reminders');
    expect(
      [
        for (final (message, at) in notifications.scheduled)
          '${at.toIso8601String()} ${message.title} | ${message.body}',
      ],
      [
        '2027-02-02T09:00:00.000 Clio: Oil change | By Mar 2, 2027 or 99,200\u00A0km',
        '2027-02-13T09:00:00.000 Clio: Roadworthiness test | By May 13, 2027',
        '2027-02-23T09:00:00.000 Clio: Oil change | By Mar 2, 2027 or 99,200\u00A0km',
        '2027-04-13T09:00:00.000 Clio: Roadworthiness test | By May 13, 2027',
        '2027-05-06T09:00:00.000 Clio: Roadworthiness test | By May 13, 2027',
      ],
    );
    expect(notifications.scheduled.first.$1.payload, '/vehicle/v1');

    // R8: one more delay.
    await tapIn(tester, find.byKey(const Key('delay-0d')));
    await settle(tester);
    expect(notifications.scheduled, hasLength(7));

    // R9: the car turned off.
    await tester.scrollUntilVisible(
      find.byKey(const Key('reminderCar-v1')),
      200,
    );
    await tapIn(tester, find.byKey(const Key('reminderCar-v1')));
    await settle(tester);
    expect(notifications.scheduled, isEmpty);
  });

  testWidgets('R7: the Reminders row is in the App card (#80)', (tester) async {
    await pumpRevizo(tester, seed: seed);
    await tapIn(tester, find.byTooltip('Settings'));
    final card = find.ancestor(
      of: find.byKey(const Key('shop')),
      matching: find.byType(GroupCard),
    );
    expect(
      find.descendant(of: card, matching: find.byKey(const Key('reminders'))),
      findsOneWidget,
    );
  });

  testWidgets('R7: refused, the page says so and opens the settings', (
    tester,
  ) async {
    final app = await pumpRevizo(tester, seed: seed);
    app.outside.notifications.grants = false;
    await tapIn(tester, find.byTooltip('Settings'));
    await tapIn(tester, find.byKey(const Key('reminders')));
    await tapIn(tester, find.byKey(const Key('remindersSwitch')));
    await settle(tester);
    expect(find.text('Notifications are blocked for Revizo.'), findsOneWidget);
    await tapIn(tester, find.byKey(const Key('remindersOpenSettings')));
    expect(app.outside.notifications.settingsOpened, 1);
    expect(app.outside.notifications.scheduled, isEmpty);
  });

  testWidgets('R10: a tapped notification opens the car', (tester) async {
    final app = await pumpRevizo(
      tester,
      seed: seed,
      prefs: {'reminders.enabled': true},
    );
    app.outside.notifications.permitted = true;
    await tapIn(tester, find.byTooltip('Settings'));
    await tapIn(tester, find.byKey(const Key('reminders')));
    await settle(tester);
    app.outside.notifications.onTap!('/vehicle/v1');
    await settle(tester);
    expect(find.text('AB-123-CD'), findsOneWidget);
  });
}
