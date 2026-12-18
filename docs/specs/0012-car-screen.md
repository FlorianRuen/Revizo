# 0012. The car screen: one page of cards

- Status: Draft
- Roadmap: v0.2.0, "Redesign the car screen" (#33)
- ADRs: [0002](../adr/0002-units-money-dates-mileage.md) (mileage, money), [0003](../adr/0003-data-model.md) (computed values)
- Specs: [0003](0003-identity.md) (identity), [0005](0005-vehicles.md) (R9 to R11, replaced here), [0006](0006-maintenance.md) (history), [0007](0007-part-references.md) (parts)
- Date: 2026-12-18

## Problem

The car screen of v0.1.0 is a header and two tabs, History and Parts,
with a floating button whose action changes with the tab. It looks
plain, hides half of the car behind a tab, and the button's change of
meaning is easy to miss. The maintainer wants it to look finished,
inspired by Envelo's screens: one page, cards, clear actions.

## Goals

- Everything about the car on one scrolling page: who it is, what was
  done lately, which parts fit it.
- Two actions always in the same place: add a maintenance, add a part.
- The full history and the full part list one tap away.

## Non-goals

- A picture or an animation of the car (maintainer's idea for later,
  depends on spec 0009's makes and models).
- Reminders (#13) and costs per year (#23); the summary leaves room for
  them.
- Changing the maintenance and part screens themselves (specs 0006,
  0007): they are reached as before.

## Behaviour

Replaces spec 0005, R9 and R10. R11 (Edit, Delete) is unchanged.

- **R1.** The car screen is one scrolling page, made of cards on the
  surface colour, as Envelo's envelope screen: the summary (R2), the
  actions (R3), the last maintenance (R4), the parts (R5), the details
  (R6).
- **R2. Summary card.** The plate badge (large), the description
  ("Renault Clio 1.0 TCe 90"), and the mileage in large type
  ("84,200 km") with a pen button that opens **Update the mileage**
  (R7). Below, a row of key figures (Q1), each a number with its label:
  - **Last maintenance**: "2 Mar 2026", or "None";
  - **Maintenance**: the number of entries ("12");
  - **Spent this year**: the sum of the costs of this year's entries
    ("245 €"); entries without a cost count as nothing.
- **R3. Actions.** Two buttons side by side under the summary:
  **Add a maintenance** (filled) and **Add a part** (tonal). The
  floating button is gone.
- **R4. Last maintenance card.** Heading "Last maintenance", then the
  3 most recent entries (Q2), each as in the history (spec 0006, R5),
  then **See all history (12)**, which opens the history page (R8).
  With no entry: "No maintenance yet" and the line of spec 0006, R6,
  without a button (R3 has it). With 3 entries or fewer, no "See all".
- **R5. Parts card.** Heading "Parts", then the part references grouped
  by type, as in spec 0007, R1, at most 5 rows, then **See all parts
  (8)**, which opens the parts page (R8). With no part: "No part yet"
  and the line of spec 0007's empty state.
- **R6. Details card.** Fuel, first registration and VIN, as the
  expandable "Details" of v0.1.0, shown only when one is known. VIN can
  be copied with a long press, "VIN copied".
- **R7. Update the mileage.** A dialog with the mileage field of spec
  0005, R5, filled with the current mileage, **Cancel** and **Save**. A
  lower mileage is allowed (a typing mistake) but asks first: "Lower
  than the current 84,200 km. Save 82,400 km?".
- **R8. History page and parts page.** The full lists of v0.1.0's
  tabs, each on its own page with the car's name in the app bar and its
  own **Add** button: the history grouped by year (spec 0006, R5), the
  parts grouped by type (spec 0007, R1).
- **R9.** After saving a maintenance or a part, the person comes back
  to the page they came from (the car screen or the full list), which
  shows it.

### Examples

- The Clio, 84,200 km, 12 entries, the last on 2 March 2026 (oil
  change, 89 €), 3 entries this year for 245 €, 8 parts: the summary
  reads "84,200 km", "Last maintenance 2 Mar 2026", "Maintenance 12",
  "Spent this year 245 €". The card below shows the 3 latest entries
  and "See all history (12)", then 5 parts and "See all parts (8)".
- A car just added, 0 entries, 0 parts: "Last maintenance None",
  "Maintenance 0", "Spent this year 0 €"; the two cards show their
  empty lines; the two buttons are there.
- Update the mileage from 84,200 to 85,000 km: saved, the summary shows
  85,000 km. To 82,400 km: asked first.

## Data

No schema change. Every figure of R2 is computed from the entries,
never stored (ADR 0003): last maintenance date, entry count, sum of this
year's costs in `Money` (ADR 0002), "this year" being the calendar year
of today's date from the app's clock.

## Screens and text

The car screen as R1 to R6; two new pages (R8) at
`/vehicle/:id/history` and `/vehicle/:id/parts`. The tabs and the
floating button disappear. Screenshots of the car screen change, and the
two pages get their own (spec 0001).

| Key | English | French |
| --- | --- | --- |
| `figureLastMaintenance` | Last maintenance | Dernier entretien |
| `figureNone` | None | Aucun |
| `figureEntries` | Maintenance | Entretiens |
| `figureSpentThisYear` | Spent this year | Dépensé cette année |
| `lastMaintenanceTitle` | Last maintenance | Derniers entretiens |
| `seeAllHistory` | See all history ({count}) | Voir tout l’historique ({count}) |
| `partsTitle` | Parts | Pièces |
| `seeAllParts` | See all parts ({count}) | Voir toutes les pièces ({count}) |
| `updateMileage` | Update the mileage | Mettre à jour le kilométrage |
| `mileageLowerConfirm` | Lower than the current {current}. Save {mileage}? | Inférieur aux {current} actuels. Enregistrer {mileage} ? |
| `vinCopied` | VIN copied | VIN copié |

`tabHistory` and `tabParts` become the titles of the two pages
("History", "Parts"). `addMaintenance`, `addPart`, `noMaintenanceYet`,
`partsEmptyTitle` and their lines are reused.

## Edge cases

- A car with only a plate: the summary has the plate and the mileage,
  no description; no Details card.
- Large text size: the three figures wrap to two lines rather than
  shrink; the two buttons stack when they no longer fit side by side.
- A cost in a later year than today (a wrong date): not in "Spent this
  year", which only counts this calendar year.
- Dark theme: cards keep the contrast checked by the contrast test.
- Deleting the last entry from the history page: back on that page, the
  empty state; the car screen's figures follow.

## Acceptance criteria

- [ ] **AC1.** The car screen has no tabs and no floating button; it
      shows the cards of R1 in that order.
- [ ] **AC2.** The figures of R2 match the example: 12 entries, last on
      2 March 2026, 245 € this year.
- [ ] **AC3.** The last maintenance card shows 3 entries and "See all
      history (12)"; it opens the history grouped by year (R4, R8).
- [ ] **AC4.** The parts card shows 5 rows at most and "See all parts
      (8)" (R5, R8).
- [ ] **AC5.** Update the mileage saves a higher mileage at once and
      asks before a lower one (R7).
- [ ] **AC6.** After adding a maintenance from the car screen, the car
      screen shows it in the last maintenance card (R9).
- [ ] **AC7.** Screenshots of the car screen and of the two pages, light
      and dark, English and French.

## Open questions

- **Q1.** **Key figures (R2)**: last maintenance, number of entries,
  spent this year (recommended: what can be computed today), or others
  (total spent, km per year)? Costs per year in detail stay #23.
- **Q2.** **How many** entries and parts on the car screen before "See
  all": 3 entries and 5 parts (recommended: the page stays short), or
  more?
- **Q3.** **Update the mileage (R7)** from the summary: yes
  (recommended: the most frequent change, without opening the editor),
  or only from the editor as today?

## Decisions

- 2026-12-18 (maintainer, #33): one page with cards, inspired by Envelo;
  animations later.

## Implementation notes

- Reuse the widgets of `widgets/common.dart` (`GroupCard`,
  `SectionLabel`, `DetailRow`) and the entry and part tiles.
- The figures of R2 are computed in `revizo_core` (garage), tested with
  the example's numbers.
- One pull request, with the screenshots from CI.
