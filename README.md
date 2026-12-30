<div align="center">

<!-- The banner is composed from the app's screenshots (docs/screenshots/README.md). -->
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/brand/banner-en-dark.png">
  <img src="docs/brand/banner-en-light.png" width="860" alt="Revizo, the maintenance log of your cars: the garage, a car and a part reference">
</picture>

<h1>Revizo</h1>

**The maintenance log of your cars. Offline, no account, no tracking.**

<sub><b>English</b> · <a href="README.fr.md">Français</a></sub>

<p>
  <a href="https://github.com/FlorianRuen/Revizo/releases/latest"><img src="https://img.shields.io/github/v/release/FlorianRuen/Revizo?label=release&color=10535F" alt="Latest release"></a>
  <img src="https://img.shields.io/badge/Android-8.0%2B-10535F?logo=android&logoColor=white" alt="Android 8.0+">
  <a href="https://github.com/FlorianRuen/Revizo/actions/workflows/ci.yml?query=branch%3Amain"><img src="https://github.com/FlorianRuen/Revizo/actions/workflows/ci.yml/badge.svg?branch=main" alt="CI"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0--only-10535F" alt="License: GPL-3.0-only"></a>
  <a href="CONTRIBUTING.md"><img src="https://img.shields.io/badge/PRs-welcome-F2A93B" alt="Pull requests welcome"></a>
</p>

<p>
  <a href="https://github.com/FlorianRuen/Revizo/releases/latest"><img src="https://img.shields.io/badge/Download_the_APK-0D3B44?style=for-the-badge&logo=github&logoColor=white" height="40" alt="Download the APK"></a>
  &nbsp;
  <a href="https://apps.obtainium.imranr.dev/redirect?r=obtainium://add/https://github.com/FlorianRuen/Revizo"><img src="https://img.shields.io/badge/Get_it_on_Obtainium-0D3B44?style=for-the-badge&logo=obtainium&logoColor=white" height="40" alt="Get it on Obtainium"></a>
</p>

</div>

When was the timing belt done? Which oil filter fits? When is the next
roadworthiness test? Revizo keeps the answers on your phone: what was done
on each of your cars, the part numbers that fit them, and what is due next.

> [!NOTE]
> **Revizo is in testing and looks for testers.** Everything below works
> today; screens and wording may still change. [Install it](#install), log
> your car's next maintenance, and [tell us what you think](#give-feedback).

<!-- Screenshots rendered by CI from the app (docs/screenshots/README.md). -->
<table>
  <tr>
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
    <td align="center" valign="top" width="25%">
      <img src="docs/screenshots/en/light/part.png" width="180" alt="A part reference with its Buy button"><br>
      <sub>The right part, and Buy</sub>
    </td>
  </tr>
</table>

<details>
<summary><b>More screens, in the dark theme</b></summary>
<br>

<table>
  <tr>
    <td align="center" valign="top" width="25%">
      <img src="docs/screenshots/en/dark/garage.png" width="180" alt="The garage, with three cars"><br>
      <sub>Your cars, the favourite first</sub>
    </td>
    <td align="center" valign="top" width="25%">
      <img src="docs/screenshots/en/dark/vehicle-parts.png" width="180" alt="A car's part references"><br>
      <sub>The parts that fit</sub>
    </td>
    <td align="center" valign="top" width="25%">
      <img src="docs/screenshots/en/dark/reminders.png" width="180" alt="The reminders settings"><br>
      <sub>Reminders before it is due</sub>
    </td>
    <td align="center" valign="top" width="25%">
      <img src="docs/screenshots/en/dark/car-lookup.png" width="180" alt="HistoVec and L'argus for the car"><br>
      <sub>The car, online</sub>
    </td>
  </tr>
</table>

</details>

## What it does

<table>
<tr>
<td width="50%" valign="top">

### Your cars

- **Several cars**, each known by its plate, the favourite first
- **71 makes** sold in France and Europe since 1990, licence-free cars
  included, and Other for the rest
- **Mileage chart** over 1 year, 3 years or all, and distance per year
- **History by year**, with what was done and what it cost

</td>
<td width="50%" valign="top">

### Maintenance

- **Logged in a few taps**: oil change, brakes, timing, tyres… then what
  was done, checked in a list
- **Parts fitted**, cost, notes, and the garage or done yourself
- The garages you used come first, then the chains (Norauto, Feu Vert,
  Speedy…)
- The car's mileage follows

</td>
</tr>
<tr>
<td width="50%" valign="top">

### Parts

- **References per car**: "Purflux LS 973", and when it was fitted
- **Their own fields** for tyres, oil, bulbs, wiper blades and batteries:
  "Michelin CrossClimate 2 · 205/55 R16 91V"
- **Buy** searches for the reference at Oscaro, Autodoc, Mister Auto,
  Piecesauto24 or Carter-Cash. No affiliation: Revizo earns nothing

</td>
<td width="50%" valign="top">

### What is due

- **Reminders you ask for**, by date or mileage: "By 2 Mar 2027 or
  99,200 km", with a notification 1 week before
- **The roadworthiness test** under the French rule, re-inspections
  included, with reminders 3 months, 1 month and 1 week before
- Planned by your phone: nothing is sent

</td>
</tr>
</table>

In French and English, light and dark. A backup file moves everything to
another phone. The [user guide](docs/USER_GUIDE.md) explains each screen.

## Why Revizo

The paper maintenance book gets lost, the garage's invoices sit in a
drawer, and the reference of the oil filter is never at hand when you need
it. Revizo keeps all of it on your phone, with a few promises:

- **No account, no server.** There is nothing to sign up for.
- **No tracking.** No analytics, no crash reporting, no ads, ever.
- **No subscription.** Revizo is free, and free software: anyone can read
  the code, check what it does and build it.

## Install

Revizo needs Android 8.0 or later.

| From | How |
| --- | --- |
| [GitHub Releases](https://github.com/FlorianRuen/Revizo/releases/latest) | Take `revizo-<version>-arm64-v8a.apk` for almost every recent phone, or `universal` if unsure. Android asks you to allow installing from your browser the first time. |
| [Obtainium](https://github.com/ImranR98/Obtainium) | Add this repository's URL: it installs Revizo and follows the releases. |

Revizo can also update itself: it looks for a new version on GitHub once a
day, only if you say yes when it asks (on its last intro screen, or in
Settings → Updates). It checks the APK's checksum before handing it to
Android's installer.

## Give feedback

Testers are welcome, in French or English. What helps most is to use
Revizo for real, for a maintenance or two, then:

- [say what was unclear or missing](https://github.com/FlorianRuen/Revizo/issues/new?template=feedback.yml);
- [report a bug](https://github.com/FlorianRuen/Revizo/issues/new?template=bug_report.yml):
  a crash, a wrong mileage, a lost entry;
- [ask for a feature](https://github.com/FlorianRuen/Revizo/issues/new?template=feature_request.yml),
  or for a make, a model, a part brand or a shop that is missing.

Issues are public: never post your real plate or VIN.

**If Revizo is useful to you, a star helps other people find it.**

## Privacy

Everything you type stays on your phone, in the app's own storage. Revizo
makes one network call, the update check on GitHub, and only once you
agreed. **Buy** opens a shop's page in your browser; from there, it is the
shop's site, not Revizo. A backup is a file you choose where to put. The
[automatic backup](docs/AUTOMATIC_BACKUP.md), off by default, writes in a
folder you choose; the app that folder belongs to, such as Google Drive, may
send it online.

## Contribute

You do not need to write code to help: a missing make, a translation or a
clear bug report counts. For code, start with the
[good first issues](https://github.com/FlorianRuen/Revizo/issues?q=is%3Aissue+is%3Aopen+label%3A%22good+first+issue%22).
For anything bigger than a small fix, open an issue first.

Revizo is written in Flutter. The rules (plates, mileage, operations,
parts, shop links) are in a pure Dart package with tests, and CI renders
the screenshots above from the app.

```sh
git clone https://github.com/FlorianRuen/Revizo.git
cd Revizo
flutter pub get
cd app && flutter run
```

| To | Read |
| --- | --- |
| set up, run the checks, add a language | [Contributing](CONTRIBUTING.md) |
| see what is planned and what changed | [Roadmap](docs/ROADMAP.md), [changelog](CHANGELOG.md) |
| understand how it works and why | [Feature specs](docs/specs/README.md), [architecture decisions](docs/adr/README.md) |
| report a vulnerability | [Security](SECURITY.md) |

## License

Revizo is free software, released under the
[GNU General Public License v3.0](LICENSE) (`GPL-3.0-only`).
