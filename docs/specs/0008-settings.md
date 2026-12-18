# 0008. Settings: appearance, shop, backup, updates, About, reset

- Status: Implemented
- Roadmap: v0.1.0, "Settings, backup, About, opt-in update check" (#10)
- ADRs: [0004](../adr/0004-distribution-and-updates.md) (updates), [0005](../adr/0005-license.md), [0006](../adr/0006-shop-links.md) (shops, links), [0007](../adr/0007-json-backups.md) (backups)
- Specs: [0002](0002-release-notes-changelog.md) (What's new), [0003](0003-identity.md) (the mark), [0004](0004-intro-and-quick-start.md) (the update question, the intro)
- Date: 2026-12-17

Decisions of the agent, accepted in advance by the maintainer, to review after testing (2026-12-17).

## Problem

Everything Revizo knows is on one phone. People need to choose how it
looks and which shop Buy opens, to save their data to a file before
changing phones, to keep the app up to date without a store, and to know
what Revizo does with their data. Someone who tried it with made-up cars
needs to start again without reinstalling.

## Goals

- One Settings screen, reached from the garage's gear.
- A backup file made and restored in a few taps, with clear errors.
- Update checks only when the person wants them (ADR 0004).
- About says who makes Revizo, under which licence, and what it does
  with data.

## Non-goals

- Automatic or encrypted backups, merging two phones' data (ADR 0007).
- Sync, accounts, a contact other than GitHub issues.
- Miles and other currencies (#18, #19).

## Behaviour

- **R1. Settings**, top to bottom: **Appearance** (System / Light /
  Dark), **Language** (System / English / Français), **Preferred shop**
  (Oscaro, Autodoc, Mister Auto, Amazon, eBay), **Data and backup** (a
  row opening its page), **Updates** (in updater builds only), **About**
  (a row opening its page, subtitle "Version 0.1.0"). Each change applies
  at once.

### Data and backup

- **R2.** The page has **Back up**, **Restore** and, apart at the bottom,
  **Reset everything** in red. A line says: "The backup file holds your
  plates and VINs in clear text. Keep it somewhere safe."
- **R3. Back up** opens the system's save screen with the name
  `revizo-backup-2026-12-17.json` (today's date). Saved: "Backup saved".
  Failed: "Could not save the backup." Cancelled: nothing.
- **R4. Restore** opens the system's file picker. The file is read and
  checked whole before anything changes. If it is good, a dialog asks
  "Replace all the cars on this phone?" with what the file holds ("2 cars,
  14 maintenance entries, 9 part references, saved on 17 December 2026")
  and **Cancel** / **Restore** in red. Restore replaces everything in one
  transaction, says "Backup restored" and opens the garage.
- **R5. Restore errors**, nothing changed in each case:
  - not JSON or not a Revizo backup: "This file is not a Revizo backup.";
  - a newer version: "This backup comes from a newer version of Revizo.
    Update Revizo, then try again.";
  - a Revizo backup with missing or wrong values: "This backup is damaged
    and cannot be restored."
- **R6.** Device settings (theme, language, shop, updates, intro) are not
  in the backup and do not change on restore.

### Updates

- **R7.** In builds with the updater (ADR 0004), the Updates section has:
  a switch **Check automatically**, "Once a day, on GitHub", reflecting
  the answer of the intro (spec 0004); a status line; **Check**.
  - Turning the switch on checks at once; turning it off stops automatic
    checks.
  - **Check** makes one check, whether the switch is on or off, and does
    not turn it on.
  - Status: "Look for a new version on GitHub" before any check; "Revizo
    is up to date"; "Version 0.2.0 is available" with **What's new**
    (spec 0002) and **Update**; "Could not check. Are you online?".
- **R8.** Update downloads the APK for the phone, checks it against
  `SHA256SUMS` and hands it to Android's installer (ADR 0004).

### About

- **R9.** The About page: the mark (spec 0003), "Revizo", "Version
  0.1.0" (`dev` in a development build); "Free software under the GNU
  GPL v3 license (GPL-3.0-only)"; **Source code on GitHub**; **Report a
  bug**, opening the bug report form with the version filled in
  (`…/issues/new?template=bug_report.yml&version=0.1.0`); and the privacy
  text: "No account, no ads, no tracking. Your data stays on this phone.
  The only network call Revizo makes is the update check, if you turn it
  on." Links open in the browser (ADR 0006); when none can, the message of
  spec 0007, R7.

### Reset everything

- **R10.** Reset everything opens one dialog: "Erase everything?", "Every
  car, its maintenance and its part references, and the settings of this
  phone are erased. Backup files you saved are not touched. There is no
  undo." **Cancel** and **Erase everything**, a filled red button.
  Nothing is typed.
- **R11.** It erases the cars, entries and parts (one transaction), then
  every device setting: theme, language, shop, `intro.seen`, the update
  answer and the date of the last check, and a downloaded update. Then
  the intro starts as on a new install (spec 0004), the update question
  included. If erasing the data fails, nothing is erased and "Could not
  erase: {error}" shows.

### Examples

- Léa changes phone: Back up on the old one saves
  `revizo-backup-2026-12-17.json` to her Drive; on the new one, after
  Later on the quick start, Settings → Data and backup → Restore, the
  file, "2 cars, 14 maintenance entries…", Restore: the garage shows
  both cars. Her theme and shop are those of the new phone.
- Restoring a photo: "This file is not a Revizo backup." The garage is
  unchanged.
- Karim said Not now on the intro. In Settings he taps Check: one request,
  "Revizo is up to date". The switch stays off.

## Data

- Device settings in `shared_preferences`, not in backups: `settings.themeMode`,
  `settings.locale`, `settings.shop` (Oscaro by default), `intro.seen`,
  `updates.automatic` (absent reads as off), `updates.lastCheck`.
- The backup file of ADR 0007, version 1. No schema change.

## Screens and text

| Key | English | French |
| --- | --- | --- |
| `settingsTitle` | Settings | Réglages |
| `settingsAppearance` | Appearance | Apparence |
| `themeSystem` / `themeLight` / `themeDark` | System / Light / Dark | Système / Clair / Sombre |
| `settingsLanguage` | Language | Langue |
| `languageSystem` | System | Système |
| `settingsShop` | Preferred shop | Boutique préférée |
| `settingsData` | Data and backup | Données et sauvegarde |
| `backupCreate` | Back up | Sauvegarder |
| `backupRestore` | Restore | Restaurer |
| `backupClearText` | The backup file holds your plates and VINs in clear text. Keep it somewhere safe. | Le fichier de sauvegarde contient vos plaques et VIN en clair. Gardez-le en lieu sûr. |
| `backupSaved` | Backup saved | Sauvegarde enregistrée |
| `backupSaveFailed` | Could not save the backup. | Impossible d’enregistrer la sauvegarde. |
| `restoreTitle` | Replace all the cars on this phone? | Remplacer toutes les voitures de ce téléphone ? |
| `restoreBody` | The file holds {cars}, {entries} and {parts}, saved on {date}. | Le fichier contient {cars}, {entries} et {parts}, enregistrés le {date}. |
| `restoreDone` | Backup restored | Sauvegarde restaurée |
| `restoreNotABackup` | This file is not a Revizo backup. | Ce fichier n’est pas une sauvegarde Revizo. |
| `restoreNewer` | This backup comes from a newer version of Revizo. Update Revizo, then try again. | Cette sauvegarde vient d’une version plus récente de Revizo. Mettez Revizo à jour, puis réessayez. |
| `restoreDamaged` | This backup is damaged and cannot be restored. | Cette sauvegarde est endommagée et ne peut pas être restaurée. |
| `settingsUpdates` | Updates | Mises à jour |
| `updateAutomatic` | Check automatically | Vérifier automatiquement |
| `updateAutomaticHint` | Once a day, on GitHub | Une fois par jour, sur GitHub |
| `updateCheck` | Check | Vérifier |
| `updateIdle` | Look for a new version on GitHub | Rechercher une nouvelle version sur GitHub |
| `updateUpToDate` | Revizo is up to date | Revizo est à jour |
| `updateAvailable` | Version {version} is available | La version {version} est disponible |
| `updateInstall` | Update | Mettre à jour |
| `updateFailed` | Could not check. Are you online? | Vérification impossible. Êtes-vous en ligne ? |
| `settingsAbout` | About | À propos |
| `aboutVersion` | Version {version} | Version {version} |
| `aboutLicense` | Free software under the GNU GPL v3 license (GPL-3.0-only) | Logiciel libre sous licence GNU GPL v3 (GPL-3.0-only) |
| `aboutSource` | Source code on GitHub | Code source sur GitHub |
| `aboutReportBug` | Report a bug | Signaler un bug |
| `aboutPrivacy` | No account, no ads, no tracking. Your data stays on this phone. The only network call Revizo makes is the update check, if you turn it on. | Pas de compte, pas de pub, aucun pistage. Vos données restent sur ce téléphone. Le seul appel réseau de Revizo est la recherche de mises à jour, si vous l’activez. |
| `resetEverything` | Reset everything | Tout effacer |
| `resetTitle` | Erase everything? | Tout effacer ? |
| `resetBody` | Every car, its maintenance and its part references, and the settings of this phone are erased. Backup files you saved are not touched. There is no undo. | Toutes les voitures, leurs entretiens et leurs références de pièces, et les réglages de ce téléphone sont effacés. Les fichiers de sauvegarde enregistrés ne sont pas touchés. Impossible d’annuler. |
| `resetConfirm` | Erase everything | Tout effacer |
| `resetFailed` | Could not erase: {error} | Effacement impossible : {error} |

## Edge cases

- Restoring onto an empty garage: the same dialog, then the cars.
- A backup of 0 cars: restoring it empties the garage, after the dialog.
- A backup with an unknown operation or part type: kept as Other (ADR
  0003).
- Offline when checking: `updateFailed`; the switch stays as it was.
- A development build: no Updates section; About shows `dev`.

## Acceptance criteria

- [ ] **AC1.** Theme, language and shop apply at once and survive a
  restart (R1).
- [ ] **AC2.** Back up writes a file named as R3 that Restore reads back
  identically (a test round-trips a garage).
- [ ] **AC3.** Each error of R5 shows for its file and changes nothing.
- [ ] **AC4.** No request to GitHub without the switch on or a tap on
  Check (R7), checked with a fake update service.
- [ ] **AC5.** About shows the version, licence, links and privacy text of
  R9; Report a bug carries the version and nothing else.
- [ ] **AC6.** Reset everything erases what R11 lists and shows the
  intro with the update question.
- [ ] **AC7.** Every string exists in English and French.

## Open questions

None.

## Decisions

- 2026-12-18 (#26): the shops are those of ADR 0009. Preferred shop shows the chosen shop under its name and opens a dialog listing the shops, with the hint; a dropdown was too wide for "Piecesauto24" and squeezed the hint onto four lines.
- 2026-12-17: Reset everything sits at the bottom of Data and backup, as
  in Envelo, with a single dialog and nothing to type (R10).
- 2026-12-17: the restore dialog is shown even on an empty garage (R4).
- 2026-12-17: the Updates section is hidden in builds without the
  updater; the switch, Check and statuses follow Envelo spec 0020 and
  ADR 0004.
- 2026-12-18: implemented in #27. The restore dialog counts the cars of the phone and of the file, not the entries and parts (R4). A downloaded update is not deleted by Reset everything; the next check clears it (R11). The string keys and some wordings differ; the ARB files are the reference.

## Implementation notes

- Backups: `BackupCodec` and `GarageRepository.replaceAll` in
  `revizo_data`; the file is written and read through the system's
  pickers, with no storage permission.
- The updater is ported from Envelo, built only with `REVIZO_UPDATER=true`.
