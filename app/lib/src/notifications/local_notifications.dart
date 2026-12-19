import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// A notification ready for the phone: its texts, already in the app's
/// language, and the route tapping it opens (spec 0017, R10).
@immutable
class NotificationMessage {
  const NotificationMessage({
    required this.id,
    required this.title,
    required this.body,
    required this.payload,
  });

  final int id;
  final String title;
  final String body;

  /// The route tapping it opens: the car's page.
  final String payload;

  @override
  String toString() => 'NotificationMessage($id, $title, $body, $payload)';
}

/// The phone's notifications, behind an interface so that tests replace
/// the plugin (ADR 0011).
abstract interface class LocalNotifications {
  /// Prepares the notifications; [onTap] gets the payload of a notification
  /// tapped while Revizo runs. Safe to call more than once.
  Future<void> initialize(void Function(String payload) onTap);

  /// The payload of the notification that started Revizo, if one did.
  Future<String?> launchPayload();

  /// Asks Android for the permission (Android 13 and later). True when it is
  /// granted.
  Future<bool> requestPermission();

  /// Whether Revizo may show notifications.
  Future<bool> isPermitted();

  /// Opens the phone's notification settings for Revizo, where a refused
  /// permission can be allowed (spec 0017, R7).
  Future<void> openSettings();

  /// Creates the reminders' channel, or renames it, with [name].
  Future<void> setChannel(String name);

  /// Schedules [message] at [at], a local time.
  Future<void> schedule(NotificationMessage message, DateTime at);

  /// Cancels every scheduled notification; those already shown stay.
  Future<void> cancelScheduled();

  /// Cancels every notification, scheduled or shown: Reset everything.
  Future<void> cancelAll();
}

/// The phone's notifications: the plugin on Android, nothing elsewhere.
final localNotificationsProvider = Provider<LocalNotifications>(
  (ref) => defaultTargetPlatform == TargetPlatform.android
      ? PluginLocalNotifications()
      : const NoLocalNotifications(),
);

/// Android's notifications, with `flutter_local_notifications` (ADR 0011).
class PluginLocalNotifications implements LocalNotifications {
  /// Revizo's own Android code, in `MainActivity.kt`.
  static const _settingsChannel = MethodChannel(
    'io.github.florianruen.revizo/notification_settings',
  );
  static const channelId = 'reminders';

  final _plugin = FlutterLocalNotificationsPlugin();
  var _name = channelId;
  Future<void>? _initialized;

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  @override
  Future<void> initialize(void Function(String payload) onTap) =>
      _initialized ??= () async {
        tz_data.initializeTimeZones();
        await _plugin.initialize(
          settings: const InitializationSettings(
            // The launcher icon's monochrome layer.
            android: AndroidInitializationSettings(
              '@mipmap/ic_launcher_monochrome',
            ),
          ),
          onDidReceiveNotificationResponse: (response) {
            final payload = response.payload;
            if (payload != null) onTap(payload);
          },
        );
      }();

  @override
  Future<String?> launchPayload() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details == null || !details.didNotificationLaunchApp) return null;
    return details.notificationResponse?.payload;
  }

  @override
  Future<bool> requestPermission() async =>
      await _android?.requestNotificationsPermission() ?? false;

  @override
  Future<bool> isPermitted() async =>
      await _android?.areNotificationsEnabled() ?? false;

  @override
  Future<void> openSettings() => _settingsChannel.invokeMethod<void>('open');

  @override
  Future<void> setChannel(String name) async {
    _name = name;
    await _android?.createNotificationChannel(
      AndroidNotificationChannel(channelId, name),
    );
  }

  @override
  Future<void> schedule(NotificationMessage message, DateTime at) =>
      _plugin.zonedSchedule(
        id: message.id,
        // The local time, as UTC: no time zone database is consulted
        // (ADR 0011). A change of zone is caught at the next start.
        scheduledDate: tz.TZDateTime.from(at.toUtc(), tz.UTC),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            channelId,
            _name,
            // On a locked phone that hides sensitive content, only
            // "Revizo" shows.
            visibility: NotificationVisibility.private,
            styleInformation: BigTextStyleInformation(message.body),
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: message.title,
        body: message.body,
        payload: message.payload,
      );

  @override
  Future<void> cancelScheduled() => _plugin.cancelAllPendingNotifications();

  @override
  Future<void> cancelAll() => _plugin.cancelAll();
}

/// No notifications: platforms Revizo does not notify on. Turning them on
/// is refused.
class NoLocalNotifications implements LocalNotifications {
  const NoLocalNotifications();

  @override
  Future<void> initialize(void Function(String payload) onTap) async {}

  @override
  Future<String?> launchPayload() async => null;

  @override
  Future<bool> requestPermission() async => false;

  @override
  Future<bool> isPermitted() async => false;

  @override
  Future<void> openSettings() async {}

  @override
  Future<void> setChannel(String name) async {}

  @override
  Future<void> schedule(NotificationMessage message, DateTime at) async {}

  @override
  Future<void> cancelScheduled() async {}

  @override
  Future<void> cancelAll() async {}
}
