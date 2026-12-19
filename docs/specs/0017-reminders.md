# 0017. Reminders: next maintenance and roadworthiness test

- Status: Implemented; R1, R5, R6 and R8 to R10 replaced by [0018](0018-reminders-opt-in.md)
- Roadmap: v0.4.0, "Reminders and notifications"
- ADRs: [0002](../adr/0002-units-money-dates-mileage.md) (dates, mileage), [0003](../adr/0003-data-model.md) (data model), [0007](../adr/0007-json-backups.md) (backups), [0011](../adr/0011-local-notifications.md) (notifications)
- Specs: [0012](0012-car-screen.md) (the car's page, distance per year), [0014](0014-roadworthiness-due-date.md) and [0016](0016-roadworthiness-tests.md) (the roadworthiness test), [0008](0008-settings.md) (Settings)
- Date: 2026-12-19

## Problem

The oil change is due every 15,000 km or every year, and the timing belt
at 120,000 km. People forget, and Revizo knows when each was last done
(#13). The roadworthiness test date of spec 0014 shows only when the car's
page is open. People want a notification some time before: 3 months,
1 month, 1 week.

## Goals

- For each car, the next due date of the operations it has done, from an
  interval per operation that the person can change.
- Notifications before those dates and before the roadworthiness test, at
  delays the person chooses, turned on in Settings and for each car.

## Non-goals

- The makers' service intervals per engine: they are not open data (#13).
  The defaults are common values, and the person sets those of their
  service book.
- A reminder for an operation never logged: log the last one first.
- Notifications after the date (late): the car's page shows them in red.
- Reading the mileage from the car: it is the one of the last maintenance,
  or the one typed (spec 0005).

## Behaviour

### Intervals and due dates

- **R1.** Each catalogue operation has a default interval, by distance,
  time or both:

  | Operation | Every |
  | --- | --- |
  | Oil change, oil filter, cabin filter | 15,000 km or 1 year |
  | Air filter | 30,000 km or 2 years |
  | Fuel filter, spark plugs | 60,000 km or 4 years |
  | Timing belt | 120,000 km or 5 years |
  | Coolant | 5 years |
  | Air conditioning | 2 years |

  The others (brakes, tyres, shock absorbers, battery, wipers, bulbs,
  clutch, other) wear with use and have none. The roadworthiness test has
  its own rule (spec 0014).
- **R2.** For a car, an operation is due when it has an interval and the
  car has a maintenance with it. Counted from the last one: by date, its
  date plus the months; by distance, its mileage plus the kilometres. Oil
  change on 2 Mar 2026 at 84,200 km: due by 2 Mar 2027 or at 99,200 km,
  whichever comes first.
- **R3.** A due distance becomes a date with the car's distance per year
  (spec 0012): from the car's last maintenance, its date and mileage.
  From 84,200 km on 2 Mar 2026, at 12,900 km a year, 99,200 km is reached
  around 1 May 2027 (15,000 km in 425 days). Without a distance per
  year, a distance-only interval has no date: it shows only its mileage
  and raises no notification.
- **R4.** The due date is the earlier of the two. It is **soon** from
  1 month before it, or from 1,000 km before the due mileage, and
  **late** after it, or once the car's mileage reaches the due mileage.
- **R5.** A car's page has a **Next maintenance** card, after the
  roadworthiness test section, listing the due operations, soonest first:
  icon, name and "By 2 Mar 2027 or 99,200 km" (only the parts known), in
  amber when soon, in red when late. With none: "Log a maintenance to see
  when it is next due."
- **R6.** Tapping one opens its interval for this car: **Every … km** and
  **Every … months**, both optional, with **Default** (R1) and **Off**.
  Off removes it from the card and from the notifications. An operation
  with no default (brakes…) gets an interval this way, from its own
  dialog reached by **Add a reminder** at the end of the card, which lists
  the logged operations without an interval.

### Notifications

- **R7.** Settings has a **Reminders** row, the last of the App card, opening a page. Its main
  switch, **Notifications**, is off at first. Turning it on asks Android
  for the permission (Android 13 and later), with a line before it:
  "Revizo will notify you before a maintenance or a roadworthiness test is
  due. Nothing leaves your phone." Refused: the switch stays off, and the
  page says "Notifications are blocked for Revizo." with **Open the
  phone's settings**. Allowed there, back in Revizo, they are on.
- **R8.** **When** lists the delays, several at once: 6 months, 3 months,
  2 months, 1 month, 2 weeks, 1 week, 3 days, 1 day, the day itself.
  Default: 3 months, 1 month, 1 week. Delays in months count calendar
  months back: 1 month before 13 May 2027 is 13 Apr 2027.
- **R9.** **Cars** lists the cars with a switch each, on by default. Off:
  no notification for that car; its page still shows its dates.
- **R10.** A notification comes at 9:00 on the day of each chosen delay
  before each due date of R4 (when it has a date) and before the
  roadworthiness test's date (spec 0014 and 0016, re-inspections
  included), when that day is still to come. Title "Clio: Oil change",
  text "By 2 Mar 2027 or 99,200 km"; for the test, "Clio: Roadworthiness
  test", "By 13 May 2027", or "Clio: Re-inspection", "By 13 Jul 2026". Tapping it opens the car's page.
- **R11.** Revizo schedules the next 12 months, at most 100 notifications,
  soonest first. It schedules them again when it starts or comes back,
  and when a car, a maintenance, an interval or a reminder setting
  changes (ADR 0011). Reset everything cancels them all.

### Examples

Today 19 Dec 2026; Clio, last maintenance 2 Mar 2026 at 84,200 km,
12,900 km a year; delays 3 months, 1 month, 1 week.

| Logged | Interval | Due | Notifications |
| --- | --- | --- | --- |
| Oil change 2 Mar 2026, 84,200 km | 15,000 km or 1 year | 2 Mar 2027 (99,200 km only around 1 May 2027): **By 2 Mar 2027 or 99,200 km** | 2 Feb 2027 and 23 Feb 2027 at 9:00 (2 Dec 2026 is past) |
| Timing belt 2 Mar 2026, 84,200 km | 120,000 km or 5 years | 2 Mar 2031 (by date; 204,200 km in 2035) | none within 12 months |
| Coolant 10 Jan 2022 | 5 years | 10 Jan 2027, soon | 3 Jan 2027 |
| Air filter 1 Jan 2024, 61,000 km | 30,000 km or 2 years | 1 Jan 2026: late, in red | none |
| Roadworthiness test 14 May 2025 | spec 0014 | 13 May 2027 | 13 Feb, 13 Apr, 6 May 2027 |

## Data

- **Stored, in the database and in backups**: the intervals changed for a
  car, one row per car and operation: `vehicle_id`, `item`, `every_km`
  (nullable), `every_months` (nullable), `enabled`. No row: the default
  of R1. Database schema 3: a new table `service_intervals`, deleted with
  its car. Backups: version 2 (spec 0016), with an `intervals` list;
  version 1 files have none.
- **Stored on the phone only** (settings, not in backups, like the theme):
  the main switch, the delays, the cars turned off.
- **Computed**: due dates, states, the notifications to schedule.

## Screens and text

| Key | English | French |
| --- | --- | --- |
| `nextMaintenance` | Next maintenance | Prochains entretiens |
| `nextMaintenanceEmpty` | Log a maintenance to see when it is next due. | Notez un entretien pour voir quand le prochain est dû. |
| `dueByDateOrKm` | By {date} or {mileage} | Avant le {date} ou {mileage} |
| `dueByDate` | By {date} | Avant le {date} |
| `dueAtKm` | At {mileage} | À {mileage} |
| `intervalTitle` | Every how long? | Tous les combien ? |
| `intervalKm` | Every … km | Tous les … km |
| `intervalMonths` | Every … months | Tous les … mois |
| `intervalDefault` | Default | Par défaut |
| `intervalOff` | Off | Désactivé |
| `intervalAdd` | Add a reminder | Ajouter un rappel |
| `intervalHint` | Check your service book: it gives your car's intervals. | Vérifiez votre carnet d'entretien : il donne les intervalles de votre voiture. |
| `remindersTitle` | Reminders | Rappels |
| `remindersSubtitleOff` | Off | Désactivés |
| `remindersNotifications` | Notifications | Notifications |
| `remindersExplain` | Revizo will notify you before a maintenance or a roadworthiness test is due. Nothing leaves your phone. | Revizo vous prévient avant qu'un entretien ou un contrôle technique soit dû. Rien ne quitte votre téléphone. |
| `remindersBlocked` | Notifications are blocked for Revizo. | Les notifications sont bloquées pour Revizo. |
| `remindersOpenSettings` | Open the phone's settings | Ouvrir les réglages du téléphone |
| `remindersWhen` | When | Quand |
| `remindersCars` | Cars | Voitures |
| `reminderDelay…` | 6 months before … the day itself | 6 mois avant … le jour même |
| `notificationTitle` | {car}: {operation} | {car} : {operation} |
| `notificationReinspection` | Re-inspection | Contre-visite |

## Edge cases

- A maintenance with a later date but a lower mileage: the last by date
  counts for both, as the history orders them (spec 0006).
- An interval of 0 or empty in both fields: refused, "Enter a distance or
  a number of months".
- The car's mileage typed higher than the due mileage: late at once.
- A restored backup: the intervals come back; the settings of this phone
  stay.
- A car deleted: its intervals go with it; its notifications are not
  scheduled again.
- Android 12 and older: no permission to ask; the switch turns on.

## Acceptance criteria

- [x] **AC1.** Every example above, in `revizo_core` tests (R1 to R4, R8,
  R10, R11).
- [x] **AC2.** The card lists the due operations with their state; an
  interval changed, set back to default or off is saved and shown (R5,
  R6, widget tests).
- [x] **AC3.** The switch asks for the permission; refused, the blocked
  line and the button show; delays and cars are saved (R7 to R9, widget
  tests with a fake plugin).
- [x] **AC4.** The scheduler cancels then schedules what `revizo_core`
  plans, at 9:00, with the texts and the car's route (R10, R11, with a
  fake plugin).
- [x] **AC5.** Intervals survive the migration to schema 3 and a backup
  round trip.
- [ ] **AC6.** On a phone: a notification arrives, opens the car, and
  survives a restart (maintainer, after the release).

## Open questions

None.

## Decisions

- 2026-12-18 (maintainer, #13): intervals per operation with defaults the
  person can change; the distance per year estimates when a mileage is
  reached; notifications need an ADR, no Play Services, off until turned
  on.
- 2026-12-19 (maintainer, v0.4.0 brief): delays to choose from a list,
  3 months, 1 month and 1 week by default; on for all and per car; the
  notification opens the car; the permission explained, a refusal handled.
- 2026-12-19 (agent): the defaults of R1, common values of French service
  books, conservative; wear parts have none. The hint says to check the
  service book.
- 2026-12-19 (agent): soon from 1 month or 1,000 km (R4), shorter than
  the 2 months of the roadworthiness test, since maintenance can wait a
  little.
- 2026-12-19 (agent): notifications at 9:00, not configurable; the next
  12 months only, at most 100 (Android limits alarms per app).
- 2026-12-19 (agent): no notification once late (Non-goals); the page
  shows it in red.
- 2026-12-19 (agent): per-car switches and delays are settings of the
  phone, not in backups; intervals are car data, in backups.
- 2026-12-19 (maintainer, #80): the **Reminders** row is the last row of
  the App card, after **Preferred shop**, with a separator; not a card of
  its own.

## Implementation notes

- `revizo_core`: `ServiceInterval`, `ServiceIntervals.defaultFor`,
  `MaintenanceDue.of`, `ReminderDelay`, `ReminderPlanner.plan`.
- `revizo_data`: schema 3, `service_intervals`, repository and backups.
- `app`: `notifications/` (plugin behind an interface, as Envelo),
  the Reminders page, the Next maintenance card and the interval dialog;
  Android manifest, desugaring, and a method channel to open the
  notification settings.
