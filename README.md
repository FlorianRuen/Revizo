<div align="center">

<!-- The logo is rendered from the app's code (app/test_screenshots/brand_test.dart). -->
<h1>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/brand/wordmark-dark.png">
    <img src="docs/brand/wordmark-light.png" height="64" alt="Revizo">
  </picture>
</h1>

**The maintenance log of your cars. Offline, no account, no tracking.**

<sub><b>English</b> · <a href="README.fr.md">Français</a></sub>

<p>
  <a href="https://github.com/FlorianRuen/Revizo/releases/latest"><img src="https://img.shields.io/github/v/release/FlorianRuen/Revizo?label=release" alt="Latest release"></a>
  <a href="https://github.com/FlorianRuen/Revizo/actions/workflows/ci.yml?query=branch%3Amain"><img src="https://github.com/FlorianRuen/Revizo/actions/workflows/ci.yml/badge.svg?branch=main" alt="CI"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0--only-blue" alt="License: GPL-3.0-only"></a>
</p>

<p><a href="https://github.com/FlorianRuen/Revizo/releases/latest"><b>⬇ Download the latest APK for Android</b></a></p>

</div>

> [!NOTE]
> **Revizo is in testing and looks for testers.** The Android app does
> everything below. Screens and wording may still change between versions.
> [Install it](#install), log your car's next maintenance with it, and
> [tell us what you think](#give-feedback).

<!-- Screenshots rendered by CI from the app (docs/screenshots/README.md). -->
<table>
  <tr>
    <td align="center" valign="top" width="25%">
      <img src="docs/screenshots/en/light/garage.png" width="180" alt="The garage, with three cars"><br>
      <sub>Your cars, the favourite first</sub>
    </td>
    <td align="center" valign="top" width="25%">
      <img src="docs/screenshots/en/light/vehicle.png" width="180" alt="A car's page, with its mileage and roadworthiness test"><br>
      <sub>A car at a glance</sub>
    </td>
    <td align="center" valign="top" width="25%">
      <img src="docs/screenshots/en/light/next-maintenance.png" width="180" alt="The next maintenance of a car"><br>
      <sub>What is due next, and when</sub>
    </td>
    <td align="center" valign="top" width="25%">
      <img src="docs/screenshots/en/light/maintenance.png" width="180" alt="A maintenance"><br>
      <sub>What was done, when, for how much</sub>
    </td>
  </tr>
  <tr>
    <td align="center" valign="top" width="25%">
      <img src="docs/screenshots/en/dark/part.png" width="180" alt="A part reference with its Buy button"><br>
      <sub>The right part, and Buy</sub>
    </td>
    <td align="center" valign="top" width="25%">
      <img src="docs/screenshots/en/dark/reminders.png" width="180" alt="The reminders settings"><br>
      <sub>Reminders before it is due</sub>
    </td>
    <td align="center" valign="top" width="25%">
      <img src="docs/screenshots/en/dark/vehicle-parts.png" width="180" alt="A car's part references"><br>
      <sub>The parts that fit</sub>
    </td>
    <td align="center" valign="top" width="25%">
      <img src="docs/screenshots/en/dark/car-lookup.png" width="180" alt="HistoVec and L'argus for the car"><br>
      <sub>The car, online</sub>
    </td>
  </tr>
</table>
<p align="center"><sub>Light theme above · dark theme below</sub></p>

## What it does

Revizo keeps what was done on each of your cars, and the part numbers that
fit them, so that the next service, sale or repair starts from facts.

- **Several cars**, each known by its plate (French `AA-123-AA` plates are
  checked and written the same way; other plates are free). The make and
  model come from a list of 71 makes sold in France and Europe since 1990,
  licence-free cars included,
  with Other for the rest. Star your favourite: Revizo opens on it.
- **A page per car**: mileage, last maintenance, distance per year, a chart
  of the mileage over 1 year, 3 years or all, and the history by year.
- **Log a maintenance in a few taps**: date, mileage, then one card per
  operation (oil change, brakes, timing, tyres…) with what was done,
  checked in a list (front pads, brake fluid, oil filter…), and the parts
  fitted, picked from the car's references; then cost, garage or done
  yourself, notes. The garages
  you used come first, then the chains (Norauto, Feu Vert, Speedy…). The
  car's mileage follows.
- **Part references** per car: type, brand from a list (or the car's
  original part), reference, notes ("from 03/2019"), and the maintenances
  it was fitted during. Tyres, oil, bulbs, wiper blades and batteries have
  their own fields: "Michelin CrossClimate 2 · 205/55 R16 91V".
- **Buy** opens the search for that reference at Oscaro, Autodoc, Mister
  Auto, Piecesauto24 or Carter-Cash, in your browser. No affiliation:
  Revizo earns nothing and sends the shop only the reference.
- **The roadworthiness test**: each test with its result (passed, or
  failed with a re-inspection within 2 months), and the last day for the
  next one under the French rule, or every 5 years for a collection
  car.
- **Reminders you ask for**: turn on "Remind me of the next one" when
  you log a maintenance and say how often; the car shows when it is next
  due ("By 2 Mar 2027 or 99,200 km"), and a notification comes 1 week
  before. The roadworthiness test can remind you 3 months, 1 month and
  1 week before. Your phone plans them: nothing is sent.
- **A backup file** moves everything to another phone.
- **French and English**, light and dark themes.

## Why Revizo

The paper maintenance book gets lost, the garage's invoices sit in a
drawer, and the reference of the oil filter is never at hand when you need
it. Revizo keeps all of it on your phone, with a few promises:

- **No account, no server.** Your cars are stored on your phone. There is
  nothing to sign up for.
- **No tracking.** No analytics, no crash reporting, no ads. The only
  connection Revizo makes is to look for a new version on GitHub, and only
  if you say yes.
- **No subscription.** Revizo is free, and free software (GPL-3.0): anyone
  can read the code, check what it does and build it.

## Install

Revizo for Android (8.0 or later) is on
[GitHub Releases](https://github.com/FlorianRuen/Revizo/releases/latest):
take `revizo-<version>-arm64-v8a.apk` for almost every recent phone, or the
`universal` APK if unsure. Android asks you to allow installing from your
browser the first time.

Revizo can look for new versions once a day on GitHub, if you say yes
when it asks (on its last intro screen, or in Settings → Updates). It then
downloads the new APK, checks its checksum and hands it to Android's
installer. You can also follow releases with
[Obtainium](https://github.com/ImranR98/Obtainium), using this repository's
URL.

## Give feedback

Testers are welcome, in French or English. What helps most is to use
Revizo for real, with your own cars, for a maintenance or two, then:

- tell what was unclear, missing or not what you expected, with the
  [tester feedback form](https://github.com/FlorianRuen/Revizo/issues/new?template=feedback.yml);
- report what is wrong (a crash, a wrong mileage, a lost entry) with the
  [bug report form](https://github.com/FlorianRuen/Revizo/issues/new?template=bug_report.yml);
- ask for a make, a model, a part brand or a shop that is missing with the
  [feature request form](https://github.com/FlorianRuen/Revizo/issues/new?template=feature_request.yml).

Issues are public: never post your real plate or VIN. If you like Revizo,
a star on the repository helps other people find it.

## Privacy

Everything you type stays on your phone, in the app's own storage. Revizo
has no analytics, no telemetry, no crash reporting and no ads, ever. It
makes one network call, the update check on GitHub, and only once you
agreed. **Buy** opens a shop's page in your browser; from there, it is the
shop's site, not Revizo. A backup is a file you choose where to put.

## Contribute

Revizo is written in Flutter. The rules (plates, mileage, the catalogue of
operations and parts, the shop links) are in a pure Dart package with
tests, every feature starts with a written spec, and the screenshots above
are rendered by CI from the app.

- [Contributing](CONTRIBUTING.md): setup, checks, translations, commits
- [Roadmap](docs/ROADMAP.md) and [changelog](CHANGELOG.md)
- [Feature specs](docs/specs/README.md) and
  [architecture decisions](docs/adr/README.md)
- [User guide](docs/USER_GUIDE.md), [releasing](docs/RELEASING.md),
  [security](SECURITY.md)

## License

Revizo is free software, released under the
[GNU General Public License v3.0](LICENSE) (`GPL-3.0-only`).
