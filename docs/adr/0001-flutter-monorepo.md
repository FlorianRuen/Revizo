# 0001. Flutter, Android first, pub workspace

- Status: Accepted (agent's decision, to review after testing)
- Date: 2026-12-17

## Context

Revizo is a maintenance log for people's cars: which operation was done,
when, at what mileage, and which part references fit each car. It is
maintained by volunteers, on the model of
[Envelo](https://github.com/FlorianRuen/Envelo), whose tooling, workflow
and release process the maintainer wants to reuse. People need it on
their phone, in the garage, offline.

## Options

1. **Flutter, as Envelo.** One codebase for Android now and other
   platforms later; the same workspace layout, CI, release workflow,
   updater and documentation can be reused as they are.
2. **Kotlin and Jetpack Compose.** Native, but Android only, and none of
   Envelo's tooling carries over.

## Decision

- **Flutter**, Android first. iOS, desktop and the web are later
  possibilities (issues), not built in v0.1.0.
- **Pub workspace**, one dependency resolution:
  - `packages/revizo_core`: the domain in pure Dart (plates, vehicles,
    maintenance, the catalogue of operations and parts, shops). No Flutter,
    no storage, no clock. Every rule lives here and is unit-tested.
  - `packages/revizo_data`: SQLite storage with drift, tested migrations,
    JSON backups.
  - `tool/`: scripts run by the workflows (release notes).
  - `app/`: the Flutter application.
- **Riverpod** for state, **go_router** for navigation, **gen-l10n** with
  ARB files for translations (English and French).
- Device preferences (theme, language, preferred shop, update checks) are
  stored with `shared_preferences`, outside the database.
- `applicationId`: `io.github.florianruen.revizo`.

## Consequences

- Contributors need only Dart; rules are tested in milliseconds without an
  emulator.
- Envelo's improvements to its tooling (release workflow, updater,
  screenshots) can be brought over file by file.
- Building for iOS would need a Mac and an Apple developer account.
