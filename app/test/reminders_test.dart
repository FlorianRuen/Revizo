import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo/src/notifications/reminder_scheduler.dart';
import 'package:revizo/src/widgets/common.dart';
import 'package:revizo_core/revizo_core.dart';
import 'package:revizo_data/revizo_data.dart';

import 'helpers.dart';

// Specs 0017 and 0018. Today is 2026-12-17 in tests, 8:00.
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
    remindRoadworthiness: true,
  );

  Future<void> seed(GarageRepository repository) async {
    await repository.saveVehicle(car);
    await repository.saveEntry(
      MaintenanceEntry(
        id: 'oil',
        vehicleId: 'v1',
        date: CalendarDate(2026, 3, 2),
        mileage: 84200,
        jobs: [
          JobDone(
            Job.engineOil,
            reminder: const ServiceInterval(km: 15000, months: 12),
          ),
          JobDone(Job.oilFilter),
        ],
      ),
    );
    await repository.saveTest(
      RoadworthinessTest(
        id: 'ct',
        vehicleId: 'v1',
        date: CalendarDate(2025, 5, 14),
        mileage: 76000,
      ),
    );
  }

  String subtitleOf(WidgetTester tester, String key) {
    final tile = tester.widget<ListTile>(find.byKey(Key(key)));
    return (tile.subtitle! as Text).data!;
  }

  Finder due(String id) => find.byKey(Key('due-$id'));

  Future<void> openCar(WidgetTester tester) async {
    await tapIn(tester, find.text('Clio'));
    await tester.scrollUntilVisible(due('oil-0'), 200);
    await settle(tester);
  }

  testWidgets('0018 R4: the card lists the reminders asked for', (
    tester,
  ) async {
    await pumpRevizo(tester, seed: seed);
    await openCar(tester);
    expect(subtitleOf(tester, 'due-oil-0'), 'By Mar 2, 2027 or 99,200\u00A0km');
    // Spec 0023, R9: one line per job reminder.
    expect(find.text('Oil change: Engine oil'), findsOneWidget);
  });

  testWidgets('0018 R4: no reminder, the card says how to get one', (
    tester,
  ) async {
    await pumpRevizo(
      tester,
      seed: (repository) async {
        await repository.saveVehicle(car);
        await repository.saveEntry(
          MaintenanceEntry(
            id: 'tyres',
            vehicleId: 'v1',
            date: CalendarDate(2026, 3, 2),
            mileage: 84200,
            legacyOperations: const [CatalogueItem.tyres],
          ),
        );
      },
    );
    await tapIn(tester, find.text('Clio'));
    await tester.scrollUntilVisible(
      find.byKey(const Key('nextMaintenanceEmpty')),
      200,
    );
    expect(
      find.text(
        'Turn on Remind me of the next one when you log a maintenance.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('0018 R5: change a reminder, refuse it empty, delete it', (
    tester,
  ) async {
    final app = await pumpRevizo(tester, seed: seed);
    await openCar(tester);
    await tapIn(tester, due('oil-0'));
    expect(find.text('Maintenance of Mar 2, 2026'), findsOneWidget);
    // Spec 0023, R9: the dialog shows the job.
    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Oil change: Engine oil'),
      ),
      findsOneWidget,
    );
    await tester.enterText(find.byKey(const Key('reminderMonths')), '');
    await tester.enterText(find.byKey(const Key('reminderKm')), '');
    await tapIn(tester, find.byKey(const Key('reminderOk')));
    expect(find.text('Enter a distance or a number of months'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('reminderKm')), '20000');
    await tapIn(tester, find.byKey(const Key('reminderOk')));
    await settle(tester);
    expect(subtitleOf(tester, 'due-oil-0'), 'At 104,200\u00A0km');

    await tapIn(tester, due('oil-0'));
    await tapIn(tester, find.byKey(const Key('reminderDelete')));
    await settle(tester);
    expect(due('oil-0'), findsNothing);
    final garage = await tester.runAsync(app.repository.loadGarage);
    final jobs = garage!.entry('oil')!.jobs;
    expect(jobs.map((job) => job.reminder), [null, null]);
    expect(jobs.map((job) => job.job), [Job.engineOil, Job.oilFilter]);
  });

  Future<void> newMaintenance(WidgetTester tester) async {
    await tapIn(tester, find.text('Clio'));
    await tapIn(tester, find.byKey(const Key('addMaintenance')));
  }

  Future<void> save(WidgetTester tester) => saveEntry(tester);

  SwitchListTile switchOf(WidgetTester tester, String key) =>
      tester.widget<SwitchListTile>(find.byKey(Key(key)));

  String fieldOf(WidgetTester tester, String key) =>
      tester.widget<TextField>(find.byKey(Key(key))).controller!.text;

  testWidgets('0018 R1, R3: the next oil change offers it again, '
      'prefilled', (tester) async {
    final app = await pumpRevizo(tester, seed: seed);
    await newMaintenance(tester);
    await addOperation(tester, 'oil_change', jobs: ['engine_oil']);
    expect(switchOf(tester, 'remindNext').value, isTrue);
    await tapIn(tester, find.byKey(const Key('reminderSummary')));
    const months = 'reminderMonths-oil_change-engine_oil';
    expect(fieldOf(tester, months), '12');
    expect(
      Mileage.tryParse(fieldOf(tester, 'reminderKm-oil_change-engine_oil')),
      15000,
    );
    await tester.enterText(find.byKey(const Key(months)), '18');
    await tapIn(tester, find.byKey(const Key('remindersDone')));
    // Spec 0026, R8: the summary follows.
    expect(
      find.text('Engine oil: 18 months or 15,000\u00A0km'),
      findsOneWidget,
    );
    await save(tester);
    final garage = await tester.runAsync(app.repository.loadGarage);
    final saved = garage!.entries.firstWhere(
      (e) => e.id != 'oil' && e.id != 'ct',
    );
    expect(
      saved.jobs.single,
      JobDone(
        Job.engineOil,
        reminder: const ServiceInterval(km: 15000, months: 18),
      ),
    );
    // The first one ended (R3).
    expect(
      MaintenanceDue.of(
        car,
        garage.timelineOf('v1'),
        CalendarDate(2026, 12, 17),
      ).single.entry.id,
      saved.id,
    );
  });

  testWidgets('0018 R1: off for a new kind; on, empty for a wear part, '
      'refused until filled', (tester) async {
    final app = await pumpRevizo(tester, seed: seed);
    await newMaintenance(tester);
    expect(find.byKey(const Key('remindNext')), findsNothing);
    await addOperation(tester, 'tyres', jobs: ['front_tyres']);
    expect(switchOf(tester, 'remindNext').value, isFalse);
    await tapIn(tester, find.byKey(const Key('remindNext')));
    await save(tester);
    expect(find.byKey(const Key('reminderEmptyError')), findsOneWidget);
    await tapIn(tester, find.byKey(const Key('reminderSummary')));
    expect(fieldOf(tester, 'reminderMonths-tyres-front_tyres'), '');
    await tester.enterText(
      find.byKey(const Key('reminderKm-tyres-front_tyres')),
      '40000',
    );
    await tapIn(tester, find.byKey(const Key('remindersDone')));
    await save(tester);
    final garage = await tester.runAsync(app.repository.loadGarage);
    expect(
      garage!.entries
          .singleWhere((e) => e.operations.contains(Operation.tyres))
          .jobs
          .single
          .reminder,
      const ServiceInterval(km: 40000),
    );
  });

  testWidgets('0018 R6: the test reminder, off by default, from the car or '
      'a test', (tester) async {
    final app = await pumpRevizo(
      tester,
      seed: (repository) =>
          repository.saveVehicle(car.copyWith(remindRoadworthiness: false)),
    );
    await tapIn(tester, find.text('Clio'));
    await tapIn(tester, find.byTooltip('Edit'));
    await tester.ensureVisible(find.byKey(const Key('remindTest')));
    await settle(tester);
    expect(switchOf(tester, 'remindTest').value, isFalse);
    await tester.pageBack();
    await settle(tester);

    await tester.scrollUntilVisible(find.byKey(const Key('testsLog')), 200);
    await tapIn(tester, find.byKey(const Key('testsLog')));
    expect(find.byKey(const Key('remindNext')), findsNothing);
    await tester.ensureVisible(find.byKey(const Key('remindTest')));
    await settle(tester);
    await tapIn(tester, find.byKey(const Key('remindTest')));
    await tester.ensureVisible(find.byKey(const Key('saveTest')));
    await tapIn(tester, find.byKey(const Key('saveTest')));
    final garage = await tester.runAsync(app.repository.loadGarage);
    expect(garage!.vehicle('v1')!.remindRoadworthiness, isTrue);
    expect(garage.tests, hasLength(1));
    expect(garage.entries, isEmpty);
  });

  testWidgets('0018 R7 to R10: on, the reminders are scheduled at 9:00', (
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
    const oil =
        'Clio: Oil change: Engine oil | By Mar 2, 2027 or 99,200\u00A0km';
    const test = 'Clio: Roadworthiness test | By May 13, 2027';
    expect(
      [
        for (final (message, at) in notifications.scheduled)
          '${at.toIso8601String()} ${message.title} | ${message.body}',
      ],
      [
        '2027-02-13T09:00:00.000 $test',
        '2027-02-23T09:00:00.000 $oil',
        '2027-03-02T09:00:00.000 $oil',
        '2027-04-13T09:00:00.000 $test',
        '2027-05-06T09:00:00.000 $test',
      ],
    );
    expect(notifications.scheduled.first.$1.payload, '/vehicle/v1');

    // R8: one more delay for the test.
    await tapIn(tester, find.byKey(const Key('delay-0d')));
    await settle(tester);
    expect(notifications.scheduled, hasLength(6));

    // R9: the list; the test reminder turned off from it.
    await tester.scrollUntilVisible(
      find.byKey(const Key('reminder-oil-0')),
      200,
    );
    expect(find.byKey(const Key('reminderTest-v1')), findsOneWidget);
    await tapIn(tester, find.byKey(const Key('reminderTest-v1')));
    await settle(tester);
    expect(notifications.scheduled, hasLength(2));
    expect(find.byKey(const Key('reminderTest-v1')), findsNothing);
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

  testWidgets('spec 0023, R13: a reminder logged before keeps working', (
    tester,
  ) async {
    final app = await pumpRevizo(
      tester,
      seed: (repository) async {
        await repository.saveVehicle(car);
        await repository.saveEntry(
          MaintenanceEntry(
            id: 'old',
            vehicleId: 'v1',
            date: CalendarDate(2026, 3, 2),
            mileage: 84200,
            legacyOperations: const [
              CatalogueItem.oilChange,
              CatalogueItem.oilFilter,
            ],
            reminder: const ServiceInterval(km: 15000, months: 12),
          ),
        );
      },
    );
    await tapIn(tester, find.text('Clio'));
    await tester.scrollUntilVisible(due('old'), 200);
    expect(find.text('Oil change: oil filter'), findsWidgets);
    await tapIn(tester, due('old'));
    await tester.enterText(find.byKey(const Key('reminderKm')), '20000');
    await tapIn(tester, find.byKey(const Key('reminderOk')));
    await settle(tester);
    final garage = await tester.runAsync(app.repository.loadGarage);
    expect(
      garage!.entry('old')!.reminder,
      const ServiceInterval(km: 20000, months: 12),
    );
  });
}
