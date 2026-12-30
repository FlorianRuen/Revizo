# Contributing to Revizo

Thanks for your interest! Bug reports, ideas, translations, documentation and
code are all welcome.

## Before you start

- Read the [architecture decisions](docs/adr/README.md): they explain the
  data model and why things are the way they are.
- For anything bigger than a small fix, open an issue first so we can agree
  on the approach. New features are described in a
  [spec](docs/specs/README.md) before they are built.
- Every pull request links its issue: `Closes #123` when it finishes it,
  `Refs #123` when it is one step. Issues carry labels (`bug`,
  `enhancement`, `design`, `needs decision`…) and, once planned, a
  milestone: see [AGENTS.md](AGENTS.md#issues-and-labels).
- Coding agents, and anyone resuming the work: read [AGENTS.md](AGENTS.md)
  for the workflow, and the "Now" section of the
  [roadmap](docs/ROADMAP.md) for where things stand.

## Project layout

```
app/                    Flutter application (Android)
  lib/l10n/             translations (ARB files)
  lib/src/              screens, theme, navigation, state
  test_screenshots/     screenshots of the main screens (docs/screenshots/)
packages/revizo_core/   domain in pure Dart: vehicles and number plates,
                        maintenance, part references, shops, dates, money
packages/revizo_data/   SQLite storage (drift): schema, repository, backups
tool/                   scripts run by the workflows (release notes), tested
docs/                   roadmap, architecture decisions (adr/),
                        feature specs (specs/), user guide, releasing
.claude/skills/         Claude Code skills for the workflow in AGENTS.md
```

Business rules go in `revizo_core`, with tests. The app only displays and
edits; it does not decide rules itself.

## Setting up

Install [Flutter](https://docs.flutter.dev/get-started/install) (stable
channel, the version of `FLUTTER_VERSION` in
[`ci.yml`](.github/workflows/ci.yml), 3.50 today), then at the repository
root:

```sh
flutter pub get                     # whole workspace
cd app && flutter run               # Android device or emulator
```

## Checks

CI runs these on every pull request; run them before pushing:

```sh
dart format .                                   # at the root
flutter analyze app packages/revizo_core packages/revizo_data tool
(cd packages/revizo_core && dart test)
(cd packages/revizo_data && dart test)
(cd app && flutter test)
(cd tool && dart test)
```

CI also runs Android's lint, which finds calls that the oldest supported
Android versions do not have: `(cd app/android && ./gradlew :app:lintDebug)`,
after a first `flutter build apk --debug`.

CI also renders the screenshots of the main screens and fails when a screen
changed without its images: commit the images CI provides, as
[docs/screenshots/README.md](docs/screenshots/README.md) explains.

## Dependencies

[Renovate](https://docs.renovatebot.com/) opens pull requests to update
dependencies; its Dependency Dashboard is an issue of this repository.

Renovate proposes a version three days after its release at the earliest, to
leave time for a broken or malicious one to be withdrawn (the JDK is the
exception: Renovate does not know its release dates).

Renovate merges its pull requests by itself, major updates included, once
every check is green: also the ones `main` does not require, such as
Screenshots. A red one waits for a person. Updates held on the Dependency
Dashboard wait there to be ticked. CI does not run the release workflow: after
an update of an action that only `release.yml` uses, watch the next release.

The workspace has a single `pubspec.lock`, at the root, and Renovate does
not update it when it changes a `pubspec.yaml` in `app/` or `packages/`. The
[Renovate lock file](.github/workflows/renovate-lock.yml) workflow does: it
runs [`tool/update_lock.sh`](tool/update_lock.sh) on Renovate's branch,
commits `pubspec.lock`, which starts CI again. The script takes the version
Renovate chose, not a newer one; packages that only come with another one get
the version pub chooses, whatever its age. The CI run of Renovate's own commit
fails at "Get dependencies, as locked": only the run of the last commit
counts.

That commit is made by a GitHub App of the maintainer, `revizo-lock-file`,
installed on this repository only, with write access to its contents. With
the workflow's own token, GitHub would hold the checks until someone approves
them. The app's client ID is the Actions variable `LOCK_APP_CLIENT_ID`, its
private key the secret `LOCK_APP_PRIVATE_KEY`. `gitIgnoredAuthors` in
`renovate.json` names the app: change it there too if the app is renamed.

If you push your own commit to a Renovate branch, Renovate no longer updates
or rebases it: tick its rebase box on the Dependency Dashboard to start over,
which drops your commit.

## Changing the database schema

The schema lives in `packages/revizo_data/lib/src/database.dart`; the
generated `database.g.dart` is committed. After editing the tables:

1. bump `schemaVersion` and write the migration step;
2. run `dart run build_runner build` then
   `dart run drift_dev make-migrations` in `packages/revizo_data`, which
   saves the new schema in `drift_schemas/` and generates migration tests;
3. commit everything, generated files included. CI fails if the generated
   code is out of date.

Never edit a released migration: people's databases already went through
it.

## Translations

Strings live in `app/lib/l10n/app_<language>.arb`. English (`app_en.arb`) is
the template: add a new string there first, with a `@description`, then in
the other languages. `flutter gen-l10n` (or `flutter run`) regenerates the
Dart code.

To add a language, copy `app_fr.arb` to `app_<code>.arb`, translate the
values and add the language to `SettingsScreen.languages`.

## Changelog

[CHANGELOG.md](CHANGELOG.md) and [CHANGELOG.fr.md](CHANGELOG.fr.md) say
what changed in each version for the people who use Revizo; the release
notes, and the app's "What's new", are built from them
([spec 0002](docs/specs/0002-release-notes-changelog.md)).

- A pull request that changes something people see or do in the app (a
  feature, a visible fix, a change of wording that matters, a new
  permission) adds **one bullet** under `## Unreleased` in `CHANGELOG.md`
  **and** under `## Pas encore publié` in `CHANGELOG.fr.md`, saying the
  same thing.
- Write it for people, not developers: what they can now do or see, in
  their words, with an example where it helps ("the car's mileage
  follows the last maintenance: '84,200 km'"). Fixes
  start with `Fix:` / `Correction :`.
- Plain text and `**bold**` only: no links, no images, no headings, no
  `---` line. The app shows exactly that.
- Refactors, tests, CI, dependency updates and documentation add nothing.
  When such a pull request touches `app/lib/` or `packages/*/lib/`, give
  it the `no changelog` label.
- The **Changelog** check fails a pull request that changes `app/lib/` or
  `packages/*/lib/` without both files (unless it has the label), and any
  pull request that changes only one of the two.
- The headline of a version and its paragraph for people already using
  Revizo are written in the release pull request
  ([docs/RELEASING.md](docs/RELEASING.md)).

## Releases

Releases are signed APKs on GitHub Releases, built by a workflow when a
`vX.Y.Z` tag is pushed. See [docs/RELEASING.md](docs/RELEASING.md) for the
signing key, the secrets and how to cut a release.

## Commits and pull requests

- Use [Conventional Commits](https://www.conventionalcommits.org/):
  `feat: …`, `fix: …`, `docs: …`, `refactor: …`, `test: …`, `chore: …`.
- **Sign your commits**: `main` only accepts signed commits, and an unsigned
  commit in a pull request can block its merge.
  [GitHub's guide](https://docs.github.com/en/authentication/managing-commit-signature-verification/signing-commits)
  explains how to set it up, with an SSH or a GPG key. To sign the last
  commit of your branch: `git commit --amend -S --no-edit`, then
  `git push --force-with-lease`.
- Keep pull requests focused on one change, with tests for new behaviour.
- Costs are always `Money` (integer cents), dates are always
  `CalendarDate`, mileage is whole kilometres. Never `double` for amounts.
  See [ADR 0002](docs/adr/0002-units-money-dates-mileage.md).
- Outside contributors stay the authors of their commits. No `Co-Authored-By`
  lines.

## License

By contributing, you agree that your contributions are licensed under the
[GPL-3.0-only](LICENSE) license, like the rest of the project.

Please follow our [code of conduct](CODE_OF_CONDUCT.md).
