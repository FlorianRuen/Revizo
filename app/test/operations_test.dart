import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo/l10n/app_localizations.dart';
import 'package:revizo/src/catalogue/catalogue_visuals.dart';
import 'package:revizo_core/revizo_core.dart';

import 'helpers.dart';

// Spec 0023: operations in two levels.
void main() {
  Future<void> newMaintenance(WidgetTester tester) async {
    await tapIn(tester, find.text('Clio'));
    await tapIn(tester, find.byKey(const Key('addMaintenance')));
  }

  Future<void> save(WidgetTester tester) => saveEntry(tester);

  String fieldOf(WidgetTester tester, String key) =>
      tester.widget<TextField>(find.byKey(Key(key))).controller!.text;

  testWidgets('AC1, R3: each operation offers its jobs, then Other; the '
      'operation Other a text only', (tester) async {
    await pumpRevizo(tester, seed: (r) => r.saveVehicle(clio()));
    await newMaintenance(tester);
    // R5: no free "What was done" field.
    expect(find.byKey(const Key('entryDescription')), findsNothing);
    await addOperation(tester, 'brakes', done: false);
    expect(find.text('Add an operation › Brakes'), findsOneWidget);
    for (final job in Operation.brakes.jobs) {
      expect(find.byKey(Key('job-${job.key}')), findsOneWidget);
    }
    expect(find.byKey(const Key('job-brakes-other')), findsOneWidget);
    expect(find.byKey(const Key('job-engine_oil')), findsNothing);
    expect(find.byKey(const Key('otherText-brakes')), findsNothing);
    await tapIn(tester, find.byKey(const Key('job-brakes-other')));
    expect(find.text('Other: Brakes'), findsOneWidget);
    // Spec 0026, R3: closed another way, a new operation is dropped.
    await dismissSheet(tester);
    expect(find.byKey(const Key('card-brakes')), findsNothing);

    await addOperation(tester, 'other', done: false);
    expect(find.byKey(const Key('job-other-other')), findsNothing);
    expect(find.byKey(const Key('otherText-other')), findsOneWidget);
  });

  testWidgets('AC2, R4: an operation with nothing done is refused', (
    tester,
  ) async {
    final app = await pumpRevizo(tester, seed: (r) => r.saveVehicle(clio()));
    await newMaintenance(tester);
    await addOperation(tester, 'brakes');
    // Spec 0026, R3: Done with nothing checked.
    expect(find.text('Choose what was done'), findsOneWidget);
    expect(find.byKey(const Key('jobsDone')), findsOneWidget);

    // Other with no text counts for nothing.
    await tapIn(tester, find.byKey(const Key('job-brakes-other')));
    await tapIn(tester, find.byKey(const Key('jobsDone')));
    expect(find.text('Choose what was done'), findsOneWidget);
    await tapIn(tester, find.byKey(const Key('job-front_brake_pads')));
    await tester.enterText(
      find.byKey(const Key('otherText-brakes')),
      'Caliper bolts',
    );
    await settle(tester);
    expect(find.text('Choose what was done'), findsNothing);
    await tapIn(tester, find.byKey(const Key('jobsDone')));
    var garage = await tester.runAsync(app.repository.loadGarage);
    expect(garage!.entries, isEmpty);
    await save(tester);
    garage = await tester.runAsync(app.repository.loadGarage);
    expect(garage!.entries.single.jobs, [
      JobDone(Job.frontPads),
      const JobDone.other(Operation.brakes, 'Caliper bolts'),
    ]);
  });

  testWidgets('R4: removing an operation removes its jobs', (tester) async {
    final app = await pumpRevizo(tester, seed: (r) => r.saveVehicle(clio()));
    await newMaintenance(tester);
    await addOperation(tester, 'brakes', jobs: ['brake_fluid']);
    await addOperation(tester, 'bulbs', jobs: ['left_dipped_beam']);
    expect(find.byKey(const Key('card-bulbs')), findsOneWidget);
    await tapIn(tester, find.byKey(const Key('removeOp-brakes')));
    expect(find.byKey(const Key('card-brakes')), findsNothing);
    await addOperation(tester, 'brakes', done: false);
    final box = tester.widget<CheckboxListTile>(
      find.byKey(const Key('job-brake_fluid')),
    );
    expect(box.value, isFalse);
    await dismissSheet(tester);
    await save(tester);
    final garage = await tester.runAsync(app.repository.loadGarage);
    // The second example: Left dipped beam, no reminder.
    expect(garage!.entries.single.jobs, [JobDone(Job.leftDippedBeam)]);
  });

  testWidgets('R6, R7: a reminder row per job, prefilled with the common '
      'values (the first example)', (tester) async {
    final app = await pumpRevizo(
      tester,
      seed: (r) => r.saveVehicle(clio(mileage: 98400)),
    );
    await newMaintenance(tester);
    await addOperation(
      tester,
      'oil_change',
      jobs: ['engine_oil', 'oil_filter', 'air_filter'],
    );
    await addOperation(
      tester,
      'brakes',
      jobs: ['front_brake_pads', 'front_brake_discs'],
    );
    await tapIn(tester, find.byKey(const Key('remindNext')));
    // Spec 0026, R8: the summary, then the rows in a sheet.
    expect(
      find.text(
        'Engine oil, oil filter: 12 months or 15,000\u00A0km · '
        'Air filter: 24 months or 30,000\u00A0km',
      ),
      findsOneWidget,
    );
    await tapIn(tester, find.byKey(const Key('reminderSummary')));
    expect(find.text('Oil change: Air filter'), findsOneWidget);
    expect(fieldOf(tester, 'reminderMonths-oil_change-engine_oil'), '12');
    expect(fieldOf(tester, 'reminderMonths-oil_change-air_filter'), '24');
    expect(
      Mileage.tryParse(fieldOf(tester, 'reminderKm-oil_change-air_filter')),
      30000,
    );
    expect(fieldOf(tester, 'reminderMonths-brakes-front_brake_pads'), '');
    expect(fieldOf(tester, 'reminderKm-brakes-front_brake_discs'), '');
    await tapIn(tester, find.byKey(const Key('remindersDone')));
    await save(tester);
    final garage = await tester.runAsync(app.repository.loadGarage);
    final jobs = garage!.entries.single.jobs;
    expect(jobs.map((job) => job.reminder), [
      const ServiceInterval(km: 15000, months: 12),
      const ServiceInterval(km: 15000, months: 12),
      const ServiceInterval(km: 30000, months: 24),
      null,
      null,
    ]);
    await settle(tester);
    await tester.scrollUntilVisible(find.text('Oil change: Air filter'), 200);
    expect(find.text('Oil change: Engine oil'), findsOneWidget);
    expect(find.text('Oil change: Oil filter'), findsOneWidget);
  });

  testWidgets('AC5, R11: the history row and the detail show operations, '
      'then jobs', (tester) async {
    await pumpRevizo(
      tester,
      seed: (r) async {
        await r.saveVehicle(clio());
        await r.saveEntry(
          MaintenanceEntry(
            id: 'e1',
            vehicleId: 'v1',
            date: CalendarDate(2026, 3, 2),
            mileage: 84200,
            jobs: [
              JobDone(Job.frontPads),
              JobDone(Job.brakeFluid),
              JobDone(Job.engineOil),
              JobDone(Job.adBlue),
            ],
          ),
        );
      },
    );
    await tapIn(tester, find.text('Clio'));
    const row =
        'Brakes: front pads, brake fluid · Oil change: engine oil · '
        'Exhaust: AdBlue';
    await tester.scrollUntilVisible(find.text(row), 200);
    expect(find.text(row), findsOneWidget);
    await tapIn(tester, find.text(row));
    expect(find.text('Front pads, Brake fluid'), findsOneWidget);
    expect(find.text('Engine oil'), findsOneWidget);
  });

  testWidgets('R13: an old maintenance shows as before; edited, it needs '
      'what was done', (tester) async {
    final app = await pumpRevizo(
      tester,
      seed: (r) async {
        await r.saveVehicle(clio());
        await r.saveEntry(
          MaintenanceEntry(
            id: 'old',
            vehicleId: 'v1',
            date: CalendarDate(2025, 3, 2),
            mileage: 72000,
            legacyOperations: const [
              CatalogueItem.brakePads,
              CatalogueItem.sparkPlugs,
            ],
            description: 'Bosch pads',
          ),
        );
      },
    );
    await tapIn(tester, find.text('Clio'));
    const row = 'Brakes · Ignition: spark plugs · Bosch pads';
    await tester.scrollUntilVisible(find.text(row), 200);
    expect(find.text(row), findsOneWidget);
    await tapIn(tester, find.text(row));
    expect(find.text('Bosch pads'), findsOneWidget);
    await tapIn(tester, find.byTooltip('Edit'));
    // Spec 0026, edge case: the card reads the operation alone.
    expect(find.byKey(const Key('card-brakes')), findsOneWidget);
    await save(tester);
    expect(find.text('Choose what was done'), findsOneWidget);
    await tapIn(tester, find.byKey(const Key('card-brakes')));
    await checkJobs(tester, 'brakes', jobs: ['rear_brake_pads']);
    expect(find.text('Choose what was done'), findsNothing);
    await save(tester);
    final garage = await tester.runAsync(app.repository.loadGarage);
    final entry = garage!.entry('old')!;
    expect(entry.legacyOperations, isEmpty);
    expect(entry.jobs, [JobDone(Job.rearPads), JobDone(Job.sparkPlugs)]);
    expect(entry.description, 'Bosch pads');
  });

  testWidgets('AC4, R10, R14: a part\'s type is a job, grouped by '
      'operation; an old type asks for one', (tester) async {
    final app = await pumpRevizo(
      tester,
      seed: (r) async {
        await r.saveVehicle(clio());
        await r.savePart(
          PartReference(
            id: 'old',
            vehicleId: 'v1',
            type: PartType.fromKey('brake_pads'),
            reference: 'DB1234',
          ),
        );
      },
    );
    await tapIn(tester, find.text('Clio'));
    await tapIn(tester, find.byKey(const Key('partsRow')));
    // R14: shown as its operation.
    expect(find.text('BRAKES'), findsOneWidget);
    await tapIn(tester, find.text('DB1234'));
    await tapIn(tester, find.byTooltip('Edit'));
    await tester.ensureVisible(find.byKey(const Key('savePart')));
    await tapIn(tester, find.byKey(const Key('savePart')));
    expect(find.text('Type'), findsWidgets);
    var garage = await tester.runAsync(app.repository.loadGarage);
    expect(garage!.part('old')!.type.key, 'brake_pads');

    await tapIn(tester, find.byKey(const Key('partType')));
    // R10: no job that is not a part.
    expect(find.byKey(const Key('partType-tyre_rotation')), findsNothing);
    expect(find.byKey(const Key('partType-ac_recharge')), findsNothing);
    await tapIn(tester, find.byKey(const Key('partType-front_brake_pads')));
    expect(find.text('Brakes: Front pads'), findsOneWidget);
    await tapIn(tester, find.byKey(const Key('savePart')));
    garage = await tester.runAsync(app.repository.loadGarage);
    expect(garage!.part('old')!.type, const PartType.job(Job.frontPads));
  });

  test('R11: an operation and its jobs, in English and French', () {
    final done = MaintenanceEntry(
      id: 'e',
      vehicleId: 'v',
      date: CalendarDate(2027, 1, 12),
      mileage: 1,
      jobs: [
        JobDone(Job.frontPads),
        JobDone(Job.brakeFluid),
        const JobDone.other(Operation.brakes, 'Caliper bolts'),
      ],
    ).done.single;
    expect(
      operationDoneText(done, lookupAppLocalizations(const Locale('en'))),
      'Brakes: front pads, brake fluid, Caliper bolts',
    );
    expect(
      operationDoneText(done, lookupAppLocalizations(const Locale('fr'))),
      'Freins : plaquettes avant, liquide de frein, Caliper bolts',
    );
  });
}
