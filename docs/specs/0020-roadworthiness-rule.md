# 0020. Which roadworthiness rule applies to a car

- Status: Implemented
- Roadmap: v0.5.0, "Roadworthiness rule per car: old plates and collection cars"
- ADRs: [0002](../adr/0002-units-money-dates-mileage.md) (dates), [0003](../adr/0003-data-model.md) (data model), [0007](../adr/0007-json-backups.md) (backups)
- Specs: replaces R6 and R7 of [0014](0014-roadworthiness-due-date.md) and its non-goal on collection cars; keeps its other rules and those of [0019](0019-roadworthiness-record.md). See also [0005](0005-vehicles.md) (the car's editor), [0018](0018-reminders-opt-in.md) R6 (the test's reminder)
- Date: 2026-12-20

## Problem

Revizo shows when the next roadworthiness test is due only for cars with a
French plate in the current format (`AB-123-CD`), and with the 2-year rule
(spec 0014, R6 and R7). Two kinds of cars get it wrong (#59):

- a car that kept a pre-2009 plate (`123 ABC 75`) is filed as "other", so
  nothing shows, although the French rule applies;
- a collection car, tested every 5 years when the registration certificate
  says "collection", is shown the 2-year rule.

## Goals

- Each car says which rule applies: the French rule, the collection rule,
  or none.
- By default, the rule comes from the plate and the first registration, as
  today.

## Non-goals

- Other countries' rules, motorbikes, taxis and VTC (spec 0014).
- Telling from the registration certificate that a car is a collection car:
  the person chooses.

## The law

Checked on 2026-12-18, spec 0014, "The law": service-public.gouv.fr
[F328](https://www.service-public.gouv.fr/particuliers/vosdroits/F328).
A car registered as a collection car is tested every 5 years; one put on
the road before 1 January 1960 is exempt. A failed test is re-inspected
within 2 months, as for other cars.

## Behaviour

- **R1.** The car's editor has a **Roadworthiness test** choice, with three
  options:
  - **French rule: 4 years, then every 2 years**;
  - **Collection car: every 5 years**;
  - **Don't show**.
- **R2.** Until the person chooses, the rule comes from the car (as spec
  0014 did): a French-format plate with a first registration in 1960 or
  later, or none, gives the French rule; a French-format plate with a first
  registration before 1960 gives **Collection car**; any other plate gives
  **Don't show**. The editor shows that option selected. If the plate or
  the first registration changes later, the default follows, until the
  person chooses.
- **R3.** Once the person chooses an option and saves, it stays, whatever
  the plate and the first registration.
- **R4.** **French rule**: spec 0014, R1 to R5, and spec 0019, whatever the
  plate and the first registration. A car put on the road before 1960 and
  set to the French rule is shown the 2-year rule.
- **R5.** **Collection car**:
  - put on the road before 1960: nothing shows (exempt);
  - otherwise, the next test is due by the day before the 5th anniversary
    of the last test that counts (spec 0019, R5). Tested on 14 May 2025:
    by 13 May 2030;
  - a failed test is re-inspected within 2 months (spec 0016, R4), and a
    passed re-inspection makes it valid 5 years from the failed test;
  - with no test logged: "Log your last roadworthiness test to know when
    the next one is due" (spec 0014, R5), since a collection car has
    always been tested before.
- **R6.** **Don't show**: the car's page shows no due date, no hint and no
  Roadworthiness test section, and the editor hides **Remind me of the
  roadworthiness test**; a reminder already set for the car stops being
  scheduled. The tests already logged are kept, and show again if the
  person chooses another rule.
- **R7.** "Soon" and "late" are unchanged (spec 0014, R4): amber from 2
  months before, red from the day after.

### Examples

| Plate | First registration | Rule chosen | Tests | Today | Shown |
| --- | --- | --- | --- | --- | --- |
| `AB-123-CD` | 2 Mar 2019 | none (default French) | 14 May 2025 | 18 Dec 2026 | Next roadworthiness test by 13 May 2027 |
| `123 ABC 75` | 12 Jun 2005 | none (default Don't show) | 14 May 2025 | 18 Dec 2026 | nothing |
| `123 ABC 75` | 12 Jun 2005 | French rule | 14 May 2025 | 18 Dec 2026 | Next roadworthiness test by 13 May 2027 |
| `AB-123-CD` | 3 Apr 1972 | Collection car | 14 May 2025 | 18 Dec 2026 | Next roadworthiness test by 13 May 2030 |
| `AB-123-CD` | 3 Apr 1972 | Collection car | 5 Jun 2026, failed: major; no re-inspection | 18 Jul 2026 | Re-inspection by 4 Aug 2026 |
| `AB-123-CD` | 3 Apr 1972 | Collection car | none | 18 Dec 2026 | Log your last roadworthiness test… |
| `AB-123-CD` | 8 Sep 1958 | none (default Collection car) | any | any | nothing (exempt) |
| `AB-123-CD` | 8 Sep 1958 | French rule | 14 May 2025 | 18 Dec 2026 | Next roadworthiness test by 13 May 2027 |

## Data

- **Stored**: on the car, `roadworthinessRule`, nullable: `french`,
  `collection` or `none`. `null` means "not chosen": the rule comes from the
  plate and the first registration (R2). Schema version 6, migration from 5:
  a new nullable column, `null` for every existing car, so nothing changes
  for them.
- **Computed**: the rule in force (R2) and the due date
  (`RoadworthinessDue.of` in `revizo_core`, with the rule in force).
- **Backups**: version 5, the car has `roadworthinessRule` (absent or
  `null` = not chosen). Files of versions 1 to 4 load with `null`. A newer
  app reads older files; an older app refuses a version 5 file, as it does
  today for any newer version.

## Screens and text

**Car editor** (spec 0005): in the part with the first registration and
**Remind me of the roadworthiness test**, a **Roadworthiness test** field
with the three options (a drop-down, like the fuel). The reminder switch
shows only when the option is not **Don't show**.

| Key | English | French |
| --- | --- | --- |
| `roadworthinessRule` | Roadworthiness test | Contrôle technique |
| `roadworthinessRuleFrench` | French rule: 4 years, then every 2 years | Règle française : 4 ans, puis tous les 2 ans |
| `roadworthinessRuleCollection` | Collection car: every 5 years | Véhicule de collection : tous les 5 ans |
| `roadworthinessRuleNone` | Don't show | Ne pas afficher |

The car's page, the reminders and the strings of specs 0014 and 0019 are
unchanged.

## Edge cases

- A car with no plate format known and no first registration: default
  **Don't show** if the plate is not French, **French rule** if it is.
- A car set to **Collection car** with no first registration: R5 without
  the exemption (the year is not known).
- A restored version 4 backup: every car is "not chosen", as after the
  migration.
- A reminder set (spec 0018, R6) on a car moved to **Don't show**: it is no
  longer scheduled, and comes back with the switch's value if the person
  chooses a rule again.

## Acceptance criteria

- [x] **AC1.** R2 to R5 with the examples above, in `revizo_core` tests.
- [x] **AC2.** Migration 5 → 6 keeps every car, with `roadworthinessRule`
  `null`, in a `revizo_data` test.
- [x] **AC3.** A version 5 backup keeps the rule; a version 4 backup loads
  with `null`.
- [x] **AC4.** The editor shows the default option from the plate, saves a
  chosen one, and hides the reminder switch on **Don't show**.
- [x] **AC5.** A car with an old plate set to the French rule shows its due
  date; a collection car shows 5 years.

## Open questions

None.

## Decisions

- 2026-12-20, #59: option A, a choice per car with three options, the
  default from the plate (maintainer). For v0.5.0.
- 2026-12-20 (agent, from the issue's option A): the default for a French
  plate put on the road before 1960 is **Collection car**, which shows
  nothing, as spec 0014, R7 did. `null` is stored until the person chooses,
  so the default follows a change of plate (R2).
- 2026-12-20 (agent, build): the drop-down sits after the VIN, just above
  **Remind me of the roadworthiness test**, so that the two settings of
  the test are together. Picking an option, even the one shown by
  default, stores it (R3).
- 2026-12-20 (agent, build): Settings → Reminders no longer lists the
  test reminder of a car on **Don't show**, since it is not scheduled
  (R6); the car keeps the switch's value.
- 2026-12-20 (agent, build): a backup whose `roadworthinessRule` is not
  one of the three keys is refused as invalid, like any other bad value.

- 2026-12-21, #91: a fourth rule, **Licence-free car**, and its default
  from the make and model: see spec 0028, which amends R1, R2 and the
  backups (version 8).

## Implementation notes

- `revizo_core`: a `RoadworthinessRule` enum, the field on `Vehicle`, a
  computed "rule in force", and `RoadworthinessDue.of` reading it.
- `revizo_data`: schema 6 and its migration, generated files, backups
  version 5, tests.
- `app`: the field in the car's editor, the section and reminders reading
  the rule in force, widget tests, user guide in both languages.
