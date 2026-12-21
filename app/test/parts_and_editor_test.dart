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
      // R3: its jobs at once (spec 0027: in the same sheet).
      expect(find.text('Add an operation › Brakes'), findsOneWidget);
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

  group('spec 0027', () {
    /// The chip of [partId] under [job].
    Finder chip(String job, String partId) =>
        find.byKey(Key('part-$job-$partId'));

    bool selected(WidgetTester tester, String job, String partId) =>
        tester.widget<FilterChip>(chip(job, partId)).selected;

    testWidgets('AC1, R1, R2: the jobs in the same sheet, a back arrow to '
        'the grid that drops the operation', (tester) async {
      await pumpRevizo(tester, seed: seedParts);
      await newMaintenance(tester);
      await tapIn(tester, find.byKey(const Key('addOperation')));
      await tapIn(tester, find.byKey(const Key('addOp-brakes')));
      expect(find.text('Add an operation › Brakes'), findsOneWidget);
      // One sheet: the grid is gone, nothing over it.
      expect(find.byKey(const Key('addOp-oil_change')), findsNothing);
      expect(find.byType(BottomSheet), findsOneWidget);
      await tapIn(tester, find.byKey(const Key('job-front_brake_pads')));
      await tapIn(tester, find.byKey(const Key('operationBack')));
      expect(find.byKey(const Key('addOp-oil_change')), findsOneWidget);
      await tapIn(tester, find.byKey(const Key('addOp-brakes')));
      // Dropped: nothing checked any more.
      expect(
        tester
            .widget<CheckboxListTile>(
              find.byKey(const Key('job-front_brake_pads')),
            )
            .value,
        isFalse,
      );
    });

    testWidgets('AC2, R5, R6: the job\'s references as chips, the last '
        'fitted first and checked; saved with the maintenance', (tester) async {
      final app = await pumpRevizo(tester, seed: seedParts);
      await newMaintenance(tester);
      await addOperation(
        tester,
        'oil_change',
        jobs: ['engine_oil', 'oil_filter'],
        done: false,
      );
      // R5: only under a checked job that can be a part, only its own.
      expect(find.byKey(const Key('partNew-engine_oil')), findsOneWidget);
      expect(chip('oil_filter', 'p-pads'), findsNothing);
      final last = tester.getTopLeft(chip('oil_filter', 'p-mann'));
      final other = tester.getTopLeft(chip('oil_filter', 'p-purflux'));
      // Reading order: above, or on the same line before.
      expect(
        last.dy < other.dy || (last.dy == other.dy && last.dx < other.dx),
        isTrue,
      );
      // R6: the last fitted comes checked.
      expect(selected(tester, 'oil_filter', 'p-mann'), isTrue);
      expect(selected(tester, 'oil_filter', 'p-purflux'), isFalse);
      await tapIn(tester, find.byKey(const Key('jobsDone')));
      expect(
        inCard('oil_change', find.text('Oil filter · Mann-Filter · W 712/75')),
        findsOneWidget,
      );
      await saveEntry(tester);
      final garage = await tester.runAsync(app.repository.loadGarage);
      // Spec 0024, AC1, R1: one reference, two maintenances.
      expect(garage!.fittedDuring('p-mann'), hasLength(2));
    });

    testWidgets('AC9, R5: one reference at most per job', (tester) async {
      final app = await pumpRevizo(tester, seed: seedParts);
      await newMaintenance(tester);
      await addOperation(
        tester,
        'oil_change',
        jobs: ['oil_filter'],
        done: false,
      );
      await tapIn(tester, chip('oil_filter', 'p-purflux'));
      expect(selected(tester, 'oil_filter', 'p-purflux'), isTrue);
      expect(selected(tester, 'oil_filter', 'p-mann'), isFalse);
      // The one checked, tapped again: none.
      await tapIn(tester, chip('oil_filter', 'p-purflux'));
      expect(selected(tester, 'oil_filter', 'p-purflux'), isFalse);
      await tapIn(tester, chip('oil_filter', 'p-purflux'));
      await tapIn(tester, find.byKey(const Key('jobsDone')));
      await saveEntry(tester);
      final garage = await tester.runAsync(app.repository.loadGarage);
      expect(garage!.entries.singleWhere((e) => e.id != 'feb').partIds, [
        'p-purflux',
      ]);
    });

    testWidgets('AC3, AC4, AC8, R7, R9, R10: a new reference in place, '
        'brand searched, checked when added', (tester) async {
      final app = await pumpRevizo(tester, seed: seedParts);
      await newMaintenance(tester);
      await addOperation(
        tester,
        'brakes',
        jobs: ['front_brake_discs'],
        done: false,
      );
      // R7: no reference for the job: New reference in full.
      expect(
        find.descendant(
          of: find.byKey(const Key('partNew-front_brake_discs')),
          matching: find.text('New reference'),
        ),
        findsOneWidget,
      );
      await tapIn(tester, find.byKey(const Key('partNew-front_brake_discs')));
      // AC3: nothing opens over the sheet.
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.byKey(const Key('savePart')), findsNothing);
      // Decisions, Q3: the original part and the brands for this part.
      expect(find.text('Renault (original part)'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('newPartBrand')), 'brem');
      await settle(tester);
      await tapIn(tester, find.byKey(const Key('brand-Brembo')));
      // Reference required for this kind.
      await tapIn(tester, find.byKey(const Key('newPartAdd')));
      expect(find.text('Enter the reference.'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('partReference')),
        '09.A820.11',
      );
      await tapIn(tester, find.byKey(const Key('newPartAdd')));
      final garage = await tester.runAsync(app.repository.loadGarage);
      final added = garage!.parts.singleWhere(
        (part) => part.reference == '09.A820.11',
      );
      expect(added.type, const PartType.job(Job.frontDiscs));
      expect(added.brand, 'Brembo');
      expect(selected(tester, 'front_brake_discs', added.id), isTrue);
      expect(
        find.text('The other details can be added from the part\'s screen.'),
        findsOneWidget,
      );
      await tapIn(tester, find.byKey(const Key('jobsDone')));
      await saveEntry(tester);
      final saved = await tester.runAsync(app.repository.loadGarage);
      expect(saved!.entries.singleWhere((e) => e.id != 'feb').partIds, [
        added.id,
      ]);
    });

    testWidgets('AC5, AC6, AC7, R11, R12: a tyre starts with the car\'s '
        'size, needs one; Cancel saves nothing', (tester) async {
      final app = await pumpRevizo(
        tester,
        seed: (r) async {
          await seedParts(r);
          await r.savePart(
            const PartReference(
              id: 't1',
              vehicleId: 'v1',
              type: PartType.job(Job.frontTyres),
              brand: 'Michelin',
              model: 'Primacy 4',
              tyreSize: '205/55 R16',
            ),
          );
        },
      );
      await newMaintenance(tester);
      await addOperation(tester, 'tyres', jobs: ['front_tyres'], done: false);
      // Never fitted: not checked.
      expect(selected(tester, 'front_tyres', 't1'), isFalse);
      await tapIn(tester, find.byKey(const Key('partNew-front_tyres')));
      expect(
        tester
            .widget<TextField>(
              find.descendant(
                of: find.byKey(const Key('partTyreSize')),
                matching: find.byType(TextField),
              ),
            )
            .controller!
            .text,
        '205/55 R16',
      );
      await tester.enterText(find.byKey(const Key('partTyreSize')), '');
      await tapIn(tester, find.byKey(const Key('newPartAdd')));
      expect(find.text('Required'), findsOneWidget);
      await tapIn(tester, find.byKey(const Key('newPartCancel')));
      expect(find.byKey(const Key('partTyreSize')), findsNothing);
      final garage = await tester.runAsync(app.repository.loadGarage);
      expect(garage!.parts, hasLength(4));

      await tapIn(tester, find.byKey(const Key('partNew-front_tyres')));
      await tapIn(tester, find.byKey(const Key('brand-Continental')));
      await tester.enterText(
        find.byKey(const Key('partModel')),
        'PremiumContact 7',
      );
      await tapIn(tester, find.byKey(const Key('newPartAdd')));
      final after = await tester.runAsync(app.repository.loadGarage);
      final tyre = after!.parts.singleWhere(
        (part) =>
            part.id != 't1' && part.type == const PartType.job(Job.frontTyres),
      );
      expect(
        (tyre.brand, tyre.model, tyre.tyreSize),
        ('Continental', 'PremiumContact 7', '205/55 R16'),
      );
      expect(selected(tester, 'front_tyres', tyre.id), isTrue);
      expect(selected(tester, 'front_tyres', 't1'), isFalse);
    });

    testWidgets('R4: a card opens its jobs, without back arrow', (
      tester,
    ) async {
      await pumpRevizo(tester, seed: seedParts);
      await newMaintenance(tester);
      await addOperation(tester, 'brakes', jobs: ['front_brake_pads']);
      await tapIn(tester, find.byKey(const Key('card-brakes')));
      expect(find.byKey(const Key('operationBack')), findsNothing);
      expect(find.byKey(const Key('operationPath')), findsNothing);
      expect(selected(tester, 'front_brake_pads', 'p-pads'), isFalse);
    });

    testWidgets('edge case: a maintenance saved with two references under '
        'one job keeps both until one is tapped', (tester) async {
      final app = await pumpRevizo(
        tester,
        seed: (r) async {
          await seedParts(r);
          await r.saveEntry(
            MaintenanceEntry(
              id: 'two',
              vehicleId: 'v1',
              date: CalendarDate(2026, 6, 1),
              mileage: 90000,
              jobs: [JobDone(Job.oilFilter)],
              partIds: const ['p-mann', 'p-purflux'],
            ),
          );
        },
      );
      await tapIn(tester, find.text('Clio'));
      await tapIn(tester, find.text('Oil change: oil filter'));
      await tapIn(tester, find.byKey(const Key('entryEditParts')));
      await tapIn(tester, find.byKey(const Key('card-oil_change')));
      expect(selected(tester, 'oil_filter', 'p-mann'), isTrue);
      expect(selected(tester, 'oil_filter', 'p-purflux'), isTrue);
      await tapIn(tester, chip('oil_filter', 'p-purflux'));
      expect(selected(tester, 'oil_filter', 'p-mann'), isFalse);
      expect(selected(tester, 'oil_filter', 'p-purflux'), isTrue);
      await tapIn(tester, find.byKey(const Key('jobsDone')));
      await saveEntry(tester);
      final garage = await tester.runAsync(app.repository.loadGarage);
      expect(garage!.entry('two')!.partIds, ['p-purflux']);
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
