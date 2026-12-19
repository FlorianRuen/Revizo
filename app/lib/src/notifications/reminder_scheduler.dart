import 'dart:async';
import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:revizo_core/revizo_core.dart';

import '../../l10n/app_localizations.dart';
import '../catalogue/catalogue_visuals.dart';
import '../data/providers.dart';
import '../formatting/formats.dart';
import '../routing/router.dart';
import '../settings/app_settings.dart';
import 'local_notifications.dart';
import 'reminder_settings.dart';

/// The route of a tapped notification, for the router (spec 0017, R10).
final notificationRouteProvider = NotifierProvider<NotificationRoute, String?>(
  NotificationRoute.new,
);

class NotificationRoute extends Notifier<String?> {
  @override
  String? build() => null;

  void open(String route) => state = route;

  void opened() => state = null;
}

/// Schedules the reminders of the next 12 months, again and again (spec
/// 0017, R10, R11; ADR 0011).
final reminderSchedulerProvider = Provider<ReminderScheduler>((ref) {
  final scheduler = ReminderScheduler._(ref);
  ref.listen(reminderSettingsProvider, (previous, next) {
    if (previous?.enabled == true && !next.enabled) {
      scheduler._cancelRequested = true;
    }
    scheduler.refresh();
  });
  // A car, a maintenance or an interval changed.
  ref.listen(garageProvider, (_, _) => scheduler.refresh());
  ref.listen(appSettingsProvider.select((s) => s.locale), (_, _) {
    scheduler.refresh();
  });
  final lifecycle = AppLifecycleListener(onResume: scheduler.refresh);
  ref.onDispose(lifecycle.dispose);
  scheduler.refresh();
  return scheduler;
});

class ReminderScheduler {
  ReminderScheduler._(this._ref);

  /// The time now; tests replace it.
  static DateTime Function() clock = DateTime.now;

  /// The hour of the notifications (R10).
  static const hour = 9;

  final Ref _ref;
  Future<void>? _running;
  var _again = false;
  var _cancelRequested = false;
  Future<void>? _initialized;

  LocalNotifications get _notifications =>
      _ref.read(localNotificationsProvider);

  /// Cancels and schedules again, once the current run is over.
  void refresh() {
    if (_running != null) {
      _again = true;
      return;
    }
    _running = _run()
        .catchError((Object error, StackTrace stack) {
          if (_ref.mounted) {
            FlutterError.reportError(
              FlutterErrorDetails(exception: error, stack: stack),
            );
          }
        })
        .whenComplete(() {
          _running = null;
          if (_again && _ref.mounted) {
            _again = false;
            refresh();
          }
        });
  }

  /// Waits for the run in progress, for tests.
  Future<void> idle() async {
    while (_running != null) {
      await _running;
    }
  }

  Future<void> _run() async {
    final settings = _ref.read(reminderSettingsProvider);
    if (!settings.enabled) {
      if (_cancelRequested) {
        _cancelRequested = false;
        await _initialize();
        await _notifications.cancelScheduled();
      }
      if (_ref.read(notificationsBlockedProvider)) {
        // Perhaps allowed in the phone's settings meanwhile (R7).
        await _initialize();
        if (await _notifications.isPermitted()) {
          await _ref.read(reminderSettingsProvider.notifier).allowedByPhone();
        }
      }
      return;
    }
    await _initialize();
    if (!await _notifications.isPermitted()) {
      // Removed in the phone's settings: off, with the blocked line (R7).
      await _ref.read(reminderSettingsProvider.notifier).blockedByPhone();
      return;
    }
    final garage = _ref.read(garageProvider).value;
    if (garage == null) return;
    final today = _ref.read(clockProvider)();
    final planned = ReminderPlanner.plan(
      vehicles: [
        for (final vehicle in garage.vehicles)
          if (!settings.mutedVehicles.contains(vehicle.id)) vehicle,
      ],
      entries: garage.entries,
      intervals: garage.intervals,
      delays: settings.delays,
      today: today,
    );
    final locale = _locale();
    await initializeDateFormatting(locale.toLanguageTag());
    final l10n = lookupAppLocalizations(locale);
    await _notifications.setChannel(l10n.remindersTitle);
    await _notifications.cancelScheduled();
    final now = clock();
    var id = 0;
    for (final reminder in planned) {
      final at = DateTime(
        reminder.day.year,
        reminder.day.month,
        reminder.day.day,
        hour,
      );
      if (!at.isAfter(now)) continue;
      await _notifications.schedule(
        reminderMessage(id++, reminder, l10n, locale.toLanguageTag()),
        at,
      );
    }
  }

  /// Reset everything: cancels every notification, once a run in progress
  /// is over.
  Future<void> cancelAll() async {
    await _running;
    await _initialize();
    await _notifications.cancelAll();
  }

  /// Prepares the plugin once, and opens the car of the notification that
  /// started the app, if any (R10).
  Future<void> _initialize() => _initialized ??= () async {
    final routes = _ref.read(notificationRouteProvider.notifier);
    await _notifications.initialize(routes.open);
    final launch = await _notifications.launchPayload();
    if (launch != null) routes.open(launch);
  }();

  /// The app's language, or the phone's when it follows it.
  Locale _locale() {
    final chosen = _ref.read(appSettingsProvider).locale;
    if (chosen != null) return chosen;
    for (final locale in PlatformDispatcher.instance.locales) {
      for (final supported in AppLocalizations.supportedLocales) {
        if (supported.languageCode == locale.languageCode) return supported;
      }
    }
    return const Locale('en');
  }
}

/// The texts of a notification (R10).
NotificationMessage reminderMessage(
  int id,
  PlannedReminder reminder,
  AppLocalizations l10n,
  String locale,
) {
  final car = reminder.vehicle.displayName;
  final (String what, String body) = switch (reminder.subject) {
    MaintenanceReminder(:final due) => (
      due.item.label(l10n),
      dueText(l10n, locale, due),
    ),
    RoadworthinessReminder(:final due) => (
      due.reinspection
          ? l10n.notificationReinspection
          : CatalogueItem.roadworthinessTest.label(l10n),
      l10n.dueByDate(formatDateIn(locale, due.date)),
    ),
  };
  return NotificationMessage(
    id: id,
    title: l10n.notificationTitle(car, what),
    body: body,
    payload: Routes.vehicle(reminder.vehicle.id),
  );
}

/// "By 2 Mar 2027 or 99,200 km", or the part that is known (R5).
String dueText(AppLocalizations l10n, String locale, MaintenanceDue due) {
  final date = due.byDate;
  final mileage = due.atMileage;
  if (date != null && mileage != null) {
    return l10n.dueByDateOrKm(
      formatDateIn(locale, date),
      formatMileageIn(locale, mileage),
    );
  }
  if (date != null) return l10n.dueByDate(formatDateIn(locale, date));
  return l10n.dueAtKm(formatMileageIn(locale, mileage!));
}
