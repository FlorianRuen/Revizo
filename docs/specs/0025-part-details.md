# 0025. Part details: tyres, oil, bulbs, wiper blades, battery

- Status: Implemented
- Roadmap: v0.7.0, "Tyres and other parts get their own fields"
- ADRs: [0003](../adr/0003-data-model.md), [0006](../adr/0006-shop-links.md) (shop links), [0007](../adr/0007-json-backups.md)
- Specs: amends [0007](0007-part-references.md) (R2, R4, R5) and [0010](0010-part-brands.md) (R2); [0023](0023-operations-and-tasks.md) (jobs); [0005](0005-vehicles.md) (car details)
- Date: 2026-12-20

## Problem

Every part is a brand and a reference (spec 0007). That fits an oil filter
(MANN, W 712/75), not a tyre: what matters is its size, 205/55 R16 91V,
then its model, Michelin CrossClimate 2. The brand list also offers Total
and Bosch for a tyre, after the tyre makers (#104).

## Goals

- Tyres, engine oil, bulbs, wiper blades and batteries get the fields
  that describe them.
- The brand list shows only the makers of the part.
- The car's tyre size on its page.

## Non-goals

- Other parts with their own fields (spark plugs, filters): later, as
  they come.
- Checking a size or a bulb against the car.

## Behaviour

### Brands

- **R1.** For a job that has makers listed (spec 0010), the brand list
  shows: "{make} (original part)", **For this part**, **Already used**
  (only brands already used for this kind of part), then **Other**. **All
  brands** is gone for it. A job with no makers listed keeps the list of
  spec 0010.

### Fields per kind of part

- **R2.** The part editor shows, after **Type**, the fields of the type's
  kind. **Reference** is required for the other kinds only (spec 0007).

| Kind (jobs) | Fields | Required |
| --- | --- | --- |
| Tyre (Front tyres, Rear tyres) | **Size** (`205/55 R16`), **Load and speed index** (`91V`), **Brand**, **Model** (`CrossClimate 2`), **Season** (Summer, Winter, All season) | Size. No reference field. |
| Engine oil (Engine oil) | **Brand**, **Product** (`Quartz Ineo ECS`), **Viscosity** (`5W-30`), **Standard** (`ACEA C3, VW 504 00`), **Reference** | Viscosity |
| Bulb (every job of Lights) | **Bulb type** (`H7`), **Brand**, **Reference** | Bulb type |
| Wiper blade (Front wiper blades, Rear wiper blade) | **Length** in mm, and for the front a second **Passenger side length** (`600` and `400`), **Brand**, **Reference** | Length |
| Battery (Battery replaced) | **Capacity** in Ah (`70`), **Cold cranking** in A (`640`), **Brand**, **Reference** | Capacity |

- **R3.** Formats:
  - Size: width / ratio R diameter; typed `205/55R16`, `205 55 16` or
    `205/55 r16`, stored `205/55 R16`. Width 125 to 355, ratio 25 to 85
    in steps of 5, diameter 12 to 24. Otherwise "Type a size like 205/55
    R16".
  - Load and speed index: 2 or 3 digits, then one letter among J K L M N
    P Q R S T H V W Y (Z, ZR accepted); stored upper case (`91V`).
  - Viscosity: picked from 0W-16, 0W-20, 0W-30, 0W-40, 5W-20, 5W-30,
    5W-40, 10W-40, 15W-40, or typed with **Other**.
  - Bulb type: picked from H1, H3, H4, H7, H8, H11, H15, HB3, HB4, D1S,
    D2S, D3S, D4S, W5W, W16W, W21W, P21W, P21/5W, PY21W, R5W, C5W, LED,
    or typed with **Other**.
  - Lengths: whole millimetres, 250 to 1,000. Capacity: 20 to 250 Ah.
    Cold cranking: 100 to 1,500 A.
- **R4.** How a part reads, in the Parts tab, the part screen (large
  type), the maintenance and the PDF:
  - tyre: "Michelin CrossClimate 2 · 205/55 R16 91V · All season";
  - oil: "Total Quartz Ineo ECS · 5W-30";
  - bulb: "Philips H7";
  - wiper blades: "Bosch · 600 + 400 mm";
  - battery: "Varta · 70 Ah, 640 A";
  each with the empty parts left out.
- **R5.** **Buy on…** (spec 0007, R5) searches for the brand, then the
  model or product, then the size, viscosity, bulb type or reference:
  `Michelin CrossClimate 2 205/55 R16 91V`, `Total Quartz Ineo ECS 5W-30`,
  `Philips H7`. **Copy the reference** copies the same text. Any other
  part searches for its brand and reference: `Purflux LS 973` (amended
  on 2026-12-21, see Decisions).

### The car's tyres

- **R6.** The car's details (spec 0005) show **Tyres**: the size and index
  of the tyre references last fitted (spec 0024) on the front and the
  rear: "205/55 R16 91V", or "Front 225/40 R18 92Y, rear 255/35 R18 94Y"
  when they differ. Without a tyre fitted, the last tyre reference added.
  Without any, nothing. Computed, not stored.

### Before this version

- **R7.** A reference added before keeps its brand and reference and
  reads as before. Editing it shows its kind's fields, empty; the old
  reference stays in **Reference** (shown for every kind when it is not
  empty).

### Examples

- Front tyres: size `225/45r17`, index `94w`, brand Michelin, model
  `Pilot Sport 5`, season Summer. Stored "225/45 R17", "94W". The car
  shows "Tyres 225/45 R17 94W"; **Buy on Oscaro** searches `Michelin Pilot
  Sport 5 225/45 R17 94W`.
- Engine oil: brand Total, product `Quartz Ineo ECS`, viscosity 5W-30,
  standard `ACEA C3`. Reads "Total Quartz Ineo ECS · 5W-30".
- Brand list for a tyre: Renault (original part), then Bridgestone,
  Continental, Michelin…, then brands already typed for tyres, then Other.
  No Total, no Bosch.

## Data

- **Stored**, on a part reference, all optional: tyre size, load and
  speed index, model, season (stable key `summer`, `winter`,
  `all_season`), product, viscosity, standard, bulb type, length, second
  length, capacity, cold cranking. The reference becomes optional in the
  table; the editor requires it for the other kinds (R2).
- **Computed**: how a part reads (R4), the search text (R5), the car's
  tyres (R6).
- Schema 8 and backups version 7, with spec 0024.

## Screens and text

| Key | English | French |
| --- | --- | --- |
| `fieldTyreSize` | Size | Dimension |
| `tyreSizeHint` | 205/55 R16 | 205/55 R16 |
| `errorTyreSize` | Type a size like 205/55 R16 | Saisissez une dimension comme 205/55 R16 |
| `fieldLoadSpeed` | Load and speed index | Indice de charge et de vitesse |
| `errorLoadSpeed` | Type an index like 91V | Saisissez un indice comme 91V |
| `fieldModel` | Model | Modèle |
| `fieldSeason` | Season | Saison |
| `seasonSummer` | Summer | Été |
| `seasonWinter` | Winter | Hiver |
| `seasonAll` | All season | Toutes saisons |
| `fieldProduct` | Product | Produit |
| `fieldViscosity` | Viscosity | Viscosité |
| `fieldOilStandard` | Standard | Norme |
| `fieldBulbType` | Bulb type | Type d'ampoule |
| `fieldLength` | Length | Longueur |
| `fieldPassengerLength` | Passenger side length | Longueur côté passager |
| `fieldCapacity` | Capacity | Capacité |
| `fieldColdCranking` | Cold cranking | Courant de démarrage |
| `errorRequired` | Required | Obligatoire |
| `carTyres` | Tyres | Pneus |
| `carTyresFrontRear` | Front {front}, rear {rear} | Avant {front}, arrière {rear} |

## Edge cases

- A tyre with an index but no size: refused, size required.
- `205/55 R16` typed with a different spacing: one stored form, so two
  identical tyres are equal.
- A part's type changed from Oil filter to Engine oil: the reference
  stays, the oil fields appear empty.
- Front tyres fitted, rear never: the car shows the front size only, as
  "205/55 R16".

## Acceptance criteria

- [ ] **AC1.** The tyre editor has no reference, requires a valid size
  and stores it normalized (R2, R3).
- [ ] **AC2.** The brand list for a tyre has no Total and no Bosch (R1).
- [ ] **AC3.** Each kind reads as R4 and searches as R5.
- [ ] **AC4.** The car shows its tyre size, front and rear when they
  differ (R6).
- [ ] **AC5.** A reference added before reads as before (R7).

## Open questions

None.

## Decisions

- 2026-12-20, Q1: the brand list shows only the makers of the part.
- 2026-12-20, Q2: tyres have size, index, brand, model and season, no
  reference.
- 2026-12-20, Q3: engine oil, bulbs, wiper blades and batteries get their
  fields now too; other parts later.
- 2026-12-20, Q4: the car's tyre size on its page.
- 2026-12-21, #107 question 1: amends R5. A kind without its own fields
  (filters, pads, discs…) searches brand + reference: `Purflux LS 973`,
  not `LS 973`. **Copy the reference** copies the same text. A reference
  added before with no details searches as before (R7).
- 2026-12-21, #107 question 2, confirmed as built: a length, capacity or
  cold cranking out of range reads "Between {min} and {max}" ("Entre
  {min} et {max}").
- 2026-12-21, #107 question 4, confirmed as built: the ZR speed rating is
  stored as typed, upper case, no space: `97ZR`.

## Implementation notes

Built with specs 0024 and 0026: one schema change (8), one backup version
(7).
