# 0018. Reminders asked for: per maintenance and per car

- Status: Implemented
- Roadmap: v0.5.0, "Reminders asked for, not guessed"
- ADRs: [0002](../adr/0002-units-money-dates-mileage.md) (dates, mileage), [0003](../adr/0003-data-model.md) (data model), [0007](../adr/0007-json-backups.md) (backups), [0011](../adr/0011-local-notifications.md) (notifications)
- Specs: replaces R1, R5, R6 and R8 to R10 of [0017](0017-reminders.md); keeps its R2 to R4, R7 and R11. See also [0012](0012-car-screen.md), [0014](0014-roadworthiness-due-date.md), [0016](0016-roadworthiness-tests.md)
- Date: 2026-12-19

## Problem

In v0.4.0 (spec 0017), every operation logged that has a default interval
gets a due date and, once notifications are on, reminders on every car.
People log the maintenance they did, not a plan: the defaults are guesses
for their car, so the notifications may be wrong and many (#82). The
roadworthiness test is different: its date is set by law and easy to
remind.

## Goals

- A maintenance reminder exists only when the person asks for it, when
  logging the maintenance, with the frequency they choose.
- The roadworthiness test reminder is turned on per car.
- Settings turns notifications on or off, sets when the test reminders
  come, and lists the reminders set.

## Non-goals

- Default intervals applied without being asked: R1 of 0017 becomes a
  prefill only.
- A delay per reminder: maintenance reminders come 1 week before and on
  the day; test reminders at the delays of Settings.
- Notifications once late (as 0017).

## Behaviour

### Maintenance reminders

- **R1.** The maintenance editor has a **Remind me of the next one**
  switch, after the operations, off for a new maintenance. On, it shows
  **Every … months** and **Every … km**, at least one filled. They are
  prefilled with the common value of 0017's R1 table for the first
  operation that has one (oil change: 12 months, 15,000 km), or empty
  (brake pads). The hint says to check the service book. Not shown for a
  roadworthiness test (R6).
- **R2.** The reminder belongs to that maintenance entry, for all its
  operations: "Oil change, Oil filter". Its due date and mileage are those
  of 0017's R2 to R4, from this entry's date and mileage: 12 months or
  15,000 km from an oil change on 2 Mar 2026 at 84,200 km: **By 2 Mar 2027
  or 99,200 km**.
- **R3.** A reminder ends when a later maintenance of the same car (by
  history order) has one of its operations: that maintenance was done
  again. Logging it, the editor turns **Remind me of the next one** on,
  prefilled with the ended reminder's frequency; the person can change it
  or turn it off.
- **R4.** A car's **Next maintenance** card lists the car's active
  reminders, soonest first: icon of the first operation, the operations,
  "By 2 Mar 2027 or 99,200 km", in amber when soon and red when late
  (0017 R4). With none: "Turn on Remind me of the next one when you log a
  maintenance." Tapping one opens the reminder dialog (R5).
- **R5.** The reminder dialog shows the operations and the maintenance's
  date, **Every … months** and **Every … km**, with **Delete** and **OK**.
  Delete removes the reminder (the maintenance stays). Both fields empty
  are refused: "Enter a distance or a number of months".

### Roadworthiness test reminders

- **R6.** A car has a **Remind me of the roadworthiness test** switch, off
  by default: in the car's editor, and in the editor of a roadworthiness
  test, where it is the same setting. On, the test's date of spec 0014 and
  0016, re-inspections included, gets notifications.

### Settings and notifications

- **R7.** Settings → **Reminders** (row in the App card): the
  **Notifications** switch, the permission and its refusal, as 0017 R7.
  The row's subtitle is **On** or **Off**.
- **R8.** **Roadworthiness test**: when, the delays of 0017 R8 (6 months …
  the day itself; 3 months, 1 month, 1 week by default).
- **R9.** **Reminders set**: every car with the test reminder on ("Clio:
  Roadworthiness test", "By 13 May 2027", with a switch to turn it off),
  then every active maintenance reminder ("Clio: Oil change, Oil filter",
  "By 2 Mar 2027 or 99,200 km"; tapping one opens the dialog of R5).
  With none: "No reminder yet. Turn one on when you log a maintenance or
  in a car's editor."
- **R10.** A notification comes at 9:00:
  - for a maintenance reminder with a date (0017 R3), 1 week before its
    due date and on the day, when still to come;
  - for a car with the test reminder on, on the day of each delay of R8
    before the test's date.

  Texts and tap as 0017 R10. 0017 R11 (12 months, at most 100, scheduled
  again on start, resume and change) stays.

### From v0.4.0

- **R11.** An interval changed by hand in v0.4.0 (a row of
  `service_intervals` with a value) becomes a reminder on the car's latest
  maintenance with that operation, with its frequency, unless that
  maintenance already has one. Rows turned off, and operations never
  changed, give nothing. The car list of v0.4.0's Reminders page is
  dropped: no car has the test reminder on after the update.

### Examples

Today 19 Dec 2026; Clio, 12,900 km a year.

| Logged | Reminder | Due | Notifications |
| --- | --- | --- | --- |
| Oil change + oil filter, 2 Mar 2026, 84,200 km | every 12 months or 15,000 km | By 2 Mar 2027 or 99,200 km | 23 Feb 2027 and 2 Mar 2027, 9:00 |
| Brake pads, 11 Feb 2025, 69,800 km | every 40,000 km | At 109,800 km (around 25 Feb 2028) | none within 12 months |
| Tyres, 2 Mar 2026 | none | — | none |
| Oil change, 2 Mar 2027, 97,000 km, after the first | offered again: every 12 months or 15,000 km | By 2 Mar 2028 or 112,000 km; the first reminder ends | 24 Feb and 2 Mar 2028 |
| Roadworthiness test 14 May 2025, test reminder on | spec 0014 | By 13 May 2027 | 13 Feb, 13 Apr, 6 May 2027 |

## Data

- **Stored, in the database and in backups**:
  - on a maintenance entry, `remind_every_months` and `remind_every_km`
    (both nullable; both null: no reminder);
  - on a car, `remind_roadworthiness` (bool, false by default).
  - Database schema 4: the three columns; the migration applies R11, then
    drops `service_intervals`. Backups version 3: `remindEveryMonths`,
    `remindEveryKm` on entries, `remindRoadworthiness` on cars; a version
    2 file's `intervals` are converted as R11.
- **Stored on the phone only**: the main switch and the test delays. The
  per-car switches of v0.4.0 (`reminders.mutedVehicles`) are removed.
- **Computed**: whether a reminder is active (R3), due dates and states,
  the notifications.

## Screens and text

| Key | English | French |
| --- | --- | --- |
| `reminderSwitch` | Remind me of the next one | Me rappeler le prochain |
| `reminderEveryMonths` | Every … months | Tous les … mois |
| `reminderEveryKm` | Every … km | Tous les … km |
| `reminderHint` | Check your service book: it gives your car's intervals. | Vérifiez votre carnet d'entretien : il donne les intervalles de votre voiture. |
| `reminderEmpty` | Enter a distance or a number of months | Saisissez une distance ou un nombre de mois |
| `reminderDelete` | Delete | Supprimer |
| `reminderOf` | Maintenance of {date} | Entretien du {date} |
| `nextMaintenanceEmpty` | Turn on Remind me of the next one when you log a maintenance. | Activez Me rappeler le prochain en notant un entretien. |
| `remindRoadworthiness` | Remind me of the roadworthiness test | Me rappeler le contrôle technique |
| `remindersSubtitleOn` | On | Activés |
| `remindersTestWhen` | Roadworthiness test | Contrôle technique |
| `remindersSet` | Reminders set | Rappels en place |
| `remindersNone` | No reminder yet. Turn one on when you log a maintenance or in a car's editor. | Aucun rappel pour l'instant. Activez-en un en notant un entretien ou dans la fiche d'une voiture. |

Removed: `intervalTitle`, `intervalKm`, `intervalMonths`, `intervalDefault`,
`intervalOff`, `intervalAdd`, `intervalHint`, `remindersCars`.

## Edge cases

- An entry edited: its reminder is edited with it; its date or mileage
  changed moves the due date.
- An entry deleted: its reminder goes; an earlier one it had ended comes
  back (R3 is computed).
- A later maintenance dated before (an old invoice logged now): history
  order decides (spec 0006), so it does not end a newer reminder.
- A car without a distance per year: a km-only reminder shows its mileage
  and raises no notification (0017 R3).
- A restored backup: reminders and test switches come back; the phone's
  main switch and delays stay.

## Acceptance criteria

- [x] **AC1.** The examples, in `revizo_core` tests (R2, R3, R10, R11).
- [x] **AC2.** Schema 3 → 4 migration applies R11 and keeps the entries;
  backups version 3 round trip; a version 2 file converts its intervals.
- [x] **AC3.** The editor's switch, its prefill (R1, R3), the card and the
  dialog (R4, R5), the test switch in the car's and test's editors (R6),
  the Reminders page (R7 to R9): widget tests.
- [x] **AC4.** The scheduler plans what `revizo_core` gives, with a fake
  plugin (R10).
- [ ] **AC5.** On a phone, as 0017 AC6 (maintainer).

## Open questions

None.

## Decisions

- 2026-12-19 (maintainer, #82): two kinds of reminders. The test reminder
  with delays before the deadline; the maintenance reminder set when
  logging it, with its own frequency; Settings turns notifications off
  and lists the reminders.
- 2026-12-19 (maintainer, #82): one reminder per maintenance entry;
  frequency prefilled; the test reminder off by default; offered again,
  prefilled, on the next maintenance of the same kind; the intervals
  changed by hand in v0.4.0 kept.
- 2026-12-19 (maintainer, #82): maintenance notifications 1 week before
  and on the day; tapping a reminder in Settings opens it to change its
  frequency or delete it.
- 2026-12-19 (agent): the prefill uses the first operation with a common
  value; a reminder ends when one of its operations is done again (R3);
  the test switch is car data, in backups; test reminders show in
  Settings' list with a switch.

## Implementation notes

- `revizo_core`: `MaintenanceEntry.reminder` (`ServiceInterval?`),
  `Vehicle.remindRoadworthiness`; `ActiveReminder.of` (R3) replacing
  `MaintenanceDue.of`; `ReminderPlanner` with fixed maintenance delays;
  `ServiceIntervals.defaultFor` kept for the prefill only.
- `revizo_data`: schema 4 and its migration, backups version 3.
- `app`: the editor's section, the card and dialog, the car editor's
  switch, the Reminders page.
