import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo_core/revizo_core.dart';
import 'package:revizo_data/revizo_data.dart';

import 'helpers.dart';

// Specs 0024 (parts fitted), 0025 (part details), 0026 (compact editor).
void main() {
  Future<void> newMaintenance(WidgetTester tester) async {
    await tapIn(tester, find.text('Clio'));
    await tapIn(tester, find.byKey(const Key('addMaintenance')));
  }

  Finder inCard(String operation, Finder finder) =>
      find.descendant(of: find.byKey(Key('card-$operation')), matching: finder);

  const purflux = PartReference(
    id: 'p-purflux',
    vehicleId: 'v1',
    type: PartType.job(Job.oilFilter),
    brand: 'Purflux',
    reference: 'LS 973',
  );
  const mann = PartReference(
    id: 'p-mann',
    vehicleId: 'v1',
    type: PartType.job(Job.oilFilter),
    brand: 'Mann-Filter',
    reference: 'W 712/75',
  );
  const pads = PartReference(
    id: 'p-pads',
    vehicleId: 'v1',
    type: PartType.job(Job.frontPads),
    brand: 'Bosch',
    reference: '0 986 494 096',
  );

  /// The Clio, three references, and an oil change on 3 Feb 2026 with
  /// MANN W 712/75 fitted.
  Future<void> seedParts(GarageRepository r) async {
    await r.saveVehicle(clio());
    for (final part in [purflux, mann, pads]) {
      await r.savePart(part);
    }
    await r.saveEntry(
      MaintenanceEntry(
        id: 'feb',
        vehicleId: 'v1',
        date: CalendarDate(2026, 2, 3),
        mileage: 84000,
        jobs: [JobDone(Job.engineOil), JobDone(Job.oilFilter)],
        partIds: const ['p-mann'],
      ),
    );
  }

  group('spec 0026', () {
    testWidgets('AC1, R6: a new editor shows date, mileage and Add an '
        'operation; Save greyed out', (tester) async {
      await pumpRevizo(tester, seed: (r) => r.saveVehicle(clio()));
      await newMaintenance(tester);
      expect(find.byKey(const Key('entryDate')), findsOneWidget);
      expect(find.byKey(const Key('entryMileage')), findsOneWidget);
      expect(find.byKey(const Key('addOperation')), findsOneWidget);
      expect(
        find.text(
          'Add an operation to enter the cost, who did it and a reminder.',
        ),
        findsOneWidget,
      );
      for (final key in ['entryCost', 'remindNext', 'entryNotes']) {
        expect(find.byKey(Key(key)), findsNothing, reason: key);
      }
      expect(find.text('Done by'.toUpperCase()), findsNothing);
      expect(
        tester.widget<TextButton>(find.byKey(const Key('saveEntry'))).onPressed,
        isNull,
      );
    });

    testWidgets('AC2, AC3, R2, R3, R5, R7: Brakes, Front pads, Done shows a '
        'card; then cost, done by, reminder and notes', (tester) async {
      final app = await pumpRevizo(tester, seed: (r) => r.saveVehicle(clio()));
      await newMaintenance(tester);
      await tapIn(tester, find.byKey(const Key('addOperation')));
      // R2: the operations not chosen yet, with their icons.
      expect(find.byKey(const Key('addOp-brakes')), findsOneWidget);
      await tapIn(tester, find.byKey(const Key('addOp-brakes')));
      // R3: its jobs sheet at once.
      expect(find.text('Brakes: what was done'), findsOneWidget);
      await checkJobs(tester, 'brakes', jobs: ['front_brake_pads']);

      expect(inCard('brakes', find.text('Brakes')), findsOneWidget);
      expect(inCard('brakes', find.text('Front pads')), findsOneWidget);
      expect(find.byTooltip('Remove Brakes'), findsOneWidget);
      for (final key in ['entryCost', 'remindNext', 'entryNotes']) {
        expect(find.byKey(Key(key)), findsOneWidget, reason: key);
      }
      expect(find.text('DONE BY'), findsOneWidget);

      // R2: an operation chosen is no longer offered.
      await tapIn(tester, find.byKey(const Key('addOperation')));
      expect(find.byKey(const Key('addOp-brakes')), findsNothing);
      await tapIn(tester, find.byKey(const Key('addOp-oil_change')));
      await checkJobs(tester, 'oil_change', jobs: ['engine_oil']);

      // R5: tapping the card opens its sheet, as it was.
      await tapIn(tester, find.byKey(const Key('card-brakes')));
      expect(
        tester
            .widget<CheckboxListTile>(
              find.byKey(const Key('job-front_brake_pads')),
            )
            .value,
        isTrue,
      );
      await checkJobs(tester, 'brakes', jobs: ['front_brake_discs']);
      expect(
        inCard('brakes', find.text('Front pads, front discs')),
        findsOneWidget,
      );

      await tester.enterText(find.byKey(const Key('entryCost')), '289');
      await saveEntry(tester);
      final garage = await tester.runAsync(app.repository.loadGarage);
      final entry = garage!.entries.single;
      expect(entry.operations, [Operation.brakes, Operation.oilChange]);
      expect(entry.cost, Money(28900, Currency.eur));
    });

    testWidgets('edge case: all 15 operations chosen hides Add an operation', (
      tester,
    ) async {
      await pumpRevizo(
        tester,
        seed: (r) async {
          await r.saveVehicle(clio());
          await r.saveEntry(
            MaintenanceEntry(
              id: 'all',
              vehicleId: 'v1',
              date: CalendarDate(2026, 2, 3),
              mileage: 84000,
              jobs: [
                for (final operation in Operation.values)
                  operation == Operation.other
                      ? const JobDone.other(Operation.other, 'Wash')
                      : JobDone(operation.jobs.first),
              ],
            ),
          );
        },
      );
      await tapIn(tester, find.text('Clio'));
      await tapIn(tester, find.textContaining('Oil change: engine oil'));
      await tapIn(tester, find.byTooltip('Edit'));
      expect(find.byKey(const Key('addOperation')), findsNothing);
    });
  });

  group('spec 0024', () {
    testWidgets('AC2, R2, R3: the job\'s references, the last fitted on top; '
        'Show all; saved with the maintenance', (tester) async {
      final app = await pumpRevizo(tester, seed: seedParts);
      await newMaintenance(tester);
      await addOperation(
        tester,
        'oil_change',
        jobs: ['engine_oil', 'oil_filter'],
        done: false,
      );
      // R2: Part fitted only under a job that can be a part.
      expect(find.byKey(const Key('choosePart-oil_filter')), findsOneWidget);
      await tapIn(tester, find.byKey(const Key('choosePart-oil_filter')));
      final last = tester.getTopLeft(find.byKey(const Key('pickPart-p-mann')));
      final other = tester.getTopLeft(
        find.byKey(const Key('pickPart-p-purflux')),
      );
      expect(last.dy, lessThan(other.dy));
      expect(
        find.text('Fitted on Feb 3, 2026 at 84,000\u00A0km'),
        findsOneWidget,
      );
      // Show all: the car's other references, by job.
      expect(find.byKey(const Key('pickPart-p-pads')), findsNothing);
      await tapIn(tester, find.byKey(const Key('partFittedShowAll')));
      expect(find.byKey(const Key('pickPart-p-pads')), findsOneWidget);
      await tapIn(tester, find.byKey(const Key('pickPart-p-mann')));
      await tapIn(tester, find.byKey(const Key('partsDone')));
      expect(find.text('Mann-Filter · W 712/75'), findsOneWidget);
      await tapIn(tester, find.byKey(const Key('jobsDone')));
      // R3: the part under the job, on the card.
      expect(
        inCard('oil_change', find.text('Oil filter · Mann-Filter · W 712/75')),
        findsOneWidget,
      );
      await saveEntry(tester);
      final garage = await tester.runAsync(app.repository.loadGarage);
      // AC1, R1: one reference, two maintenances.
      expect(garage!.fittedDuring('p-mann'), hasLength(2));
    });

    testWidgets('AC3, R2: New reference from the sheet comes back checked', (
      tester,
    ) async {
      final app = await pumpRevizo(tester, seed: seedParts);
      await newMaintenance(tester);
      await addOperation(
        tester,
        'brakes',
        jobs: ['front_brake_pads'],
        done: false,
      );
      await tapIn(tester, find.byKey(const Key('choosePart-front_brake_pads')));
      await tapIn(tester, find.byKey(const Key('partFittedNew')));
      // The job is the type already.
      expect(find.text('Brakes: Front pads'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('partReference')), 'GDB1234');
      await tapIn(tester, find.byKey(const Key('savePart')));
      final garage = await tester.runAsync(app.repository.loadGarage);
      final added = garage!.parts.singleWhere(
        (part) => part.reference == 'GDB1234',
      );
      expect(added.type, const PartType.job(Job.frontPads));
      expect(
        tester
            .widget<CheckboxListTile>(find.byKey(Key('pickPart-${added.id}')))
            .value,
        isTrue,
      );
      await tapIn(tester, find.byKey(const Key('partsDone')));
      await tapIn(tester, find.byKey(const Key('jobsDone')));
      await saveEntry(tester);
      final saved = await tester.runAsync(app.repository.loadGarage);
      expect(saved!.entries.singleWhere((e) => e.id != 'feb').partIds, [
        added.id,
      ]);
    });

    testWidgets('edge case: a job unchecked loses its parts when saving', (
      tester,
    ) async {
      final app = await pumpRevizo(tester, seed: seedParts);
      await tapIn(tester, find.text('Clio'));
      await tapIn(tester, find.text('Oil change: engine oil, oil filter'));
      // R6: Edit, where Add a part was.
      expect(find.byKey(const Key('entryEditParts')), findsOneWidget);
      await tapIn(tester, find.byKey(const Key('entryEditParts')));
      expect(
        inCard('oil_change', find.text('Oil filter · Mann-Filter · W 712/75')),
        findsOneWidget,
      );
      await tapIn(tester, find.byKey(const Key('card-oil_change')));
      await checkJobs(tester, 'oil_change', jobs: ['oil_filter']);
      await saveEntry(tester);
      final garage = await tester.runAsync(app.repository.loadGarage);
      expect(garage!.entry('feb')!.partIds, isEmpty);
      expect(garage.part('p-mann'), isNotNull);
    });

    testWidgets('R5, R7: Fitted during on the part; deleting says from how '
        'many', (tester) async {
      final app = await pumpRevizo(tester, seed: seedParts);
      await tapIn(tester, find.text('Clio'));
      await tapIn(tester, find.byKey(const Key('partsRow')));
      await tapIn(tester, find.text('Purflux · LS 973'));
      expect(
        find.text('Not fitted during a logged maintenance'),
        findsOneWidget,
      );
      await tester.pageBack();
      await settle(tester);
      await tapIn(tester, find.text('Mann-Filter · W 712/75'));
      expect(find.byKey(const Key('fitted-feb')), findsOneWidget);
      expect(
        find.text('Feb 3, 2026 · 84,000\u00A0km · Oil change'),
        findsOneWidget,
      );
      await tapIn(tester, find.byType(PopupMenuButton<void>));
      await tapIn(tester, find.text('Delete'));
      expect(
        find.text('Delete this reference? It is removed from 1 maintenance.'),
        findsOneWidget,
      );
      await tapIn(tester, find.text('Delete').last);
      final garage = await tester.runAsync(app.repository.loadGarage);
      expect(garage!.part('p-mann'), isNull);
      // AC4: the maintenance stays.
      expect(garage.entry('feb')!.partIds, isEmpty);
    });
  });

  group('spec 0025', () {
    Future<void> newTyre(WidgetTester tester) async {
      await tapIn(tester, find.text('Clio'));
      await tapIn(tester, find.byKey(const Key('partsRow')));
      await tapIn(tester, find.byKey(const Key('partsAdd')));
      await tapIn(tester, find.byKey(const Key('partType')));
      await tapIn(tester, find.byKey(const Key('partType-front_tyres')));
    }

    testWidgets('AC1, AC2: the tyre editor has no reference, needs a valid '
        'size, stores it normalized; its brands are tyre makers', (
      tester,
    ) async {
      final app = await pumpRevizo(tester, seed: (r) => r.saveVehicle(clio()));
      await newTyre(tester);
      expect(find.byKey(const Key('partReference')), findsNothing);
      await tapIn(tester, find.byKey(const Key('savePart')));
      expect(find.text('Required'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('partTyreSize')), '225/47');
      await tester.enterText(find.byKey(const Key('partLoadSpeed')), '94x');
      await tapIn(tester, find.byKey(const Key('savePart')));
      expect(find.text('Type a size like 205/55 R16'), findsOneWidget);
      expect(find.text('Type an index like 91V'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('partTyreSize')),
        '225/45r17',
      );
      await tester.enterText(find.byKey(const Key('partLoadSpeed')), '94w');

      // R1: the tyre makers, then Other; no Total, no Bosch.
      await tapIn(tester, find.byKey(const Key('partBrand')));
      expect(find.text('FOR THIS PART'), findsOneWidget);
      expect(find.text('Renault (original part)'), findsOneWidget);
      expect(find.byKey(const Key('pick-BFGoodrich')), findsOneWidget);
      for (final other in ['bosch', 'total']) {
        await tester.enterText(find.byKey(const Key('pickerSearch')), other);
        await settle(tester);
        expect(find.text('No brand matches'), findsOneWidget, reason: other);
      }
      await tester.enterText(find.byKey(const Key('pickerSearch')), 'mich');
      await settle(tester);
      await tapIn(tester, find.byKey(const Key('pick-Michelin')));
      await tester.enterText(
        find.byKey(const Key('partModel')),
        'Pilot Sport 5',
      );
      await tapIn(tester, find.text('Summer'));
      await tapIn(tester, find.byKey(const Key('savePart')));

      final garage = await tester.runAsync(app.repository.loadGarage);
      final tyre = garage!.parts.single;
      expect(
        (tyre.tyreSize, tyre.loadSpeed, tyre.brand, tyre.model, tyre.season),
        ('225/45 R17', '94W', 'Michelin', 'Pilot Sport 5', TyreSeason.summer),
      );
      expect(tyre.reference, isEmpty);
    });

    testWidgets('AC3, AC4, R4 to R6: the tyre reads and searches as the '
        'spec says; the car shows its size', (tester) async {
      final app = await pumpRevizo(
        tester,
        seed: (r) async {
          await r.saveVehicle(clio());
          await r.savePart(
            const PartReference(
              id: 't1',
              vehicleId: 'v1',
              type: PartType.job(Job.frontTyres),
              brand: 'Michelin',
              model: 'Pilot Sport 5',
              tyreSize: '225/45 R17',
              loadSpeed: '94W',
              season: TyreSeason.summer,
            ),
          );
        },
      );
      await tapIn(tester, find.text('Clio'));
      final page = find
          .byWidgetPredicate(
            (widget) =>
                widget is Scrollable &&
                widget.axisDirection == AxisDirection.down,
          )
          .first;
      await tester.scrollUntilVisible(
        find.byKey(const Key('carTyres')),
        200,
        scrollable: page,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('carTyres')),
          matching: find.text('225/45 R17 94W'),
        ),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(
        find.byKey(const Key('partsRow')),
        -200,
        scrollable: page,
      );
      await tapIn(tester, find.byKey(const Key('partsRow')));
      const reads = 'Michelin Pilot Sport 5 · 225/45 R17 94W · Summer';
      expect(find.text(reads), findsOneWidget);
      await tapIn(tester, find.text(reads));
      await tapIn(tester, find.byKey(const Key('buy')));
      expect(
        app.outside.opened.single.queryParameters['q'],
        'Michelin Pilot Sport 5 225/45 R17 94W',
      );
    });

    testWidgets('R2, R7: engine oil needs a viscosity; an old reference stays '
        'in Reference', (tester) async {
      final app = await pumpRevizo(
        tester,
        seed: (r) async {
          await r.saveVehicle(clio());
          await r.savePart(
            const PartReference(
              id: 'oil',
              vehicleId: 'v1',
              type: PartType.job(Job.engineOil),
              brand: 'Total',
              reference: 'Q-5W30',
            ),
          );
        },
      );
      await tapIn(tester, find.text('Clio'));
      await tapIn(tester, find.byKey(const Key('partsRow')));
      // R7: reads as before.
      await tapIn(tester, find.text('Total · Q-5W30'));
      await tapIn(tester, find.byTooltip('Edit'));
      expect(find.text('Q-5W30'), findsOneWidget);
      await tapIn(tester, find.byKey(const Key('savePart')));
      expect(find.text('Required'), findsOneWidget);
      await tapIn(tester, find.byKey(const Key('partViscosity')));
      await tapIn(tester, find.byKey(const Key('partViscosity-5W-30')).last);
      await tester.enterText(
        find.byKey(const Key('partProduct')),
        'Quartz Ineo ECS',
      );
      await tapIn(tester, find.byKey(const Key('savePart')));
      final garage = await tester.runAsync(app.repository.loadGarage);
      final oil = garage!.part('oil')!;
      expect(
        (oil.viscosity, oil.product, oil.reference),
        ('5W-30', 'Quartz Ineo ECS', 'Q-5W30'),
      );
      expect(find.text('Total Quartz Ineo ECS · 5W-30'), findsOneWidget);
    });
  });
}
