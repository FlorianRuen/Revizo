/// Consent to automatic update checks (ADR 0004): off by default, asked
/// once in the intro, changed at any time in Settings.
///
/// How to use it:
///
/// - Intro, last slide, only when `ref.watch(updaterEnabledProvider)` is
///   true (see `updater_build.dart`): show `updatesQuestion` with two
///   buttons of the same size, **Not now** calling
///   `ref.read(automaticUpdateChecksProvider.notifier).notNow()` and
///   **Turn on** calling `.turnOn()`; both then leave the intro. Neither
///   checks at once: the first check happens at the next launch.
/// - Settings: `UpdateTile` already holds the switch (it calls [set]).
/// - Reset everything: `await ref.read(automaticUpdateChecksProvider
///   .notifier).reset()`, with the other settings.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../settings/app_settings.dart';
import 'update_check_throttle.dart';

/// Whether Revizo looks for a new version once a day on its own. A device
/// preference: not in the garage, not in backups, erased by Reset
/// everything.
final automaticUpdateChecksProvider =
    NotifierProvider<AutomaticUpdateChecksController, AutomaticUpdateChecks>(
      AutomaticUpdateChecksController.new,
    );

@immutable
class AutomaticUpdateChecks {
  const AutomaticUpdateChecks({this.on = false, this.answered = false});

  /// Automatic checks are on: at most one a day, when the app starts.
  final bool on;

  /// The person said yes or no, in the intro or in Settings: the question is
  /// not asked again on this phone.
  final bool answered;
}

class AutomaticUpdateChecksController extends Notifier<AutomaticUpdateChecks> {
  /// `true` or `false` once answered; absent before, which reads as off.
  static const key = 'updates.automatic';

  /// Every key of the updater, erased by [reset]: the answer and the date
  /// of the last check.
  static const keys = [key, UpdateCheckThrottle.lastCheckKey];

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  AutomaticUpdateChecks build() => switch (_prefs.getBool(key)) {
    final bool answer => AutomaticUpdateChecks(on: answer, answered: true),
    null => const AutomaticUpdateChecks(),
  };

  /// Stores the answer, from the intro or the switch in Settings.
  Future<void> set({required bool on}) async {
    state = AutomaticUpdateChecks(on: on, answered: true);
    await _prefs.setBool(key, on);
  }

  /// **Turn on** in the intro.
  Future<void> turnOn() => set(on: true);

  /// **Not now** in the intro.
  Future<void> notNow() => set(on: false);

  /// Back to a new install: never answered, off (Reset everything).
  Future<void> reset() async {
    for (final key in keys) {
      await _prefs.remove(key);
    }
    state = const AutomaticUpdateChecks();
  }
}
