# Automatic backup

[Français](AUTOMATIC_BACKUP.fr.md)

Revizo can save your cars by itself, in a folder you choose, each time
something changed. If the folder belongs to an app such as Google Drive,
that app sends the files online: lose the phone, and your cars are still
there.

Revizo has no account and sends nothing itself. It writes a file in the
folder, and the app the folder belongs to does the rest.

**A folder that stays on the phone does not protect you if you lose the
phone.** It helps after a mistake or an uninstall only.

## Turn it on with Google Drive

You need the Google Drive app, installed and signed in.

1. In Google Drive, create a folder for Revizo, for example "Revizo".
2. In Revizo, open **Settings → Data and backup**. Under **Automatic
   backup**, tap **Choose a folder**, then **Continue**.
3. Android's folder screen opens. Tap **☰**, at the top left, then
   **Drive**, then **My Drive**, and open your folder.
4. Tap **Use this folder**, then **Allow**. Revizo gets access to this
   folder only.

Revizo writes a first backup and reads it back. When it worked, "Automatic
backup is on" shows, and the section says where the files go: "In Drive".

If it says **On this phone only**, you chose a folder of the phone: tap
**Change the folder** and start again from step 3.

## Check that the files arrive

Open Google Drive, or [drive.google.com](https://drive.google.com) on a
computer, then your folder. A file such as
`revizo-auto-2026-12-30-1842-7f3a.json` is there: the date, the time, and a
code for your phone. Its size is not 0.

Look again after a few days. In Revizo, **Settings → Data and backup** shows
the date of the last backup.

## What Revizo does

- It makes a backup when you leave the app, if a car, a maintenance, a test
  or a part changed. Nothing changed: no file. Nothing happens while Revizo
  is closed.
- Each backup is a new file. Revizo reads it back, and only then deletes its
  own older ones. **Backups kept** says which ones stay: **The last 5
  days** (the latest file of each of the last 5 days that have one), or
  **Only the latest**.
- It never touches another file of the folder, nor the backups of another
  phone. Two phones can use the same folder.
- With no car in the garage, it makes no backup: an empty garage never
  takes the place of a full one.

The files hold your plates and VINs in clear text: do not share the folder.

## When it does not work

- **Last backup not confirmed yet**: Revizo could not read the file back,
  for example offline. It tries again the next time you open or leave the
  app. There is nothing to do.
- **No backup since…**, in red, in the settings and above your cars:
  changes have waited for 7 days or more. Open the app the folder belongs
  to and check that you are signed in and that there is room left. If the
  folder was moved or deleted, tap **Change the folder**.
- **Revizo cannot write to this folder**: the app refused the file. Try
  again, or choose another folder. From Android 11, Android refuses the root
  of the storage and the Download folder.

You can always save a backup by hand, with **Save a backup**.

## Restore on a new phone

1. Install Revizo and, on the new phone, the Google Drive app. Sign in.
2. In Revizo, open **Settings → Data and backup → Choose a backup file**.
   On the first start, add nothing: skip the first car.
3. In Android's file screen, tap **☰**, then **Drive**, and open your
   folder. Choose the file with the latest date.
4. Revizo shows how many cars it holds and asks before replacing those of
   the phone.
5. Turn the automatic backup on again: the new phone needs its own access
   to the folder. The files of the old phone stay there; delete them
   yourself once you no longer need them.

If your cars came with a direct transfer from the old phone, there is nothing
to restore, but the folder still needs your permission: tap **Change the
folder** and choose it again.

A car deleted by mistake yesterday? Restore the file of the day before.
Restoring replaces everything: what you logged since is lost.

## Turn it off

**Settings → Data and backup → Turn off**. Revizo gives its access to the
folder back. The files stay.

## Other apps

- **Google Drive**: works, tried on a Samsung Galaxy S26 with Revizo 0.10.0
  (30 December 2026), after a restart and without network too. After your
  first backup, check on drive.google.com that the file is there and is not
  empty.
- **Nextcloud**: its app offers its folders in the same screen, under **☰**.
  **It was not tried with Revizo.** If you use it, check that the files
  arrive and are not empty, and
  [tell us](https://github.com/FlorianRuen/Revizo/issues/new/choose) what
  you see.
- Any other app that offers its folders in Android's screen may work. Not
  all of them do.
