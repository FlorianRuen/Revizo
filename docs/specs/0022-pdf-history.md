# 0022. A car's history as a PDF

- Status: Implemented
- Roadmap: v0.5.0, "Export a car's history as a PDF"
- ADRs: [0002](../adr/0002-units-money-dates-mileage.md) (formats), [0003](../adr/0003-data-model.md) (computed, not stored), [0007](../adr/0007-json-backups.md) (saving a file)
- Specs: [0005](0005-vehicles.md) (the car), [0006](0006-maintenance.md) (maintenance), [0007](0007-part-references.md) (part references), [0019](0019-roadworthiness-record.md) (tests), [0021](0021-costs.md) (costs)
- Date: 2026-12-20

## Problem

When selling a car, the buyer asks for its maintenance history. Revizo
holds it, but only inside the app: the backup is a JSON file for Revizo,
not something to show or print (#15). A PDF that anyone can open, print or
send is what a seller hands over, next to the paper invoices.

## Goals

- One PDF per car: the car, its maintenance history, its roadworthiness
  tests and the part references fitted.
- Costs left out unless the person includes them.
- Saved where the person chooses, as a backup is.

## Non-goals

- Several cars in one file, a chosen period, photos of invoices (#14).
- Sharing straight to an app (mail, messaging): the file is saved, then
  sent from the phone's files.
- A signature or any proof that the history is true: it is what the person
  logged.

## Behaviour

- **R1.** The car's page menu (⋮) has **Export as PDF**, above
  **Delete**. It opens a dialog: **Export the history as PDF**, a switch
  **Include costs**, off each time it opens, and **Cancel** / **Export**.
- **R2.** **Export** builds the PDF and opens the system's "save as",
  with the file name `revizo-<plate>-<date>.pdf` (the plate without spaces
  or dashes, lower case, today's date: `revizo-ab123cd-2026-12-20.pdf`;
  the car's display name with spaces as dashes when it has no plate). Saved:
  "History exported". Cancelled: nothing. Failed: "The PDF could not be
  saved".
- **R3.** The PDF is in the app's language, A4, and has:
  1. a title, "Maintenance history", and the car: display name, make,
     model, version, plate, VIN, first registration, fuel, current
     mileage, each only when known;
  2. **Maintenance**, newest first: date, mileage, the operations (their
     names in the app's language) and the description, who did it (the
     garage's name, "Garage", or "Done myself"), and the parts fitted
     during it (type, brand, reference);
  3. **Roadworthiness tests**, newest first: date, mileage, result, test
     centre and location when known, each re-inspection under its test.
     Absent when no test is logged;
  4. **Part references**: the car's references that are not linked to a
     maintenance (type, brand, reference, note). Absent when there are
     none;
  5. at the foot of each page: "Exported from Revizo on 20 Dec 2026" and
     "Page 2 of 5".
- **R4.** With **Include costs**, each maintenance and test shows its cost
  when it has one, and the PDF ends with the costs per year of spec 0021
  (total, years, the note). Without it, no amount appears anywhere.
- **R5.** The notes of maintenances and tests are not in the PDF: they are
  the person's own (see Decisions).
- **R6.** Accented and other letters print as in the app: Citroën, Škoda,
  "Contrôle technique", "€".

### Example

A Renault Clio 1.5 dCi 90, plate `AB-123-CD`, 84,200 km, with an oil
change on 12 Mar 2026 at 84,200 km by "Garage du Centre", 89.00 €, an
oil filter Purflux L358A fitted, and a test on 14 May 2026, passed, at
"Contrôle Auto Sud", Lyon, 78.00 €:

- without costs: `revizo-ab123cd-2026-12-20.pdf`, with the car, "12 Mar
  2026 · 84,200 km — Oil change — Garage du Centre — Oil filter: Purflux
  L358A", and "14 May 2026 · 84,900 km — Passed — Contrôle Auto Sud,
  Lyon"; no "€" in the file;
- with costs: the same, with 89.00 € and 78.00 €, and "Total: 167.00 €,
  since 2026".

## Data

Nothing stored. The content is computed from the car, its entries, tests
and parts. A new dependency, [`pdf`](https://pub.dev/packages/pdf)
(Apache-2.0, pure Dart, no Play Services), lays the pages out. A font
that covers the Latin letters (with its licence, such as the OFL) is
bundled for R6, unless the app already bundles one.

## Screens and text

| Key | English | French |
| --- | --- | --- |
| `pdfExport` | Export as PDF | Exporter en PDF |
| `pdfExportTitle` | Export the history as PDF | Exporter l'historique en PDF |
| `pdfIncludeCosts` | Include costs | Inclure les coûts |
| `pdfExportButton` | Export | Exporter |
| `pdfSaveTitle` | Save the history | Enregistrer l'historique |
| `pdfSaved` | History exported | Historique exporté |
| `pdfFailed` | The PDF could not be saved | Le PDF n'a pas pu être enregistré |
| `pdfTitle` | Maintenance history | Historique d'entretien |
| `pdfMaintenance` | Maintenance | Entretiens |
| `pdfTests` | Roadworthiness tests | Contrôles techniques |
| `pdfParts` | Part references | Références des pièces |
| `pdfPartsFitted` | Parts fitted | Pièces posées |
| `pdfFooter` | Exported from Revizo on {date} | Exporté depuis Revizo le {date} |
| `pdfPage` | Page {page} of {count} | Page {page} sur {count} |

The labels already in the app (operation names, "Done myself", the test
results, "Re-inspection", the fields of the car, the costs of spec 0021)
are reused.

## Edge cases

- A car with no maintenance: the PDF has the car and "No maintenance
  logged yet."
- Very long histories: the sections continue on the next pages; an entry
  is not split across two pages unless it is longer than a page.
- Very long texts (a description of 2,000 characters): wrapped, never cut.
- A car with no plate (a foreign plate left empty): the file name uses its
  display name, without characters a file name cannot have.
- The save is cancelled: no message, nothing left behind.

## Acceptance criteria

- [ ] **AC1.** The content of R3 and R4 is built in a tested pure function
  (what goes in, in which order, with and without costs).
- [ ] **AC2.** Without **Include costs**, no amount is in the content.
- [ ] **AC3.** The menu entry, the dialog and the save are covered by a
  widget test with a fake "save as".
- [ ] **AC4.** A PDF of the demo garage's car, with accents, opens in a
  PDF reader and prints the letters of R6 (checked by a person, and by a
  test that the file starts with `%PDF`).

## Open questions

None.

## Decisions

- 2026-12-20, #15 (maintainer): costs are a choice at export, off by
  default; tests and part references are included; the `pdf` package is
  accepted; in v0.5.0.
- 2026-12-20 (agent): saved with the same "save as" as backups, so no
  sharing package is added; the notes are left out (R5), since a buyer
  reads the PDF and notes are often personal. The maintainer can ask for
  them in a later issue.
- 2026-12-20 (agent, while implementing):
  - the font is the app's own, Archivo, embedded from
    `assets/fonts/archivo/` (OFL, its licence is there): no new font
    file. The `pdf` package reads the default instance of the variable
    font only, weight 600, so the PDF has one weight; titles differ by
    size and colour. It covers Š, ë, € and Latin Extended (R6);
  - the file name: the display name is lower case too, without the
    characters a file name cannot have (`\ / : * ? " < > |`), repeated
    dashes made one; `revizo-<date>.pdf` when nothing is left;
  - a maintenance at a garage with no name shows "At a garage", the
    label the app already uses (no "Garage" label exists); a car with no
    maintenance shows "No maintenance yet", the app's label;
  - re-inspections are under their test, oldest first; a re-inspection
    whose test no longer exists is listed as a test;
  - the part references of R3.4 are those with no maintenance, or with a
    maintenance that no longer exists; parts are in the order of the
    car's parts page; a part shows its type, then its brand and reference
    in a second column (no colon, which French writes with a space);
  - the current mileage is always shown, since a car always has one;
  - an entry whose description is over 1,500 characters may be split
    around its description; any other entry stays on one page;
  - the save screen gets the type `application/pdf`, so that Android
    does not add `.json` to the name;
  - the costs per year (R4) are a **Costs** section after the part
    references, with the labels of spec 0021; it is absent when no cost
    was entered, as on the car's page.

## Implementation notes

- `revizo_core`: the content as plain data (sections, lines, amounts
  only when costs are included), tested without Flutter.
- `app`: the layout with `pdf`, the menu entry and dialog, the save through
  the existing `saveFileProvider`, strings, widget tests, user guide in
  both languages. Say in the pull request why the dependency is needed.
