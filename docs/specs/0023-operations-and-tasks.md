# 0023. Operations in two levels: the part of the car, then what was done

- Status: Implemented
- Roadmap: v0.6.0, "Operations in two levels"
- ADRs: [0003](../adr/0003-data-model.md) (computed, not stored; stable keys), [0007](../adr/0007-json-backups.md) (backups)
- Specs: [0006](0006-maintenance.md) (maintenance), [0007](0007-part-references.md) (part references), [0017](0017-reminders.md) and [0018](0018-reminders-opt-in.md) (reminders), [0022](0022-pdf-history.md) (PDF)
- Date: 2026-12-20

## Problem

The catalogue of spec 0006 is one flat list: *oil change*, *oil filter*,
*air filter* and *fuel filter* are four operations, though the filters are
part of an oil change. What was done is a free text. The history and the
PDF then say little: "Brakes" does not say front or rear, pads or discs, and
a reminder for "Brake pads" cannot tell the brake fluid apart (#98).

## Goals

- Two levels: the **operation** is the part of the car (Brakes); **what
  was done** is picked from the usual jobs of that operation (front pads,
  brake fluid).
- No free text by default: **Other** is the way to type one.
- Reminders and part references on what was done, not on the operation.

## Non-goals

- Converting the data logged before this version (Decisions, Q5): it
  stays readable, it is not upgraded.
- Custom operations or jobs (#20).
- The roadworthiness test: its own record since spec 0019.

## Behaviour

### The catalogue

- **R1.** There are 15 operations, each with its list of jobs, in this
  order. Every list ends with **Other**. Each job belongs to one operation
  only.

| Operation | Jobs |
| --- | --- |
| Oil change / Vidange | Engine oil / Huile moteur · Oil filter / Filtre à huile · Air filter / Filtre à air · Fuel filter / Filtre à carburant · Cabin filter / Filtre d'habitacle · Service indicator reset / Remise à zéro de l'indicateur d'entretien |
| Brakes / Freins | Front pads / Plaquettes avant · Rear pads / Plaquettes arrière · Front discs / Disques avant · Rear discs / Disques arrière · Rear drums / Tambours arrière · Rear brake shoes / Mâchoires arrière · Brake fluid / Liquide de frein · Calipers / Étriers · Brake hoses / Flexibles de frein · Handbrake cable / Câble de frein à main |
| Tyres / Pneus | Front tyres / Pneus avant · Rear tyres / Pneus arrière · Front/rear rotation / Permutation avant/arrière · Balancing / Équilibrage · Wheel alignment / Géométrie (parallélisme) · Puncture repair / Réparation de crevaison · Seasonal change / Changement saisonnier (hiver/été) · Valves or pressure sensors / Valves ou capteurs de pression |
| Timing / Distribution | Timing belt / Courroie de distribution · Tensioner and idler pulleys / Galets tendeur et enrouleur · Water pump / Pompe à eau · Timing chain / Chaîne de distribution · Auxiliary belt / Courroie d'accessoires |
| Cooling / Refroidissement | Coolant / Liquide de refroidissement · Thermostat / Thermostat · Radiator / Radiateur · Hoses / Durites |
| Air conditioning / Climatisation | Gas recharge / Recharge de gaz · Disinfection / Désinfection · Compressor / Compresseur |
| Ignition / Allumage | Spark plugs / Bougies d'allumage · Glow plugs / Bougies de préchauffage · Ignition coils / Bobines d'allumage |
| Battery / Batterie | Battery replaced / Batterie remplacée · Battery charged / Batterie rechargée · Terminals / Cosses |
| Lights / Éclairage | Left dipped beam / Feu de croisement gauche · Right dipped beam / Feu de croisement droit · Left main beam / Feu de route gauche · Right main beam / Feu de route droit · Left front position light / Feu de position avant gauche · Right front position light / Feu de position avant droit · Left front indicator / Clignotant avant gauche · Right front indicator / Clignotant avant droit · Left rear indicator / Clignotant arrière gauche · Right rear indicator / Clignotant arrière droit · Left rear light / Feu arrière gauche · Right rear light / Feu arrière droit · Left brake light / Feu stop gauche · Right brake light / Feu stop droit · Third brake light / Troisième feu stop · Left front fog light / Antibrouillard avant gauche · Right front fog light / Antibrouillard avant droit · Rear fog light / Antibrouillard arrière · Reversing light / Feu de recul · Number plate light / Éclairage de plaque · Interior light / Plafonnier |
| Wipers / Essuie-glaces | Front wiper blades / Balais avant · Rear wiper blade / Balai arrière · Washer fluid / Liquide de lave-glace |
| Suspension / Suspension | Front shock absorbers / Amortisseurs avant · Rear shock absorbers / Amortisseurs arrière · Strut mounts / Coupelles d'amortisseur · Springs / Ressorts · Bushes / Silentblocs · Ball joints and links / Rotules et biellettes · Wishbones / Triangles |
| Clutch / Embrayage | Clutch kit / Kit d'embrayage · Flywheel / Volant moteur · Release bearing / Butée · Clutch fluid / Liquide d'embrayage · Clutch cable / Câble d'embrayage |
| Gearbox and drivetrain / Boîte et transmission | Gearbox oil / Huile de boîte · Differential oil / Huile de pont · CV joint boots / Soufflets de cardan · Driveshafts / Cardans |
| Exhaust / Échappement | Silencer / Silencieux · Catalytic converter / Catalyseur · Particulate filter / Filtre à particules (FAP) · AdBlue / AdBlue · Lambda sensor / Sonde lambda |
| Other / Autre | (free text only) |

### The maintenance editor

- **R2.** **Operations** shows the 15 operations as chips, several can be
  chosen, as today (spec 0006).
- **R3.** Under it, each chosen operation has a **What was done** block
  titled with the operation ("What was done: Brakes"), listing its jobs as
  chips, several can be chosen. Choosing **Other** shows a text field under
  the block ("Other: Brakes"). The operation **Other** shows the text field
  only.
- **R4.** Each chosen operation needs at least one job, or a text under
  Other. Saving without: the block shows "Choose what was done" and the
  maintenance is not saved. Removing an operation removes its jobs.
- **R5.** The free **What was done** field of spec 0006 is gone from the
  editor. **Notes** stays.

### Reminders

- **R6.** **Remind me of the next one** (spec 0018, R1) stays one switch
  per maintenance. On, it lists each chosen job with its own **Every …
  months** and **Every … km**, prefilled with the job's common values
  (R7), empty otherwise. A job with both empty has no reminder; at least
  one job must have one, or the switch is turned off.
- **R7.** The common values move from the operations to the jobs:

| Job | Every |
| --- | --- |
| Engine oil, Oil filter, Cabin filter | 12 months or 15,000 km |
| Air filter | 24 months or 30,000 km |
| Fuel filter, Spark plugs | 48 months or 60,000 km |
| Timing belt | 60 months or 120,000 km |
| Coolant | 60 months |
| Gas recharge | 24 months |

- **R8.** A job's reminder ends when a later maintenance of the same car
  has that job (spec 0018, R3, per job). Logging it, the job's reminder
  row is prefilled with the ended reminder's frequency.
- **R9.** **Next maintenance** (spec 0018, R4) lists one line per active
  job reminder: the operation's icon, "Brakes: Brake fluid", "By 2 Mar
  2028". The reminder dialog (R5 of 0018) shows that job.

### Part references

- **R10.** A part reference's type is a job: the type list groups the jobs
  under their operation ("Brakes" › "Front pads"). Jobs that are not
  parts are left out: Service indicator reset, Front/rear rotation,
  Balancing, Wheel alignment, Puncture repair, Seasonal change, Battery
  charged, Disinfection, Gas recharge, Other.

### History, detail, PDF, search

- **R11.** The history row shows the operations, then the jobs: "Brakes:
  front pads, brake fluid · Oil change: engine oil, oil filter". The
  maintenance detail and the PDF (spec 0022, R3) show one line per
  operation with its jobs, and the Other text.
- **R12.** Removed on 2026-12-21: the app has no search of the history
  (spec 0006 has none). "Search in the history" is on the roadmap,
  `Later`.

### Data logged before this version

- **R13.** Nothing is converted (Q5). A maintenance logged before keeps its
  operations as they were: an old operation that is now an operation
  (Oil change, Battery…) shows as that operation with no job; one that is
  now a job (Oil filter, Spark plugs, Timing belt…) shows as its operation
  (Oil change, Ignition, Timing) with that job; Brake pads, Brake discs and
  Shock absorbers show as Brakes or Suspension with no job. Its old free
  text and its reminder show as before. Editing it applies R4.
- **R14.** An old part reference keeps its type: one that is now a job
  shows as that job; brake pads, brake discs, shock absorbers, tyres,
  wipers, bulbs, battery and clutch show as the operation. Editing it asks
  for a job.

### Examples

- Garage visit on 12 Jan 2027 at 98,400 km: **Oil change** (Engine oil,
  Oil filter, Air filter) and **Brakes** (Front pads, Front discs). Remind
  me on: Engine oil 12 months or 15,000 km, Oil filter the same, Air
  filter 24 months or 30,000 km, Front pads and discs left empty. Next
  maintenance shows "Oil change: Engine oil, by 12 Jan 2028 or 113,400 km",
  the same for the oil filter, and "Oil change: Air filter, by 12 Jan 2029
  or 128,400 km".
- Done myself on 3 Mar 2027: **Lights**, Left dipped beam. Saved without
  any reminder.
- **Brakes** chosen, nothing ticked, Save: "Choose what was done" under
  Brakes, not saved.

## Data

- The catalogue gains the operations `brakes`, `timing`, `ignition`,
  `suspension`, `drivetrain`, `exhaust`, and the jobs, each with a stable
  key (ADR 0003: never renamed or reused). The keys of today keep their
  meaning: `oil_change`, `tyres`, `coolant`, `air_conditioning`,
  `battery`, `bulbs` (Lights), `wipers`, `clutch` and `other` are
  operations; `oil_filter`, `air_filter`, `cabin_filter`, `fuel_filter`,
  `spark_plugs` and `timing_belt` are jobs; `brake_pads`, `brake_discs`,
  `shock_absorbers` and `roadworthiness_test` are read only (R13, R14).
- **Stored**, per maintenance: its jobs, in the order chosen, each with
  its operation, the Other text when it is Other, and its reminder (months
  and km, both nullable). **Computed**: the maintenance's operations, from
  its jobs; a job's last done date; the active reminders.
- Old maintenances keep their operation rows, their description and their
  entry reminder (R13).
- Schema 7, a new table, no row converted. Backups version 6; versions 1
  to 5 still restore, read as R13 and R14.

## Screens and text

| Key | English | French |
| --- | --- | --- |
| `workDoneLabel` | What was done: {operation} | Ce qui a été fait : {operation} |
| `workDoneOtherLabel` | Other: {operation} | Autre : {operation} |
| `workDoneRequired` | Choose what was done | Choisissez ce qui a été fait |
| `opBrakes`… | the operation and job names of R1 | the names of R1 |

The names of R1 are the English and French text of each key.

## Edge cases

- A maintenance with the operation **Other** only: its text is required
  (R4).
- The same job twice in one maintenance: not possible, each job is a chip.
- A job reminder on a maintenance later deleted: the reminder goes with it,
  as in spec 0018.
- A backup from 0.5.0 restored in this version: R13, R14. A backup of this
  version restored in 0.5.0: refused, as every newer backup (spec 0018).
- Very long Other text: wraps in the detail and the PDF, one line in the
  history row.

## Acceptance criteria

- [ ] **AC1.** Each operation of R1 offers exactly its jobs, then Other.
- [ ] **AC2.** Saving an operation with no job and no Other text is
  refused with "Choose what was done" (R4).
- [ ] **AC3.** Reminders are per job, prefilled with R7, and one ends when
  a later maintenance has that job (R6 to R8).
- [ ] **AC4.** A part reference's type is a job, grouped by operation
  (R10).
- [ ] **AC5.** History, detail and PDF show operations then jobs (R11).
- [ ] **AC6.** A 0.5.0 database and a version 5 backup open with their
  maintenances, references and reminders shown as R13 and R14.

## Open questions

None.

## Decisions

- 2026-12-20, Q1: reminders are per job, not per operation (R6 to R9).
- 2026-12-20, Q2: part references are per job (R10).
- 2026-12-20, Q3: one maintenance can have several operations (R2).
- 2026-12-20, Q4: each operation needs at least one job; "Brakes" alone
  says nothing (R4).
- 2026-12-20, Q5: no conversion of existing data, the maintainer is the
  only user and will start again; old data stays readable (R13, R14).
- 2026-12-20, Q6: left and right are separate jobs for the lights (R1).
- 2026-12-20, Q7: no duplicates: the cabin filter is in Oil change, the
  water pump in Timing (R1).
- 2026-12-20, Q8: the lists of R1 are approved.
- 2026-12-20, Q9: no common value for the brake fluid. Only values that
  hold for most cars are prefilled; the others start empty (R7).
- 2026-12-20, Q10: one **Remind me of the next one** switch per
  maintenance, with a row per chosen job (R6).
- 2026-12-21, #100 question 1: R12 is removed; a search of the history
  is a later item of its own.
- 2026-12-21, #100 question 2, confirmed as built: a reminder on
  **Other** ends with any later **Other** of the same operation,
  whatever its text (R8).
- 2026-12-21, #100 question 3, confirmed as built: the free text of a
  maintenance logged before v0.6.0 is kept and shown, not editable; its
  reminder prefills every job row (R13).
- 2026-12-21, #100 question 4, confirmed as built: an old reminder ends
  with any later job of its operation (Oil change, Brakes); Oil filter
  only with the job Oil filter (R13).
- 2026-12-21, #100 question 5, confirmed as built: the history row is
  limited to 3 lines in all, not the Other text to one line.

## Implementation notes

- `revizo_core`: the operations and jobs, their keys and links, the
  reminder rules per job. `revizo_data`: schema 7 and backups version 6.
  `app`: editor, history, detail, references, Next maintenance, PDF, the
  names in both ARB files, icons for the new operations.
- One pull request per layer, stacked, or one if it stays readable.
