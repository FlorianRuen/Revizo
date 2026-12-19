# Releasing Revizo

Revizo is published as APKs on
[GitHub Releases](https://github.com/FlorianRuen/Revizo/releases), and the
app updates itself from there
([ADR 0004](adr/0004-distribution-and-updates.md)). The
[release workflow](../.github/workflows/release.yml) does the work; this page
covers the one-time setup and how to cut a release.

## The signing key

Every release must be signed with **the same key**. Android installs an
update only if it is signed with the key of the installed app: with another
key, people would have to uninstall Revizo, and lose their data, to get the
new version.

### Create it (once)

On a trusted machine, with the JDK's `keytool`:

```sh
keytool -genkeypair -v \
  -keystore revizo-release.jks -storetype PKCS12 \
  -alias revizo -keyalg RSA -keysize 4096 -validity 10000
```

`keytool` asks for a password and a name (the name ends up in the
certificate; any value works). With PKCS12 the key password is the keystore
password.

### Back it up offline

**If the key is lost, no update can ever be published again**: every
existing install would be stuck on its version. If it leaks, someone else
can publish "updates". So:

- keep `revizo-release.jks` and its password in at least two offline places
  (for example an encrypted USB key and a password manager), separately
  from the GitHub secrets;
- never commit it: `*.jks`, `*.keystore` and `android/key.properties` are in
  `.gitignore`. Don't keep it in the working copy either: `git clean -x`
  would delete it.

A password manager that cannot hold files can hold the keystore as text.
Store its base64 encoding (the same value as the `REVIZO_KEYSTORE_BASE64`
secret) with the file's SHA-256, to check a restore:

```sh
base64 -w 0 revizo-release.jks; echo
sha256sum revizo-release.jks
```

Test the restore right away, before relying on the backup.

### Restore it

From a file backup, copy `revizo-release.jks` back. From a text backup,
paste the base64 text into a file (for example with a text editor), then
decode it:

```sh
base64 -d revizo-release.b64 > revizo-release.jks
sha256sum revizo-release.jks         # must match the stored checksum
keytool -list -keystore revizo-release.jks
rm revizo-release.b64
```

`keytool -list` asks for the keystore password and must show one
`PrivateKeyEntry` with the alias `revizo`. If `base64 -d` reports
`invalid input`, or the checksum differs, the text was truncated or picked up
extra characters (spaces, a missing end) when copied: the restored file
cannot sign releases.

The restored key is used like the original: recreate the GitHub secrets
below, or point a local build at it.

### GitHub secrets

In the repository, **Settings > Secrets and variables > Actions > New
repository secret**, create:

| Secret                     | Value                                  |
| -------------------------- | -------------------------------------- |
| `REVIZO_KEYSTORE_BASE64`   | the keystore file, base64-encoded      |
| `REVIZO_KEYSTORE_PASSWORD` | the keystore password                  |
| `REVIZO_KEY_ALIAS`         | the key alias (`revizo` above)         |
| `REVIZO_KEY_PASSWORD`      | the key password (same as the keystore password with PKCS12) |

To get the base64 value on one line:

```sh
base64 -w 0 revizo-release.jks          # Linux
base64 -i revizo-release.jks | tr -d '\n'   # macOS
```

With the GitHub CLI, without the value going through the clipboard:

```sh
base64 -w 0 revizo-release.jks | gh secret set REVIZO_KEYSTORE_BASE64
gh secret set REVIZO_KEYSTORE_PASSWORD   # prompts for the value
gh secret set REVIZO_KEY_ALIAS --body revizo
gh secret set REVIZO_KEY_PASSWORD
```

If a secret is missing, the workflow stops before building. It also checks
that every APK is signed with that key, so a debug-signed APK is never
published.

## Cutting a release

1. Make sure `main` is green and contains what you want to ship.
2. **The release pull request** (`docs/release-notes-vX.Y.Z`,
   [spec 0002](specs/0002-release-notes-changelog.md), R7). In
   `CHANGELOG.md` and `CHANGELOG.fr.md`:
   - move the bullets of `## Unreleased` / `## Pas encore publié` into a
     new section `## X.Y.Z (YYYY-MM-DD)`, just below, and leave the
     `Unreleased` section empty;
   - write the **headline** on the first line of the section, in lower
     case after the colon it will follow ("a logo, and a quicker start");
   - if the update changes something for people already using Revizo,
     add a short paragraph after the bullets ("Your cars and their history
     do not change.");
   - check that both files say the same things, with the same number of
     bullets.

   Preview the notes exactly as they will be published:

   ```sh
   dart run tool/bin/release_notes.dart --version X.Y.Z
   ```

   The maintainer reviews the notes in this pull request and merges it.
   For a hotfix while `Unreleased` holds bullets for the next version,
   move only the bullets that ship.
3. Tag the merge commit of that pull request with the version,
   `vMAJOR.MINOR.PATCH`, and push the tag:

   ```sh
   git switch main && git pull
   git tag -a v0.4.0 -m "Revizo 0.4.0"
   git push origin v0.4.0
   ```

4. The [Release workflow](https://github.com/FlorianRuen/Revizo/actions/workflows/release.yml)
   first builds the notes from the changelogs (its "Release notes" job):
   the English part, `---`, the French part, then, when screenshots changed
   since the previous tag, a `## Screens` part with the English light
   images linked at the tag. It stops there, before building anything, if
   a changelog has no section for the version, a section has no headline
   or no bullet, or the two files have different numbers of bullets. Then
   it runs the checks, builds and signs the APKs, and creates the release
   with these notes. The app shows the part in its language under "What's
   new"; a correction made on GitHub afterwards is what the app shows (make
   it in the changelogs too).

To retry a failed run for an existing tag, run the workflow by hand
(**Actions > Release > Run workflow**) with the tag.

Prerelease tags such as `v0.2.0-beta.1` are refused: the updater only offers
stable releases.

### What gets published

| Asset                               | For                                  |
| ----------------------------------- | ------------------------------------ |
| `revizo-<version>-arm64-v8a.apk`    | almost every recent phone            |
| `revizo-<version>-armeabi-v7a.apk`  | older 32-bit phones                  |
| `revizo-<version>-x86_64.apk`       | emulators, Chromebooks               |
| `revizo-<version>-universal.apk`    | any device (bigger download)         |
| `SHA256SUMS`                        | checksums of the APKs (`sha256sum -c SHA256SUMS`) |

The app is built with `--dart-define=REVIZO_VERSION=<version>` and
`--dart-define=REVIZO_UPDATER=true`. The in-app updater picks the APK for the
device's main ABI (or the universal one), checks it against `SHA256SUMS` and
hands it to the Android installer. Builds without `REVIZO_UPDATER=true`
(development, future store builds) have no updater.

### Fastlane metadata

`fastlane/metadata/android/en-US/` and `fr-FR/` describe Revizo for
F-Droid clients and IzzyOnDroid (title, short and full description, icon,
and six screenshots in `images/phoneScreenshots`).
Update the descriptions, in both languages, when a release changes what
Revizo does (80 characters at most for the short one, under 3,500 for the
full one). The icon is rendered by the Screenshots check; the screenshots
are copies of `docs/screenshots/<language>/light/`, kept up to date by the
**Screenshots on main** workflow (see `docs/screenshots/README.md`).

## Version codes

Android refuses an update whose `versionCode` is not higher than the
installed one. The version name comes from the tag; the code is derived from
it:

```
build number = MAJOR × 100,000,000 + MINOR × 1,000,000 + PATCH × 10,000
```

`flutter build apk --split-per-abi` then adds `ABI × 1000` to each APK
(see `ABI_VERSION` in Flutter's `FlutterPluginConstants.kt`): 1 for
`armeabi-v7a`, 2 for `arm64-v8a`, 4 for `x86_64` (3 was x86, no longer
built). The universal APK, built without `--split-per-abi`, keeps the build
number as is.

| Version | universal   | armeabi-v7a | arm64-v8a   | x86_64      |
| ------- | ----------- | ----------- | ----------- | ----------- |
| 0.1.0   | 1,000,000   | 1,001,000   | 1,002,000   | 1,004,000   |
| 0.1.1   | 1,010,000   | 1,011,000   | 1,012,000   | 1,014,000   |
| 1.2.3   | 102,030,000 | 102,031,000 | 102,032,000 | 102,034,000 |

The ABI offset (at most 4,000) stays below one patch step (10,000), so the
codes of two versions never overlap: any APK of a newer version has a higher
code than any APK of an older one, and switching between the universal APK
and an ABI-specific APK across versions always works. A simpler
`MAJOR×10000 + MINOR×100 + PATCH` would not: Flutter's `+ABI×1000` would let
an older arm64 APK (0.1.0 → 2,100) outrank a newer universal one
(0.2.0 → 200).

Limits: minor and patch at most 99, major at most 20 (Google Play's maximum
versionCode is 2,100,000,000). The workflow refuses tags outside this range.

The `version:` in `app/pubspec.yaml` is only used by local builds; release
builds override it with `--build-name` and `--build-number`.

## Building a signed release locally

Gradle reads the key from the same environment variables as CI, with a path
instead of base64: `REVIZO_KEYSTORE_PATH`, `REVIZO_KEYSTORE_PASSWORD`,
`REVIZO_KEY_ALIAS`, `REVIZO_KEY_PASSWORD`. Or create
`app/android/key.properties` (ignored by git):

```properties
storeFile=/absolute/path/to/revizo-release.jks
storePassword=…
keyAlias=revizo
keyPassword=…
```

A relative `storeFile` is relative to `app/android/app/`. Without either,
release builds are signed with the debug key, so that
`flutter run --release` works; such an APK cannot update a published one.

Check which key signed an APK with `apksigner`, from the Android SDK
build-tools:

```sh
apksigner verify --print-certs revizo-0.2.0-arm64-v8a.apk
```
