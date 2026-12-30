# 0030. Automatic backup to a folder

- Status: Implemented (AC8 checked with Google Drive; two weeks, a phone folder and Nextcloud left)
- Roadmap: next version, "Automatic backup to a folder"
- ADRs: [0007](../adr/0007-json-backups.md) (backups), [0012](../adr/0012-folder-chosen-by-the-person.md) (folder), [0004](../adr/0004-distribution-and-updates.md) (network calls)
- Specs: adds to [0008](0008-settings.md) (R2 to R6, R9, R11), whose non-goals left automatic backups out
- Date: 2026-12-30

## Problem

A backup is made only when the person thinks of it. Léa saved one in
December, logged six maintenances since, and lost her phone in June: those
six are gone. She already has Nextcloud on her phone, and nothing in Revizo
uses it.

## Goals

- Once a folder is chosen, backups are made with nothing to do.
- The person sees when the last one was made, and learns when they stop.
- No account, no network call from Revizo.
- The person knows that a folder that stays on the phone is lost with it.

## Non-goals

- Sync or merge between phones (#144): restoring still replaces everything.
- Encrypting the files (#148).
- A connection from Revizo to Google Drive or Nextcloud (ADR 0012).
- Backups while Revizo is closed: nothing changes then.
- Google's own backup of the phone (#142).

## Behaviour

### Turning it on

- **R1.** **Data and backup** has an **Automatic backup** section between
  **Back up** and **Restore**. It is off until a folder is chosen, and
  shows a text and **Choose a folder**. The text says that a folder that
  stays on the phone does not protect from losing it: it helps after a
  mistake or an uninstall only.
- **R2.** **Choose a folder** first shows how to find an online folder: "In
  the next screen, open the ☰ menu to find Google Drive or Nextcloud." It
  has **How it works**, which opens the guide in the browser, in the app's
  language, and **Continue**, which opens Android's folder picker. Revizo
  gets access to the folder chosen and nothing else. Cancelled: nothing
  changes.
- **R3.** A backup is written at once. If it works, automatic backup is on
  and "Automatic backup is on" shows. If not, it stays off, the access is
  given back, and "Revizo cannot write to this folder. Choose another one."
  shows. With no car yet, R3 writes and deletes an empty test file instead.
- **R4.** Once on, the section shows the folder's name and where it is: "In
  Google Drive", with the name of the app it belongs to, or "On this phone
  only: you lose the files if you lose the phone.", as a warning, for the
  phone's storage or its SD card. Then the last backup
  ("Last backup: 30 December 2026, 18:42", or "No backup yet"), **Backups
  kept** (R10), **Change the folder** and **Turn off**.
  - **Change the folder** does R2 and R3 with the new one. The old folder
    stays in use if the new one is cancelled or fails.
  - **Turn off** gives the access back at once, without a question. The
    files stay in the folder.

### When a backup is made

- **R5.** Revizo makes a backup when it goes to the background, if the
  cars, maintenances, tests or parts changed since the last one. When that
  could not be done or was interrupted, it tries again at the next opening.
- **R6.** Nothing shows when it works, and the app never waits for it.
- **R7.** With no car in the garage, no backup is made: an empty garage
  never takes the place of a full one.

### The files

- **R8.** Each backup is a new file, never written over another:
  `revizo-auto-2026-12-30-1842-7f3a.json`, the date, the time and a code
  of 4 characters drawn for this phone. The content is a backup file (ADR
  0007), which **Restore** reads.
- **R9.** Revizo reads the new file back. The backup counts as made only
  if it is complete. Some apps create the file and leave it empty (see
  Implementation notes).
- **R10.** Only then, Revizo deletes its older files. **Backups kept** says
  which ones stay:
  - **The last 5 days**, by default: the latest file of each of the last 5
    days that have one;
  - **Only the latest**: the file just written.

  Changing it applies from the next backup. Revizo deletes only files with
  its own name and this phone's code: never those of another phone,
  backups saved by hand, or anything else.

### When it does not work

- **R11.** When a backup fails, or cannot be read back, the section shows
  "Last backup not confirmed yet. Revizo will try again." under the last
  one, in the usual colour: offline, the folder's app may still send the
  file later. Revizo keeps trying (R5).
- **R12.** When changes have waited for a backup for 7 days or more, the
  section shows "No backup since 30 December 2026" and "Revizo cannot write
  to the folder." instead, in the error colour, and the garage shows a line
  with the first text; tapping it opens **Data and backup**. Both go once a
  backup works or automatic backup is turned off.

### Elsewhere

- **R13.** **Restore** does not change the folder. The restored garage is
  a change (R5).
- **R14.** **Reset everything** turns automatic backup off, gives the
  access back and forgets the code. The files stay in the folder.
- **R15.** The privacy text of About says that files go to the folder the
  person chose, and that another app may send them online.

### Examples

| Situation | Result |
| --- | --- |
| Folder "Revizo" chosen in Nextcloud on 30 Dec 2026 at 18:42, two cars | `revizo-auto-2026-12-30-1842-7f3a.json` is written; "Last backup: 30 December 2026, 18:42" |
| Same day, 21:10: oil change of the Clio logged, 84,200 km, 89 €, then the app is left | `…-2110-7f3a.json` is written, `…-1842-7f3a.json` is deleted |
| The app is opened and left on 31 Dec, nothing changed | No file |
| Files of 5 different days, then a change on 9 Jan 2027 | The file of 9 Jan is written, the oldest day's is deleted |
| **Only the latest** chosen, then a change on 10 Jan | The file of 10 Jan is written and checked, then all this phone's others are deleted |
| Karim deletes the Clio by mistake on 9 Jan | The file of 9 Jan has no Clio; those of the 4 days before have it |
| Léa's new phone uses the same folder, code `c20e` | Each phone deletes only its own files |
| Folder deleted; last backup on 30 Dec 2026, a change on 2 Jan 2027 | Settings say "not confirmed yet" from 2 Jan; the error shows in Settings and in the garage from 9 Jan |

## Data

- **Stored, device settings** (`shared_preferences`), not in backups: the
  folder's address, name and app, the backups kept (the last 5 days by
  default), the date and time of the last backup, a fingerprint of what it
  held (without its date), the names of the files read back in full, and the
  day since which changes have waited.
- **Stored, this phone's code**, in the files that Android never copies to
  another phone. With the settings, a transfer to a new phone would give
  both phones the same code, and each would delete the other's files (R10).
- **Computed**: whether something changed (the fingerprints differ), which
  files to delete (from the names in the folder).
- No schema change. The backup format does not change (version 8).

## Screens and text

**Data and backup**, section **Automatic backup**: off (R1), on (R4), not
confirmed (R11), failing (R12). **Garage**: the line of R12. **About**: R15.

| Key | English | French |
| --- | --- | --- |
| `autoBackupTitle` | Automatic backup | Sauvegarde automatique |
| `autoBackupBody` | Saves your cars to a folder you choose, each time something changed. If the folder belongs to an app such as Nextcloud, that app sends the files online. A folder that stays on this phone does not protect you if you lose it. The files hold your plates and VINs in clear text. | Enregistre vos voitures dans un dossier de votre choix, à chaque changement. Si le dossier appartient à une app comme Nextcloud, c’est elle qui envoie les fichiers en ligne. Un dossier qui reste sur ce téléphone ne protège pas si vous le perdez. Les fichiers contiennent vos plaques et vos VIN en clair. |
| `autoBackupChoose` | Choose a folder | Choisir un dossier |
| `autoBackupOn` | Automatic backup is on | La sauvegarde automatique est activée |
| `autoBackupFolderRefused` | Revizo cannot write to this folder. Choose another one. | Revizo ne peut pas écrire dans ce dossier. Choisissez-en un autre. |
| `autoBackupFolder` | Folder: {name} | Dossier : {name} |
| `autoBackupHowTitle` | Where to save? | Où enregistrer ? |
| `autoBackupHowBody` | In the next screen, open the ☰ menu to find Google Drive or Nextcloud. Their app must be installed and signed in. | Sur l’écran suivant, ouvrez le menu ☰ pour trouver Google Drive ou Nextcloud. Leur app doit être installée et connectée. |
| `autoBackupHowLink` | How it works | Comment ça marche |
| `autoBackupContinue` | Continue | Continuer |
| `autoBackupInApp` | In {app} | Dans {app} |
| `autoBackupPhoneOnly` | On this phone only: you lose the files if you lose the phone. | Sur ce téléphone seulement : si vous le perdez, vous perdez les fichiers. |
| `autoBackupLast` | Last backup: {date}, {time} | Dernière sauvegarde : {date} à {time} |
| `autoBackupNone` | No backup yet | Aucune sauvegarde pour l’instant |
| `autoBackupChange` | Change the folder | Changer de dossier |
| `autoBackupTurnOff` | Turn off | Désactiver |
| `autoBackupOff` | Automatic backup is off. The files stay in the folder. | La sauvegarde automatique est désactivée. Les fichiers restent dans le dossier. |
| `autoBackupKept` | Backups kept | Sauvegardes gardées |
| `autoBackupKeptDays` | The last 5 days | Les 5 derniers jours |
| `autoBackupKeptLatest` | Only the latest | Seulement la dernière |
| `autoBackupPending` | Last backup not confirmed yet. Revizo will try again. | Dernière sauvegarde pas encore confirmée. Revizo réessaiera. |
| `autoBackupLate` | No backup since {date} | Pas de sauvegarde depuis le {date} |
| `autoBackupFailing` | Revizo cannot write to the folder. | Revizo ne peut pas écrire dans le dossier. |
| `aboutPrivacyBody` (changed) | No account, no ads, no tracking, no statistics. Your cars stay on this phone, and in the backup folder if you choose one: the app that folder belongs to may send them online. Revizo connects to the internet only to look for a new version on GitHub, and only if you allowed it. | Sans compte, sans pub, sans pistage, sans statistiques. Vos voitures restent sur ce téléphone, et dans le dossier de sauvegarde si vous en choisissez un : l’app à qui appartient ce dossier peut les envoyer en ligne. Revizo ne se connecte à internet que pour chercher une nouvelle version sur GitHub, et seulement si vous l’avez autorisé. |

## Edge cases

- Offline, folder of an online app: when the app takes the file, the
  backup counts as made; when it is sent is up to that app. When it
  refuses, R11.
- Android stops Revizo during a write: the incomplete file does not count
  (R9). At the next opening it is deleted and a new one is written.
- The app adds something to the file's name, such as " (1)": the file
  still counts, and is still recognised as Revizo's.
- The phone's date goes back: "last days" follows the names of the files,
  but the file just written is never deleted.
- The storage's root or Download: Android refuses them in its own picker.
- The app a folder belongs to has no name Revizo can read: only the
  folder's name shows.
- A very long folder name: cut on one line, with an ellipsis.
- Text at 200 %: the buttons go under one another, nothing is cut.
- No app can show a folder picker: the message of R3.
- Settings brought to a new phone by a system transfer, without the access
  to the folder: R11, then **Change the folder**.

## Acceptance criteria

- [x] **AC1.** Off by default; choosing a folder writes a file that
  **Restore** reads back identically (R1 to R3, R8).
- [x] **AC2.** A folder that cannot be written to leaves it off, or keeps
  the previous folder (R3, R4).
- [x] **AC3.** Leaving the app writes a file after a change, and none
  without a change or without a car (R5, R7).
- [x] **AC4.** Which files are deleted: 5 days kept, the latest of each,
  or only the latest; another code, a backup by hand and other files are
  never touched (R10).
- [x] **AC5.** An incomplete file does not count and deletes nothing (R9).
- [x] **AC6.** A failure shows as not confirmed in Settings at once, as an
  error in Settings and in the garage after 7 days, and goes once a backup
  works (R11, R12).
- [x] **AC7.** Turn off and Reset everything give the access back and
  leave the files (R4, R14).
- [ ] **AC8.** On a phone: a folder of the phone, one of Nextcloud and one
  of Google Drive, still written to after a restart and after two weeks.
  Nextcloud may come after the release (Decisions, Q3). What works is
  noted here, with the versions of the apps. At least one of
  Nextcloud and Google Drive works, or the feature is not released
  (Decisions).
  - Google Drive, on the maintainer's Galaxy S26, 2026-12-30: writing,
    reading back, deleting the older file, after a restart, without network
    then with it, and restoring a file all work. The version of the Drive
    app was not noted.
  - To check: two weeks later (from 2027-01-13), a folder of the phone,
    Nextcloud.
- [x] **AC9.** The text before the picker shows, its link opens the guide,
  and the section names the app of the folder or warns that it is on the
  phone only (R2, R4).
- [x] **AC10.** Every string exists in English and French; a guide in
  English and French, `docs/AUTOMATIC_BACKUP.md` and
  `docs/AUTOMATIC_BACKUP.fr.md`, linked from the user guides, explains step
  by step how to turn it on with Google Drive, check that files arrive, and
  restore on a new phone.

## Open questions

None.

## Decisions

- 2026-12-30 (maintainer): the text of R1 says that a folder that stays on
  the phone does not protect from losing it.
- 2026-12-30 (maintainer): if neither Nextcloud nor Google Drive works, the
  feature is not released as it is; we discuss it again, starting with a
  direct connection (WebDAV).
- 2026-12-30 (maintainer), Q3: Google Drive is enough to go on. Nextcloud,
  which the maintainer does not use, is checked later and does not block
  the release; until then, the user guide says that it was not tried.
- 2026-12-30 (maintainer), Q1: a backup is made when leaving the app, if
  something changed.
- 2026-12-30 (maintainer), Q2: the last 5 days by default, and a choice to
  keep only the latest.
- 2026-12-30 (maintainer), Q4: files in clear text, and the screen says it;
  a password may come later (#148).
- 2026-12-30 (maintainer), Q5: not confirmed at first, in Settings; an
  error in Settings and in the garage after 7 days.
- 2026-12-30 (maintainer), Q6: offered in Settings only; a guide in the
  repository explains how to turn it on.
- 2026-12-30 (maintainer), Q7: a text before the picker, with a link to the
  guide; then the section says where the files go.

## Implementation notes

- What other apps show, read on 2026-12-30, not tried here:
  - [Aegis](https://github.com/beemdevelopment/Aegis/blob/master/FAQ.md)
    does the same thing (automatic backups in a chosen folder, no network
    access) and lists Nextcloud as supported.
  - Google Drive: one person says
    [Aegis backs up to it](https://github.com/beemdevelopment/Aegis/issues/1426)
    (June 2026); another app's developer could choose a Drive folder on
    Android 16, but
    [the first write often failed and the second worked](https://github.com/hherb/secretary/issues/330).
  - Nextcloud: the same Aegis issue reports backups that stop after some
    weeks, and files created empty in 2026, fixed in Nextcloud 34.1.0. One
    person had to remove the Nextcloud app's passcode.
  - So R5 (try again), R9 (read back) and R11 (say so) are needed, and a
    test that works once is not enough.
- Tried by the maintainer on 2026-12-30, on a Galaxy S26, with Aegis: a
  Google Drive folder can be chosen, and the backup arrives on Drive;
  after a restart, a new file arrives without choosing the folder again;
  the file on Drive, imported after erasing Aegis's data, brings the entry
  back. Offline, Aegis says that the backup was not saved, and yet Drive
  sends it by itself once online: an error offline does not mean that the
  file is lost. Left to try: after two weeks, deleting old files, and
  Nextcloud.
- In that try, a folder of the phone was chosen first and was thought to be
  online; the online folder was then hard to find in Android's picker
  (R2, R4).
- As built: only a file that Revizo read back in full counts as the latest
  of its day, and only such a file is deleted for being old. After each
  backup that worked, Revizo reads its other files again: a complete one
  counts from then on, an incomplete one is deleted, one that cannot be read
  stays without counting. When a folder is chosen, a first write that fails
  is tried once more. A call that the folder's app does not answer within a
  minute has failed.
- First step: a test build of Revizo with the folder picker only.
- Choosing the files to delete and naming them: pure functions with dates
  passed in, tested without Android. `BackupCodec` already writes the
  content.
- The name of the app a folder belongs to comes from Android; the manifest
  may need a `<queries>` entry to read it.
- Android code in the app's own channel (ADR 0012); tests replace it, as
  `saveFileProvider` today.
