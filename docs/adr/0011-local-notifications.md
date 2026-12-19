# 0011. Local notifications with flutter_local_notifications

- Status: Accepted
- Date: 2026-12-19

## Context

People want a reminder before their car's roadworthiness test and before
a maintenance falls due (#13,
[spec 0017](../specs/0017-reminders.md)). Revizo has no server, no account
and no network call except the opt-in release check
([ADR 0004](0004-distribution-and-updates.md)), and it must not need
Google Play Services. A reminder must come when the app is closed, so the
phone has to schedule it in advance.

Flutter has no notification API of its own. Showing and scheduling
notifications needs a plugin, which is a new dependency. Envelo, the
maintainer's other app, made the same choice in its own ADR 0011 and has
used it since v0.5.0.

## Options

1. **`flutter_local_notifications`** (BSD-3-Clause, a Flutter Favorite,
   released monthly; 23.x in December 2026). It shows and schedules
   notifications with Android's `NotificationManager` and `AlarmManager`,
   uses AndroidX only, and needs neither Play Services nor the network.
   Scheduled dates need `timezone` (BSD-2-Clause) and Java core library
   desugaring in Gradle.
2. **`workmanager`** plus a plugin to show the notification: a periodic
   Dart task in the background checks the dates and notifies. That is two
   dependencies and Dart running in the background. Android decides the
   timing, sometimes hours late, and it costs more battery.
3. **A Kotlin platform channel written in Revizo**: no dependency, but
   Revizo's own Android code for channels, permissions, alarms and
   restarts. That is more to maintain than the plugin.
4. **No notifications**: the dates stay on the car's page only. This
   misses the point, because nobody opens the app to check a date.

## Decision

- **Option 1**: `flutter_local_notifications` and `timezone`, in `app/`
  only. The maintainer asked for notifications in the v0.4.0 brief and
  noted this need for an ADR in #13.
- **Scheduled, not computed in the background.** Revizo schedules again
  each time it starts, comes back to the foreground, or a car, a
  maintenance or a reminder setting changes. It cancels what it scheduled
  and schedules the reminders of the next 12 months, computed by
  `revizo_core`. No Dart code runs in the background.
- **Inexact alarms** (`inexactAllowWhileIdle`): a reminder may come some
  minutes late. Revizo does not ask for `SCHEDULE_EXACT_ALARM` or
  `USE_EXACT_ALARM`.
- **Permissions**:
  - `POST_NOTIFICATIONS` (Android 13 and later), asked when the person
    turns reminders on, never at first launch;
  - `RECEIVE_BOOT_COMPLETED`, so that the plugin restores the schedule
    after a restart or an update.
- **Times** are computed from the local date at 9:00 with `DateTime`, and
  converted to UTC for the plugin. The `timezone` database is not used to
  guess the zone, and no time zone plugin is added. A change of time zone
  or of daylight saving time is caught at the next start, when everything
  is scheduled again.
- **No network, and no data leaves the phone.** Revizo builds the text on
  the phone; nothing is sent to Google or anyone else. `timezone` depends
  on `http` for its own update scripts, not at run time, and Revizo calls
  none of it.
- **Off by default.** Nothing is scheduled until the person turns
  reminders on in Settings.

## Consequences

- Two new dependencies, and Gradle desugaring
  (`com.android.tools:desugar_jdk_libs`, downloaded at build time like
  the rest of Gradle's dependencies).
- The manifest gains the two permissions and the plugin's receivers.
- A reminder can be a few minutes late. It is only as fresh as the last
  time Revizo ran: a maintenance logged today moves the next reminders
  once it is saved, which is always in the app.
- Renovate keeps both dependencies up to date, like the others.
