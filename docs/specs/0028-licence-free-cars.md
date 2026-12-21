# 0028. The roadworthiness test of licence-free cars

- Status: Implemented
- Roadmap: v0.8.0, "Roadworthiness test of licence-free cars"
- ADRs: [0002](../adr/0002-units-money-dates-mileage.md) (dates), [0007](../adr/0007-json-backups.md) (backups)
- Specs: amends [0020](0020-roadworthiness-rule.md) (R1, R2, Data); keeps [0014](0014-roadworthiness-due-date.md), [0016](0016-roadworthiness-tests.md) and [0019](0019-roadworthiness-record.md)
- Date: 2026-12-21

## Problem

Light quadricycles (category L6e, "voitures sans permis": Aixam,
Chatenet, Ligier, Microcar, the Citroën Ami) have had their own
roadworthiness test since 2024. Revizo shows them the car rule, 4 years
then every 2 years, because their plate is French (#91). The date shown
is wrong for every one of them.

## Goals

- A fourth rule, for licence-free cars, with the right dates.
- Chosen by default for the known makes, with no setting.

## Non-goals

- The transition calendar for licence-free cars registered before 2021.
  The person logs their last test, and the 3 years count from it.
- Motorbikes and other categories (spec 0014).

## The law

Checked on 2026-12-21: service-public.gouv.fr
[F37538](https://www.service-public.gouv.fr/particuliers/vosdroits/F37538).
The first test is within the 6 months before the 5th anniversary of the
first registration, then every 3 years. A failed test is re-inspected
within 2 months, as for other cars.

## Behaviour

- **R1.** The car's editor gets a fourth option in **Roadworthiness
  test**, after the collection rule: **Licence-free car: 5 years, then
  every 3 years** (spec 0020, R1).
- **R2.** Until the person chooses (spec 0020, R2), a car with a
  French-format plate whose make is Aixam, Chatenet, Ligier or Microcar,
  or whose make is Citroën and model Ami, gets **Licence-free car**. The
  make and the model are compared without case or accents. The other
  defaults of spec 0020, R2 are unchanged; a plate that is not French
  still gives **Don't show**.
- **R3.** **Licence-free car**:
  - with a test logged, the next one is due by the day before the 3rd
    anniversary of the last test that counts (spec 0019, R5). Tested on
    14 May 2025: by 13 May 2028;
  - with no test logged, the first is due by the day before the 5th
    anniversary of the first registration. Registered on 2 Mar 2023: by
    1 Mar 2028. If that day has passed: "Log your last roadworthiness
    test to know when the next one is due" (spec 0014, R5);
  - with no first registration and no test: as the French rule with no
    first registration (spec 0014);
  - a failed test is re-inspected within 2 months (spec 0016, R4), and a
    passed re-inspection makes it valid 3 years from the failed test.
- **R4.** "Soon" and "late", the reminder and the Roadworthiness test
  section work as for the other rules (spec 0014, R4; spec 0018, R6).

### Examples

| Make, model | First registration | Rule chosen | Tests | Today | Shown |
| --- | --- | --- | --- | --- | --- |
| Aixam City | 2 Mar 2023 | none (default licence-free) | none | 21 Dec 2026 | Next roadworthiness test by 1 Mar 2028 |
| Citroën Ami | 15 Sep 2021 | none (default licence-free) | none | 21 Dec 2026 | Log your last roadworthiness test… (due by 14 Sep 2026, passed) |
| Ligier JS50 | 10 Jan 2019 | none (default licence-free) | 14 May 2025 | 21 Dec 2026 | Next roadworthiness test by 13 May 2028 |
| Microcar M.Go | 4 Apr 2020 | none (default licence-free) | 5 Jun 2026, failed: major; no re-inspection | 18 Jul 2026 | Re-inspection by 4 Aug 2026 |
| Renault Clio | 2 Mar 2019 | none (default French) | 14 May 2025 | 21 Dec 2026 | Next roadworthiness test by 13 May 2027 |
| Aixam City | 2 Mar 2023 | French rule | none | 21 Dec 2026 | Next roadworthiness test by 1 Mar 2027 |

## Data

- **Stored**: the car's `roadworthinessRule` gets a fourth key,
  `licence_free`. No schema change: the column is text.
- **Computed**: the default rule (R2) and the due date
  (`RoadworthinessDue.of`).
- **Backups**: version 8, which may hold `licence_free`. Files of
  versions 1 to 7 restore as before. An older app refuses a version 8
  file as made by a newer version (ADR 0007), instead of calling it
  invalid.

## Screens and text

**Car editor**: the fourth option of the **Roadworthiness test**
drop-down.

| Key | English | French |
| --- | --- | --- |
| `roadworthinessRuleLicenceFree` | Licence-free car: 5 years, then every 3 years | Voiture sans permis : 5 ans, puis tous les 3 ans |

## Edge cases

- A licence-free car typed with another make name ("Aixam Mega"): its
  make is still Aixam; a make not in the list gets the default of spec
  0020, and the person chooses the option.
- A make changed from Renault to Ligier before the person chose: the
  default follows (spec 0020, R2).
- A car registered before 2021 with no test logged: the 5th anniversary
  has passed; "Log your last roadworthiness test…" (non-goal: the
  transition calendar).
- A restored version 7 backup: no car has `licence_free`; the defaults
  apply.

## Acceptance criteria

- [x] **AC1.** R2 and R3 with the examples above, in `revizo_core`
  tests.
- [x] **AC2.** A version 8 backup keeps `licence_free`; a version 7 one
  restores as before.
- [x] **AC3.** The editor shows **Licence-free car** selected for a new
  Aixam with a French plate, and saves another option chosen.

## Open questions

None.

## Decisions

- 2026-12-21, #91: option A, a fourth rule chosen by default for Aixam,
  Chatenet, Ligier, Microcar and the Citroën Ami; the transition
  calendar is not covered (maintainer).

## Implementation notes

- `revizo_core`: the enum value and its key, the default from make and
  model, the due dates.
- `revizo_data`: backups version 8; tests.
- `app`: the option in the editor, its string, a widget test; user guide
  in both languages.
