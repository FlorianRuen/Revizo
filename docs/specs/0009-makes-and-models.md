# 0009. Make and model chosen from a list

- Status: Implemented
- Roadmap: v0.2.0, "Make and model from a list" (#30)
- ADRs: [0003](../adr/0003-data-model.md) (vehicles)
- Specs: [0004](0004-intro-and-quick-start.md) (quick start), [0005](0005-vehicles.md) (vehicle editor)
- Date: 2026-12-18

## Problem

Adding a car means typing its make and its model by hand, on a phone
keyboard, and each person spells them their own way ("VW Golf",
"Volkswagen golf 7"). Choosing them from a list is faster and gives
the same names every time.

## Goals

- The make is chosen from a list of the makes sold in France and Europe.
- Once a make is chosen, the model is chosen from that make's models.
- No free text for either (maintainer's decision, 2026-12-18).

## Non-goals

- Versions and engines ("1.0 TCe 90"): **Version** stays free text.
- Finding the make and model from the plate (#12).
- Logos of the makes: they are trademarks, and the app works without them.
- A picture or animation of the car matching its model: a later idea
  (#33's discussion), not planned.
- Commercial vehicles beyond the vans sold as cars (Kangoo, Berlingo,
  Vivaro), motorbikes, trucks.

## Behaviour

- **R1.** In the vehicle editor (spec 0005, R5) and the quick start
  (spec 0004), **Make** and **Model** are no longer text fields. Each
  shows the chosen value, or "Choose" when there is none, and opens a
  list when tapped.
- **R2.** The list is a sheet with a search field on top and the names
  below, in alphabetical order. Typing filters the names: case, accents,
  spaces and dashes do not count ("citroen" finds Citroën, "mercedes"
  finds Mercedes-Benz, "ds" finds DS). Tapping a name chooses it and
  closes the sheet.
- **R3.** **Model** cannot be opened before a make is chosen: it shows
  "Choose the make first" and is greyed out.
- **R4.** Choosing another make clears the model, unless the new make
  has a model with exactly the same name.
- **R5.** Both stay optional, as today: a car may have no make, or a
  make and no model. Each has a way to clear it (a cross in the field).
- **R6.** The list ships with the app, in `revizo_core`. It holds the
  makes of passenger cars sold new in France or Europe since 1990, and
  for each make its model families ("Clio", "Golf", "308"), not
  generations ("Clio IV") nor body styles ("308 SW"), with the
  generations and body styles going in **Version**. A make or a model
  that is missing is added in a later release. (Spec 0015 adds the
  generations of the most common families to the list.)
- **R7.** A car whose make or model is not in the list (created with
  v0.1.0, or restored from a backup) keeps it: the garage, the car's
  screen and the editor show it as it is. In the editor, the field shows
  the stored text; opening the list and choosing a name replaces it, and
  clearing it removes it. Saving without touching the field keeps it.
- **R8.** Below the list, a line "Make or model missing?" opens the
  feature request form on GitHub (as About does, spec 0008), with the
  title "Missing make or model: ".

### Examples

- New car: tap **Make**, type `opel`, tap Opel. Tap **Model**: Adam,
  Agila, Ampera, Antara, Astra, Cascada, Combo, Corsa, Crossland,
  Frontera, Grandland, GT, Insignia, Karl, Meriva, Mokka, Omega, Rocks,
  Signum, Speedster, Tigra, Vectra, Vivaro, Zafira. Tap Corsa. The card
  in the garage reads "Opel Corsa".
- Then change the make to Peugeot: the model is cleared.
- A Clio created with v0.1.0 with make "renault" and model "Clio IV":
  it still reads "renault Clio IV" everywhere. Editing its mileage and
  saving keeps both. Choosing Renault then Clio stores "Renault" and
  "Clio"; "IV" can go in **Version**.

## Data

No schema change: the `make` and `model` text fields of the `vehicles`
table (ADR 0003) store the names as the list writes them ("Mercedes-Benz",
"Classe A" being the French and English name alike). Names are the same
in every language, so a backup made in French restores in English.

The list is code in `revizo_core` (a constant), not stored and not
downloaded. Its first version covers at least these makes:

Abarth, Alfa Romeo, Alpine, Aston Martin, Audi, Bentley, BMW, BYD,
Cadillac, Chevrolet, Chrysler, Citroën, Cupra, Dacia, Daewoo, Daihatsu,
Dodge, DS, Ferrari, Fiat, Ford, Honda, Hyundai, Infiniti, Isuzu, Jaguar,
Jeep, Kia, Lada, Lamborghini, Lancia, Land Rover, Lexus, Lotus,
Lynk & Co, Maserati, Mazda, Mercedes-Benz, MG, Mini, Mitsubishi, Nissan,
Opel, Peugeot, Polestar, Porsche, Renault, Rover, Saab, Seat, Skoda,
Smart, SsangYong (KGM), Subaru, Suzuki, Tesla, Toyota, Volkswagen, Volvo.

## Screens and text

The vehicle editor and the quick start keep their layout; the two fields
change as R1 says. The sheet: a search field, the list, the line of R8.
No result: "No make matches" or "No model matches".

| Key | English | French |
| --- | --- | --- |
| `chooseValue` | Choose | Choisir |
| `chooseMakeFirst` | Choose the make first | Choisissez d’abord la marque |
| `searchMake` | Search a make | Rechercher une marque |
| `searchModel` | Search a model | Rechercher un modèle |
| `noMakeMatches` | No make matches | Aucune marque ne correspond |
| `noModelMatches` | No model matches | Aucun modèle ne correspond |
| `missingMakeOrModel` | Make or model missing? | Marque ou modèle manquant ? |
| `clearValue` | Clear | Effacer |

`makeHint` and `modelHint` are no longer used and are removed.

## Edge cases

- No car yet: the quick start works the same, with the two pickers.
- A backup from v0.1.0 with free text: R7.
- Spelling: each model is written once, with its maker's spelling
  ("Mégane", "e-208"); the search finds "megane" and "e208" (R2).
- Very long names ("Land Rover Range Rover Evoque"): one line in the
  garage card with an ellipsis, as today.
- Large text size: the sheet scrolls; the search field stays at the top.

## Acceptance criteria

- [ ] **AC1.** The make and model fields open a list; neither accepts
      typed text (R1).
- [ ] **AC2.** Typing `citroen`, `mercedes` or `land rover` filters to
      Citroën, Mercedes-Benz and Land Rover (R2).
- [ ] **AC3.** Model is disabled until a make is chosen; choosing
      another make clears it (R3, R4).
- [ ] **AC4.** Every make of the Data section is in the list, each with
      at least one model, with no duplicate make and no duplicate model
      within a make (a `revizo_core` test).
- [ ] **AC5.** A car with make "renault" and model "Clio IV" shows them
      as they are and keeps them when saved untouched (R7).
- [ ] **AC6.** "Make or model missing?" opens the feature request form
      (R8).
- [ ] **AC7.** The screenshots of the editor are updated.

## Open questions

None.

## Decisions

- 2026-12-18 (maintainer, #30): a list, no free text.
- 2026-12-18 (maintainer, #34), Q1: no special treatment for the cars
  of v0.1.0 beyond R7, since the maintainer resets his test data.
- 2026-12-18 (maintainer, #34), Q2: makes sold since 1990, as listed in
  Data.
- 2026-12-20 (maintainer, #37): licence-free cars are in the list: Aixam
  (City, Coupé, Crossline, Crossover, e-Aixam, Minauto), Chatenet (CH26,
  CH40, CH46), Ligier (JS50, JS60, Myli, Pulse, X-Too), Microcar (Dué,
  M.Go, M8, MC). The Citroën Ami stays a Citroën model.
- 2026-12-18 (maintainer, #34), Q3: "Make or model missing?" links to a
  feature request (R8).
- 2026-12-18 (agent, implementation): a second review of the list against
  Wikipedia, L'argus and the makers' French sites added models (Citroën
  C15 and C3 Pluriel, Mercedes 190, Classe T, EQT and Classe CLE, Toyota
  Yaris Verso, Avensis Verso and Corolla Verso, Audi Q8 e-tron, Honda
  CRX, and others) and makes sold new in France (Aiways, Ineos, Jaecoo,
  Leapmotor, McLaren, Omoda, Rolls-Royce, Xpeng). Škoda is written with
  its accent, as the maker does. Mini's three- and five-door is "Cooper",
  its name since 2024. Models are sorted in reading order: "106" before
  "1007". Licence-free cars (Aixam, Ligier…) are a question for the
  maintainer (#37).

## Implementation notes

- The list in `revizo_core`, with the search (accents, case) and its
  tests; the pickers in `app/`. One pull request.
- The model list is long to write: check each make against its maker's
  French site or a reference list, and say in the PR how it was checked.
