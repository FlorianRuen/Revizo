# 0012. Automatic backups go to a folder the person chooses, with Android's folder picker

- Status: Proposed
- Date: 2026-12-30

## Context

Backups are made by hand (ADR [0007](0007-json-backups.md)). An automatic
one (#143, [spec 0030](../specs/0030-automatic-backup.md)) must write files
without asking each time, to a place that survives the loss of the phone.
Revizo has no server and no account, and its only network call is the
update check (ADR [0004](0004-distribution-and-updates.md)).

`file_picker`, already used, opens a screen for each file. It is not made
to keep the access to a folder and write to it later.

## Options

1. **Android's folder picker** (`ACTION_OPEN_DOCUMENT_TREE`). The person
   chooses a folder, on the phone or in an app that offers its folders;
   Android gives access to that folder only, and
   [keeps it](https://developer.android.com/training/data-storage/shared/documents-files)
   after a restart. No permission in the manifest. Each app decides
   whether it offers its folders, and how well writing works.
2. **Revizo talks to each service**: WebDAV for Nextcloud, Google's API for
   Drive. Works the same on every phone, but adds network calls, passwords
   or sign-ins to keep, and a Google Cloud project in the maintainer's
   name.
3. **Google's Auto Backup**, built into Android. Nothing to build, but the
   person sees neither the file nor its date, and it only goes to Google
   Drive (#142).

## Decision

- **Option 1.** Revizo writes files in the folder; it makes no network
  call. An app such as Nextcloud sends them if the folder is its own.
- **Our own Android code** in `MainActivity`'s channels, as for the
  updater: choose a folder, write, read back, list, delete, give the
  access back. No new dependency.
- **The files are those of ADR 0007**, in the same format: Restore reads
  them, and restoring still replaces everything.
- **Written while Revizo runs**, when it opens or goes to the background.
  No task runs while it is closed.
- **Off by default**, like every feature that sends data out of the app.

## Consequences

- Google Drive works only if its app offers folders to the picker, which
  is to be checked on a phone. If it does not, Drive stays possible by
  hand, with **Save a backup**.
- Android 11 and later refuse the root of the storage and the Download
  folder: the person picks or creates another one.
- The access is lost when the folder is moved or deleted: the app must
  notice and say so.
- Android may stop Revizo while it writes: a file can be incomplete, so
  each one is read back before older ones are deleted.
- A sync between phones (#144) can use the same folder. It needs its own
  ADR.
