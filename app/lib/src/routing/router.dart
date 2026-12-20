import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo_core/revizo_core.dart';

import '../features/garage/garage_screen.dart';
import '../features/intro/intro_screen.dart';
import '../features/maintenance/entry_editor.dart';
import '../features/roadworthiness/test_editor.dart';
import '../features/maintenance/entry_screen.dart';
import '../features/parts/part_editor.dart';
import '../features/parts/part_screen.dart';
import '../features/settings/about_screen.dart';
import '../features/settings/data_screen.dart';
import '../features/settings/reminders_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/vehicles/vehicle_editor.dart';
import '../features/vehicles/vehicle_screen.dart';
import '../data/providers.dart';
import '../settings/app_settings.dart';
import '../settings/favourite.dart';

abstract final class Routes {
  static const intro = '/intro';
  static const welcome = '/welcome';
  static const garage = '/';
  static const newVehicle = '/vehicle/new';
  static const settings = '/settings';
  static const data = '/settings/data';
  static const about = '/settings/about';
  static const reminders = '/settings/reminders';

  static String vehicle(String id) => '/vehicle/$id';
  static String editVehicle(String id) => '/vehicle/$id/edit';
  static String vehicleParts(String id) => '/vehicle/$id/parts';
  static String newEntry(String vehicleId) => '/vehicle/$vehicleId/entry/new';

  /// A new roadworthiness test, or the re-inspection of the failed test
  /// [of] (spec 0019, R3).
  static String newTest(String vehicleId, {String? of}) =>
      '/vehicle/$vehicleId/test/new${of == null ? '' : '?of=$of'}';
  static String test(String id) => '/test/$id';

  /// A new part reference, of [job] when given (spec 0024, R2).
  static String newPart(String vehicleId, {Job? job}) =>
      '/vehicle/$vehicleId/part/new${job == null ? '' : '?job=${job.key}'}';
  static String entry(String id) => '/entry/$id';
  static String editEntry(String id) => '/entry/$id/edit';
  static String part(String id) => '/part/$id';
  static String editPart(String id) => '/part/$id/edit';
}

/// The router. Until the intro was seen on this phone, every location
/// leads to it (spec 0004).
GoRouter buildRouter(WidgetRef ref) {
  final introSeen = ValueNotifier(ref.read(appSettingsProvider).introSeen);
  // Decided at launch, before the intro can change it (spec 0012, R11).
  ref.read(openFavouriteAtLaunchProvider);
  ref.listenManual(
    appSettingsProvider.select((settings) => settings.introSeen),
    (previous, next) => introSeen.value = next,
  );
  return GoRouter(
    initialLocation: Routes.garage,
    refreshListenable: introSeen,
    redirect: (context, state) {
      final atIntro = state.matchedLocation == Routes.intro;
      if (!introSeen.value) return atIntro ? null : Routes.intro;
      if (!atIntro) return null;
      // After the intro, the quick start when there is no car yet.
      final empty = ref.read(garageProvider).value?.vehicles.isEmpty ?? true;
      return empty ? Routes.welcome : Routes.garage;
    },
    routes: [
      GoRoute(
        path: Routes.intro,
        builder: (context, state) => const IntroScreen(),
      ),
      GoRoute(
        path: Routes.welcome,
        builder: (context, state) => const VehicleEditor(welcome: true),
      ),
      GoRoute(
        path: Routes.garage,
        builder: (context, state) => const GarageScreen(),
        routes: [
          GoRoute(
            path: 'settings',
            builder: (context, state) => const SettingsScreen(),
            routes: [
              GoRoute(
                path: 'data',
                builder: (context, state) => const DataScreen(),
              ),
              GoRoute(
                path: 'about',
                builder: (context, state) => const AboutScreen(),
              ),
              GoRoute(
                path: 'reminders',
                builder: (context, state) => const RemindersScreen(),
              ),
            ],
          ),
          GoRoute(
            path: 'vehicle/new',
            builder: (context, state) => const VehicleEditor(),
          ),
          GoRoute(
            path: 'vehicle/:id',
            builder: (context, state) =>
                VehicleScreen(vehicleId: state.pathParameters['id']!),
            routes: [
              GoRoute(
                path: 'edit',
                builder: (context, state) =>
                    VehicleEditor(vehicleId: state.pathParameters['id']),
              ),
              GoRoute(
                path: 'parts',
                builder: (context, state) =>
                    VehiclePartsScreen(vehicleId: state.pathParameters['id']!),
              ),
              GoRoute(
                path: 'entry/new',
                builder: (context, state) =>
                    EntryEditor(vehicleId: state.pathParameters['id']!),
              ),
              GoRoute(
                path: 'test/new',
                builder: (context, state) => TestEditor(
                  vehicleId: state.pathParameters['id']!,
                  reinspectionOf: state.uri.queryParameters['of'],
                ),
              ),
              GoRoute(
                path: 'part/new',
                builder: (context, state) => PartEditor(
                  vehicleId: state.pathParameters['id']!,
                  job: Job.fromKey(state.uri.queryParameters['job'] ?? ''),
                ),
              ),
            ],
          ),
          GoRoute(
            path: 'entry/:id',
            builder: (context, state) =>
                EntryScreen(entryId: state.pathParameters['id']!),
            routes: [
              GoRoute(
                path: 'edit',
                builder: (context, state) =>
                    EntryEditor(entryId: state.pathParameters['id']),
              ),
            ],
          ),
          GoRoute(
            path: 'test/:id',
            builder: (context, state) =>
                TestEditor(testId: state.pathParameters['id']),
          ),
          GoRoute(
            path: 'part/:id',
            builder: (context, state) =>
                PartScreen(partId: state.pathParameters['id']!),
            routes: [
              GoRoute(
                path: 'edit',
                builder: (context, state) =>
                    PartEditor(partId: state.pathParameters['id']),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
