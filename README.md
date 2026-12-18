# Revizo

**[Français](README.fr.md)** · English

Revizo is a maintenance log and part-reference book for your cars. Note
what was done, when and at what mileage, keep the part numbers that fit
each car, and open a shop's search for a part in one tap.

- **Free and open source** ([GPL-3.0-only](LICENSE)). No account, no ads,
  no tracking, no analytics.
- **Offline**: everything stays on your phone. A backup file moves it to
  another one.
- **Several cars**, each known by its plate (French `AA-123-AA` plates are
  checked and written the same way; other plates are free).
- **Maintenance history** per car: date, mileage, operations from a
  catalogue with icons (oil change, brake pads, timing belt, tyres,
  roadworthiness test…), cost, garage or done yourself, notes. The car's
  mileage follows.
- **Part references** per car: type, brand, reference, notes ("from
  03/2019"), the maintenance where it was fitted, and **Buy**, which opens
  the search of Oscaro, Autodoc, Mister Auto, Piecesauto24 or Carter-Cash in your
  browser, without affiliation.
- **French and English**, light and dark themes.

Android 8.0 or later.

## Install

Download the APK for your phone from the
[latest release](https://github.com/FlorianRuen/Revizo/releases/latest):
`revizo-<version>-arm64-v8a.apk` for almost every recent phone, or the
`universal` one if unsure. Android asks you to allow installing from your
browser the first time.

Revizo can look for new versions once a day on GitHub, if you say yes
when it asks (on its last intro screen, or in Settings → Updates). It then
downloads the new APK, checks its checksum and hands it to Android's
installer. Nothing else is sent.

## Documentation

- [User guide](docs/USER_GUIDE.md)
- [Roadmap](docs/ROADMAP.md) and [changelog](CHANGELOG.md)
- [Architecture decisions](docs/adr/README.md) and
  [feature specs](docs/specs/README.md)
- [Contributing](CONTRIBUTING.md), [releasing](docs/RELEASING.md),
  [security](SECURITY.md)

## License

[GPL-3.0-only](LICENSE).
