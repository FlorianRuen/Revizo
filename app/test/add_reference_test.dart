import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo_core/revizo_core.dart';
import 'package:revizo_data/revizo_data.dart';

import 'helpers.dart';

/// Spec 0029: adding a reference in the operation sheet without the wrong
/// button.
typedef App = ({
  RevizoDatabase db,
  GarageRepository repository,
  Outside outside,
});

void main() {
  Finder key(String name) => find.byKey(Key(name));

  /// The sheet of Cooling in a new maintenance of the Clio, with
  /// Thermostat checked and its form open.
  Future<App> openForm(
    WidgetTester tester, {
    String operation = 'coolant',
    String job = 'thermostat',
    Future<void> Function(GarageRepository)? seed,
  }) async {
    final app = await pumpRevizo(
      tester,
      seed: (r) async {
        await r.saveVehicle(clio());
        await seed?.call(r);
      },
    );
    await tapIn(tester, find.text('Clio'));
    await tapIn(tester, key('addMaintenance'));
    await addOperation(tester, operation, jobs: [job], done: false);
    await tapIn(tester, key('partNew-$job'));
    return app;
  }

  Future<List<PartReference>> parts(WidgetTester tester, App app) async =>
      (await tester.runAsync(app.repository.loadGarage))!.parts;

  /// The text typed in the only free field of the form.
  String typedReference(WidgetTester tester) => tester
      .widget<EditableText>(
        find.descendant(
          of: key('partReference'),
          matching: find.byType(EditableText),
        ),
      )
      .controller
      .text;

  Future<void> androidBack(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await settle(tester);
  }

  void showKeyboard(WidgetTester tester) {
    // 300 logical pixels.
    tester.view.viewInsets = const FakeViewPadding(bottom: 300 * 2.75);
    addTearDown(tester.view.resetViewInsets);
  }

  testWidgets('AC1, AC2, R1, R2: Cancel and Add the reference replace Done, '
      'above the keyboard', (tester) async {
    await openForm(tester);
    expect(key('jobsDone'), findsNothing);
    expect(find.text('Add the reference'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
    // The form has no button of its own.
    for (final button in ['newPartAdd', 'newPartCancel']) {
      expect(
        find.descendant(of: key('newPart-thermostat'), matching: key(button)),
        findsNothing,
      );
    }
    await tester.showKeyboard(
      find.descendant(
        of: key('partReference'),
        matching: find.byType(EditableText),
      ),
    );
    showKeyboard(tester);
    await settle(tester);
    final screen =
        tester.view.physicalSize.height / tester.view.devicePixelRatio;
    for (final button in ['newPartAdd', 'newPartCancel']) {
      expect(key(button).hitTestable(), findsOneWidget);
      expect(
        tester.getBottomLeft(key(button)).dy,
        lessThanOrEqualTo(screen - 300),
      );
    }
    // The field being typed in stays in view too.
    expect(key('partReference').hitTestable(), findsOneWidget);
  });

  testWidgets('AC1, R3, R4: added, checked, the keyboard closed, Done back', (
    tester,
  ) async {
    final app = await openForm(tester);
    await tester.enterText(key('partReference'), 'TH 48');
    await tapIn(tester, key('newPartAdd'));
    final part = (await parts(tester, app)).single;
    expect(part.reference, 'TH 48');
    expect(part.type, const PartType.job(Job.thermostat));
    expect(
      tester.widget<FilterChip>(key('part-thermostat-${part.id}')).selected,
      isTrue,
    );
    expect(key('newPart-thermostat'), findsNothing);
    expect(tester.testTextInput.isVisible, isFalse);
    expect(key('newPartAdd'), findsNothing);
    expect(key('jobsDone').hitTestable(), findsOneWidget);
  });

  testWidgets('AC3, R3: a missing reference is said under its field, in '
      'view, nothing saved', (tester) async {
    final app = await openForm(tester);
    showKeyboard(tester);
    await settle(tester);
    await tapIn(tester, key('newPartAdd'));
    expect(find.text('Enter the reference.').hitTestable(), findsOneWidget);
    expect(await parts(tester, app), isEmpty);
    expect(key('newPartAdd'), findsOneWidget);
  });

  testWidgets('AC4, R5, R6, R7: Brand opens the list in the same sheet, '
      'without the keyboard', (tester) async {
    await openForm(
      tester,
      seed: (r) => r.savePart(
        const PartReference(
          id: 'used',
          vehicleId: 'v1',
          type: PartType.job(Job.oilFilter),
          brand: 'Zebra',
          reference: 'Z 1',
        ),
      ),
    );
    await tapIn(tester, key('newPartBrand'));
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);
    expect(tester.testTextInput.isVisible, isFalse);
    expect(find.text('Brand'), findsOneWidget);
    expect(find.text('Cooling › Thermostat › New reference'), findsOneWidget);
    expect(key('pickerSearch'), findsOneWidget);
    expect(key('newPartAdd'), findsNothing);
    expect(key('jobsDone'), findsNothing);
    // The car maker's own part first, then, no maker being listed for a
    // thermostat, all the brands.
    expect(find.text('Renault (original part)'), findsOneWidget);
    expect(find.text('FOR THIS PART'), findsNothing);
    final brands = PartBrands.groups(
      job: Job.thermostat,
      parts: const [],
      query: '',
    ).others;
    expect(
      tester.getTopLeft(key('brandOriginal')).dy,
      lessThan(tester.getTopLeft(find.text('ALL BRANDS')).dy),
    );
    expect(
      tester.getTopLeft(find.text('ALL BRANDS')).dy,
      lessThan(tester.getTopLeft(key('pick-${brands.first}')).dy),
    );
    // Not the brands already used.
    expect(find.text('ALREADY USED'), findsNothing);
    await tester.enterText(key('pickerSearch'), 'zebra');
    await settle(tester);
    expect(key('pick-Zebra'), findsNothing);
    // Edge case: nothing matches, only Other.
    expect(key('brandOriginal'), findsNothing);
    expect(find.text('Other: “zebra”'), findsOneWidget);
  });

  testWidgets('AC5, R9: a brand chosen comes back to the form, nothing lost; '
      'the cross clears it', (tester) async {
    await openForm(tester);
    await tester.enterText(key('partReference'), 'TH 48');
    await tapIn(tester, key('newPartBrand'));
    const brand = 'Mahle';
    await tapIn(tester, key('pick-$brand'));
    expect(key('pickerSearch'), findsNothing);
    expect(
      find.descendant(of: key('newPartBrand'), matching: find.text(brand)),
      findsOneWidget,
    );
    expect(typedReference(tester), 'TH 48');
    await tapIn(
      tester,
      find.descendant(
        of: key('newPartBrand'),
        matching: find.byType(IconButton),
      ),
    );
    expect(find.text(brand), findsNothing);
    expect(typedReference(tester), 'TH 48');
  });

  testWidgets('AC6, R8: Other, last, takes the brand typed in the search', (
    tester,
  ) async {
    final app = await openForm(tester);
    await tester.enterText(key('partReference'), 'TH 48');
    await tapIn(tester, key('newPartBrand'));
    // Nothing typed: it says what to do, and does nothing.
    await tester.scrollUntilVisible(
      key('brandOther'),
      300,
      scrollable: find
          .descendant(
            of: find.byType(BottomSheet),
            matching: find.byType(Scrollable),
          )
          .hitTestable()
          .last,
    );
    expect(find.text('Other: type the brand in the search.'), findsOneWidget);
    await tapIn(tester, key('brandOther'));
    expect(key('pickerSearch'), findsOneWidget);

    await tester.enterText(key('pickerSearch'), 'x' * 50);
    await settle(tester);
    expect(find.text('Other: “${'x' * 40}”'), findsOneWidget);

    await tester.enterText(key('pickerSearch'), ' Vernet ');
    await settle(tester);
    expect(find.text('Other: “Vernet”'), findsOneWidget);
    await tapIn(tester, key('brandOther'));
    expect(
      find.descendant(of: key('newPartBrand'), matching: find.text('Vernet')),
      findsOneWidget,
    );

    // Stored as the listed name when it matches one.
    await tapIn(tester, key('newPartBrand'));
    await tester.enterText(key('pickerSearch'), 'mann filter');
    await settle(tester);
    await tapIn(tester, key('brandOther'));
    await tapIn(tester, key('newPartAdd'));
    expect((await parts(tester, app)).single.brand, 'Mann-Filter');
  });

  for (final (name, goBack) in [
    ('the arrow', (WidgetTester t) => tapIn(t, key('operationBack'))),
    ("Android's back", androidBack),
  ]) {
    testWidgets('AC7, R10: $name goes back one step at a time', (tester) async {
      await openForm(tester);
      await tapIn(tester, key('newPartBrand'));
      await goBack(tester);
      expect(key('pickerSearch'), findsNothing);
      expect(key('newPart-thermostat'), findsOneWidget);
      await goBack(tester);
      expect(key('newPart-thermostat'), findsNothing);
      expect(key('job-thermostat'), findsOneWidget);
      expect(key('jobsDone'), findsOneWidget);
      await goBack(tester);
      expect(key('addOp-coolant'), findsOneWidget);
    });
  }

  testWidgets("R10: Android's back closes the sheet from its first step", (
    tester,
  ) async {
    await openForm(tester);
    await tapIn(tester, key('newPartCancel'));
    await tapIn(tester, key('jobsDone'));
    // Opened from a card: the jobs are the first step.
    await tapIn(tester, key('card-coolant'));
    await androidBack(tester);
    expect(find.byType(BottomSheet), findsNothing);
    expect(key('card-coolant'), findsOneWidget);
    await tapIn(tester, key('addOperation'));
    await androidBack(tester);
    expect(find.byType(BottomSheet), findsNothing);
    expect(key('addOperation'), findsOneWidget);
  });

  testWidgets('edge case: a small screen with large text keeps the two '
      'buttons in view', (tester) async {
    await openForm(tester);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    tester.view.physicalSize = const Size(320 * 2.75, 640 * 2.75);
    await settle(tester);
    for (final button in ['newPartAdd', 'newPartCancel']) {
      expect(key(button).hitTestable(), findsOneWidget);
    }
    await tapIn(tester, key('newPartBrand'));
    expect(key('pickerSearch').hitTestable(), findsOneWidget);
  });

  final swipe = find.byType(BottomSheet);
  for (final (name, leave, closes) in [
    ('the arrow', (WidgetTester t) => tapIn(t, key('operationBack')), false),
    ("Android's back", androidBack, false),
    (
      'a fast swipe down',
      (WidgetTester t) async {
        await t.flingFrom(
          t.getTopLeft(swipe) + const Offset(150, 10),
          const Offset(0, 300),
          2000,
        );
        await settle(t);
      },
      true,
    ),
    (
      'a slow drag down',
      (WidgetTester t) async {
        await t.timedDragFrom(
          t.getTopLeft(swipe) + const Offset(150, 10),
          const Offset(0, 600),
          const Duration(seconds: 2),
        );
        await settle(t);
      },
      true,
    ),
    ('a tap outside', dismissSheet, true),
    (
      'unchecking the job',
      (WidgetTester t) => tapIn(t, key('job-thermostat')),
      false,
    ),
    (
      "another job's New reference",
      (WidgetTester t) => tapIn(t, key('partNew-radiator')),
      false,
    ),
  ]) {
    testWidgets('AC8, R11: $name asks before dropping what is typed', (
      tester,
    ) async {
      final app = await openForm(tester);
      await tapIn(tester, key('job-radiator'));
      await tester.enterText(key('partReference'), 'TH 48');
      await settle(tester);
      final top = tester.getTopLeft(swipe);

      await leave(tester);
      expect(find.text('Drop this reference?'), findsOneWidget);
      expect(find.text('What you typed will not be saved.'), findsOneWidget);
      await tapIn(tester, key('partDropKeep'));
      expect(typedReference(tester), 'TH 48');
      expect(key('newPart-thermostat'), findsOneWidget);
      // The sheet is back in its place, not left half way down.
      expect(tester.getTopLeft(swipe), top);

      await leave(tester);
      await tapIn(tester, key('partDropConfirm'));
      expect(key('newPart-thermostat'), findsNothing);
      expect(swipe, closes ? findsNothing : findsOneWidget);
      expect(await parts(tester, app), isEmpty);
    });
  }

  testWidgets('AC9, R12: Cancel never asks; nor does a form as the app '
      'filled it', (tester) async {
    await openForm(
      tester,
      operation: 'tyres',
      job: 'front_tyres',
      seed: (r) => r.savePart(
        const PartReference(
          id: 't1',
          vehicleId: 'v1',
          type: PartType.job(Job.frontTyres),
          brand: 'Michelin',
          model: 'Primacy 4',
          tyreSize: '205/55 R16',
        ),
      ),
    );
    expect(find.text('205/55 R16'), findsWidgets);
    await tapIn(tester, key('operationBack'));
    expect(find.text('Drop this reference?'), findsNothing);
    expect(key('newPart-front_tyres'), findsNothing);

    await tapIn(tester, key('partNew-front_tyres'));
    await tester.enterText(key('partModel'), 'PremiumContact 7');
    await tapIn(tester, key('newPartCancel'));
    expect(find.text('Drop this reference?'), findsNothing);
    expect(key('newPart-front_tyres'), findsNothing);
    expect(key('jobsDone'), findsOneWidget);

    // Untouched: a swipe closes the sheet at once.
    await tapIn(tester, key('partNew-front_tyres'));
    await tester.flingFrom(
      tester.getTopLeft(swipe) + const Offset(150, 10),
      const Offset(0, 300),
      2000,
    );
    await settle(tester);
    expect(find.text('Drop this reference?'), findsNothing);
    expect(swipe, findsNothing);
  });
}
