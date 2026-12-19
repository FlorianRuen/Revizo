# 0019. The roadworthiness test, its own record

- Status: Implemented
- Roadmap: v0.5.0, "Roadworthiness test as its own record"
- ADRs: [0002](../adr/0002-units-money-dates-mileage.md) (dates, mileage, money), [0003](../adr/0003-data-model.md) (data model), [0007](../adr/0007-json-backups.md) (backups)
- Specs: replaces R1 to R3 and R7 of [0016](0016-roadworthiness-tests.md) and R2's "a test is an entry with the operation" and R3 of [0014](0014-roadworthiness-due-date.md); keeps their other rules. See also [0018](0018-reminders-opt-in.md) R6, [0006](0006-maintenance-log.md) (history), [0012](0012-car-screen.md) (car page, chart)
- Date: 2026-12-19

## Problem

Since v0.3.0 a roadworthiness test is a maintenance entry with a
"Roadworthiness test" operation (#86). **Log a test** opens the
maintenance editor, with what was done, the garage and parts fitted; the
test shows in the history like an oil change, and a test can have parts
fitted. A test is a legal inspection, not a maintenance: it has a centre,
a result, and maybe a re-inspection, and it sets the next due date and its
reminders.

## Goals

- A test is recorded apart: date, mileage, result, and optional centre,
  centre location, cost and note.
- A failed test's re-inspection is a separate visit, linked to it.
- The Roadworthiness test section shows the tests, their re-inspections
  and their status; the due date and reminders come from there.
- Tests leave the history, the maintenance editor and parts fitted.

## Non-goals

- Defects one by one (the report's list): a note is enough.
- Other countries' rules (spec 0014, R6).

## Behaviour

- **R1.** A **test** has: date, mileage, result (**Passed**, **Failed:
  major defects**, **Failed: critical defects**), and optional **Test
  centre** (name), **Location** (town or address), **Cost**, **Note**. A
  **re-inspection** has the same fields and belongs to a failed test.
- **R2.** The car's **Roadworthiness test** section lists the tests,
  newest first: "14 May 2026 · 84,200 km", result, and centre if known.
  Under a failed test, its re-inspections, then its status:
  - "Re-inspection by 13 Jul 2026" (amber; red once past: "Re-inspection
    overdue: due by 13 Jul 2026") while none passed, with **Log the
    re-inspection**;
  - "Re-inspection passed on 4 Jul 2026" once one passed.
  - After critical defects, until a re-inspection passes: "Critical
    defects: do not drive until repaired", in red.
  The section ends with **Log a test**. With none: "No test logged yet."
- **R3.** **Log a test** opens the test editor: date (today), mileage (the
  car's), result (Passed), the optional fields, and **Remind me of the
  roadworthiness test** (spec 0018, R6). **Log the re-inspection** opens
  the same editor titled **Re-inspection**, linked to the test, with the
  test's centre and location prefilled. Tapping a test or re-inspection
  opens it in the editor, with **Delete** in its menu; deleting a test
  deletes its re-inspections.
- **R4.** A test's or re-inspection's mileage raises the car's mileage as a
  maintenance does (spec 0006), and is a point of the mileage chart and
  of the distance per year (spec 0012).
- **R5.** The due date (spec 0014, 0016): the last **test** (not
  re-inspection) counts.
  - Passed: 2 years from it, the day before (14 May 2025 → 13 May 2027).
  - Failed, a re-inspection passed: 2 years from the failed test
    (5 Jun 2026 → 4 Jun 2028).
  - Failed, none passed: the re-inspection's date, the day before the
    2-month mark (14 May 2026 → 13 Jul 2026).
  Soon and late, the first test from the first registration, and the cars
  left out are as spec 0014. A failed re-inspection keeps the date.
- **R6.** Tests and re-inspections are not in the history, the maintenance
  editor's operations, an entry's parts fitted, or a part's "fitted
  during".
- **R7.** Existing tests (schema 5, backups version 4): each maintenance
  with the "Roadworthiness test" operation becomes a test with its date,
  mileage, result (none said counts as Passed), cost, note (its notes, and
  its description if any) and garage name as centre. A test within the 2
  months after a converted test (spec 0014, R3) becomes its re-inspection.
  An entry with other operations too stays a maintenance without the test
  operation and without its cost (the cost goes to the test); otherwise it
  is removed, and parts fitted during it lose the link.

### Examples

| Logged | Today | Section shows |
| --- | --- | --- |
| Test 14 May 2025, passed, Autosur, Lyon 3e | 19 Dec 2026 | 14 May 2025 · 76,000 km, Passed, Autosur; next by 13 May 2027 |
| Test 14 May 2026, failed major | 20 May 2026 | Re-inspection by 13 Jul 2026, amber; Log the re-inspection |
| Test 5 Jun 2026 failed major; re-inspection 4 Jul 2026 passed | 19 Dec 2026 | Re-inspection passed on 4 Jul 2026; next by 4 Jun 2028 |
| Test 14 May 2026 failed critical | 15 May 2026 | Re-inspection by 13 Jul 2026; Critical defects: do not drive until repaired |
| Entry 14 May 2025 "Roadworthiness test, Wipers", 95 €, Autosur (v0.4) | after the update | a test 14 May 2025, 95 €, Autosur; a maintenance 14 May 2025 "Wipers", no cost |

## Data

- **Stored, in the database and in backups**: a test, table
  `roadworthiness_tests` (schema 5): `id` (UUID), `vehicle_id` (deleted
  with the car), `date`, `mileage`, `result`, `centre`, `location`,
  `cost_cents`, `notes`, `reinspection_of` (a test's id, or null; deleted
  with it). Backups version 4: a `tests` list; older files convert as R7.
- `maintenance_entries.test_result` stays, unused, in the database; it is
  no longer in backups.
- **Computed**: re-inspection status, due date, the readings of the chart.

## Screens and text

| Key | English | French |
| --- | --- | --- |
| `testNew` | New roadworthiness test | Nouveau contrôle technique |
| `testEdit` | Roadworthiness test | Contrôle technique |
| `reinspectionNew` | Re-inspection | Contre-visite |
| `testCentre` | Test centre | Centre de contrôle |
| `testLocation` | Location | Lieu |
| `testLocationHint` | Town or address | Ville ou adresse |
| `reinspectionLog` | Log the re-inspection | Enregistrer la contre-visite |
| `reinspectionPassedOn` | Re-inspection passed on {date} | Contre-visite favorable le {date} |
| `testDeleteConfirm` | Delete this test and its re-inspections? | Supprimer ce contrôle et ses contre-visites ? |
| `reinspectionDeleteConfirm` | Delete this re-inspection? | Supprimer cette contre-visite ? |
| `testNotFound` | This test no longer exists. | Ce contrôle n’existe plus. |

The existing texts of spec 0016 (results, "Re-inspection by…",
"Critical defects…", "Log a test", "No test logged yet") are kept.

## Edge cases

- A re-inspection dated before its test, or more than 2 months after:
  allowed (people log what happened); it still belongs to that test.
- A test logged with a mileage lower than the car's: the car's stays
  (spec 0006).
- Two tests the same day: both shown; the later id counts.
- A backup restored: tests and re-inspections come back with their link.

## Acceptance criteria

- [ ] **AC1.** R5 and the examples, in `revizo_core`.
- [ ] **AC2.** R7: the migration from schema 4 and the conversion of a
  version 3 backup, with an entry with only the test and one with other
  operations; a test in the 2 months becomes a re-inspection.
- [ ] **AC3.** The section, the editor, the re-inspection, deleting, the
  car's mileage raised, and no test in the history or the operations:
  widget tests.
- [ ] **AC4.** Reminders (spec 0018) use the tests.

## Open questions

None.

## Decisions

- 2026-12-19 (maintainer, #86): a test is its own record; centre, cost,
  and the centre's location optional; its mileage counts for the car and
  the chart; the re-inspection a separate visit; no trace in the history.
- 2026-12-19 (agent, while building): the result is chosen with radio
  buttons (always one: "Not said" goes); the reminder switch is in the
  editor of a re-inspection too; only the last test's re-inspection can
  still be due; the deletion asks with its own text for a re-inspection.
- 2026-12-19 (agent): a test with no result said (from v0.4) counts as
  Passed (as spec 0016, R7); on conversion, an entry with other operations
  stays a maintenance and its cost goes to the test; a test within 2
  months of a converted one becomes its re-inspection.

## Implementation notes

- `revizo_core`: `RoadworthinessTest`, `RoadworthinessDue.of` from tests;
  `RoadworthinessTests.fromEntries` for R7; the "Roadworthiness test"
  catalogue item no longer offered for maintenance.
- `revizo_data`: schema 5 and its migration, backups version 4.
- `app`: the test editor and routes, the section, the chart's readings.
