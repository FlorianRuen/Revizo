# 0027. One sheet for an operation, parts picked under each job

- Status: Implemented
- Roadmap: v0.8.0, "One sheet for an operation, parts under each job"
- ADRs: [0003](../adr/0003-data-model.md) (UUIDs, computed not stored)
- Specs: amends [0024](0024-parts-fitted.md) (R1 within one job, R2, R3) and [0026](0026-compact-maintenance-editor.md) (R2, R3, R4); keeps [0025](0025-part-details.md) (fields per kind)
- Date: 2026-12-21

## Problem

Logging a maintenance stacks windows on top of each other (#110). Tyres,
Front tyres, a new reference: the jobs sheet, then the **Part fitted**
sheet over it, then the **New part** screen, then the brand sheet over
that. Up to four levels above the editor, and every way back asks where
one is. The flow is right (spec 0026); the stacking is not.

## Goals

- At most one sheet above the editor, from **Add an operation** to
  **Done**.
- The car's references are picked under the job they belong to, without
  opening anything.
- A new reference is added where it is needed, with the few fields that
  tell it apart.

## Non-goals

- Any data change: same links between parts and maintenances (spec 0024).
- The part editor and the part screen (specs 0007, 0025) stay as they
  are; they remain the place for every field of a reference.
- Choosing an operation in the editor itself, without a sheet (option C
  of the images, not chosen).

## Behaviour

### One sheet

- **R1.** **Add an operation** opens one sheet, nearly the screen's
  height. It shows the operations not yet chosen, as a grid of icons and
  names. Picking one replaces the grid, in the same sheet, by that
  operation's jobs (R3). Nothing opens over the sheet.
- **R2.** The jobs step has a back arrow and, under its title, the path
  "Add an operation › Brakes". The arrow comes back to the grid and drops
  the operation not yet validated. Closing the sheet another way does the
  same (spec 0026, R3).
- **R3.** The jobs step is the jobs sheet of spec 0026, R3: title with the
  operation's icon ("Brakes"), check boxes, **Other** with its text
  field, **Done**, and "Choose what was done" when nothing is checked.
- **R4.** Tapping an operation's card in the editor opens the same sheet
  directly on its jobs, without back arrow: the operation cannot be
  changed there; it is removed with the cross of its card (Decisions,
  Q5).

### Parts under each job

- **R5.** Under each checked job that can be a part (spec 0023, R10), the
  sheet shows a row of chips, one per reference of the car for that job,
  the last fitted first, then the others alphabetically (spec 0024, R2.1).
  A chip reads as the part reads (spec 0025, R4). One reference at most
  per job (Decisions, Q6): tapping a chip checks it and unchecks the
  other one of the job; tapping the checked chip unchecks it, and the job
  has no part. Checked, a chip is filled and has a tick. Unchecked jobs
  show nothing under them.
- **R6.** Checking a job checks its last fitted reference, if it has one
  (Decisions, Q1). The person can uncheck it.
- **R7.** The row ends with a **+** chip, "New reference" for screen
  readers. When the job has no reference on the car, the chip reads
  **New reference** in full.
- **R8.** Only the references of the job are offered: **Show all**
  (spec 0024, R2.2) is gone (Decisions, Q4). A reference saved under
  another type is changed from its screen. A reference already linked to
  the maintenance under this job shows checked, whatever its type.

### A new reference, in place

- **R9.** **+** opens, under the job and inside the sheet, a short form
  titled **New reference**, its type already the job:
  - **Brand**: a field that searches the brand list (spec 0010) as one
    types. Before anything is typed, it shows as chips the original part
    ("Renault (original part)") and the brands **For this part** (spec
    0025, R1). Not **Already used**. A brand not in the list is kept as
    typed, as with **Other** today (Decisions, Q3);
  - the fields that tell the reference apart, by kind (Decisions, Q2):
    tyre: Size, Model; engine oil: Product, Viscosity; bulb: Bulb type; wiper blade:
    Length (and Passenger side length for the front); battery: Capacity;
    other kinds: Reference;
  - **Cancel** and **Add**.
  The required field of spec 0025, R2 is still required, with the same
  formats and errors (spec 0025, R3).
- **R10.** **Add** saves the reference on the car, closes the form, and
  shows its chip checked under the job, in place of the one checked
  before (R5). The line "The other details can
  be added from the part's screen." shows under the row until the sheet
  is closed.
- **R11.** A tyre's Size is filled in with the car's size for that axle
  when the car has one (spec 0025, R6). The person can change it.
- **R12.** **Cancel**, the back arrow or closing the sheet while the form
  is open: nothing is saved for the form.

### What does not change

- The editor (spec 0026, R1, R5 to R8): cards, **Add an operation**,
  cost, done by, reminder, notes, **Save** greyed out until an operation
  is chosen.
- Parts are linked when the maintenance is saved (spec 0024, R3); a
  reference added with **Add** exists even if the maintenance is not
  saved, as with **New reference** today.

### Examples

From the images (Clio, 12 Jan 2027, 98,400 km):

- **Add an operation** › Oil change. Check Engine oil: the chip
  "TotalEnergies Quartz Ineo ECS · 5W-30", fitted on 3 Feb 2026, comes
  checked. Check Oil filter: "Purflux LS 973" comes checked, "Bosch F 026
  407 078" (fitted in 2024) unchecked after it. **Done**. 1 sheet, 5 taps
  with the operation and the three jobs.
- **Add an operation** › Brakes › check Front pads: no front pads on the
  Clio, the row shows **New reference** › Brand Bosch, Reference
  `0 986 494 096` › **Add**: the chip "Bosch 0 986 494 096" comes checked.
  **Done**.
- **Add an operation** › Tyres › check Front tyres: "Michelin Primacy 4 ·
  205/55 R16" checked. **+** instead: Size already `205/55 R16`, brand
  Continental, model PremiumContact 7, **Add**.
- Whole maintenance (the three above, then **Save**): 13 screens and 12
  taps besides checking jobs and typing, against 21 and 20 when the part
  is a step of its own.

## Data

None. Same tables and links as specs 0024 and 0025; nothing new is
stored. "Last fitted" and the order of the chips are computed (spec 0024).

## Screens and text

- **Operation sheet**: grid step (R1), jobs step (R2, R3) with the chips
  (R5 to R8) and the form (R9 to R12). Images:
  [B 01 to B 13](https://claude.ai/artifact/QcH14JzA6BLZBWdu6FR4Mo#page-parcours),
  approved by the maintainer.
- **Gone from the editor's flow**: the **Part fitted** sheet (spec 0024,
  R2) and the part editor opened from it. The part editor stays for
  **Add a part** in the Parts tab and **Edit** on a part.

| Key | English | French |
| --- | --- | --- |
| `operationPath` | Add an operation › {operation} | Ajouter une opération › {operation} |
| `partFittedAdd` | Add | Ajouter |
| `partFittedLater` | The other details can be added from the part's screen. | Les autres détails se complètent depuis la fiche de la pièce. |

Kept: `addOperation`, `jobsDone`, `partFittedNew`, `cancel`, the field
labels of spec 0025. No longer used: `partFittedChoose`,
`partFittedShowAll`.

## Edge cases

- A car with no reference at all: each part job shows **New reference**
  alone.
- A long reading ("Michelin CrossClimate 2 · 205/55 R16 91V · All
  season"): the chip takes two lines at most, then ends with "…".
- Many references for one job (8 oil filters over the years): the chips
  wrap on several lines; the sheet scrolls.
- The same reference checked under two jobs of one maintenance: one link
  (spec 0024).
- A job unchecked after its form was filled but not added: the form is
  dropped (R12).
- A new tyre whose size does not match the car's: accepted; the car's
  size does not change.
- An old maintenance reopened (before v0.7.0) whose part belongs to
  another job: its chip shows under the job it was fitted for, checked
  (R8).
- A maintenance saved with v0.7.0 with two references under one job:
  both show checked until one chip is tapped; then only that one stays
  (R5).
- The keyboard open on the form: the sheet scrolls so that **Add** stays
  visible.

## Acceptance criteria

- [x] **AC1.** **Add an operation** › Brakes shows the jobs in the same
  sheet, with a back arrow that comes back to the grid (R1, R2).
- [x] **AC2.** Checking Oil filter on a car where Purflux LS 973 was
  fitted last shows its chip checked; saving links it (R5, R6).
- [x] **AC3.** No sheet or screen opens over the operation sheet, from
  **Add an operation** to **Done**, new reference included (R1, R9).
- [x] **AC4.** **+** › Brand Bosch, Reference 0 986 494 096 › **Add**
  creates the reference on the car and shows its chip checked (R9, R10).
- [x] **AC5.** A tyre without a size cannot be added: "Required" (R9).
- [x] **AC6.** The tyre form opens with the car's front size (R11).
- [x] **AC7.** **Cancel** saves nothing (R12).
- [x] **AC8.** Typing "Conti" in Brand offers Continental (R9).
- [x] **AC9.** Oil filter with Purflux LS 973 checked: tapping "Bosch F
  026 407 078" checks it and unchecks Purflux (R5).

## Open questions

None.

## Decisions

- 2026-12-21: option B of the images ("parts under the job, in one
  sheet") is chosen over A (the part as a step of the sheet) and C (no
  sheet).
- 2026-12-21, Q1: the last fitted reference is checked with its job.
- 2026-12-21, Q2: the short form has the brand, the required field of
  the kind, and Model for a tyre, Product for an oil.
- 2026-12-21, Q3: brands are searched as one types, with the original
  part and the brands for this part as chips; not the brands already
  used.
- 2026-12-21, Q5: a card opens its jobs without back arrow. To confirm
  on a phone.
- 2026-12-21, Q4: **Show all** is removed; a reference with the wrong
  type is changed from its screen.
- 2026-12-21, Q6: one reference per job: a car has one oil filter; other
  references of the job are the ones fitted before.
- 2026-12-22: R9, R10 and R12, for the form's buttons and its brand, and
  Q3, for the brand searched as one types, replaced by spec 0029: the
  buttons are in the sheet's bar, and the brand comes from a list. R2: the
  back arrow first closes the list of brands, then the form.

## Implementation notes

- App only (`app/lib/src/features/maintenance/`): the operation and jobs
  sheets become one; the part picker becomes the chips under the job;
  the short form reuses the validation of the part editor (spec 0025)
  from `revizo_core`.
- In the same pull request: 0024 R2, R3 and 0026 R2 to R4 get a dated
  line in their "Decisions" pointing to this spec; the user guide (EN,
  FR) and the screenshots `maintenance-jobs` change.
