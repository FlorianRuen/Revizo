# 0021. What a car costs, per year

- Status: Implemented
- Roadmap: v0.5.0, "Costs per car and per year"
- ADRs: [0002](../adr/0002-units-money-dates-mileage.md) (money), [0003](../adr/0003-data-model.md) (computed, not stored)
- Specs: [0006](0006-maintenance.md) (a maintenance's cost), [0012](0012-car-screen.md) (the car's page), [0019](0019-roadworthiness-record.md) (a test's cost)
- Date: 2026-12-20

## Problem

Each maintenance and each roadworthiness test can have a cost, but Revizo
never adds them up. People want to know what a car cost them this year and
the years before, to compare with another car or to decide whether to keep
it (#23). Many people do part of the work themselves: their costs are the
parts only, never the labour, so a total must say what it counts.

## Goals

- On a car's page, the costs entered, per calendar year, with a total.
- Maintenance and roadworthiness tests on separate lines.
- Nothing shown when no cost was entered, and a plain note on what is
  counted.

## Non-goals

- Costs of all cars together, per operation type, fuel, insurance,
  charts: later, if asked.
- Estimating the labour of work done by oneself.
- Other currencies (#19).

## Behaviour

- **R1.** The car's page has a **Costs** section only when at least one of
  its maintenances or roadworthiness tests (re-inspections included) has a
  cost. A cost of 0 € counts as entered.
- **R2.** The section starts with the total of every cost entered for the
  car: "Total: 1,234.50 €", and the year of the oldest cost: "since 2021".
- **R3.** Then one row per calendar year that has a cost, newest first: the
  year and its total. Under it, "Maintenance" and "Roadworthiness tests"
  with their amounts, each only when that year has such a cost. The year is
  the year of the maintenance's or test's date.
- **R4.** The section ends with a note: "Only the costs you entered are
  counted, so work you did yourself is counted without your time." When
  some maintenances of the car have no cost, it adds: "3 maintenances
  without a cost are not counted."
- **R5.** Amounts are formatted as everywhere else in Revizo (spec 0006),
  in euros.

### Examples

A car with:

| Date | What | Cost |
| --- | --- | --- |
| 12 Mar 2026 | Oil change | 89.00 € |
| 4 Sep 2026 | Brake pads, done myself | 64.90 € |
| 14 May 2026 | Roadworthiness test, failed | 78.00 € |
| 27 May 2026 | Re-inspection | 25.00 € |
| 20 Nov 2025 | Tyres | 412.00 € |
| 3 Jun 2025 | Air filter, done myself | no cost |

Shown:

- Total: 668.90 €, since 2025
- 2026: 256.90 € — Maintenance 153.90 €, Roadworthiness tests 103.00 €
- 2025: 412.00 € — Maintenance 412.00 €
- the note, and "1 maintenance without a cost is not counted."

## Data

Nothing stored. The totals are computed from the car's maintenances and
tests (ADR 0003), in `revizo_core` with `Money`, never `double` (ADR 0002).

## Screens and text

The car's page (spec 0012): a **Costs** section after **History**, before
**Parts**. A card: the total line, then the years (a row per year, the
year in bold with its total on the right, the two lines under it, smaller),
then the note in the secondary colour.

| Key | English | French |
| --- | --- | --- |
| `costsTitle` | Costs | Coûts |
| `costsTotal` | Total: {amount} | Total : {amount} |
| `costsSince` | since {year} | depuis {year} |
| `costsMaintenance` | Maintenance | Entretien |
| `costsTests` | Roadworthiness tests | Contrôles techniques |
| `costsNote` | Only the costs you entered are counted, so work you did yourself is counted without your time. | Seuls les coûts saisis sont comptés : le travail fait vous-même l'est sans votre temps. |
| `costsWithout` | {count, plural, =1{1 maintenance without a cost is not counted.} other{{count} maintenances without a cost are not counted.}} | {count, plural, =1{1 entretien sans coût n'est pas compté.} other{{count} entretiens sans coût ne sont pas comptés.}} |

## Edge cases

- A maintenance dated in the future: counted in its year.
- Only tests have a cost: the section shows, with "Roadworthiness tests"
  lines only.
- A single year: one row, and "since 2026" on the total.
- Large amounts: formatted with thousands separators, as elsewhere.
- Several cars: each page counts its own car only.

## Acceptance criteria

- [ ] **AC1.** The example above gives those totals, in a `revizo_core`
  test.
- [ ] **AC2.** No section when no cost was entered; the section appears
  with the first one.
- [ ] **AC3.** The note and the count of maintenances without a cost, in a
  widget test.

## Open questions

None.

## Decisions

- 2026-12-20, #23 (maintainer): on the car's page, shown only when the
  person entered costs, because work done oneself never includes labour.
- 2026-12-20 (agent, from the recommendations of the question): per year
  only, no breakdown per operation type in this version; the tests'
  costs on their own line; the note and the count of maintenances without
  a cost, so that the total does not look complete when it is not. Parts
  have no cost in Revizo, so nothing to add for them.
- 2026-12-20 (agent, build): "since {year}" sits on the right of the
  total line, in the secondary colour; the count of maintenances without a
  cost follows the note in the same paragraph. The section is its own
  widget (`costs_section.dart`), with its label, so that the car's page
  only gains one line.

## Implementation notes

- `revizo_core`: a pure `CostSummary.of(entries, tests)` returning the
  total, the first year and the years with their two amounts, and the
  count of maintenances without a cost.
- `app`: the section on the car's page, widget tests, a screenshot scene
  with the demo garage, user guide in both languages.
