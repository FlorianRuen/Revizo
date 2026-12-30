# 0013. Phones sync through the chosen folder: one file per phone, merged record by record

- Status: Proposed (the questions at the end are the maintainer's)
- Date: 2026-12-30

## Context

People want the same cars on two devices (#144). The automatic backup
([ADR 0012](0012-folder-chosen-by-the-person.md)) already writes to a folder
that can be in Google Drive, but no phone reads the files of another one,
and restoring replaces everything ([ADR 0007](0007-json-backups.md)).

What makes a sync hard here:

- Revizo has no server and no account. The folder's app sends and receives
  the files when it wants, in any order; a list of files can be out of date
  and a file incomplete. No file can be locked.
- The database ([ADR 0003](0003-data-model.md)) has UUIDs, so a record is
  the same on every phone. It does not keep when a record changed, nor what
  was deleted: a maintenance deleted on one phone would come back from the
  other.
- Two cars cannot share a plate, yet the same car can be added on both.

## Options

1. **Offer to load the newest file.** Small: no change to the database. But
   it replaces everything: phone 1 logs an oil change at 84,200 km, phone 2
   logs tyres the same day, and one of the two is lost. Right only when a
   single phone writes.
2. **One shared file that every phone reads, merges and rewrites.** One file
   to look at. Without a lock, two phones that write at the same time erase
   each other's changes, or the folder's app makes two copies.
3. **One file per phone, holding all its records.** Each phone writes only
   its own and reads the others'. Nobody writes to the same file, a file
   missed today is read tomorrow, and merging twice changes nothing. Each
   file holds all the cars, which is small without photos.
4. **A journal of changes per phone.** Smaller writes, but many files, an
   order to respect, and a cleaning that must know what every phone has
   read.
5. **A sync library or database extension** (CRDT). Solves merging in
   general, for a heavy dependency at the heart of the storage. Revizo's
   records are few and rarely changed by two people at once.
6. **A server**, for changes in seconds. Against "no account, no server",
   with a cost and other people's data to look after.

## Decision (proposed)

**Option 3**, off by default, in the folder of ADR 0012. No network call and
no dependency added.

- **Files.** `revizo-sync-<phone>-<number>.json`, the phone being a UUID
  drawn when the sync is turned on: the 4 characters of the backups' code are
  too few here. A new number each time, read back, then the phone's older
  ones deleted, as in [spec 0030](../specs/0030-automatic-backup.md). A phone
  never writes or deletes the file of another one. Backups stay separate
  files, never read by the sync.
- **What is a record.** A car; a maintenance with its operations, jobs and
  fitted parts; a part; a roadworthiness test. Each is taken whole.
- **A stamp on each record**: the time of the change, a counter and the
  phone. It is always later than every stamp the phone has seen, so a clock
  a few minutes slow does not lose a change (a hybrid logical clock). It is
  storage, not a maintenance date: ADR 0002 stands.
- **The latest stamp wins**, record by record. The result is the same on
  every phone, whatever the order the files arrive in.
- **The car's mileage has its own stamp.** Otherwise renaming the car on
  phone 2 would bring back 82,000 km after phone 1 logged 84,200 km.
- **Deletions are kept**: the record's UUID and stamp, without its content,
  for good. A phone found in a drawer a year later does not bring them back.
- **Restore a backup and Reset everything turn the sync off on that phone**,
  after saying so, and delete nothing on the others.
- **A backup is confirmed before the first merge**, and merging is one
  transaction: all of a file or nothing.
- **A file of a newer version is not read**: Revizo asks to update it, and
  the other phones go on.
- **When**: Revizo opens, comes back or goes to the background, as for the
  backups, plus a **Sync now** button. Nothing runs while it is closed.
- **The rules are in `revizo_core`**, pure and without a clock: two sets of
  records in, one out. `revizo_data` stores the stamps and the deletions.

## Consequences

- A new schema with a migration, and a new version of the backups if they
  carry the stamps.
- Changes arrive when the folder's app has sent and received them and
  Revizo is opened: minutes, sometimes hours. It is not live, and the
  screen must say when each phone was last seen.
- If two people change the same maintenance before a sync, one version is
  lost, unless question 2 says otherwise.
- The files hold plates and VINs in clear text, now for longer and perhaps
  in a folder shared by two people (#148).
- Invoice photos (#14) would be too big to rewrite each time: they would be
  separate files, named once and never changed.
- Every later feature that stores something must say how it merges.

## To check before accepting

With a test build, on two phones; if it fails, this decision is reviewed:

- a phone sees, in a Google Drive folder, a file written by the other one,
  and how long it takes. ADR 0012 only needs a phone to see its own files;
- a folder shared between two Google accounts is offered by Android's
  folder picker, for two people with a car in common;
- the same with Nextcloud.

## Questions for the maintainer

1. **Who is it for?** (a) one person with two devices, or (b) two people who
   both log. Recommended: build the rules for (b), which cover (a).
2. **The same record changed on both phones:** (a) the latest wins, silently;
   (b) the latest wins and the other version is shown, to choose again.
   Recommended: (a) first, with a line saying what was replaced.
3. **A car deleted on one phone while the other logs a maintenance in it:**
   (a) it stays deleted; (b) it comes back with its history. Recommended:
   (b), nothing logged is lost without a person deciding it.
4. **The same plate added on both phones:** (a) made one car, with both
   histories; (b) the person is asked. Recommended: (b), because the details
   can differ.
5. **First sync with records that differ and have no stamp**, such as a
   backup restored on phone 2, then changed on both: ask which phone is
   right for all of them (recommended), or record by record.
6. **Encryption (#148):** before the sync, or after. Recommended: before if
   the answer to question 1 is (b), since adding it later changes the format
   of files that several phones read.
