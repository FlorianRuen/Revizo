import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo_data/revizo_data.dart';

import 'helpers.dart';

// Spec 0022, AC3: the menu entry, the dialog and the save, with a fake
// "save as". Today is 2026-12-17.
void main() {
  Future<void> seed(GarageRepository repository) async {
    await repository.saveVehicle(clio());
    await repository.saveEntry(oilChange());
    await repository.savePart(oilFilter());
  }

  Future<void> openDialog(WidgetTester tester) async {
    await tapIn(tester, find.text('Clio'));
    await tapIn(tester, find.byType(PopupMenuButton<void>));
    // R1: above Delete.
    expect(
      tester.getTopLeft(find.text('Export as PDF')).dy,
      lessThan(tester.getTopLeft(find.text('Delete')).dy),
    );
    await tapIn(tester, find.byKey(const Key('exportPdf')));
    expect(find.text('Export the history as PDF'), findsOneWidget);
  }

  bool costsSwitch(WidgetTester tester) => tester
      .widget<SwitchListTile>(find.byKey(const Key('pdfIncludeCosts')))
      .value;

  testWidgets('R1, R2: Export saves the PDF under the plate and the date', (
    tester,
  ) async {
    final app = await pumpRevizo(tester, seed: seed);
    await openDialog(tester);
    expect(costsSwitch(tester), isFalse);
    await tapIn(tester, find.text('Export'));
    final bytes = app.outside.saved!;
    expect(latin1.decode(bytes.sublist(0, 5)), '%PDF-');
    expect(app.outside.savedName, 'revizo-ab123cd-2026-12-17.pdf');
    expect(app.outside.savedType, 'application/pdf');
    expect(find.text('History exported'), findsOneWidget);
  });

  testWidgets('R1: Include costs is off each time the dialog opens', (
    tester,
  ) async {
    final app = await pumpRevizo(tester, seed: seed);
    await openDialog(tester);
    await tapIn(tester, find.byKey(const Key('pdfIncludeCosts')));
    expect(costsSwitch(tester), isTrue);
    await tapIn(tester, find.text('Export'));
    expect(app.outside.saved, isNotNull);

    await tapIn(tester, find.byType(PopupMenuButton<void>));
    await tapIn(tester, find.byKey(const Key('exportPdf')));
    expect(costsSwitch(tester), isFalse);
  });

  testWidgets('Cancel in the dialog saves nothing', (tester) async {
    final app = await pumpRevizo(tester, seed: seed);
    await openDialog(tester);
    await tapIn(tester, find.text('Cancel'));
    expect(find.text('Export the history as PDF'), findsNothing);
    expect(app.outside.saved, isNull);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('R2: a cancelled save shows no message', (tester) async {
    final app = await pumpRevizo(tester, seed: seed);
    app.outside.saves = false;
    await openDialog(tester);
    await tapIn(tester, find.text('Export'));
    expect(app.outside.saved, isNull);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('R2: a failed save says so', (tester) async {
    final app = await pumpRevizo(tester, seed: seed);
    app.outside.saveFails = true;
    await openDialog(tester);
    await tapIn(tester, find.text('Export'));
    expect(find.text('The PDF could not be saved'), findsOneWidget);
  });
}
