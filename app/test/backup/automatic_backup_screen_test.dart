// Spec 0030 on the screens: Data and backup, the garage, About.
import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo/src/app.dart';
import 'package:revizo/src/backup/automatic_backup.dart';
import 'package:revizo/src/features/garage/garage_screen.dart';
import 'package:revizo/src/routing/router.dart';
import 'package:revizo_data/revizo_data.dart';

import '../helpers.dart';
import 'fake_folder.dart';

Future<void> addClio(GarageRepository repository) =>
    repository.saveVehicle(clio());

Future<void> openData(WidgetTester tester) async {
  tester.element(find.byType(GarageScreen)).push<void>(Routes.data).ignore();
  await settle(tester);
}

/// **Choose a folder** or **Change the folder**, then **Continue**.
Future<void> choose(WidgetTester tester) async {
  await tapIn(tester, find.byKey(const Key('autoBackupChoose')));
  await tapIn(tester, find.byKey(const Key('autoBackupContinue')));
}

/// Leaves the app, then comes back.
Future<void> leaveAndReturn(WidgetTester tester) async {
  for (final state in [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(state);
  }
  // No frame is drawn while the app is hidden: nothing to settle.
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
  }
  for (final state in [
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    tester.binding.handleAppLifecycleStateChanged(state);
  }
  await settle(tester);
}

void main() {
  testWidgets('AC9: the text before the picker, its guide, then the folder', (
    tester,
  ) async {
    final app = await pumpRevizo(tester, seed: addClio);
    app.outside.folder.toChoose = FakeBackupFolder.drive;
    await openData(tester);
    expect(find.text('Automatic backup'), findsOneWidget);
    expect(
      find.textContaining('A folder that stays on this phone'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('autoBackupTurnOff')), findsNothing);

    await tapIn(tester, find.byKey(const Key('autoBackupChoose')));
    expect(find.text('Where to save?'), findsOneWidget);
    expect(find.textContaining('open the ☰ menu'), findsOneWidget);
    expect(app.outside.folder.chosen, 0);
    await tapIn(tester, find.byKey(const Key('autoBackupHow')));
    expect(
      app.outside.opened.single.toString(),
      'https://github.com/FlorianRuen/Revizo/blob/main/docs/AUTOMATIC_BACKUP.md',
    );
    await tapIn(tester, find.byKey(const Key('autoBackupContinue')));
    expect(app.outside.folder.chosen, 1);
    expect(find.text('Automatic backup is on'), findsOneWidget);
    expect(find.text('Folder: Revizo'), findsOneWidget);
    expect(find.text('In Google Drive'), findsOneWidget);
    expect(find.text('Last backup: December 17, 2026, 18:42'), findsOneWidget);
    expect(find.text('The last 5 days'), findsOneWidget);
    expect(find.textContaining('On this phone only'), findsNothing);
  });

  testWidgets('AC9: a folder of the phone is a warning', (tester) async {
    final app = await pumpRevizo(tester, seed: addClio);
    app.outside.folder.toChoose = FakeBackupFolder.phone;
    await openData(tester);
    await choose(tester);
    expect(
      find.text(
        'On this phone only: you lose the files if you lose the phone.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('External Storage'), findsNothing);
  });

  testWidgets('AC9, AC10: in French, the French guide', (tester) async {
    final app = await pumpRevizo(
      tester,
      seed: addClio,
      prefs: {'settings.locale': 'fr'},
    );
    app.outside.folder.toChoose = FakeBackupFolder.drive;
    await openData(tester);
    await tapIn(tester, find.byKey(const Key('autoBackupChoose')));
    await tapIn(tester, find.byKey(const Key('autoBackupHow')));
    expect(
      app.outside.opened.single.path,
      endsWith('/docs/AUTOMATIC_BACKUP.fr.md'),
    );
    await tapIn(tester, find.byKey(const Key('autoBackupContinue')));
    expect(
      find.text('Dernière sauvegarde : 17 décembre 2026 à 18:42'),
      findsOneWidget,
    );
  });

  testWidgets('AC2: a folder that refuses says so and leaves it off', (
    tester,
  ) async {
    final app = await pumpRevizo(tester, seed: addClio);
    app.outside.folder
      ..toChoose = FakeBackupFolder.drive
      ..refuses = 9;
    await openData(tester);
    await choose(tester);
    expect(
      find.text('Revizo cannot write to this folder. Choose another one.'),
      findsOneWidget,
    );
    expect(find.text('Choose a folder'), findsOneWidget);
  });

  testWidgets('AC2: closing the text or the picker changes nothing', (
    tester,
  ) async {
    final app = await pumpRevizo(tester, seed: addClio);
    await openData(tester);
    await tapIn(tester, find.byKey(const Key('autoBackupChoose')));
    await dismissSheet(tester);
    expect(find.text('Where to save?'), findsNothing);
    await choose(tester);
    expect(find.byType(SnackBar), findsNothing);
    expect(find.text('Choose a folder'), findsOneWidget);
    expect(app.outside.folder.folders, isEmpty);
  });

  testWidgets('AC3, AC6: leaving the app; not confirmed, late, then gone', (
    tester,
  ) async {
    final app = await pumpRevizo(tester, seed: addClio);
    final folder = app.outside.folder..toChoose = FakeBackupFolder.drive;
    await openData(tester);
    await choose(tester);
    Future<void> drive(int mileage) => tester.runAsync(
      () => app.repository.saveVehicle(clio(mileage: mileage)),
    );

    await drive(85000);
    app.outside.now = DateTime(2026, 12, 18, 9);
    await leaveAndReturn(tester);
    expect(folder.created, 2);
    expect(find.text('Last backup: December 18, 2026, 09:00'), findsOneWidget);
    await leaveAndReturn(tester);
    expect(folder.created, 2, reason: 'nothing changed');

    const pending = 'Last backup not confirmed yet. Revizo will try again.';
    folder.access.clear();
    await drive(86000);
    app.outside.now = DateTime(2026, 12, 20, 9);
    await leaveAndReturn(tester);
    expect(find.text(pending), findsOneWidget);
    expect(find.text('Last backup: December 18, 2026, 09:00'), findsOneWidget);

    // 7 days after the change: an error, in the garage too.
    app.outside.now = DateTime(2026, 12, 27, 9);
    await leaveAndReturn(tester);
    final error = Theme.of(tester.element(find.byKey(const Key('restore'))))
        .colorScheme
        .error;
    expect(find.text(pending), findsNothing);
    for (final text in [
      'No backup since December 18, 2026',
      'Revizo cannot write to the folder.',
    ]) {
      expect(tester.widget<Text>(find.text(text)).style?.color, error);
    }
    await tester.pageBack();
    await settle(tester);
    expect(find.text('No backup since December 18, 2026'), findsOneWidget);
    expect(find.text('Clio'), findsOneWidget);
    await tapIn(tester, find.byKey(const Key('backupLate')));
    expect(find.text('Automatic backup'), findsOneWidget);

    folder.access.add(FakeBackupFolder.drive.uri);
    await leaveAndReturn(tester);
    expect(find.textContaining('No backup since'), findsNothing);
    expect(find.text('Last backup: December 27, 2026, 09:00'), findsOneWidget);
    await tester.pageBack();
    await settle(tester);
    expect(find.byKey(const Key('backupLate')), findsNothing);
  });

  testWidgets('R11: an app that never answers: not confirmed after a while', (
    tester,
  ) async {
    final app = await pumpRevizo(tester, seed: addClio);
    final folder = app.outside.folder..toChoose = FakeBackupFolder.drive;
    await openData(tester);
    await choose(tester);
    await tester.runAsync(
      () => app.repository.saveVehicle(clio(mileage: 85000)),
    );
    folder.beforeWrite = () => Completer<void>().future;
    await leaveAndReturn(tester);
    expect(find.textContaining('not confirmed'), findsNothing);
    var waiting = false;
    final container = ProviderScope.containerOf(
      tester.element(find.byType(RevizoApp)),
    );
    container.listen(automaticBackupProvider, (_, backup) {
      waiting = waiting || backup.waitingSince != null;
    });
    // Coming back asked for another one: it runs next, and works.
    folder.beforeWrite = null;
    await tester.pump(const Duration(minutes: 2));
    await settle(tester);
    expect(waiting, isTrue);
    expect(find.textContaining('not confirmed'), findsNothing);
  });

  testWidgets('R5: a backup that could not be made is tried when it opens', (
    tester,
  ) async {
    final app = await pumpRevizo(
      tester,
      seed: addClio,
      prefs: {
        AutomaticBackupController.folderKey: jsonEncode({
          'uri': FakeBackupFolder.drive.uri,
          'waitingSince': '2026-12-16',
        }),
      },
      phone: (outside) => outside.folder
        ..code = '7f3a'
        ..access.add(FakeBackupFolder.drive.uri)
        ..folders[FakeBackupFolder.drive.uri] = {},
    );
    expect(app.outside.folder.names(), [
      'revizo-auto-2026-12-17-1842-7f3a.json',
    ]);
  });

  testWidgets('R10: Backups kept', (tester) async {
    final app = await pumpRevizo(tester, seed: addClio);
    app.outside.folder.toChoose = FakeBackupFolder.drive;
    await openData(tester);
    await choose(tester);
    await tapIn(tester, find.byKey(const Key('autoBackupKept')));
    await tapIn(tester, find.byKey(const Key('kept-only_latest')));
    expect(find.text('Only the latest'), findsOneWidget);
    expect(find.text('The last 5 days'), findsNothing);
  });

  testWidgets('AC7: Turn off, and Reset everything', (tester) async {
    final app = await pumpRevizo(tester, seed: addClio);
    final folder = app.outside.folder..toChoose = FakeBackupFolder.drive;
    await openData(tester);
    await choose(tester);
    final files = folder.names();
    await tapIn(tester, find.byKey(const Key('autoBackupTurnOff')));
    expect(
      find.text('Automatic backup is off. The files stay in the folder.'),
      findsOneWidget,
    );
    expect(find.text('Choose a folder'), findsOneWidget);
    expect(folder.access, isEmpty);
    expect(folder.names(), files);

    app.outside.now = DateTime(2026, 12, 17, 21, 10);
    await choose(tester);
    expect(folder.access, isNotEmpty);
    // The message above the bottom of the page goes.
    await tester.pump(const Duration(seconds: 5));
    await settle(tester);
    await tapIn(tester, find.byKey(const Key('reset')));
    await tapIn(tester, find.text('Delete everything'));
    expect(folder.access, isEmpty);
    expect(folder.code, isNull);
    expect(folder.names(), hasLength(1));
    final container = ProviderScope.containerOf(
      tester.element(find.byType(RevizoApp)),
    );
    expect(container.read(automaticBackupProvider).on, isFalse);
  });

  testWidgets('R13: Restore keeps the folder', (tester) async {
    final app = await pumpRevizo(tester, seed: addClio);
    final folder = app.outside.folder..toChoose = FakeBackupFolder.drive;
    await openData(tester);
    await choose(tester);
    final backup = folder.content(folder.names().single);
    await tester.runAsync(
      () => app.repository.saveVehicle(clio(mileage: 90000)),
    );
    app.outside.toPick = backup;
    await tapIn(tester, find.byKey(const Key('restore')));
    await tapIn(tester, find.text('Replace'));
    final garage = await tester.runAsync(app.repository.loadGarage);
    expect(garage!.vehicles.single.mileage, 80000);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(RevizoApp)),
    );
    expect(
      container.read(automaticBackupProvider).folder,
      FakeBackupFolder.drive,
    );
  });

  testWidgets('R15: About says where the files go', (tester) async {
    await pumpRevizo(tester);
    tester.element(find.byType(GarageScreen)).push<void>(Routes.about).ignore();
    await settle(tester);
    expect(
      find.textContaining('in the backup folder if you choose one'),
      findsOneWidget,
    );
  });

  for (final language in ['en', 'fr']) {
    testWidgets('text at 200 % on a narrow phone, in $language', (
      tester,
    ) async {
      final app = await pumpRevizo(
        tester,
        seed: addClio,
        prefs: {'settings.locale': language},
      );
      app.outside.folder.toChoose = FakeBackupFolder.phone;
      tester.view.physicalSize = const Size(990, 2400); // 360 dp
      await openData(tester);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await settle(tester);
      await choose(tester);
      app.outside.folder.access.clear();
      await tester.runAsync(
        () => app.repository.saveVehicle(clio(mileage: 85000)),
      );
      await leaveAndReturn(tester);
      app.outside.now = DateTime(2026, 12, 27);
      await leaveAndReturn(tester);
      // An overflow would fail the test.
      expect(find.byIcon(Icons.sync_problem), findsOneWidget);
      final change = tester.getRect(find.byKey(const Key('autoBackupChoose')));
      final off = tester.getRect(find.byKey(const Key('autoBackupTurnOff')));
      expect(off.top, greaterThanOrEqualTo(change.bottom));
    });
  }
}
