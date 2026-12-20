// Screenshots of the main screens (spec 0001), compared with the images in
// docs/screenshots/. See docs/screenshots/README.md to update them.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo/src/notifications/local_notifications.dart';
import 'package:revizo/src/app.dart';
import 'package:revizo/src/data/providers.dart';
import 'package:revizo/src/routing/router.dart';
import 'package:revizo/src/settings/app_settings.dart';
import 'package:revizo/src/settings/favourite.dart';
import 'package:revizo/src/updates/update_controller.dart';
import 'package:revizo_data/revizo_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../test/updates/fakes.dart';
import 'demo_garage.dart';

/// A phone close to a Galaxy S26: 1080 × 2400 pixels at 2.625 (R1).
const _physicalSize = Size(1080, 2400);
const _pixelRatio = 2.625;
const _screenKey = ValueKey('screenshot');

typedef Shot = ({
  String name,
  bool withGarage,
  bool intro,
  Future<void> Function(Screen screen)? go,
});

List<Shot> shots() => [
  for (var slide = 1; slide <= 4; slide++)
    (
      name: 'intro-$slide',
      withGarage: false,
      intro: true,
      go: (screen) async {
        for (var i = 1; i < slide; i++) {
          await screen.tester.tap(find.byKey(const Key('introNext')));
          await screen.settle();
        }
      },
    ),
  (
    name: 'onboarding-vehicle',
    withGarage: false,
    intro: false,
    go: (screen) async {
      await screen.go(Routes.welcome);
      final tester = screen.tester;
      await tester.enterText(find.byKey(const Key('plate')), 'AB-123-CD');
      await tester.enterText(find.byKey(const Key('nickname')), 'Clio');
      await tester.enterText(find.byKey(const Key('mileage')), '84200');
      FocusManager.instance.primaryFocus?.unfocus();
      await screen.settle();
      await tester.tap(find.byKey(const Key('make')));
      await screen.settle();
      await tester.enterText(find.byKey(const Key('pickerSearch')), 'ren');
      await screen.settle();
      await tester.tap(find.byKey(const Key('pick-Renault')));
      await screen.settle();
      await tester.tap(find.byKey(const Key('model')));
      await screen.settle();
      await tester.enterText(find.byKey(const Key('pickerSearch')), 'clio');
      await screen.settle();
      await tester.tap(find.byKey(const Key('pick-Clio IV')));
      await screen.settle();
      FocusManager.instance.primaryFocus?.unfocus();
      await screen.settle();
    },
  ),
  (
    name: 'vehicle-model-picker',
    withGarage: false,
    intro: false,
    go: (screen) async {
      await screen.go(Routes.welcome);
      final tester = screen.tester;
      await tester.tap(find.byKey(const Key('make')));
      await screen.settle();
      await tester.enterText(find.byKey(const Key('pickerSearch')), 'ren');
      await screen.settle();
      await tester.tap(find.byKey(const Key('pick-Renault')));
      await screen.settle();
      await tester.tap(find.byKey(const Key('model')));
      await screen.settle();
    },
  ),
  (name: 'garage', withGarage: true, intro: false, go: null),
  (
    name: 'vehicle',
    withGarage: true,
    intro: false,
    go: (screen) => screen.go(Routes.vehicle(clioId)),
  ),
  (
    name: 'vehicle-parts',
    withGarage: true,
    intro: false,
    go: (screen) => screen.go(Routes.vehicleParts(clioId)),
  ),
  (
    // Spec 0026: the filled editor, two operations and their parts.
    name: 'maintenance-editor',
    withGarage: true,
    intro: false,
    go: (screen) async {
      await screen.go(Routes.newEntry(clioId));
      final tester = screen.tester;
      Future<void> tap(String key) async {
        await tester.tap(find.byKey(Key(key)));
        await screen.settle();
      }

      await tap('addOperation');
      await tap('addOp-oil_change');
      await tap('job-engine_oil');
      await tap('job-oil_filter');
      await tap('choosePart-oil_filter');
      await tap('pickPart-$oilFilterPartId');
      await tap('partsDone');
      await tap('jobsDone');
      await tap('addOperation');
      await tap('addOp-brakes');
      await tap('job-front_brake_pads');
      await tap('job-front_brake_discs');
      await tap('choosePart-front_brake_pads');
      await tap('pickPart-demo-part-pads');
      await tap('partsDone');
      await tap('jobsDone');
      await tester.enterText(find.byKey(const Key('entryCost')), '289');
      FocusManager.instance.primaryFocus?.unfocus();
      await screen.settle();
    },
  ),
  (
    // Spec 0026, R3, R4: the jobs sheet, with a part fitted.
    name: 'maintenance-jobs',
    withGarage: true,
    intro: false,
    go: (screen) async {
      await screen.go(Routes.newEntry(clioId));
      final tester = screen.tester;
      Future<void> tap(String key) async {
        await tester.tap(find.byKey(Key(key)));
        await screen.settle();
      }

      await tap('addOperation');
      await tap('addOp-brakes');
      await tap('job-front_brake_pads');
      await tap('job-front_brake_discs');
      await tap('choosePart-front_brake_pads');
      await tap('pickPart-demo-part-pads');
      await tap('partsDone');
    },
  ),
  (
    name: 'maintenance',
    withGarage: true,
    intro: false,
    go: (screen) => screen.go(Routes.entry(oilChangeId)),
  ),
  (
    name: 'part',
    withGarage: true,
    intro: false,
    go: (screen) => screen.go(Routes.part(oilFilterPartId)),
  ),
  (
    name: 'part-brand-picker',
    withGarage: true,
    intro: false,
    go: (screen) async {
      await screen.go(Routes.editPart(oilFilterPartId));
      await screen.tester.tap(find.byKey(const Key('partBrand')));
      await screen.settle();
    },
  ),
  (
    name: 'engine-picker',
    withGarage: true,
    intro: false,
    go: (screen) async {
      await screen.go(Routes.editVehicle(clioId));
      final tester = screen.tester;
      await tester.ensureVisible(find.byKey(const Key('version')));
      await screen.settle();
      await tester.tap(find.byKey(const Key('version')));
      await screen.settle();
    },
  ),
  (
    name: 'garage-picker',
    withGarage: true,
    intro: false,
    go: (screen) async {
      await screen.go(Routes.editEntry(oilChangeId));
      final tester = screen.tester;
      await tester.ensureVisible(find.byKey(const Key('entryGarage')));
      await screen.settle();
      await tester.tap(find.byKey(const Key('entryGarage')));
      await screen.settle();
    },
  ),
  (
    name: 'car-lookup',
    withGarage: true,
    intro: false,
    go: (screen) async {
      await screen.go(Routes.vehicle(clioId));
      final tester = screen.tester;
      await tester.scrollUntilVisible(
        find.byKey(const Key('lookupOnline')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await screen.settle();
      await tester.tap(find.byKey(const Key('lookupOnline')));
      await screen.settle();
    },
  ),
  (
    name: 'settings',
    withGarage: true,
    intro: false,
    go: (screen) => screen.go(Routes.settings),
  ),
  (
    name: 'next-maintenance',
    withGarage: true,
    intro: false,
    go: (screen) async {
      await screen.go(Routes.vehicle(clioId));
      final tester = screen.tester;
      // The card's first line, then the whole card in view.
      await tester.scrollUntilVisible(
        find.byKey(const Key('due-$oilChangeId-0')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await Scrollable.ensureVisible(
        tester.element(find.byKey(const Key('due-$oilChangeId-0'))),
        alignment: 0.3,
      );
      await screen.settle();
    },
  ),
  (
    name: 'roadworthiness-tests',
    withGarage: true,
    intro: false,
    go: (screen) async {
      await screen.go(Routes.vehicle(clioId));
      final tester = screen.tester;
      // Spec 0019: the section, with the failed test and its re-inspection.
      await tester.scrollUntilVisible(
        find.byKey(const Key('testsLog')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await Scrollable.ensureVisible(
        tester.element(find.byKey(const Key('test-demo-ct-2025'))),
        alignment: 0.2,
      );
      await screen.settle();
    },
  ),
  (
    name: 'costs',
    withGarage: true,
    intro: false,
    go: (screen) async {
      await screen.go(Routes.vehicle(clioId));
      final tester = screen.tester;
      // Spec 0021: the costs, per year, with the note.
      await tester.scrollUntilVisible(
        find.byKey(const Key('costsNote')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await Scrollable.ensureVisible(
        tester.element(find.byKey(const Key('costsSection'))),
        alignment: 0.2,
      );
      await screen.settle();
    },
  ),
  (
    name: 'roadworthiness-editor',
    withGarage: true,
    intro: false,
    go: (screen) => screen.go(Routes.test('demo-ct-2025')),
  ),
  (
    name: 'reminders',
    withGarage: true,
    intro: false,
    go: (screen) => screen.go(Routes.reminders),
  ),
  (
    name: 'data-backup',
    withGarage: true,
    intro: false,
    go: (screen) => screen.go(Routes.data),
  ),
  (
    name: 'about',
    withGarage: true,
    intro: false,
    go: (screen) => screen.go(Routes.about),
  ),
];

class Screen {
  Screen(this.tester);

  final WidgetTester tester;

  Future<void> settle() async {
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pumpAndSettle();
    }
  }

  Future<void> go(String location) async {
    GoRouter.of(tester.element(find.byType(Navigator).first)).go(location);
    await settle();
  }

  /// The whole screen in physical pixels.
  Future<ui.Image> capture() async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(_screenKey),
    );
    final image = await tester.runAsync<ui.Image>(
      () => boundary.toImage(pixelRatio: _pixelRatio),
    );
    addTearDown(image!.dispose);
    return image;
  }
}

Future<Screen> pumpRevizoScreen(
  WidgetTester tester,
  String language,
  Brightness brightness, {
  required bool withGarage,
  required bool intro,
}) async {
  tester.view
    ..physicalSize = _physicalSize
    ..devicePixelRatio = _pixelRatio;
  final phone = Locale(language, language == 'fr' ? 'FR' : 'GB');
  tester.platformDispatcher
    ..platformBrightnessTestValue = brightness
    ..localeTestValue = phone
    ..localesTestValue = [phone];
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  debugDisableShadows = false;
  addTearDown(() => debugDisableShadows = true);

  // A test outside test/, which the analyzer does not know.
  // ignore: invalid_use_of_visible_for_testing_member
  SharedPreferences.setMockInitialValues({
    'settings.locale': language,
    'intro.seen': !intro,
    // The Clio is the favourite: its star shows (spec 0012).
    if (withGarage) 'settings.favouriteVehicle': clioId,
    // Reminders on, as most people will have them (spec 0017).
    if (withGarage) 'reminders.enabled': true,
  });
  final preferences = await SharedPreferences.getInstance();
  final database = RevizoDatabase(
    DatabaseConnection(
      NativeDatabase.memory(),
      closeStreamsSynchronously: true,
    ),
  );
  if (withGarage) {
    await tester.runAsync(() => createDemoGarage(GarageRepository(database)));
  }
  addTearDown(() => tester.runAsync(database.close));
  final updates = Directory.systemTemp.createTempSync('revizo_updates');
  addTearDown(() => updates.deleteSync(recursive: true));

  await tester.pumpWidget(
    RepaintBoundary(
      key: _screenKey,
      child: ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          databaseProvider.overrideWithValue(database),
          clockProvider.overrideWithValue(() => demoToday),
          // Each screen is reached directly, not through the launch.
          openFavouriteAtLaunchProvider.overrideWith(_StayOnGarage.new),
          // Settings shows the update check, without any network access;
          // slide 4 asks the update question.
          updaterEnabledProvider.overrideWithValue(true),
          currentVersionProvider.overrideWithValue('0.1.0'),
          updateHttpClientProvider.overrideWithValue(
            fakeGithub(releaseJson('0.1.0')),
          ),
          updatePlatformProvider.overrideWithValue(
            FakeUpdatePlatform(directory: updates),
          ),
          updateClockProvider.overrideWithValue(
            () => DateTime(2026, 12, 12, 9),
          ),
          localNotificationsProvider.overrideWithValue(
            const _AllowedNotifications(),
          ),
        ],
        child: const RevizoApp(),
      ),
    ),
  );
  final screen = Screen(tester);
  await screen.settle();
  return screen;
}

void main() {
  for (final language in ['en', 'fr']) {
    for (final brightness in Brightness.values) {
      group('$language ${brightness.name}', () {
        for (final shot in shots()) {
          testWidgets(shot.name, (tester) async {
            final screen = await pumpRevizoScreen(
              tester,
              language,
              brightness,
              withGarage: shot.withGarage,
              intro: shot.intro,
            );
            await shot.go?.call(screen);
            await expectLater(
              await screen.capture(),
              matchesGoldenFile(
                '../../docs/screenshots/$language/${brightness.name}/'
                '${shot.name}.png',
              ),
            );
          });
        }
      });
    }
  }
}

/// The favourite car is not opened at launch in screenshots: each scene
/// goes to its own screen.
class _StayOnGarage extends OpenFavouriteAtLaunch {
  @override
  bool build() => false;
}

/// The phone's notifications, allowed, scheduling nothing (spec 0017).
class _AllowedNotifications extends NoLocalNotifications {
  const _AllowedNotifications();

  @override
  Future<bool> isPermitted() async => true;
}
