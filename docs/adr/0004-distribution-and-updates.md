# 0004. GitHub Releases, and an in-app update check only once the person agreed

- Status: Accepted (agent's decision, to review after testing)
- Date: 2026-12-17

## Context

Revizo is not on a store at first. People install the APK from GitHub
Releases and need a way to learn about new versions. Envelo solved this
with an in-app updater ([Envelo ADR 0006](https://github.com/FlorianRuen/Envelo/blob/main/docs/adr/0006-distribution-and-updates.md))
and then made its check opt-in, off by default
([Envelo ADR 0016](https://github.com/FlorianRuen/Envelo/blob/main/docs/adr/0016-update-check-with-consent.md)),
which is what IzzyOnDroid and F-Droid require and what "no telemetry"
promises.

## Decision

- **Signed APKs on GitHub Releases**, built by the release workflow from a
  `vX.Y.Z` tag: one per ABI and a universal one, with `SHA256SUMS`
  ([RELEASING.md](../RELEASING.md)). Version codes follow Envelo's scheme.
- **The in-app updater of Envelo**, in builds made with
  `REVIZO_UPDATER=true` (release builds):
  1. it asks GitHub's API for the latest release **only** when automatic
     checks are on (at most once a day, at start) or when the person taps
     **Check** in Settings;
  2. it shows the release notes in the app's language;
  3. it downloads the APK for the phone's ABI (or the universal one) and
     checks it against `SHA256SUMS`;
  4. it hands it to the Android installer, which asks for confirmation.
- **Automatic checks are off by default.** The intro asks once (Not now /
  Turn on), Settings changes it at any time. Nothing is sent but the
  request for the latest release.
- This is the **only network call Revizo makes**. A new one needs an ADR.

## Consequences

- People who say no stay on their version unless they check by hand.
- The signing key must never change: see RELEASING.md.
