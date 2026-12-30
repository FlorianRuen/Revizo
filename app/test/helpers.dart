import 'dart:typed_data';

import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo/src/app.dart';
import 'package:revizo/src/backup/backup_folder.dart';
import 'package:revizo/src/data/providers.dart';
import 'package:revizo/src/features/settings/data_screen.dart';
import 'package:revizo/src/notifications/local_notifications.dart';
import 'package:revizo/src/links/links.dart';
import 'package:revizo/src/settings/app_settings.dart';
import 'package:revizo_core/revizo_core.dart';
import 'package:revizo_data/revizo_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'backup/fake_folder.dart';

/// What a test app did with the outside world.
class Outside {
  final opened = <Uri>[];
  final notifications = FakeNotifications();

  /// The folder of the automatic backups (spec 0030).
  final folder = FakeBackupFolder();

  /// The time on the phone.
  DateTime now = DateTime(2026, 12, 17, 18, 42);

  /// False: no app can open a link.
  bool canOpen = true;
  Uint8List? saved;
  String? savedName;
  String? savedType;

  /// False: the person cancels the save screen.
  bool saves = true;

  /// True: the save screen fails.
  bool saveFails = false;
  Uint8List? toPick;
}

/// The phone's notifications, recorded (spec 0017).
class FakeNotifications implements LocalNotifications {
  /// What Android answers when asked, and whether it allows them.
  bool grants = true;
  bool permitted = false;
  int asked = 0;
  int settingsOpened = 0;
  String? channel;
  final scheduled = <(NotificationMessage, DateTime)>[];
  void Function(String payload)? onTap;

  @override
  Future<void> initialize(void Function(String payload) onTap) async {
    this.onTap = onTap;
  }

  @override
  Future<String?> launchPayload() async => null;

  @override
  Future<bool> requestPermission() async {
    asked++;
    permitted = grants;
    return grants;
  }

  @override
  Future<bool> isPermitted() async => permitted;

  @override
  Future<void> openSettings() async => settingsOpened++;

  @override
  Future<void> setChannel(String name) async => channel = name;

  @override
  Future<void> schedule(NotificationMessage message, DateTime at) async =>
      scheduled.add((message, at));

  @override
  Future<void> cancelScheduled() async => scheduled.clear();

  @override
  Future<void> cancelAll() async => scheduled.clear();
}

/// The app with an in-memory database, on 17 December 2026. The intro is
/// seen unless [introSeen] is false.
Future<({RevizoDatabase db, GarageRepository repository, Outside outside})>
pumpRevizo(
  WidgetTester tester, {
  bool introSeen = true,

  /// A `null` value leaves the key out.
  Map<String, Object?> prefs = const {},
  Future<void> Function(GarageRepository repository)? seed,

  /// Prepares the phone, before the app starts.
  void Function(Outside outside)? phone,
  List<Override> overrides = const [],
}) async {
  SharedPreferences.setMockInitialValues({
    for (final MapEntry(:key, :value) in {
      if (introSeen) 'intro.seen': true,
      'settings.locale': 'en',
      // No favourite, chosen: tests start on the garage (spec 0012).
      'settings.favouriteVehicle': '',
      ...prefs,
    }.entries)
      key: ?value,
  });
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final db = RevizoDatabase(
    DatabaseConnection(
      NativeDatabase.memory(),
      closeStreamsSynchronously: true,
    ),
  );
  final repository = GarageRepository(db);
  if (seed != null) await tester.runAsync(() => seed(repository));
  final outside = Outside();
  phone?.call(outside);
  final preferences = await SharedPreferences.getInstance();
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        databaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(
          () => CalendarDate.fromDateTime(outside.now),
        ),
        nowProvider.overrideWithValue(() => outside.now),
        backupFolderProvider.overrideWithValue(outside.folder),
        openLinkProvider.overrideWithValue((uri) async {
          if (!outside.canOpen) return false;
          outside.opened.add(uri);
          return true;
        }),
        saveFileProvider.overrideWithValue(({
          required title,
          required fileName,
          required bytes,
          mimeType = 'application/json',
        }) async {
          if (outside.saveFails) throw StateError('No room left');
          if (!outside.saves) return false;
          outside
            ..saved = bytes
            ..savedName = fileName
            ..savedType = mimeType;
          return true;
        }),
        localNotificationsProvider.overrideWithValue(outside.notifications),
        pickFileProvider.overrideWithValue(
          ({required title}) async => outside.toPick,
        ),
        ...overrides,
      ],
      child: const RevizoApp(),
    ),
  );
  addTearDown(() => tester.runAsync(db.close));
  await settle(tester);
  return (db: db, repository: repository, outside: outside);
}

/// Lets drift's streams deliver, then the frames settle.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pumpAndSettle();
  }
}

Plate french(String plate) => Plate.parse(plate, PlateFormat.french).plate!;

Vehicle clio({int mileage = 80000}) => Vehicle(
  id: 'v1',
  plate: french('AB-123-CD'),
  mileage: mileage,
  nickname: 'Clio',
  make: 'Renault',
  model: 'Clio IV',
  version: '1.5 dCi 90',
  fuel: Fuel.diesel,
);

MaintenanceEntry oilChange() => MaintenanceEntry(
  id: 'e1',
  vehicleId: 'v1',
  date: CalendarDate(2026, 3, 2),
  mileage: 84200,
  jobs: [JobDone(Job.engineOil), JobDone(Job.oilFilter)],
  cost: Money(8900, Currency.eur),
  garageName: 'Garage du Centre',
  // Spec 0024: linked when the reference is saved first.
  partIds: const ['p1'],
);

PartReference oilFilter() => const PartReference(
  id: 'p1',
  vehicleId: 'v1',
  type: PartType.job(Job.oilFilter),
  brand: 'Mahle',
  reference: 'OC 90',
);

/// Taps [finder] after scrolling it into view.
Future<void> tapIn(WidgetTester tester, Finder finder) async {
  // A lazy list builds only what is near the screen: scroll to it first.
  // Only a vertical list of the screen in front, not one of the page
  // behind it.
  final scrollable = find
      .byWidgetPredicate(
        (widget) =>
            widget is Scrollable &&
            axisDirectionToAxis(widget.axisDirection) == Axis.vertical,
      )
      .hitTestable();
  if (finder.evaluate().isEmpty && scrollable.evaluate().isNotEmpty) {
    await tester.scrollUntilVisible(finder, 200, scrollable: scrollable.last);
  }
  // Only when it is off screen: ensureVisible brings it to the top, which
  // scrolls a page that the test then reads.
  final rect = tester.getRect(finder);
  // Above the keyboard, when a test shows one.
  final height =
      (tester.view.physicalSize.height - tester.view.viewInsets.bottom) /
      tester.view.devicePixelRatio;
  // Or under something else: the end of a sheet's list, behind its
  // button.
  if (rect.top < 0 ||
      rect.bottom > height ||
      finder.hitTestable().evaluate().isEmpty) {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
  }
  await tester.tap(finder);
  await settle(tester);
}

/// Spec 0026: **Add an operation**, then [operation]'s jobs sheet: checks
/// [jobs] (by key), types [other] under Other, and taps **Done** unless
/// [done] is false.
Future<void> addOperation(
  WidgetTester tester,
  String operation, {
  List<String> jobs = const [],
  String? other,
  bool done = true,
}) async {
  await tapIn(tester, find.byKey(const Key('addOperation')));
  await tapIn(tester, find.byKey(Key('addOp-$operation')));
  await checkJobs(tester, operation, jobs: jobs, other: other, done: done);
}

/// In the jobs sheet of [operation]: checks [jobs], types [other], Done.
Future<void> checkJobs(
  WidgetTester tester,
  String operation, {
  List<String> jobs = const [],
  String? other,
  bool done = true,
}) async {
  for (final job in jobs) {
    await tapIn(tester, find.byKey(Key('job-$job')));
  }
  if (other != null) {
    if (operation != 'other') {
      await tapIn(tester, find.byKey(Key('job-$operation-other')));
    }
    await tester.enterText(find.byKey(Key('otherText-$operation')), other);
    await settle(tester);
  }
  if (done) await tapIn(tester, find.byKey(const Key('jobsDone')));
}

/// Closes the sheet on top without Done: a tap above it.
Future<void> dismissSheet(WidgetTester tester) async {
  await tester.tapAt(const Offset(20, 20));
  await settle(tester);
}

/// Taps **Save** in the maintenance editor's bar.
Future<void> saveEntry(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('saveEntry')));
  await settle(tester);
}
