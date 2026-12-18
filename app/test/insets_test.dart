import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo/src/routing/router.dart';
import 'package:revizo_core/revizo_core.dart';

import 'helpers.dart';

/// Issue #46: Android draws its navigation bar over the app
/// (edge-to-edge). A list that sets its own padding must add the system's
/// bottom inset, or its end stays under the bar.
void main() {
  // 48 logical pixels at the test phone's 2.75 pixel ratio.
  const inset = 132.0;

  Future<void> pumpWithInset(WidgetTester tester) async {
    tester.view.padding = const FakeViewPadding(bottom: inset);
    tester.view.viewPadding = const FakeViewPadding(bottom: inset);
    await pumpRevizo(
      tester,
      seed: (r) async {
        await r.saveVehicle(
          Vehicle(
            id: 'v1',
            plate: french('AB-123-CD'),
            mileage: 80000,
            nickname: 'Clio',
            make: 'Renault',
            model: 'Clio',
            fuel: Fuel.diesel,
            firstRegistration: CalendarDate(2019, 3, 15),
            vin: 'VF1RJA00X12345678',
          ),
        );
        await r.saveEntry(oilChange());
        await r.savePart(oilFilter());
      },
    );
  }

  Future<void> go(WidgetTester tester, String location) async {
    GoRouter.of(tester.element(find.byType(Navigator).first)).go(location);
    await settle(tester);
  }

  testWidgets("#46: a car's page scrolls to the VIN, above the bar", (
    tester,
  ) async {
    await pumpWithInset(tester);
    await go(tester, Routes.vehicle('v1'));
    final scrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.byKey(const Key('vin')),
      300,
      scrollable: scrollable,
    );
    final state = tester.state<ScrollableState>(scrollable);
    state.position.jumpTo(state.position.maxScrollExtent);
    await tester.pumpAndSettle();
    final screen =
        tester.view.physicalSize.height / tester.view.devicePixelRatio;
    final bar = inset / tester.view.devicePixelRatio;
    expect(
      tester.getBottomLeft(find.byKey(const Key('vin'))).dy,
      lessThanOrEqualTo(screen - bar),
    );
  });

  for (final (name, location) in [
    ('garage', Routes.garage),
    ("a car's page", Routes.vehicle('v1')),
    ("a car's parts", Routes.vehicleParts('v1')),
    ('a maintenance', Routes.entry('e1')),
    ('a part', Routes.part('p1')),
    ('settings', Routes.settings),
    ('data', Routes.data),
    ('about', Routes.about),
  ]) {
    testWidgets('#46: $name keeps its end above the bar', (tester) async {
      await pumpWithInset(tester);
      await go(tester, location);
      final list = tester.widget<ListView>(find.byType(ListView).first);
      final bar = inset / tester.view.devicePixelRatio;
      expect(
        list.padding?.resolve(TextDirection.ltr).bottom,
        greaterThanOrEqualTo(bar),
        reason: '$name: the list must add the bottom system inset',
      );
    });
  }
}
