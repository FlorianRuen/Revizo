import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo/src/catalogue/catalogue_visuals.dart';
import 'package:revizo/src/catalogue/drawn_icons.dart';
import 'package:revizo/src/theme/app_theme.dart';
import 'package:revizo_core/revizo_core.dart';

import 'helpers.dart';

/// The paths of a source file of docs/design/icons.
List<String> source(String name) => [
  for (final match in RegExp(
    ' d="([^"]*)"',
  ).allMatches(File('../docs/design/icons/$name.svg').readAsStringSync()))
    match[1]!,
];

String snake(String name) => name.replaceAllMapped(
  RegExp('[A-Z]'),
  (match) => '_${match[0]!.toLowerCase()}',
);

void main() {
  test('spec 0003 AC8: every operation has the drawing of its SVG file', () {
    for (final operation in Operation.values) {
      expect(
        operation.drawing,
        source(snake(operation.name)),
        reason: operation.name,
      );
    }
    expect(roadworthinessDrawing, source('roadworthiness_test'));
  });

  test('spec 0003 R12: each drawing stays inside its 24 px grid', () {
    for (final drawing in [
      for (final operation in Operation.values) operation.drawing,
      roadworthinessDrawing,
    ]) {
      final bounds = readDrawing(drawing).getBounds();
      expect(bounds.isEmpty, isFalse);
      // The stroke adds 1 px on each side.
      expect(bounds.left, greaterThanOrEqualTo(1), reason: '$drawing');
      expect(bounds.top, greaterThanOrEqualTo(1), reason: '$drawing');
      expect(bounds.right, lessThanOrEqualTo(23), reason: '$drawing');
      expect(bounds.bottom, lessThanOrEqualTo(23), reason: '$drawing');
    }
  });

  test('path data: relative, smooth and compact forms', () {
    expect(
      readDrawing(const ['M2 3h4v5H2z']).getBounds(),
      const Rect.fromLTRB(2, 3, 6, 8),
    );
    expect(
      readDrawing(const ['M1 1l.5.5-.5 2']).getBounds(),
      const Rect.fromLTRB(1, 1, 1.5, 3.5),
    );
    final wave = readDrawing(const ['M0 5c1-2 3-2 4 0s3 2 4 0']).getBounds();
    expect(wave.right, 8);
    final circle = readDrawing(const ['M3 12a9 9 0 1 0 18 0a9 9 0 1 0 -18 0'])
        .getBounds();
    expect(circle.top, closeTo(3, 0.1));
    expect(circle.bottom, closeTo(21, 0.1));
    expect(() => readDrawing(const ['M1 1Q2 2 3 3']), throwsFormatException);
  });

  testWidgets('spec 0003 R12: the size and colour of the Material icon', (
    tester,
  ) async {
    for (final theme in [AppTheme.light(), AppTheme.dark()]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: const Row(
            children: [
              OperationIcon(Operation.brakes),
              IconTheme(
                data: IconThemeData(size: 40, color: Color(0xFF123456)),
                child: RoadworthinessIcon(),
              ),
              CatalogueIcon(Operation.tyres, size: 28),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byType(OperationIcon).first),
        const Size.square(24),
      );
      expect(
        tester.getSize(find.byType(RoadworthinessIcon)),
        const Size.square(40),
      );
      expect(
        tester.getSize(
          find.descendant(
            of: find.byType(CatalogueIcon),
            matching: find.byType(OperationIcon),
          ),
        ),
        within(distance: 0.01, from: const Size.square(15.4)),
      );
    }
  });

  testWidgets('spec 0003 R12: a wide place does not stretch the drawing', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: SizedBox(
            width: 90,
            height: 40,
            child: OperationIcon(Operation.brakes),
          ),
        ),
      ),
    );
    expect(
      tester.getSize(
        find.descendant(
          of: find.byType(OperationIcon),
          matching: find.byType(CustomPaint),
        ),
      ),
      const Size.square(24),
    );
  });

  testWidgets('spec 0003 AC8: the grid and the tests show the drawings', (
    tester,
  ) async {
    await pumpRevizo(tester, seed: (r) => r.saveVehicle(clio()));
    await tapIn(tester, find.text('Clio'));
    final empty = find.byKey(const Key('testsEmpty'));
    await tester.scrollUntilVisible(
      empty,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.descendant(of: empty, matching: find.byType(RoadworthinessIcon)),
      findsOneWidget,
    );
    await tapIn(tester, find.byKey(const Key('addMaintenance')));
    await tapIn(tester, find.byKey(const Key('addOperation')));
    for (final operation in [Operation.oilChange, Operation.wipers]) {
      expect(
        find.descendant(
          of: find.byKey(Key('addOp-${operation.key}')),
          matching: find.byType(OperationIcon),
        ),
        findsOneWidget,
      );
    }
  });
}
