import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo/src/features/garage/garage_screen.dart';
import 'package:revizo/src/features/vehicles/vehicle_screen.dart';
import 'package:revizo/src/updates/updates.dart';
import 'package:revizo/src/features/vehicles/mileage_chart.dart';
import 'package:revizo_core/revizo_core.dart';
import 'package:revizo_data/revizo_data.dart';

import 'helpers.dart';

void main() {
  testWidgets('spec 0004: intro, then the quick start adds the first car', (
    tester,
  ) async {
    final app = await pumpRevizo(tester, introSeen: false);
    expect(find.text('Every car, its history'), findsOneWidget);
    await tapIn(tester, find.byKey(const Key('introSkip')));
    // Skip goes to the last slide (spec 0004, R4).
    expect(find.text('Free and up to date'), findsOneWidget);
    await tapIn(tester, find.byKey(const Key('introContinue')));
    expect(find.text('Add your first car'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('plate')), 'ab123cd');
    await tester.enterText(find.byKey(const Key('nickname')), 'Clio');
    await tester.enterText(find.byKey(const Key('mileage')), '80 000');
    await tapIn(tester, find.byKey(const Key('saveVehicle')));

    expect(find.text('Garage'), findsOneWidget);
    expect(find.text('Clio'), findsOneWidget);
    expect(find.text('AB-123-CD'), findsOneWidget);
    expect(find.text('80,000\u00A0km'), findsOneWidget);
    final garage = await tester.runAsync(app.repository.loadGarage);
    expect(garage!.vehicles.single.plate.format, PlateFormat.french);
  });

  testWidgets('spec 0004: the update question, in builds with the updater', (
    tester,
  ) async {
    await pumpRevizo(
      tester,
      introSeen: false,
      overrides: [updaterEnabledProvider.overrideWithValue(true)],
    );
    await tapIn(tester, find.byKey(const Key('introSkip')));
    expect(find.byKey(const Key('introContinue')), findsNothing);
    final notNow = tester.getSize(find.byKey(const Key('updatesNotNow')));
    final turnOn = tester.getSize(find.byKey(const Key('updatesTurnOn')));
    expect(notNow, turnOn);
    await tapIn(tester, find.byKey(const Key('updatesTurnOn')));
    expect(find.text('Add your first car'), findsOneWidget);
    final container = ProviderScope.containerOf(
      tester.element(find.text('Add your first car')),
    );
    expect(container.read(automaticUpdateChecksProvider).on, isTrue);
  });

  testWidgets('spec 0004: Later opens the empty garage', (tester) async {
    await pumpRevizo(tester, introSeen: false);
    await tapIn(tester, find.byKey(const Key('introSkip')));
    await tapIn(tester, find.byKey(const Key('introContinue')));
    await tapIn(tester, find.text('Later'));
    expect(find.text('No car yet'), findsOneWidget);
  });

  testWidgets('spec 0005: plates are checked, duplicates refused', (
    tester,
  ) async {
    await pumpRevizo(tester, seed: (r) => r.saveVehicle(clio()));
    await tapIn(tester, find.text('Add a car'));
    await tester.enterText(find.byKey(const Key('plate')), 'AB-000-CD');
    await tester.enterText(find.byKey(const Key('mileage')), '1000');
    await tapIn(tester, find.byKey(const Key('saveVehicle')));
    expect(find.textContaining('cannot exist'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('plate')), 'ab 123 cd');
    // The field scrolls into view as it gets the focus: let it end.
    await tester.pumpAndSettle();
    await tapIn(tester, find.byKey(const Key('saveVehicle')));
    expect(find.text('Another car already has this plate.'), findsOneWidget);

    await tapIn(tester, find.text('Other'));
    await tester.enterText(find.byKey(const Key('plate')), 'b mw 1234');
    await tapIn(tester, find.byKey(const Key('saveVehicle')));
    expect(find.text('B MW 1234'), findsWidgets);
  });

  testWidgets('spec 0009: make and model come from the list', (tester) async {
    final app = await pumpRevizo(tester);
    await tapIn(tester, find.text('Add a car'));
    await tester.enterText(find.byKey(const Key('plate')), 'GH-456-JK');
    await tester.enterText(find.byKey(const Key('mileage')), '121500');

    // R3: no model before a make.
    expect(find.text('Choose the make first'), findsOneWidget);
    await tapIn(tester, find.byKey(const Key('model')));
    expect(find.byKey(const Key('pickerSearch')), findsNothing);

    // R2: the search ignores accents.
    await tapIn(tester, find.byKey(const Key('make')));
    await tester.enterText(find.byKey(const Key('pickerSearch')), 'citroen');
    await settle(tester);
    await tapIn(tester, find.byKey(const Key('pick-Citroën')));
    await tapIn(tester, find.byKey(const Key('model')));
    await tester.enterText(find.byKey(const Key('pickerSearch')), 'berl');
    await settle(tester);
    // Spec 0015, R1: the generations, with their years.
    expect(find.text('Berlingo III (2018–)'), findsOneWidget);
    await tapIn(tester, find.byKey(const Key('pick-Berlingo III')));
    expect(find.text('Berlingo III'), findsOneWidget);

    // R4: another make clears the model.
    await tapIn(tester, find.byKey(const Key('make')));
    await tester.enterText(find.byKey(const Key('pickerSearch')), 'peugeot');
    await settle(tester);
    await tapIn(tester, find.byKey(const Key('pick-Peugeot')));
    expect(find.text('Berlingo III'), findsNothing);
    await tapIn(tester, find.byKey(const Key('model')));
    await tester.enterText(find.byKey(const Key('pickerSearch')), '308');
    await settle(tester);
    expect(find.text('308 II (2013–2021)'), findsOneWidget);
    await tapIn(tester, find.byKey(const Key('pick-308 II')));

    // R8: a missing make or model opens a feature request.
    await tapIn(tester, find.byKey(const Key('model')));
    await tester.enterText(find.byKey(const Key('pickerSearch')), 'zzz');
    await settle(tester);
    expect(find.text('No model matches'), findsOneWidget);
    await tapIn(tester, find.byKey(const Key('missingMakeOrModel')));
    expect(
      app.outside.opened.single.queryParameters['title'],
      'Missing make or model: ',
    );
    await tester.tapAt(const Offset(10, 10));
    await settle(tester);

    await tapIn(tester, find.byKey(const Key('saveVehicle')));
    final garage = await tester.runAsync(app.repository.loadGarage);
    final car = garage!.vehicles.single;
    expect((car.make, car.model), ('Peugeot', '308 II'));
  });

  testWidgets('spec 0009, R7: a model typed in v0.1.0 is kept', (tester) async {
    final app = await pumpRevizo(tester, seed: (r) => r.saveVehicle(clio()));
    await tapIn(tester, find.text('Clio'));
    await tapIn(tester, find.byTooltip('Edit'));
    expect(find.text('Clio IV'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('mileage')), '81000');
    await tapIn(tester, find.byKey(const Key('saveVehicle')));
    final garage = await tester.runAsync(app.repository.loadGarage);
    final car = garage!.vehicles.single;
    expect((car.make, car.model, car.mileage), ('Renault', 'Clio IV', 81000));
  });

  testWidgets('spec 0012: the car screen is a dashboard', (tester) async {
    MaintenanceEntry at(String id, CalendarDate date, int mileage) =>
        MaintenanceEntry(
          id: id,
          vehicleId: 'v1',
          date: date,
          mileage: mileage,
          legacyOperations: const [CatalogueItem.tyres],
        );
    await pumpRevizo(
      tester,
      seed: (r) async {
        await r.saveVehicle(clio());
        await r.saveEntry(at('e0', CalendarDate(2022, 3, 10), 52000));
        await r.savePart(oilFilter());
        await r.saveEntry(oilChange());
      },
    );
    await tapIn(tester, find.text('Clio'));

    // AC1: no tabs, no floating button.
    expect(find.byType(TabBar), findsNothing);
    expect(find.byType(FloatingActionButton), findsNothing);

    // AC2, R2, R9: the key figures.
    final figures = [
      find.descendant(
        of: find.byKey(const Key('figureEntries')),
        matching: find.text('2'),
      ),
      find.descendant(
        of: find.byKey(const Key('figurePerYear')),
        matching: find.text('8,090\u00A0km'),
      ),
      find.descendant(
        of: find.byKey(const Key('figureLast')),
        matching: find.text('Mar 2, 2026'),
      ),
    ];
    for (final figure in figures) {
      expect(figure, findsOneWidget);
    }

    // AC3, R4: two points in All, fewer than two in 1 year.
    // The tests and next maintenance come first (specs 0016, 0017).
    await tester.scrollUntilVisible(
      find.byKey(const Key('mileageChart')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const Key('mileageChart')), findsOneWidget);
    await tapIn(tester, find.text('1 year'));
    expect(find.byKey(const Key('chartEmpty')), findsOneWidget);
    await tapIn(tester, find.text('All'));
    expect(find.byKey(const Key('mileageChart')), findsOneWidget);

    // AC4, R6, R8: the parts row opens the parts page.
    await tester.scrollUntilVisible(
      find.text('1 reference'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('1 reference'), findsOneWidget);
    await tapIn(tester, find.byKey(const Key('partsRow')));
    expect(find.text('Mahle · OC 90'), findsOneWidget);
    expect(find.byKey(const Key('partsAdd')), findsOneWidget);
  });

  testWidgets('#122: three entries on one day show a message, not a line', (
    tester,
  ) async {
    MaintenanceEntry on(String id, CalendarDate date, int mileage) =>
        MaintenanceEntry(
          id: id,
          vehicleId: 'v1',
          date: date,
          mileage: mileage,
          legacyOperations: const [CatalogueItem.tyres],
        );
    final day = CalendarDate(2026, 12, 1);
    late GarageRepository repository;
    await pumpRevizo(
      tester,
      seed: (r) async {
        repository = r;
        await r.saveVehicle(clio());
        await r.saveEntry(on('e1', day, 202325));
        await r.saveEntry(on('e2', day, 202500));
        await r.saveEntry(on('e3', day, 245000));
      },
    );
    await tapIn(tester, find.text('Clio'));
    await tester.scrollUntilVisible(
      find.byKey(const Key('chartEmpty')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.text('The chart appears after maintenance on two different dates.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('mileageChart')), findsNothing);

    // A reading on another day: the line, with one point per day.
    await repository.saveEntry(on('e0', CalendarDate(2025, 3, 10), 198000));
    await settle(tester);
    final chart = tester.widget<MileageChart>(find.byType(MileageChart));
    expect(chart.points.map((p) => p.mileage), [198000, 245000]);
  });

  testWidgets('spec 0012: a new car shows its empty states', (tester) async {
    await pumpRevizo(tester, seed: (r) => r.saveVehicle(clio()));
    await tapIn(tester, find.text('Clio'));
    expect(find.text('None'), findsOneWidget);
    expect(find.text('–'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('historyEmpty')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const Key('chartEmpty')), findsOneWidget);
    expect(find.byKey(const Key('historyEmpty')), findsOneWidget);
    expect(find.byKey(const Key('addPart')), findsOneWidget);

    // #51: short labels after the + icon; the whole action stays for
    // screen readers and in the tooltip.
    final semantics = tester.ensureSemantics();
    expect(
      find.descendant(
        of: find.byKey(const Key('addMaintenance')),
        matching: find.text('Maintenance'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('addPart')),
        matching: find.text('Part'),
      ),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Add a maintenance'), findsOneWidget);
    expect(find.bySemanticsLabel('Add a part'), findsOneWidget);
    semantics.dispose();
  });

  group('spec 0012: the favourite car', () {
    final peugeot = Vehicle(
      id: 'v2',
      plate: french('GH-456-JK'),
      mileage: 121500,
      make: 'Peugeot',
      model: '308',
    );
    Future<void> twoCars(GarageRepository r) async {
      await r.saveVehicle(clio());
      await r.saveVehicle(peugeot);
    }

    testWidgets('AC6, R12: a star in the garage, the favourite first', (
      tester,
    ) async {
      await pumpRevizo(tester, seed: twoCars);
      double top(String text) => tester.getTopLeft(find.text(text)).dy;
      expect(top('Clio'), lessThan(top('Peugeot 308')));

      await tapIn(tester, find.byKey(const Key('star-v2')));
      expect(find.byTooltip('Remove from favourite'), findsOneWidget);
      expect(find.byTooltip('Make Clio the favourite'), findsOneWidget);
      expect(top('Peugeot 308'), lessThan(top('Clio')));
      expect(find.byType(GarageScreen), findsOneWidget);
      expect(find.byKey(const Key('vehicleStar')), findsNothing);

      // R10: only one favourite.
      await tapIn(tester, find.byKey(const Key('star-v1')));
      expect(find.byTooltip('Remove from favourite'), findsOneWidget);
      expect(top('Clio'), lessThan(top('Peugeot 308')));
    });

    testWidgets('AC5, R11: the app opens on the favourite, Back to garage', (
      tester,
    ) async {
      await pumpRevizo(
        tester,
        seed: twoCars,
        prefs: {'settings.favouriteVehicle': 'v2'},
      );
      expect(find.byType(VehicleScreen), findsOneWidget);
      expect(find.text('121,500\u00A0km'), findsOneWidget);
      await tester.pageBack();
      await settle(tester);
      expect(find.byType(GarageScreen), findsOneWidget);
      expect(find.byType(VehicleScreen), findsNothing);
    });

    testWidgets('a garage from v0.1.0: its first car becomes the favourite', (
      tester,
    ) async {
      await pumpRevizo(
        tester,
        seed: twoCars,
        prefs: {'settings.favouriteVehicle': null},
      );
      expect(find.byType(VehicleScreen), findsOneWidget);
      expect(find.byTooltip('Remove from favourite'), findsOneWidget);
      await tester.pageBack();
      await settle(tester);
      // The Clio, added first, is the one with the filled star.
      expect(
        find.descendant(
          of: find.byKey(const Key('star-v1')),
          matching: find.byIcon(Icons.star),
        ),
        findsOneWidget,
      );
    });

    testWidgets('R13: a favourite that no longer exists is none', (
      tester,
    ) async {
      await pumpRevizo(
        tester,
        seed: twoCars,
        prefs: {'settings.favouriteVehicle': 'gone'},
      );
      expect(find.byType(VehicleScreen), findsNothing);
      expect(find.byTooltip('Remove from favourite'), findsNothing);
    });

    testWidgets('AC7, R13: the first car added is the favourite', (
      tester,
    ) async {
      await pumpRevizo(tester);
      await tapIn(tester, find.text('Add a car'));
      await tester.enterText(find.byKey(const Key('plate')), 'GH-456-JK');
      await tester.enterText(find.byKey(const Key('mileage')), '121500');
      await tapIn(tester, find.byKey(const Key('saveVehicle')));
      expect(find.byKey(const Key('vehicleStar')), findsOneWidget);
      expect(find.byTooltip('Remove from favourite'), findsOneWidget);

      // Deleting it leaves no favourite.
      await tapIn(tester, find.byType(PopupMenuButton<void>));
      await tapIn(tester, find.text('Delete'));
      await tapIn(tester, find.text('Delete').last);
      expect(find.byType(GarageScreen), findsOneWidget);
    });
  });

  testWidgets('spec 0006: a maintenance raises the mileage', (tester) async {
    final app = await pumpRevizo(tester, seed: (r) => r.saveVehicle(clio()));
    await tapIn(tester, find.text('Clio'));
    await tester.scrollUntilVisible(find.text('No maintenance yet'), 200);
    expect(find.text('No maintenance yet'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('addMaintenance')),
      -200,
    );
    await tapIn(tester, find.byKey(const Key('addMaintenance')));

    // Spec 0026, R6: Save is greyed out until an operation is chosen.
    expect(
      tester.widget<TextButton>(find.byKey(const Key('saveEntry'))).onPressed,
      isNull,
    );

    await tester.enterText(find.byKey(const Key('entryMileage')), '84 200');
    await addOperation(
      tester,
      'oil_change',
      jobs: ['engine_oil', 'oil_filter'],
    );
    await tester.enterText(find.byKey(const Key('entryCost')), '89,90');
    await tapIn(tester, find.byKey(const Key('entryGarage')));
    await tapIn(tester, find.byKey(const Key('garageOther')));
    await tester.enterText(
      find.byKey(const Key('otherGarage')),
      'Garage du Centre',
    );
    await tapIn(tester, find.byKey(const Key('otherGarageOk')));
    await saveEntry(tester);

    expect(find.text('Oil change: engine oil, oil filter'), findsOneWidget);
    expect(find.text('At Garage du Centre'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('84,200\u00A0km'), -200);
    expect(find.text('84,200\u00A0km'), findsOneWidget);
    final garage = await tester.runAsync(app.repository.loadGarage);
    expect(garage!.vehicle('v1')!.mileage, 84200);
    expect(garage.entries.single.cost, Money(8990, Currency.eur));
  });

  testWidgets('spec 0011: garages used before, then the chains', (
    tester,
  ) async {
    final app = await pumpRevizo(
      tester,
      seed: (r) async {
        await r.saveVehicle(clio());
        await r.saveEntry(oilChange());
      },
    );
    await tapIn(tester, find.text('Clio'));
    await tapIn(tester, find.byKey(const Key('addMaintenance')));
    await addOperation(tester, 'tyres', jobs: ['front_tyres']);
    await tapIn(tester, find.byKey(const Key('entryGarage')));
    final used = find.byKey(const Key('pick-Garage du Centre'));
    final chain = find.byKey(const Key('pick-AD'));
    expect(find.text('ALREADY USED'), findsOneWidget);
    expect(find.text('CHAINS'), findsOneWidget);
    expect(used, findsOneWidget);
    expect(chain, findsOneWidget);
    expect(
      tester.getTopLeft(used).dy,
      lessThan(tester.getTopLeft(chain).dy),
      reason: 'R2: the garages used before come first',
    );

    // #47: with the keyboard open, a search shows its result where it
    // can be seen and tapped, not behind the bars.
    tester.view.viewInsets = const FakeViewPadding(bottom: 950);
    addTearDown(tester.view.resetViewInsets);
    await tester.enterText(find.byKey(const Key('pickerSearch')), 'feu');
    await tester.pumpAndSettle();
    expect(used, findsNothing);
    final feuVert = find.byKey(const Key('pick-Feu Vert'));
    final keyboardTop =
        (tester.view.physicalSize.height - 950) / tester.view.devicePixelRatio;
    final search = tester.getRect(find.byKey(const Key('pickerSearch')));
    final box = tester.getRect(feuVert);
    expect(box.top, greaterThanOrEqualTo(search.bottom));
    expect(box.bottom, lessThanOrEqualTo(keyboardTop));
    await tester.tap(feuVert);
    await settle(tester);
    expect(find.text('Feu Vert'), findsOneWidget);
    await saveEntry(tester);

    final garage = await tester.runAsync(app.repository.loadGarage);
    expect(
      garage!.entries.map((entry) => entry.garageName),
      containsAll(['Garage du Centre', 'Feu Vert']),
    );
  });

  testWidgets('spec 0011, R5: Other types any garage, a chain is spelt right', (
    tester,
  ) async {
    final app = await pumpRevizo(tester, seed: (r) => r.saveVehicle(clio()));
    await tapIn(tester, find.text('Clio'));
    await tapIn(tester, find.byKey(const Key('addMaintenance')));
    await addOperation(tester, 'tyres', jobs: ['front_tyres']);
    await tapIn(tester, find.byKey(const Key('entryGarage')));
    await tester.enterText(
      find.byKey(const Key('pickerSearch')),
      'Garage Émile',
    );
    await tester.pumpAndSettle();
    expect(find.text('No garage matches'), findsOneWidget);
    await tapIn(tester, find.byKey(const Key('garageOther')));
    expect(find.byKey(const Key('otherGarage')), findsOneWidget);
    await tapIn(tester, find.byKey(const Key('otherGarageOk')));
    expect(find.text('Garage Émile'), findsOneWidget);

    // Clearing, then typing a chain in lower case: stored as the chain.
    await tapIn(tester, find.byTooltip('Clear'));
    await tapIn(tester, find.byKey(const Key('entryGarage')));
    await tapIn(tester, find.byKey(const Key('garageOther')));
    await tester.enterText(find.byKey(const Key('otherGarage')), 'norauto');
    await tapIn(tester, find.byKey(const Key('otherGarageOk')));
    await saveEntry(tester);
    final garage = await tester.runAsync(app.repository.loadGarage);
    expect(garage!.entries.single.garageName, 'Norauto');
  });

  testWidgets('spec 0006: a lower mileage is accepted, with a hint', (
    tester,
  ) async {
    final app = await pumpRevizo(tester, seed: (r) => r.saveVehicle(clio()));
    await tapIn(tester, find.text('Clio'));
    await tapIn(tester, find.byKey(const Key('addMaintenance')));
    await tester.enterText(find.byKey(const Key('entryMileage')), '70000');
    await tester.pumpAndSettle();
    expect(find.textContaining('its mileage stays as it is'), findsOneWidget);
    await addOperation(tester, 'other', other: 'Old invoice');
    await saveEntry(tester);
    final garage = await tester.runAsync(app.repository.loadGarage);
    expect(garage!.vehicle('v1')!.mileage, 80000);
  });

  testWidgets('spec 0007: Buy opens the preferred shop, others in the menu', (
    tester,
  ) async {
    final app = await pumpRevizo(
      tester,
      seed: (r) async {
        await r.saveVehicle(clio());
        await r.savePart(oilFilter());
        await r.saveEntry(oilChange());
      },
    );
    await tapIn(tester, find.text('Clio'));
    await tapIn(tester, find.byKey(const Key('partsRow')));
    await tapIn(tester, find.text('Mahle · OC 90'));
    // Spec 0024, R5: the maintenances it was fitted during.
    expect(find.byKey(const Key('fitted-e1')), findsOneWidget);

    await tapIn(tester, find.byKey(const Key('buy')));
    expect(
      app.outside.opened.single.toString(),
      // Spec 0025, R5 (2026-12-21): brand + reference.
      'https://www.oscaro.com/search?q=Mahle+OC+90',
    );

    await tapIn(tester, find.byKey(const Key('otherShops')));
    await tapIn(tester, find.text('Search at Autodoc'));
    expect(app.outside.opened.last.host, 'www.auto-doc.fr');
  });

  /// A new part of [type], from the car's parts page.
  Future<void> newPart(WidgetTester tester, String type) async {
    await tapIn(tester, find.text('Clio'));
    await tapIn(tester, find.byKey(const Key('partsRow')));
    await tapIn(tester, find.byKey(const Key('partsAdd')));
    await tapIn(tester, find.byKey(const Key('partType')));
    await tapIn(tester, find.byKey(Key('partType-$type')).last);
  }

  testWidgets('spec 0010: part brands from the list, or Other', (tester) async {
    final app = await pumpRevizo(
      tester,
      seed: (r) async {
        await r.saveVehicle(clio());
        await r.saveEntry(oilChange());
      },
    );
    await newPart(tester, 'oil_filter');
    await tester.enterText(find.byKey(const Key('partReference')), 'W 712');

    // R2: oil filter brands first; R6: the car maker's line on top.
    await tapIn(tester, find.byKey(const Key('partBrand')));
    expect(find.text('FOR THIS PART'), findsOneWidget);
    expect(find.byKey(const Key('pick-Purflux')), findsOneWidget);
    expect(find.text('Renault (original part)'), findsOneWidget);
    await tapIn(tester, find.byKey(const Key('brandOriginal')));
    expect(find.text('Renault'), findsWidgets);

    // R3, R4: Other, empty refused, then a listed brand typed by hand.
    await tapIn(tester, find.byKey(const Key('partBrand')));
    await tester.enterText(find.byKey(const Key('pickerSearch')), 'zzz');
    await settle(tester);
    expect(find.text('No brand matches'), findsOneWidget);
    await tapIn(tester, find.byKey(const Key('brandOther')));
    await tester.enterText(find.byKey(const Key('otherBrand')), '  ');
    await tapIn(tester, find.byKey(const Key('otherBrandOk')));
    expect(find.text('Type the brand.'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('otherBrand')), 'mann filter');
    await tapIn(tester, find.byKey(const Key('otherBrandOk')));
    expect(find.text('Mann-Filter'), findsOneWidget);

    await tapIn(tester, find.byKey(const Key('savePart')));
    final garage = await tester.runAsync(app.repository.loadGarage);
    expect(garage!.parts.single.brand, 'Mann-Filter');
  });

  testWidgets('spec 0010: a brand typed with Other comes back', (tester) async {
    await pumpRevizo(
      tester,
      seed: (r) async {
        await r.saveVehicle(clio());
        await r.saveEntry(oilChange());
        await r.savePart(
          const PartReference(
            id: 'p9',
            vehicleId: 'v1',
            type: PartType.job(Job.frontPads),
            brand: 'Bendix',
            reference: 'DB1234',
          ),
        );
      },
    );
    // Spec 0025, R1: brands already used for this kind of part.
    await newPart(tester, 'rear_brake_pads');
    await tapIn(tester, find.byKey(const Key('partBrand')));
    await tester.enterText(find.byKey(const Key('pickerSearch')), 'bend');
    await settle(tester);
    expect(find.text('ALREADY USED'), findsOneWidget);
    expect(find.byKey(const Key('pick-Bendix')), findsOneWidget);
  });

  testWidgets('ADR 0009: a removed shop reads as Oscaro; choose another', (
    tester,
  ) async {
    final app = await pumpRevizo(
      tester,
      prefs: {'settings.shop': 'amazon'},
      seed: (r) async {
        await r.saveVehicle(clio());
        await r.savePart(oilFilter());
        await r.saveEntry(oilChange());
      },
    );
    await tapIn(tester, find.byTooltip('Settings'));
    expect(find.text('Oscaro'), findsOneWidget);
    await tapIn(tester, find.byKey(const Key('shop')));
    await tapIn(tester, find.byKey(const Key('shop-carter_cash')));
    expect(find.text('Carter-Cash'), findsOneWidget);

    await tester.pageBack();
    await settle(tester);
    await tapIn(tester, find.text('Clio'));
    await tapIn(tester, find.byKey(const Key('partsRow')));
    await tapIn(tester, find.text('Mahle · OC 90'));
    await tapIn(tester, find.byKey(const Key('buy')));
    expect(
      app.outside.opened.single.toString(),
      'https://www.carter-cash.com/recherche?query=Mahle+OC+90',
    );
  });

  testWidgets('spec 0008: back up, then restore', (tester) async {
    final app = await pumpRevizo(
      tester,
      seed: (r) async {
        await r.saveVehicle(clio());
        await r.saveEntry(oilChange());
      },
    );
    await tapIn(tester, find.byTooltip('Settings'));
    await tapIn(tester, find.text('Data and backup'));
    await tapIn(tester, find.byKey(const Key('backup')));
    expect(app.outside.savedName, 'revizo-backup-2026-12-17.json');
    final json = utf8.decode(app.outside.saved!);
    expect(BackupCodec.decode(json).entries, hasLength(1));

    app.outside.toPick = app.outside.saved;
    await tapIn(tester, find.byKey(const Key('restore')));
    expect(find.text('Replace everything?'), findsOneWidget);
    await tapIn(tester, find.text('Replace'));
    final garage = await tester.runAsync(app.repository.loadGarage);
    expect(garage!.vehicles.single.plate.value, 'AB-123-CD');

    // Restored: back to the garage (spec 0008, R4).
    expect(find.text('Clio'), findsOneWidget);
    await tapIn(tester, find.byTooltip('Settings'));
    await tapIn(tester, find.text('Data and backup'));
    app.outside.toPick = Uint8List.fromList(utf8.encode('{"format":"x"}'));
    await tapIn(tester, find.byKey(const Key('restore')));
    expect(find.text('This file is not a Revizo backup.'), findsOneWidget);
  });

  testWidgets('spec 0008: Reset everything erases and brings the intro back', (
    tester,
  ) async {
    final app = await pumpRevizo(tester, seed: (r) => r.saveVehicle(clio()));
    await tapIn(tester, find.byTooltip('Settings'));
    await tapIn(tester, find.text('Data and backup'));
    await tapIn(tester, find.byKey(const Key('reset')));
    await tapIn(tester, find.text('Delete everything'));
    expect(find.text('Every car, its history'), findsOneWidget);
    final garage = await tester.runAsync(app.repository.loadGarage);
    expect(garage!.vehicles, isEmpty);
  });

  testWidgets('French: mileage and labels', (tester) async {
    await pumpRevizo(
      tester,
      prefs: {'settings.locale': 'fr'},
      seed: (r) => r.saveVehicle(clio()),
    );
    expect(find.text('80\u00A0000\u00A0km'), findsOneWidget);
    expect(find.text('Ajouter une voiture'), findsOneWidget);
  });
}
