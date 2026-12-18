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

</div>

> [!NOTE]
> **Revizo is in testing and looks for testers.** The Android app does
> everything below. Screens and wording may still change between versions.
> [Install it](#install), log your car's next maintenance with it, and
> [tell us what you think](#give-feedback).

<!-- Screenshots rendered by CI from the app (docs/screenshots/README.md). -->
<table>
  <tr>
    <td align="center" valign="top" width="20%">
      <img src="docs/screenshots/en/light/garage.png" width="160" alt="The garage, with three cars"><br>
      <sub>Your cars, the favourite first</sub>
    </td>
    <td align="center" valign="top" width="20%">
      <img src="docs/screenshots/en/light/vehicle.png" width="160" alt="A car's page, with its mileage chart"><br>
      <sub>A car: mileage, chart, history</sub>
    </td>
    <td align="center" valign="top" width="20%">
      <img src="docs/screenshots/en/light/maintenance.png" width="160" alt="A maintenance"><br>
      <sub>What was done, when, for how much</sub>
    </td>
    <td align="center" valign="top" width="20%">
      <img src="docs/screenshots/en/light/part.png" width="160" alt="A part reference with its Buy button"><br>
      <sub>The right part, and Buy</sub>
    </td>
    <td align="center" valign="top" width="20%">
      <img src="docs/screenshots/en/dark/vehicle.png" width="160" alt="A car's page in the dark theme">
    </td>
  </tr>
</table>

## What it does

Revizo keeps what was done on each of your cars, and the part numbers that
fit them, so that the next service, sale or repair starts from facts.

- **Several cars**, each known by its plate (French `AA-123-AA` plates are
  checked and written the same way; other plates are free). The make and
  model come from a list of 67 makes sold in France and Europe since 1990,
  with Other for the rest. Star your favourite: Revizo opens on it.
- **A page per car**: mileage, last maintenance, distance per year, a chart
  of the mileage over 1 year, 3 years or all, and the history by year.
- **Log a maintenance in a few taps**: date, mileage, operations from a
  catalogue with icons (oil change, brake pads, timing belt, tyres,
  roadworthiness test…), cost, garage or done yourself, notes. The garages
  you used come first, then the chains (Norauto, Feu Vert, Speedy…). The
  car's mileage follows.
- **Part references** per car: type, brand from a list (or the car's
  original part), reference, notes ("from 03/2019"), and the maintenance
  where it was fitted.
- **Buy** opens the search for that reference at Oscaro, Autodoc, Mister
  Auto, Piecesauto24 or Carter-Cash, in your browser. No affiliation:
  Revizo earns nothing and sends the shop only the reference.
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
