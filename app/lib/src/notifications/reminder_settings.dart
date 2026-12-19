import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:revizo_core/revizo_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../settings/app_settings.dart';
import 'local_notifications.dart';

/// The reminder settings of this phone (spec 0018, R7, R8): kept in the
/// device preferences, not in backups.
class ReminderSettings {
  const ReminderSettings({
    this.enabled = false,
    this.delays = ReminderDelay.defaults,
  });

  /// The main switch, off at first (R7).
  final bool enabled;

  /// When the roadworthiness test notifications come (R8).
  final Set<ReminderDelay> delays;

  ReminderSettings copyWith({bool? enabled, Set<ReminderDelay>? delays}) =>
      ReminderSettings(
        enabled: enabled ?? this.enabled,
        delays: delays ?? this.delays,
      );
}

final reminderSettingsProvider =
    NotifierProvider<ReminderSettingsController, ReminderSettings>(
      ReminderSettingsController.new,
    );

class ReminderSettingsController extends Notifier<ReminderSettings> {
  static const enabledKey = 'reminders.enabled';
  static const delaysKey = 'reminders.delays';

  /// The cars turned off in v0.4.0, dropped (spec 0018, R11).
  static const legacyMutedKey = 'reminders.mutedVehicles';

  /// Every key, erased by Reset everything.
  static const keys = [enabledKey, delaysKey, legacyMutedKey];

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  ReminderSettings build() {
    final delays = _prefs.getStringList(delaysKey);
    if (_prefs.containsKey(legacyMutedKey)) _prefs.remove(legacyMutedKey);
    return ReminderSettings(
      enabled: _prefs.getBool(enabledKey) ?? false,
      delays: delays == null
          ? ReminderDelay.defaults
          : {for (final key in delays) ?ReminderDelay.fromKey(key)},
    );
  }

  Future<void> _save(ReminderSettings settings) async {
    state = settings;
    await _prefs.setBool(enabledKey, settings.enabled);
    await _prefs.setStringList(delaysKey, [
      for (final delay in ReminderDelay.values)
        if (settings.delays.contains(delay)) delay.key,
    ]);
  }

  /// Turns the main switch on, after asking Android (R7). Refused, it stays
  /// off and the page says why. Returns whether reminders are on.
  Future<bool> turnOn() async {
    final granted = await ref
        .read(localNotificationsProvider)
        .requestPermission();
    ref.read(notificationsBlockedProvider.notifier).set(!granted);
    if (granted) await _save(state.copyWith(enabled: true));
    return granted;
  }

  Future<void> turnOff() => _save(state.copyWith(enabled: false));

  /// Allowed in the phone's settings after a refusal: on (R7).
  Future<void> allowedByPhone() async {
    ref.read(notificationsBlockedProvider.notifier).set(false);
    await _save(state.copyWith(enabled: true));
  }

  /// Removed in the phone's settings: off, with the blocked line (R7).
  Future<void> blockedByPhone() async {
    ref.read(notificationsBlockedProvider.notifier).set(true);
    await _save(state.copyWith(enabled: false));
  }

  Future<void> setDelay(ReminderDelay delay, {required bool on}) => _save(
    state.copyWith(
      delays: on
          ? {...state.delays, delay}
          : ({...state.delays}..remove(delay)),
    ),
  );

  /// Back to a new install's settings (Reset everything).
  Future<void> reset() async {
    for (final key in keys) {
      await _prefs.remove(key);
    }
    ref.read(notificationsBlockedProvider.notifier).set(false);
    state = const ReminderSettings();
  }
}

/// Android refused the permission (R7): the page says so and offers the
/// phone's settings. Not stored: checked again at each start.
final notificationsBlockedProvider =
    NotifierProvider<NotificationsBlocked, bool>(NotificationsBlocked.new);

class NotificationsBlocked extends Notifier<bool> {
  @override
  bool build() => false;

  // A notifier's state is protected: this sets it from the controller.
  // ignore: use_setters_to_change_properties
  void set(bool blocked) => state = blocked;
}
