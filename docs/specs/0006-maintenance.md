# 0006. Maintenance log

- Status: Implemented
- Roadmap: v0.1.0, "Maintenance log" (#8)
- ADRs: [0002](../adr/0002-units-money-dates-mileage.md) (costs, dates, mileage), [0003](../adr/0003-data-model.md) (entries, the mileage rule)
- Specs: [0003](0003-identity.md) (catalogue icons and names), [0005](0005-vehicles.md) (the vehicle screen), [0007](0007-part-references.md) (parts fitted during an entry)
- Date: 2026-12-17

Decisions of the agent, accepted in advance by the maintainer, to review after testing (2026-12-17).

## Problem

A car's maintenance history lives in a pile of invoices and a booklet
that is never at hand. When a garage asks "when was the timing belt
done?", or when the car is sold, people cannot answer without searching.

## Goals

- Log a maintenance in a few taps: date, mileage, what was done, cost,
  who did it.
- See a car's whole history, newest first, readable at a glance by its
  icons.
- The car's mileage follows the maintenance, without ever going back.

## Non-goals

- Reminders by date or mileage (#13), photos of invoices (#14), PDF
  export (#15), costs per car and per year (#23).
- Custom operations (#20): what is not in the catalogue goes in the free
  text or as "Other".
- Other currencies than the euro (#19).

## Behaviour

### Entry editor

- **R1.** Fields, in this order:
  - **Date**, a date picker, today by default, not after today;
  - **Mileage**, the car's current mileage by default, 0 to 2,000,000 km,
    typed as in spec 0005;
  - **Operations**: the catalogue (spec 0003) as chips with their icons;
    any number can be chosen, kept in the order they were tapped;
    tapping a chosen chip removes it;
  - **What was done**, free text, required when no operation is chosen;
  - **Cost**, optional, in euros, cents allowed (`89`, `89,90`,
    `1 234,50`), not negative;
  - **Done by**: **Garage** (default), with an optional **Garage name**,
    or **Myself**;
  - **Notes**, optional.
- **R2.** **Save** with neither an operation nor a text shows "Choose an
  operation or say what was done." and saves nothing.
- **R3. Mileage rule.** Saving an entry raises the car's mileage to the
  entry's when it is higher. It never lowers it. A lower mileage is
  accepted (an old invoice): the field shows the hint "Lower than the
  car's 84,200 km: the car's mileage stays." and Save works.
- **R4.** Editing an entry follows R3 again; editing it to a lower
  mileage, or deleting it, does not change the car's mileage.

### History tab

- **R5.** The car's entries, grouped by year, newest year first, each
  year newest first (by date, then mileage). Each entry shows: the date,
  the mileage, the icons and names of its operations, the free text (two
  lines at most), the cost, and "Garage Martin", "Garage" or "Myself".
- **R6.** With no entry: "No maintenance yet" and **Add a maintenance**.

### Entry detail

- **R7.** Tapping an entry opens its detail: everything of R1, the notes,
  and **Parts fitted** with the part references linked to it (spec 0007),
  each opening its part. **Add a part** opens the part editor with
  "Fitted during" set to this entry.
- **R8.** **Edit** opens the editor filled in. **Delete** asks: "Delete
  this maintenance? The parts fitted during it are kept. The car's
  mileage does not change." with **Cancel** and **Delete** in red. After
  deleting, the History tab.

### Examples

- The Clio is at 80,000 km. On 2 March 2026 Léa logs an oil change and
  an oil filter at 84,200 km, Garage Martin, 89 €: the Clio shows
  84,200 km, and the history starts with "2026 · 2 March · 84,200 km ·
  Oil change, Oil filter · Garage Martin · 89 €".
- She then logs an old invoice: 14 May 2024, 61,000 km, timing belt,
  650 €. The hint shows, Save works, the Clio stays at 84,200 km, and the
  entry is under 2024.
- She changes her wipers herself, 12 €, typing "Bosch front wipers" with
  the Wipers operation: "Myself · 12 €".
- She deletes the 2 March entry: the Purflux oil filter reference stays
  in Parts, without "Fitted during"; the Clio stays at 84,200 km.

## Data

The `maintenance_entries` and `maintenance_operations` tables of ADR 0003,
unchanged: date as a day, mileage in km, cost in cents (EUR) or none,
performer `garage` or `myself`, the garage's name only for a garage, free
text and notes trimmed. Operations by stable name, in the chosen order,
without duplicates. The order of the history and the last date are
computed, never stored. No schema change.

## Screens and text

| Key | English | French |
| --- | --- | --- |
| `maintenanceNew` | New maintenance | Nouvel entretien |
| `maintenanceEdit` | Edit the maintenance | Modifier l’entretien |
| `maintenanceAdd` | Add a maintenance | Ajouter un entretien |
| `maintenanceDate` | Date | Date |
| `maintenanceMileage` | Mileage | Kilométrage |
| `maintenanceOperations` | Operations | Opérations |
| `maintenanceDescription` | What was done | Ce qui a été fait |
| `maintenanceCost` | Cost | Coût |
| `maintenanceDoneBy` | Done by | Fait par |
| `performerGarage` | Garage | Garage |
| `performerMyself` | Myself | Moi-même |
| `maintenanceGarageName` | Garage name | Nom du garage |
| `maintenanceNotes` | Notes | Notes |
| `maintenanceLowerMileage` | Lower than the car's {mileage}: the car's mileage stays. | Inférieur aux {mileage} de la voiture : son kilométrage ne change pas. |
| `errorMaintenanceEmpty` | Choose an operation or say what was done. | Choisissez une opération ou dites ce qui a été fait. |
| `errorCost` | Type an amount, such as 89 or 89.90. | Saisissez un montant, comme 89 ou 89,90. |
| `historyEmpty` | No maintenance yet | Aucun entretien pour l’instant |
| `maintenancePartsFitted` | Parts fitted | Pièces posées |
| `maintenanceDeleteTitle` | Delete this maintenance? | Supprimer cet entretien ? |
| `maintenanceDeleteBody` | The parts fitted during it are kept. The car's mileage does not change. | Les pièces posées sont conservées. Le kilométrage de la voiture ne change pas. |

Costs are shown with the language's format: "89.90 €" / "89,90 €";
"1,234.50 €" / "1 234,50 €".

## Edge cases

- Two entries on the same day: the higher mileage first.
- An entry of a past year at a higher mileage than the car (a typing
  mistake): the car's mileage is raised; the person corrects it in the
  vehicle editor.
- Very long text or notes: no limit; two lines in the history, whole on
  the detail screen.
- A cost of 0: shown "0 €" (a free repair under warranty); no cost: no
  amount shown.
- The garage name is dropped when Done by is Myself.
- An operation from a newer backup unknown to this version shows as
  Other (ADR 0003).

## Acceptance criteria

- [ ] **AC1.** The editor has the fields and defaults of R1; chips keep the
  order tapped; a negative or malformed cost shows `errorCost`.
- [ ] **AC2.** Save without operation and text shows the error of R2.
- [ ] **AC3.** A higher mileage raises the car's; a lower one shows the
  hint and leaves it (R3); editing and deleting never lower it (R4).
  Tested in `revizo_core` and `revizo_data`.
- [ ] **AC4.** The history groups by year, newest first, with the content
  of R5, in both languages.
- [ ] **AC5.** The detail shows the parts fitted, and Add a part pre-fills
  "Fitted during" (R7).
- [ ] **AC6.** Deleting keeps the parts, without their link, and the car's
  mileage (R8).

## Open questions

None.

## Decisions

- 2026-12-17: dates not after today: Revizo logs what was done; planned
  maintenance is for reminders (#13).
- 2026-12-17: a lower mileage is accepted with a hint, never refused
  (R3).
- 2026-12-17: Garage is the default for Done by; cost not negative; no
  length limit on texts.
- 2026-12-18: implemented in #27. The string keys and a few wordings differ from the tables; the ARB files are the reference.

## Implementation notes

- Rules: `Mileage.raised`, `Money.tryParse`, `History.byYear` in
  `revizo_core`; `GarageRepository.saveEntry` raises the car's mileage in
  the same transaction.
