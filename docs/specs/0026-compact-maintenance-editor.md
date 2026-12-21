# 0026. A compact maintenance editor

- Status: Implemented
- Roadmap: v0.7.0, "Maintenance editor: compact operations and jobs"
- ADRs: none
- Specs: amends [0006](0006-maintenance.md) (editor) and [0023](0023-operations-and-tasks.md) (R2, R3, R6); [0024](0024-parts-fitted.md) (parts fitted)
- Date: 2026-12-20

## Problem

The editor shows the 15 operations as chips, then each chosen operation's
jobs as chips (spec 0023): they fill the screen. The cost, who did it and
the notes come first, though a cost means nothing before an operation is
chosen, and one is required (#105).

## Goals

- The editor reads as the list of what was done: one row per operation.
- Cost, done by, reminder and notes once something was done.

## Non-goals

- A cost per operation (Decisions, Q11).
- Any data change.

## Behaviour

- **R1.** From the top: **Date** and **Mileage** side by side, then **What
  was done**: one card per chosen operation, then **Add an operation**.
- **R2.** **Add an operation** opens a sheet listing the operations not
  yet chosen, with their icons. Picking one opens its jobs sheet (R3) at
  once.
- **R3.** The jobs sheet, titled "Brakes: what was done", lists the jobs
  with check boxes, then **Other** (with its text field when checked),
  and **Done**. **Done** with nothing checked says "Choose what was done"
  (spec 0023, R4). Closing the sheet another way on a new operation
  drops it.
- **R4.** Under each checked job that can be a part (spec 0023, R10), the
  sheet shows **Choose the part fitted**, or the parts chosen, which open
  the picker of spec 0024, R2.
- **R5.** A card shows the operation's icon and name, its jobs ("Front
  pads, front discs"), each part fitted on its own line, and a cross to
  remove the operation. Tapping the card opens its jobs sheet.
- **R6.** Until an operation is chosen, the editor shows only R1 and the
  line "Add an operation to enter the cost, who did it and a reminder."
  **Save** is greyed out.
- **R7.** Then come **Cost**, **Done by** (and the garage), **Remind me of
  the next one** and **Notes**. One cost for the maintenance.
- **R8.** **Remind me of the next one** shows, when on, a one-line summary
  ("Engine oil, oil filter: 12 months or 15,000 km"); tapping it opens
  the reminder rows of spec 0023, R6, in a sheet.

### Examples

- New maintenance: date 12/01/2027, mileage 98,400 km, **Add an
  operation**, the line of R6; **Save** greyed out.
- **Add an operation** › Oil change › check Engine oil, Oil filter, Air
  filter, choose MANN W 712/75 under Oil filter, **Done**. Then Brakes ›
  Front pads (Bosch 0 986 494 096), Front discs, **Done**. The editor
  shows two cards, "Oil change · Engine oil, oil filter, air filter" with
  its parts under it, and "Brakes · Front pads, front discs", then Cost
  289 €, Done by Garage, Garage du Centre, the reminder summary, Notes.

## Data

None.

## Screens and text

| Key | English | French |
| --- | --- | --- |
| `addOperation` | Add an operation | Ajouter une opération |
| `addOperationFirst` | Add an operation to enter the cost, who did it and a reminder. | Ajoutez une opération pour saisir le coût, qui l'a fait et un rappel. |
| `jobsSheetTitle` | {operation}: what was done | {operation} : ce qui a été fait |
| `jobsDone` | Done | Valider |
| `removeOperation` | Remove {operation} | Retirer {operation} |

## Edge cases

- All 15 operations chosen: **Add an operation** is hidden.
- A maintenance logged before v0.6.0, with an operation and no job: its
  card reads the operation alone; opening it asks for a job.
- Long Other text: two lines on the card, whole in the sheet.

## Acceptance criteria

- [ ] **AC1.** A new editor shows only date, mileage and **Add an
  operation** (R6).
- [ ] **AC2.** Adding Brakes, checking Front pads and Done shows a card
  "Brakes · Front pads" (R2, R3, R5).
- [ ] **AC3.** Cost, done by, reminder and notes appear after the first
  operation (R7).

## Open questions

None.

## Decisions

- 2026-12-20, Q9: one operation at a time with **Add an operation**,
  as in the three images shown to the maintainer.
- 2026-12-20, Q10: cost, done by, notes and reminder hidden until an
  operation is chosen.
- 2026-12-20, Q11: one cost per maintenance.
- 2026-12-20, Q12: the images (empty editor, filled editor, Brakes
  sheet with a part) are approved.
- 2026-12-21: R2, R3 and R4 replaced by spec 0027 (R1 to R4): one sheet
  for the grid of operations and the jobs, a back arrow to the grid, the
  title the operation's name; the parts under the jobs are spec 0027's.

## Implementation notes

Built with specs 0024 and 0025.
