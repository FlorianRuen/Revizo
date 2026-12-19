# 0016. Roadworthiness tests and their result

- Status: Implemented; R1 to R3 and R7 replaced by [0019](0019-roadworthiness-record.md)
- Roadmap: v0.4.0, "Roadworthiness test section"
- ADRs: [0002](../adr/0002-units-money-dates-mileage.md) (dates), [0003](../adr/0003-data-model.md) (data model), [0007](../adr/0007-json-backups.md) (backups)
- Specs: [0006](0006-maintenance.md) (maintenance entries), [0012](0012-car-screen.md) (the car's page), [0014](0014-roadworthiness-due-date.md) (the due date)
- Date: 2026-12-19

## Problem

A roadworthiness test (contrôle technique) is logged today as a maintenance
with the "Roadworthiness test" operation, among the others. Its result is
not recorded. After a failed test, the car has 2 months for its
re-inspection (contre-visite), and spec 0014 shows the 2-year date as if
the test had passed. People want to see their tests in one place and log
one in a tap (#70).

## Goals

- A **Roadworthiness test** section on a car's page: the tests logged,
  and a button to log one.
- The result of a test: passed, failed with major defects, failed with
  critical defects.
- After a failed test, the due date is the re-inspection's.

## Non-goals

- Reminders before the date: spec 0017 (#13).
- The list of defects, the test centre's report, a photo of it (#14).
- Tests of other countries; motorbikes, vans (spec 0014, R6).

## The law

From service-public.gouv.fr, "Contrôle technique d'une voiture (catégorie
M1)" ([F33354](https://www.service-public.gouv.fr/particuliers/vosdroits/F33354),
checked on 2026-01-01 by the site, read on 2026-12-19):

- Three results: **favorable** (A), when there is no major and no
  critical defect; **défavorable pour défaillances majeures** (S), with at
  least one major defect and no critical one; **défavorable pour
  défaillances critiques** (R), with at least one critical defect. Minor
  defects do not change the result.
- After S or R, a re-inspection must be done within 2 months of the test:
  tested on 14 May 2026, re-inspection by 13 July 2026.
- After R, the test is valid only on its day: the car may not be driven
  after it until it is repaired.
- A favorable re-inspection is valid 2 years from the date of the failed
  test, not from the re-inspection: tested on 5 June 2026 (failed),
  re-inspected on 4 July 2026, valid until 4 June 2028.

The page does not say what happens when the re-inspection is late or
fails again; see R5.

## Behaviour

- **R1.** A car's page has a **Roadworthiness test** card, after the
  summary, for every car. It lists the tests logged (entries with the
  "Roadworthiness test" operation), newest first: date, mileage and
  result, "14 May 2026 · 84,200 km · Failed: major defects". A test
  without a result shows date and mileage only. Tapping one opens the
  entry (spec 0006). With none: "No test logged yet."
- **R2.** The card ends with **Log a test**: it opens a new maintenance
  for the car with the "Roadworthiness test" operation chosen and the
  result **Passed**.
- **R3.** In a maintenance's editor, when "Roadworthiness test" is chosen,
  a **Result** field shows: Not said, Passed, Failed: major defects,
  Failed: critical defects. Choosing the operation in a new maintenance
  sets **Passed**; removing it clears the result. The entry's page shows
  the result.
- **R4.** Spec 0014's due date takes the result into account. When the
  last counted test (spec 0014, R3) failed and none of the tests of its
  2 months (its re-inspections) is passed or without a result, the due
  date is the re-inspection's: the day before the 2-month mark of the
  failed test. The summary then shows "Re-inspection by 13 Jul 2026",
  in amber, and in red after it: "Re-inspection overdue: due by
  13 Jul 2026". Once a re-inspection passes, the date is 2 years from the
  failed test, as today (spec 0014, R2).
- **R5.** A re-inspection that fails again leaves the re-inspection's date
  as it was: the 2 months still count from the first test. A test after
  those 2 months is a new test (spec 0014, R3), with its own result.
- **R6.** After a test failed with critical defects, until a re-inspection
  passes, the summary adds a line in red: "Critical defects: do not drive
  until repaired".
- **R7.** Tests logged before this version have no result: they count as
  passed, so their due date does not change.

### Examples

| Tests logged (result) | Today | Shown |
| --- | --- | --- |
| 14 May 2025 (passed) | 18 Dec 2026 | Next roadworthiness test by 13 May 2027 |
| 14 May 2026 (major) | 20 May 2026 | Re-inspection by 13 Jul 2026, amber |
| 14 May 2026 (major) | 14 Jul 2026 | Re-inspection overdue: due by 13 Jul 2026, red |
| 5 Jun 2026 (major), 4 Jul 2026 (passed) | 18 Dec 2026 | Next roadworthiness test by 4 Jun 2028 |
| 14 May 2026 (critical) | 15 May 2026 | Re-inspection by 13 Jul 2026, and Critical defects: do not drive until repaired |
| 14 May 2026 (major), 1 Jun 2026 (major) | 2 Jun 2026 | Re-inspection by 13 Jul 2026 |
| 14 May 2026 (major), 20 Jul 2026 (passed) | 18 Dec 2026 | Next roadworthiness test by 19 Jul 2028 |
| 14 May 2025 (no result) | 18 Dec 2026 | Next roadworthiness test by 13 May 2027 |

## Data

- **Stored**: a maintenance entry gets a `testResult`, empty or one of
  `passed`, `failedMajor`, `failedCritical`. It is empty when the entry
  has no "Roadworthiness test" operation. Database schema 2: a nullable
  text column `test_result` on maintenance entries; the migration adds it
  empty, so existing tests have no result (R7).
- **Backups**: version 2 of the file, with `testResult` on each entry
  (absent or `null` when empty). Version 1 files are still read, with no
  result. A version 2 file is refused by older Revizo, with the message
  asking to update (ADR 0007).
- **Computed**: the list of tests, the due date and its kind, never stored.

## Screens and text

The card is a `SectionCard` like the others of the car's page, with
`Icons.fact_check_outlined`. The result field is a dropdown under the
operations.

| Key | English | French |
| --- | --- | --- |
| `testsTitle` | Roadworthiness test | Contrôle technique |
| `testsEmpty` | No test logged yet. | Aucun contrôle enregistré. |
| `testsLog` | Log a test | Enregistrer un contrôle |
| `testResult` | Result | Résultat |
| `testResultNone` | Not said | Non précisé |
| `testResultPassed` | Passed | Favorable |
| `testResultFailedMajor` | Failed: major defects | Défavorable : défaillances majeures |
| `testResultFailedCritical` | Failed: critical defects | Défavorable : défaillances critiques |
| `roadworthinessReinspection` | Re-inspection by {date} | Contre-visite avant le {date} |
| `roadworthinessReinspectionLate` | Re-inspection overdue: due by {date} | Contre-visite en retard : avant le {date} |
| `roadworthinessCritical` | Critical defects: do not drive until repaired | Défaillances critiques : ne roulez pas avant réparation |

## Edge cases

- A foreign plate: the card lists the tests, but no date shows (spec
  0014, R6).
- A maintenance with the test and other operations: listed in the card
  as a test.
- Restoring a version 1 backup: tests come back with no result.
- Editing an old test to set "Failed": the due date changes at once.

## Acceptance criteria

- [x] **AC1.** The card lists the tests newest first with their result,
  and opens one; "No test logged yet." with none (R1).
- [x] **AC2.** **Log a test** opens the editor with the operation and
  Passed; the result is saved (R2, R3).
- [x] **AC3.** Every example above, in `revizo_core` tests (R4 to R7).
- [x] **AC4.** The migration from schema 1 keeps every entry, with no
  result; backups of version 1 and 2 restore (Data).

## Open questions

None.

## Decisions

- 2026-12-19 (maintainer, in the brief): a section to log a test with
  date, mileage, result (passed, or failed with a re-inspection), garage,
  cost and note; the due date takes it into account (re-inspection within
  2 months); tests already logged stay and count.
- 2026-12-19 (agent): a test stays a maintenance entry with the
  operation, plus its result, so that garage, cost and notes, the history
  and backups work as today; no separate table.
- 2026-12-19 (agent): the three results of the law, so that a critical
  failure can warn not to drive (R6). "Not said" exists for tests logged
  before, which count as passed (R7).
- 2026-12-19 (agent): a re-inspection that fails again keeps the first
  test's deadline (R5). The law's page is silent; this is the safer
  reading, and the person sees the date to check with their centre.
- 2026-12-19 (agent): the card shows for every car, since tests can be
  logged for any; the date stays French-only (spec 0014).

## Implementation notes

- `revizo_core`: `RoadworthinessResult` enum with stable keys;
  `MaintenanceEntry.testResult`; `RoadworthinessDue.of` returns a
  `RoadworthinessDate` with `reinspection` and `critical`.
- `revizo_data`: schema 2 and its migration (`drift_dev make-migrations`),
  backup version 2.
- `app`: the card in `vehicle_screen.dart`, the field in
  `entry_editor.dart`, the route `newEntry` with `?test=1`.
