# 0012. The car screen: a dashboard of its maintenance

- Status: Implemented
- Roadmap: v0.2.0, "Redesign the car screen" (#33)
- ADRs: [0002](../adr/0002-units-money-dates-mileage.md) (mileage, dates), [0003](../adr/0003-data-model.md) (computed values)
- Specs: [0003](0003-identity.md) (identity), [0005](0005-vehicles.md) (R1, R9 to R11), [0006](0006-maintenance.md) (history), [0007](0007-part-references.md) (parts)
- Date: 2026-12-18

## Problem

The car screen of v0.1.0 is a header and two tabs, History and Parts,
with a floating button whose action changes with the tab. It looks
plain, and it shows nothing that the lists do not already say. The
maintainer wants it to look finished, as Envelo's screens do. It should
be a dashboard of one car's maintenance: its figures, how its mileage
grew, and its history. It should not mix several cars.

## Goals

- Each car's screen is a dashboard of that car alone: key figures, a
  chart of its mileage over time, its maintenance history.
- One car can be the favourite. The app opens on it.
- Two clear actions: add a maintenance, add a part.

## Non-goals

- Costs. The maintainer does not fill them in for the maintenance he
  does himself, so "spent this year" would mislead. Costs per year stay
  in #23.
- A daily mileage, or a mileage typed outside a maintenance or the car's
  editor. The car's mileage is the one of its latest maintenance (spec
  0006, R3), or the one typed in the car's editor.
- A picture or an animation of the car (a later idea, which depends on
  spec 0009's makes and models).
- Reminders (#13).

## Behaviour

Replaces spec 0005, R9 and R10. R11 (Edit, Delete) is unchanged.

### The car screen

- **R1.** The car screen is one scrolling page of cards, as Envelo's
  envelope screen is, in this order: the summary (R2), the actions (R3),
  the mileage chart (R4), the history (R5), the parts row (R6), the
  details (R7).
- **R2. Summary card.** The plate badge (large), the description
  ("Renault Clio 1.0 TCe 90"), and the mileage in large type
  ("84,200 km"). Below it, three key figures, each a value above its
  label:
  - **Last maintenance**: "2 Mar 2026", or "None";
  - **Maintenance**: the number of entries, "12";
  - **Per year**: the average distance per year (R9), "11,400 km", or
    "–" when it cannot be computed.
- **R3. Actions.** Two buttons side by side under the summary: **Add a
  maintenance** (filled) and **Add a part** (tonal). The floating button
  is gone.
- **R4. Mileage chart.** A card titled "Mileage". It shows a line that
  goes through the car's mileage at each maintenance, oldest on the
  left, with the dates along the bottom and the kilometres up the side.
  A period switcher above it offers **1 year**, **3 years** and **All**,
  with **All** selected at first. Tapping a point shows its date and
  mileage. With fewer than two entries in the period, the card shows
  "The chart appears after two maintenance entries" instead of the
  line.
- **R5. History.** The car's entries grouped by year, newest first, as
  the History tab of v0.1.0 was (spec 0006, R5), directly on the page.
  With no entry, "No maintenance yet" and the line of spec 0006, R6,
  without a button, since R3 has one.
- **R6. Parts row.** A single row "Parts", with the number of
  references ("8 references"), that opens the car's parts page (R8). The
  parts themselves are not listed on the car screen.
- **R7. Details card.** Fuel, first registration and VIN, shown only
  when at least one is known, as the expandable "Details" of v0.1.0.
  A long press on the VIN copies it and shows "VIN copied".
- **R8. Parts page.** The Parts tab of v0.1.0 on a page of its own: the
  car's name in the app bar, the references grouped by type (spec 0007,
  R1), and its own **Add a part** button.

- **R9. Per year.** The distance between the oldest and the newest
  entry, divided by the years between their dates: entries on 10 March
  2022 at 52,000 km and 2 March 2026 at 84,200 km give 32,200 km over
  3.98 years, so 8,090 km per year, rounded to the nearest 10 km. It
  takes at least two entries at least 6 months apart; otherwise it
  shows "–".
### Favourite car

- **R10.** The car screen's app bar has a star. Tapping it makes this
  car the favourite, and only this one: the previous favourite loses
  its star. Tapping the star of the favourite removes it.
- **R11.** At launch, once the intro is done, the app opens on the
  favourite car's screen. Back from it leads to the garage. Without a
  favourite, the app opens on the garage, as in v0.1.0.
- **R12.** In the garage, the favourite car comes first. Every card has
  a star button: filled on the favourite, outlined on the others.
  Tapping an outlined star makes that car the favourite (R10's rule:
  only one), without opening the car. Tapping the filled star removes
  the favourite. The other cars follow in the order they were added.
- **R13.** The first car added becomes the favourite, so that a person
  with one car lands on it without doing anything. Deleting the
  favourite leaves no favourite.

### Examples

- The Clio: 12 entries, the first on 10 March 2022 at 52,000 km, the
  last on 2 March 2026 at 84,200 km. The summary reads "84,200 km",
  "Last maintenance 2 Mar 2026", "Maintenance 12", "Per year 8,090 km".
  The chart, with **All** selected, rises from 52,000 to 84,200 km.
  With **1 year** selected, it shows the entries since 18 December 2025.
- A car just added, with no entry: "Last maintenance None",
  "Maintenance 0", "Per year –". The chart card says it appears after
  two entries. The history shows its empty line. Both buttons are there.
- Two cars, the Clio and the 308. The person stars the 308. The next
  time the app opens, it shows the 308's screen, and Back leads to the
  garage, where the 308 comes first.

## Data

- **Computed, never stored** (ADR 0003): the figures of R2, the points
  of the chart (each entry's date and mileage), "per year". "1 year"
  and "3 years" count back from today's date, taken from the app's
  clock.
- **Stored**: the favourite car's ID, as a device setting
  (`settings.favouriteVehicle`), as the preferred shop is (spec 0008).
  It is not in backups: like every device setting, it belongs to the
  phone (spec 0008, R6). After a restore, a favourite ID that matches no
  car means no favourite. No schema change.

## Screens and text

The car screen as R1 to R7. A new parts page at `/vehicle/:id/parts`.
The tabs and the floating button disappear. A star in the car screen's
app bar and on the favourite's card in the garage. The screenshots of
the car screen, of the parts page and of the garage change (spec 0001).

| Key | English | French |
| --- | --- | --- |
| `figureLastMaintenance` | Last maintenance | Dernier entretien |
| `figureNone` | None | Aucun |
| `figureEntries` | Maintenance | Entretiens |
| `figurePerYear` | Per year | Par an |
| `mileageChartTitle` | Mileage | Kilométrage |
| `periodOneYear` | 1 year | 1 an |
| `periodThreeYears` | 3 years | 3 ans |
| `periodAll` | All | Tout |
| `mileageChartEmpty` | The chart appears after two maintenance entries. | Le graphique apparaît après deux entretiens. |
| `partsCount` | {count, plural, =0{No reference} =1{1 reference} other{{count} references}} | {count, plural, =0{Aucune référence} =1{1 référence} other{{count} références}} |
| `favouriteAdd` | Make it the favourite | En faire la favorite |
| `favouriteRemove` | Remove from favourite | Retirer des favoris |
| `favouriteTooltip` | Favourite car | Voiture favorite |
| `favouriteMake` | Make {name} the favourite | Faire de {name} la favorite |
| `vinCopied` | VIN copied | VIN copié |

`tabParts` becomes the title of the parts page and of the parts row.
`tabHistory` becomes the heading of the history on the car screen.
`addMaintenance`, `addPart`, `noMaintenanceYet` and `partsEmptyTitle`
are reused.

## Edge cases

- Two entries on the same day: two points at the same date. The line
  goes through both.
- An entry with a lower mileage than the one before (a typing mistake,
  spec 0006, R4): the line goes down at that point. The chart shows the
  data as it is.
- A car with only a plate: the summary has the plate and the mileage,
  but no description, and there is no Details card.
- Large text size: the three figures wrap rather than shrink. The two
  buttons stack when they no longer fit side by side. The chart keeps a
  height of at least 160 dp.
- Dark theme: the line and the axes keep the contrast that the contrast
  test checks.
- A favourite deleted, or missing after a restore: no favourite, so the
  app opens on the garage (R11, R13).
- Screen readers: the chart has a description, "Mileage from 52,000 km
  on 10 Mar 2022 to 84,200 km on 2 Mar 2026".

## Acceptance criteria

- [ ] **AC1.** The car screen has no tabs and no floating button. It
      shows the cards of R1, in that order.
- [ ] **AC2.** The figures of R2 match the example: 12 entries, the last
      on 2 March 2026, 8,090 km per year (a `revizo_core` test for R9).
- [ ] **AC3.** The chart shows one point per entry in the period. 1 year
      and 3 years leave out the older entries. With fewer than two
      points, the empty message shows (R4).
- [ ] **AC4.** The parts row shows the count and opens the parts page
      (R6, R8).
- [ ] **AC5.** Starring a car removes the star from the other one. The
      next launch opens on the starred car, and Back leads to the garage
      (R10, R11).
- [ ] **AC6.** In the garage, tapping the outlined star of the 308 makes
      it the favourite, moves it first, and does not open it (R12).
- [ ] **AC7.** The first car added is the favourite. Deleting it leaves
      none (R13).
- [ ] **AC8.** Screenshots of the car screen, the parts page and the
      garage with a favourite, in light and dark, English and French.

## Open questions

None.

## Decisions

- 2026-12-18 (maintainer, #33): one page of cards, inspired by Envelo.
  No "spent this year", since costs are often left empty. Instead, a
  chart of the mileage over a period. The parts are not listed on the
  car screen. The dashboard shows one car only, the favourite. No quick
  "update the mileage": the car's mileage is the one of its latest
  maintenance, or the one typed in the car's editor. Animations may
  come later.
- 2026-12-18 (maintainer, #34), Q1: the dashboard is each car's own
  screen, and the app opens on the favourite (R11).
- 2026-12-18 (maintainer, #34), Q2: last maintenance, number of entries,
  km per year, for now.
- 2026-12-18 (maintainer, #34), Q3: the first car added is the
  favourite, and a star on each card of the garage changes it in one
  tap (R12, R13).
- 2026-12-18 (agent, first implementation PR): the history on the car
  screen leaves out v0.1.0's "Total known" line, since the car screen
  shows no costs (Non-goals); each entry still shows its own cost. The
  details are a card titled "Details", always open. "Per year" is not
  shown when the mileage went down between the oldest and the newest
  entry.
- 2026-12-18 (agent, second implementation PR): the stars' tooltips are
  `favouriteMake` ("Make Clio the favourite") and `favouriteRemove`; the
  table's `favouriteAdd` and `favouriteTooltip` were not needed. The
  filled star is amber (the theme's tertiary colour). The app opens on
  the favourite only when the intro was already done at launch, so the
  quick start still ends on the garage. Reset everything forgets the
  favourite with the other device settings.
- 2026-12-18 (agent): a garage that never had a favourite, such as one
  from v0.1.0, gets its first car as the favourite at the first launch
  after the update, as the maintainer asked ("par défaut sur la
  première"). R13 alone would leave it without one. Removing the
  favourite is remembered as a choice ("no favourite"), so it does not
  come back.
- 2026-12-18 (maintainer, #51): the two buttons of R3 read **+ Maintenance**
  and **+ Part** (**+ Entretien**, **+ Pièce**), since the + icon already
  says "add"; they fit on one line. Screen readers and the tooltip keep
  "Add a maintenance" and "Add a part".
- 2026-12-22 (maintainer, #122): the chart shows one point per day, the
  highest mileage of that day (maintenance or roadworthiness test). With
  fewer than two different dates in the period, it shows "The chart
  appears after maintenance on two different dates." This replaces the
  "fewer than two entries" of R4 and the edge case "Two entries on the
  same day". The history, the car's mileage and "per year" do not change.

## Implementation notes

- Draw the chart with `CustomPaint`, as Envelo draws its
  `period_bar_chart`, with a period switcher like Envelo's. There is no
  charting package, so no new dependency.
- Reuse `GroupCard`, `SectionLabel`, `DetailRow`, and the entry and part
  tiles.
- The figures (R2, R9) and the points of the chart are computed in
  `revizo_core`, and tested with the example's numbers.
- Two pull requests: the screen and the parts page, then the favourite
  car.
