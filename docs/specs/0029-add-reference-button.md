# 0029. Adding a reference without the wrong button

- Status: Accepted
- Roadmap: Next release, "Add a reference without the wrong button"
- ADRs: [0003](../adr/0003-data-model.md) (part references)
- Specs: amends [0027](0027-one-sheet-editor.md) (R2, R3, R9, R12); keeps [0010](0010-part-brands.md) (R3, R4, R6) and [0025](0025-part-details.md) (R1 to R3)
- Date: 2026-12-22

## Problem

In the operation sheet (spec 0027), the **New reference** form has its own
**Add** button, which scrolls with the form, while **Done** stays at the
bottom. With the keyboard open, **Done** is the only button in view.
Tapping it validates the operation and drops the reference typed, without
a message. **Brand** makes it worse: it opens the keyboard instead of a
list, and for a thermostat it offers only the original part.

## Goals

- One filled button in the sheet at any time, always the right one.
- A brand is chosen from a list, without the keyboard.
- A reference being typed is never lost without the person knowing.

## Non-goals

- Any change to the part editor and its brand list (specs 0007, 0010).
- Any change to the fields of the form (spec 0027, R9; spec 0025).
- Makers listed for more kinds of part.

## Behaviour

### One button at the bottom

- **R1.** While the **New reference** form is open, the bar at the bottom
  of the sheet shows **Cancel** and **Add the reference**, in place of
  **Done**. The form has no buttons of its own.
- **R2.** The bar stays in view above the keyboard.
- **R3.** **Add the reference** does what **Add** did (spec 0027, R10).
  When a field is missing or wrong, nothing is saved, the error shows
  under the field and the sheet scrolls to it.
- **R4.** Once the reference is added or the form cancelled, the keyboard
  closes and **Done** comes back.

### The brand, from a list

- **R5.** **Brand** in the form looks and works as in the part editor
  (spec 0010, R1): it shows the brand or "Choose", with a cross to clear
  it. It stays optional.
- **R6.** Tapping it shows the list of brands in the same sheet, in place
  of the jobs: nothing opens over the sheet (spec 0027, R1). The keyboard
  is closed. This step has a back arrow, the title **Brand**, the path
  "Cooling › Thermostat › New reference", a search field and no button at
  the bottom.
- **R7.** The list holds, in this order: the original part (spec 0010,
  R6), then **For this part** when the job has makers listed, else
  **All brands** (spec 0025, R1). Not **Already used** (spec 0027, Q3).
  Typing in the search filters it.
- **R8.** **Other** is the last line. With nothing typed it reads "Other:
  type the brand in the search." and does nothing. With a text it reads
  "Other: “Vernet”"; tapping it chooses that text, 40 characters at most,
  stored as the listed name when it matches one (spec 0010, R4).
- **R9.** Choosing a brand comes back to the form, with what was typed in
  the other fields kept.

### Going back

- **R10.** The back arrow and Android's back do the same thing, one step
  at a time: from the list of brands to the form, brand unchanged; from
  the form to the jobs, form closed; from the jobs, as in spec 0027
  (R2, or the sheet closes when opened from a card, R4).
- **R11.** When something was typed or chosen in the form, any action that
  would drop it, except **Cancel**, first asks "Drop this reference?":
  going back from the form, closing the sheet (swipe down or tap
  outside), unchecking the form's job, opening the form of another job.
  **Keep typing** changes nothing. **Drop** does the action.
- **R12.** A size filled in by the app (spec 0027, R11) does not count as
  typed. **Cancel** drops the form without asking.

### Examples

On a Clio, 98,400 km:

- **Add an operation** › Cooling › check Thermostat › **New reference** ›
  **Brand** › Mahle › Reference `TH 48 87` › **Add the reference**: the
  chip "Mahle · TH 48 87" comes checked and **Done** is back. The
  keyboard opened once, for the reference.
- Brand not listed: **Brand**, search `Vernet`, tap "Other: “Vernet”".
- Reference `TH 48` typed, then a swipe down: "Drop this reference?".
  **Keep typing**: the form still reads `TH 48`.
- Front tyres, form open with `205/55 R16` filled in by the app, nothing
  else: the back arrow closes the form without asking.

## Data

None. Nothing new is stored.

## Screens and text

- **Operation sheet**: jobs step (R1 to R4), list of brands (R5 to R9),
  dialog (R11). Images A1 to A5 and a model to try:
  [canvas](https://claude.ai/artifact/UeFvH2wQ4Da8xxZp5Rq4YN), approved by
  the maintainer.

| Key | English | French |
| --- | --- | --- |
| `partFittedAdd` (changed) | Add the reference | Ajouter la référence |
| `brandPath` | {operation} › {job} › New reference | {operation} › {job} › Nouvelle référence |
| `brandOtherTyped` | Other: “{brand}” | Autre : « {brand} » |
| `brandOtherHint` | Other: type the brand in the search. | Autre : écrivez la marque dans la recherche. |
| `partDropTitle` | Drop this reference? | Abandonner cette référence ? |
| `partDropBody` | What you typed will not be saved. | Ce que vous avez saisi ne sera pas enregistré. |
| `partDropKeep` | Keep typing | Continuer la saisie |
| `partDropConfirm` | Drop | Abandonner |

Kept: `cancel`, `jobsDone`, `fieldBrand`, `chooseValue`, `clearValue`,
`searchBrand`, `brandsForPart`, `brandsAll`, `brandOriginal`.

## Edge cases

- A car without a make: no original part line (spec 0010, R6).
- A search that matches nothing: only the **Other** line.
- A long path ("Refroidissement › Liquide de refroidissement › Nouvelle
  référence"): it wraps on two lines.
- A small screen or large text: the two buttons of the bar wrap, and
  stay in view.
- The sheet opened from a card (spec 0027, R4): the list of brands has a
  back arrow all the same.
- Only a brand chosen, no reference: it counts as typed (R11).

## Acceptance criteria

- [ ] **AC1.** Form open: **Cancel** and **Add the reference** show,
  **Done** does not; after adding or cancelling, **Done** is back (R1, R4).
- [ ] **AC2.** With the keyboard open, **Add the reference** is in view
  and can be tapped (R2).
- [ ] **AC3.** **Add the reference** without a reference shows the error
  and saves nothing (R3).
- [ ] **AC4.** Thermostat, **Brand**: the original part and all the
  brands show in the same sheet, without the keyboard (R6, R7).
- [ ] **AC5.** Choosing Mahle keeps the reference already typed (R9).
- [ ] **AC6.** `mann filter` with **Other** gives "Mann-Filter" (R8).
- [ ] **AC7.** Back from the list, then the form, then the jobs, one step
  each, with the arrow and with Android's back (R10).
- [ ] **AC8.** With `TH 48` typed, back, a swipe down, a tap outside,
  unchecking Thermostat and another job's **New reference** ask first;
  **Keep typing** keeps `TH 48` (R11).
- [ ] **AC9.** **Cancel**, and a tyre form with only the size filled in
  by the app, close without asking (R12).

## Open questions

None.

## Decisions

- 2026-12-22 (maintainer): proposal A + 1 of the images is chosen: one
  bar that follows the context (A), the brand from a list in the sheet
  (1). Not chosen: the form as a step of its own (B), **Done** also
  adding the reference (C), a brand typed with suggestions (2). It
  replaces the brand field of spec 0027, Q3.

## Implementation notes

- App only: `operation_sheet.dart`; the list shares its content with
  `name_picker.dart`, without opening a sheet. No change in `revizo_core`
  or `revizo_data`.
- A swipe down on a bottom sheet may close it without asking the route:
  test R11 with a real drag, not only with back.
- One pull request, with the dated line in spec 0027's "Decisions", the
  user guide (EN, FR), the changelogs and the screenshot
  `maintenance-jobs`.
