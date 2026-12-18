# 0005. Vehicles: the garage, the vehicle editor and the vehicle screen

- Status: Implemented
- Roadmap: v0.1.0, "Vehicles" (#7)
- ADRs: [0002](../adr/0002-units-money-dates-mileage.md) (mileage, dates), [0003](../adr/0003-data-model.md) (vehicles), [0008](../adr/0008-number-plates.md) (plates, VIN)
- Specs: [0003](0003-identity.md) (plate badge), [0006](0006-maintenance.md) (History tab), [0007](0007-part-references.md) (Parts tab)
- Date: 2026-12-17

Decisions of the agent, accepted in advance by the maintainer, to review after testing (2026-12-17).

## Problem

People who look after one or several cars need to find each one quickly,
by the name they use or by its plate, and to have its details at hand
(engine, VIN, first registration) when a garage or a shop asks for them.

## Goals

- The garage, the home screen, lists every car with what matters at a
  glance.
- Adding or editing a car takes the fields a garage or a shop asks for,
  with checks that catch typing mistakes on plates, VINs and mileage.
- Each car has its screen, with its history and its parts.

## Non-goals

- Looking up a car's make and model from its plate (#12).
- Miles (#18), photos of the car, reminders (#13), costs per car (#23).
- Sorting or searching the garage: the list stays short.

## Behaviour

### Garage

- **R1.** The garage lists the cars in the order they were added. Each
  card shows: the plate badge (spec 0003), the display name, the
  description, the mileage, and "Last maintenance: 2 March 2026" when the
  car has an entry. Tapping a card opens the vehicle screen.
- **R2.** The display name is the nickname; without one, make and model
  ("Renault Clio"); without them, the plate. The description is make,
  model and version as far as known ("Renault Clio 1.0 TCe 90"); it is
  hidden when it is the same text as the display name.
- **R3.** Mileage is shown with the language's separator: "84,200 km" in
  English, "84 200 km" in French.
- **R4.** With no car, the garage shows "No car yet" and **Add a car**.
  Otherwise **Add a car** is a floating button. A gear opens Settings.

### Vehicle editor

- **R5.** Fields, in this order:
  - **Plate**, required, with **Format**: a segmented button French /
    Other. For a new car the format is guessed as in spec 0004, R7; for a
    car being edited it stays as stored until changed.
  - **Nickname**, **Make**, **Model**, **Version** ("1.0 TCe 90"),
    optional.
  - **Fuel**, optional: Petrol, Diesel, Hybrid, Plug-in hybrid,
    Electric, LPG, Other.
  - **First registration**, optional, a date picker, not after today.
  - **VIN**, optional: 17 letters and digits without I, O and Q; spaces
    are removed and letters upper-cased.
  - **Mileage**, required, 0 to 2,000,000 km; `84200`, `84 200`,
    `84.200` and `84,200` all read 84,200; decimals are refused.
- **R6.** Plates are checked and written as ADR 0008 says: a French plate
  `ab 123 cd` is saved `AB-123-CD`; an Other plate is upper-cased, spaces
  collapsed.
- **R7.** Errors show under their field when **Save** is tapped, and
  clear as the field is corrected. Save does nothing while one remains.
- **R8.** Two cars cannot have the same plate: `AB123CD` and `AB-123-CD`
  are the same plate. Editing a car keeps its own plate.

### Vehicle screen

- **R9.** A header: the plate badge, the display name, the description,
  the mileage, then the details known: fuel, first registration ("14 May
  2019"), VIN. Unknown details are not shown.
- **R10.** Two tabs: **History** (spec 0006) and **Parts** (spec 0007).
  The floating button adds a maintenance on History and a part on Parts.
- **R11.** The app bar has **Edit** (the editor of R5, filled in) and a
  menu with **Delete**. Delete asks: "Delete Clio? Its 12 maintenance
  entries and 8 part references are deleted too. There is no undo."
  with **Cancel** and **Delete** in red. After deleting, the garage.

### Examples

- Garage with the Clio (`AB-123-CD`, 84,200 km, last maintenance
  2 March 2026) and a 308 without nickname (`GH-456-JK`, make Peugeot,
  model 308 SW): the cards read "Clio · Renault Clio 1.0 TCe 90 ·
  84,200 km · Last maintenance: 2 March 2026" and "Peugeot 308 SW ·
  Peugeot 308 SW 1.5 BlueHDi 130 · 121,500 km". Without its version, the
  308's description would be "Peugeot 308 SW", the same as its name, and
  is not shown.
- Adding `AB 123 CD` again, French: "Another car already has this
  plate."
- `AB-000-CD`: "This plate is never issued: no I, O or U, no SS or WW,
  no 000." Changing the format to Other accepts it.
- Mileage `84,5`: "Type a whole number of kilometres, from 0 to
  2,000,000."

## Data

The `vehicles` table of ADR 0003, unchanged: plate and format, nickname,
make, model, version, fuel, first registration, VIN, mileage. IDs are
UUIDs v7, so ordering by ID is the order of adding. The last maintenance
date is computed from the entries, never stored. No schema change.

## Screens and text

| Key | English | French |
| --- | --- | --- |
| `garageTitle` | Garage | Garage |
| `garageEmpty` | No car yet | Aucune voiture pour l’instant |
| `garageAddCar` | Add a car | Ajouter une voiture |
| `garageLastMaintenance` | Last maintenance: {date} | Dernier entretien : {date} |
| `mileageValue` | {mileage} km | {mileage} km |
| `vehicleNew` | New car | Nouvelle voiture |
| `vehicleEdit` | Edit the car | Modifier la voiture |
| `vehiclePlate` | Plate | Plaque |
| `vehicleFormatFrench` | French | Française |
| `vehicleFormatOther` | Other | Autre |
| `vehicleNickname` | Nickname | Surnom |
| `vehicleMake` | Make | Marque |
| `vehicleModel` | Model | Modèle |
| `vehicleVersion` | Version (engine) | Version (moteur) |
| `vehicleFuel` | Fuel | Énergie |
| `fuelPetrol` … `fuelOther` | Petrol, Diesel, Hybrid, Plug-in hybrid, Electric, LPG, Other | Essence, Diesel, Hybride, Hybride rechargeable, Électrique, GPL, Autre |
| `vehicleFirstRegistration` | First registration | Première immatriculation |
| `vehicleVin` | VIN | Numéro VIN |
| `vehicleMileage` | Current mileage | Kilométrage actuel |
| `errorPlateEmpty` | Type the plate. | Saisissez la plaque. |
| `errorPlateFrenchShape` | A French plate reads AB-123-CD. | Une plaque française s’écrit AB-123-CD. |
| `errorPlateNotIssued` | This plate is never issued: no I, O or U, no SS or WW, no 000. | Cette plaque n’existe pas : ni I, O ou U, ni SS ou WW, ni 000. |
| `errorPlateOther` | Up to 15 letters, digits, spaces or dashes. | Jusqu’à 15 lettres, chiffres, espaces ou tirets. |
| `errorPlateDuplicate` | Another car already has this plate. | Une autre voiture a déjà cette plaque. |
| `errorVin` | A VIN has 17 letters and digits, without I, O or Q. | Un VIN compte 17 lettres et chiffres, sans I, O ni Q. |
| `errorMileage` | Type a whole number of kilometres, from 0 to 2,000,000. | Saisissez un nombre entier de kilomètres, de 0 à 2 000 000. |
| `vehicleHistoryTab` | History | Historique |
| `vehiclePartsTab` | Parts | Pièces |
| `vehicleDeleteTitle` | Delete {name}? | Supprimer {name} ? |
| `vehicleDeleteBody` | Its {entries} maintenance entries and {parts} part references are deleted too. There is no undo. | Ses {entries} entretiens et {parts} références de pièces sont supprimés aussi. Impossible d’annuler. |
| `actionSave` / `actionCancel` / `actionDelete` / `actionEdit` | Save / Cancel / Delete / Edit | Enregistrer / Annuler / Supprimer / Modifier |

Counts use plural forms ("1 maintenance entry", "1 entretien").

## Edge cases

- Very long nickname or model: one line on the card, cut with an
  ellipsis; whole on the vehicle screen.
- A car with only a plate: its name is the plate, no description, no
  details.
- Lowering the mileage in the editor is allowed (a typing mistake); the
  history does not change.
- An old French plate (`123 ABC 45`): refused as French, accepted as
  Other.
- Deleting the last car: the empty garage of R4.

## Acceptance criteria

- [ ] **AC1.** The garage lists cars in the order added, with the card of
  R1, the name of R2 and the mileage format of R3, in both languages.
- [ ] **AC2.** The empty garage shows "No car yet" and Add a car (R4).
- [ ] **AC3.** Each error of the table shows for its case and blocks Save
  (R5 to R8); widget tests cover plates, VIN and mileage.
- [ ] **AC4.** A French plate typed `ab 123 cd` is saved and shown
  `AB-123-CD`; a duplicate is refused, its own plate is not (R6, R8).
- [ ] **AC5.** The vehicle screen shows the header of R9 and the two tabs.
- [ ] **AC6.** Delete asks with the counts, then removes the car, its
  entries and its parts (R11).

## Open questions

None.

## Decisions

- 2026-12-17: the fields of R5 and their order; fuel, first registration
  and VIN optional.
- 2026-12-17: first registration cannot be after today.
- 2026-12-17: the description is hidden when it is the same text as the
  display name (R2).
- 2026-12-18: implemented in #27. The string keys and a few wordings differ from the tables; the ARB files are the reference.

## Implementation notes

- Rules are in `revizo_core` (`Plate`, `Vin`, `Mileage`, `Vehicle`); the
  duplicate plate comes from the repository's `DuplicatePlateException`.
