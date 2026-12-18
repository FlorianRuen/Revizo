/// The in-app updater (docs/adr/0004-distribution-and-updates.md), for the
/// rest of the app: import this file only.
///
/// - `currentVersionProvider`: the version to show in About (`dev` in a
///   development build).
/// - `updaterEnabledProvider`: whether this build has the updater; the intro
///   asks its question only then.
/// - `automaticUpdateChecksProvider`: the person's answer (off until they
///   say yes), with `turnOn()`, `notNow()`, `set(on:)` and `reset()`.
/// - `UpdatePrompt`: the startup check and its snack bar, around the
///   router's child.
/// - `UpdateTile`: the Updates row of Settings.
library;

export 'automatic_checks.dart'
    show
        AutomaticUpdateChecks,
        AutomaticUpdateChecksController,
        automaticUpdateChecksProvider;
export 'update_prompt.dart' show UpdatePrompt;
export 'update_tile.dart' show UpdateTile;
export 'updater_build.dart' show currentVersionProvider, updaterEnabledProvider;
