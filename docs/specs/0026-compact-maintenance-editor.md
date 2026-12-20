# 0026. A compact maintenance editor

- Status: Draft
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

The three images of #105: the empty editor, the editor with an oil change
and front brakes, and the Brakes sheet with a part chosen.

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

- **Q12.** Do the three images of #105 suit you, or what should change?

## Decisions

- 2026-12-20, Q9: one operation at a time with **Add an operation**,
  pending the maintainer's look at the images (Q12).
- 2026-12-20, Q10: cost, done by, notes and reminder hidden until an
  operation is chosen.
- 2026-12-20, Q11: one cost per maintenance.

## Implementation notes

Built with specs 0024 and 0025.
