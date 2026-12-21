# 0024. Parts fitted: picked from the car's references

- Status: Implemented
- Roadmap: v0.7.0, "Parts fitted picked from the car's references"
- ADRs: [0003](../adr/0003-data-model.md) (UUIDs, computed not stored), [0007](../adr/0007-json-backups.md) (backups)
- Specs: amends [0007](0007-part-references.md) (R2, R3, R4, Data); [0023](0023-operations-and-tasks.md) (jobs); [0022](0022-pdf-history.md) (PDF); [0026](0026-compact-maintenance-editor.md) (where the picker sits)
- Date: 2026-12-20

## Problem

A part reference is linked to at most one maintenance, the one it was
fitted during (spec 0007). The same oil filter, MANN W 712/75, is fitted
at every oil change: today the person types it again each time, or links
it to one maintenance only (#103).

## Goals

- Logging a maintenance, pick the parts fitted from the car's references,
  or add a new one there.
- One reference fitted during several maintenances.

## Non-goals

- Stock, quantities or prices of parts.
- Moving a reference from one car to another.

## Behaviour

- **R1.** A reference can be fitted during any number of the car's
  maintenances; a maintenance can have any number of references fitted.
- **R2.** In the maintenance editor, each chosen job that can be a part
  (spec 0023, R10) has **Part fitted** under it (spec 0026, R4). Tapping
  it opens a sheet:
  1. the car's references of that job, the last fitted first, then the
     others alphabetically, one check box each;
  2. **Show all**, which adds the car's other references, grouped by job;
  3. **New reference**, which opens the part editor with the job as type;
     saved, the new reference is checked.
  None, one or several can be checked. Nothing is required.
- **R3.** The job then reads its parts under it: "Oil filter · MANN W
  712/75". They are saved with the maintenance.
- **R4.** Editing a reference changes it in every maintenance it was
  fitted during. A part that really changed is a new reference (Decisions,
  Q3).
- **R5.** The part screen (spec 0007, R4) lists **Fitted during**: every
  maintenance with it, newest first ("12 Jan 2027 · 98,400 km · Oil
  change"), each opening that maintenance. None: "Not fitted during a
  logged maintenance".
- **R6.** The part editor no longer has **Fitted during**: the link is
  made from the maintenance. **Add a part** on a maintenance's detail
  (spec 0007, R3) is replaced by **Edit**, which opens the editor.
- **R7.** Deleting a maintenance removes its links, never the references.
  Deleting a reference fitted during maintenances asks "Delete this
  reference? It is removed from 3 maintenances."
- **R8.** The PDF (spec 0022, R3) lists under each maintenance the parts
  fitted; its **Part references** section lists those never fitted.
- **R9.** A reference linked to a maintenance before this version keeps
  that link, as its first (Decisions, Q4).

### Examples

- Oil change on 12 Jan 2027: Engine oil, Oil filter. Under Oil filter,
  **Part fitted** offers "MANN W 712/75" (fitted on 3 Feb 2026) first;
  check it. The reference now shows two maintenances under **Fitted
  during**.
- Front pads, Bosch not in the car's references: **New reference**, type
  Front pads already set, brand Bosch, reference `0 986 494 096`, Save:
  it is checked under Front pads.

## Data

- **Stored**: a new table of links, part reference and maintenance, both
  by id, unique together. The `maintenance_id` column of
  `part_references` is read once by the migration, which makes it a link
  (R9), then no longer used.
- **Computed**: a reference's maintenances, a maintenance's parts, "the
  last fitted first".
- Schema 8 (with spec 0025). Backups version 7, with the links; versions
  1 to 6 still restore, their `maintenanceId` read as one link.

## Screens and text

| Key | English | French |
| --- | --- | --- |
| `partFittedLabel` | Part fitted | Pièce posée |
| `partFittedChoose` | Choose the part fitted | Choisir la pièce posée |
| `partFittedShowAll` | Show all | Tout afficher |
| `partFittedNew` | New reference | Nouvelle référence |
| `partFittedNone` | Not fitted during a logged maintenance | Pas posée lors d'un entretien noté |
| `partDeleteFitted` | Delete this reference? It is removed from {count, plural, =1{1 maintenance} other{{count} maintenances}}. | Supprimer cette référence ? Elle est retirée de {count, plural, =1{1 entretien} other{{count} entretiens}}. |

## Edge cases

- A job with no reference of its kind on the car: the sheet shows **Show
  all** (when the car has others) and **New reference**.
- A job unchecked in the editor: its parts are unlinked when saving.
- The same reference under two jobs of one maintenance: one link.
- A car with no reference at all: **New reference** only.

## Acceptance criteria

- [ ] **AC1.** A reference fitted during two maintenances shows both on
  its screen (R1, R5).
- [ ] **AC2.** The sheet lists the job's references first, the last
  fitted on top (R2).
- [ ] **AC3.** **New reference** from the sheet comes back checked (R2).
- [ ] **AC4.** Deleting a maintenance keeps its references (R7).
- [ ] **AC5.** A schema 7 database and a version 6 backup keep their
  links (R9).

## Open questions

None.

## Decisions

- 2026-12-20, Q1: the parts are picked in the maintenance editor, under
  each job.
- 2026-12-20, Q2: the job's references first, then **Show all**.
- 2026-12-20, Q3: editing a reference changes it everywhere.
- 2026-12-20, Q4: today's links are kept.
- 2026-12-21: R2 and R3 replaced by spec 0027 (R5 to R12): the parts are
  chips under the job, one reference per job (R1 within one job), the
  last fitted checked; **Show all** removed; a new reference is added in
  place.

## Implementation notes

Built with specs 0025 and 0026, which change the same editor and table:
one schema change (8) and one backup version (7) for the three.
