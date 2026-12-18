# 0015. Generations of the models, and engines

- Status: Implemented
- Roadmap: v0.3.0, "Model generations; engines from a list"
- ADRs: [0003](../adr/0003-data-model.md)
- Specs: [0009](0009-makes-and-models.md) (makes and models), [0013](0013-car-lookup-links.md) (See it online)
- Date: 2026-12-18

## Problem

The model list (spec 0009) has one name per family: "Corsa", "Mégane".
A Corsa may be a Corsa A to F, and their parts differ: an oil filter for a
Corsa D does not fit a Corsa F (#48). Typing the engine by hand is tedious,
so most people leave **Version** empty (#49).

## Goals

- Choose the generation of the most common models, helped by its years.
- Choose the engine of a generation from a list, which fills the fuel.
- Keep the cars already saved as they are.

## Non-goals

- Engines of the generations sold only before 2012: ADEME's files for
  those years are Excel 97 files, which the script does not read (see
  "The engines"). **Version** stays free text for them.
- Generations of every family of every make: the list starts with the
  41 most common families in France and grows through requests (spec 0009,
  R8).

## The engines

The source is ADEME's open data, under Licence Ouverte (Etalab; v1.0 for
the yearly files, v2.0 for Car Labelling), read on 2026-12-18:

- **"Émissions de CO2 et de polluants des véhicules commercialisés en
  France"**
  ([data.gouv.fr](https://www.data.gouv.fr/datasets/emissions-de-co2-et-de-polluants-des-vehicules-commercialises-en-france)):
  one file per year from 2001 to 2015, from the UTAC. The files of 2012
  to 2015 are CSV; those of 2001 to 2011 are Excel 97 (`.xls`). Columns
  used: the make (`lib_mrq`, `lib_mrq_doss` or `Marque`), the model family
  (`lib_mod_doss`, "CLIO"), the commercial description (`dscom`), the fuel
  (`typ_cbr`, `cod_cbr`, `energ` or `Carburant`: `ES`, `GO`, `EH`, `EE`,
  `EL`, `ES/GP`…) and the power in kW (`puiss_max`).
- **"ADEME - Car Labelling"**
  ([data.gouv.fr](https://www.data.gouv.fr/datasets/ademe-car-labelling)):
  the cars on sale today (file of 2026-12-15). Columns `Marque`, `Modèle`,
  `Description Commerciale` ("CLIO (101ch)"), `Energie`, `Cylindrée`,
  `Puissance maximale`.

The descriptions carry the engine and the power, written in many ways
("CLIO Energy dCi (90ch) eco² 90g", "208 5P. 1.6 e_Hdi FAP BVM5 BLUE
LION"). The script `tool/bin/car_engines.dart` keeps three things and
drops the rest (body, trim, gearbox, "eco²", "Nouvelle"):

1. the displacement, "1.6", from the description, Ford's "1600", or Car
   Labelling's column in cm³;
2. the engine codes of a fixed list, written as makers do: dCi, TCe, HDi,
   e-HDi, BlueHDi, PureTech, VTi, THP, TDI, TSI, CDTI, TDCi, EcoBoost,
   MultiJet, TwinAir, 16V…;
3. the power in ch, from "(90ch)" or the kW column (× 1.36).

A gas or hybrid version says so ("1.2 16V GPL 75 ch", "1.6 Hybrid
94 ch"). The result reads like the makers' names: "1.5 dCi 90 ch",
"1.6 TDI 110 ch", "1.2 PureTech 82 ch". Car Labelling gives no engine
name, so today's generations read "1.0 91 ch".

The script reads files downloaded by hand and writes
`packages/revizo_core/lib/src/car_engines.dart`, which is versioned: the
app makes no network call for it. Run it again with newer files to update
the list (its header says how). Today: 609 engines for 74 of the 138
generations.

## Behaviour

- **R1.** In the model list (spec 0009, R2), a family whose generations
  are known is replaced by its generations, oldest first, each with its
  years: "Corsa D (2006–2014)", "Corsa F (2019–)" while still sold. Other
  families stay as they are ("Adam").
- **R2.** The search finds a generation by its name or its family's:
  "corsa" lists Corsa A to F, "corsa d" Corsa D, "megane iii" Mégane III.
- **R3.** Choosing a generation stores its name as the model: "Corsa D".
- **R4.** Changing the make keeps the model when the new make has it,
  family or generation (spec 0009, R4).
- **R5.** A generation belongs to its family: See it online opens the
  family's page on L'argus ("Corsa D" opens the Corsa's).
- **R6.** Cars already saved keep their model ("Corsa", "Clio IV" typed by
  hand), as spec 0009, R7 says; opening the list shows the generations.
- **R7.** A missing generation is asked for with the line "Make or model
  missing?" (spec 0009, R8).
- **R8.** When the car's model is a generation with engines, **Version**
  is a list of them, grouped by fuel, with a search: "dci 90" finds
  "dCi 90 ch". A line of the file of year Y belongs to every generation
  of its family sold in Y; when two were sold that year, "Nouvelle" or
  "NEW" in the description picks the newer one, and a numeral ("CLIO
  III") picks that one. Otherwise **Version** stays a text field.
- **R9.** Below the list, **Other** opens a field to type any version, and
  **Engine missing?** opens the feature request form on GitHub, titled
  "Missing engine: Renault Clio IV ".
- **R10.** Choosing an engine of the list fills **Fuel**; it can still be
  changed by hand.
- **R11.** A version saved before (typed, "1.5 dCi 90") is kept and shown
  as it is; choosing in the list replaces it.

### Examples

- New car: make Opel, tap **Model**, type `corsa`: Corsa A (1982–1993),
  Corsa B (1993–2000), Corsa C (2000–2006), Corsa D (2006–2014),
  Corsa E (2014–2019), Corsa F (2019–). Tap Corsa D: the garage reads
  "Opel Corsa D".
- A Clio saved with v0.2.0 as "Clio" still reads "Renault Clio"; its
  editor's list offers Clio I to Clio VI.
- A Clio IV: tap **Version**, type `dci 90`, tap "dCi 90 ch": **Fuel**
  becomes Diesel.

## Data

Nothing new is stored: the model is the text it was. The list ships in
`revizo_core` (`car_generations.dart`): 138 generations of 41 families of 9
makes (Renault, Peugeot, Citroën, Dacia, Volkswagen, Opel, Ford, Toyota,
Fiat).

**How it was checked.** Each family was read on French Wikipedia on
2026-12-18 (the family's page, and a generation's page where the family's
gave no years). The years are the generation's on the family's page. When a
page contradicts itself (Twingo I: 1992 in its box, launched in April 1993
in its text), the dates of sale in its text win. The names are French
Wikipedia's: Roman numerals for Renault, Peugeot, Citroën, Dacia,
Volkswagen, Ford, Toyota and Fiat (Golf VII, Fiesta VI), letters for Opel
(Corsa D). The new electric generations keep their sale names (Mégane
E-Tech, Scénic E-Tech, which Wikipedia also numbers V). C4 Picasso II rests
on a caption of the C4 page only.

## Screens and text

The model list of spec 0009 shows "name (years)". **Version**, for a
generation with engines, is a field that opens the list (like **Model**).

| Key | English | French |
| --- | --- | --- |
| `searchEngine` | Search an engine | Rechercher une motorisation |
| `noEngineMatches` | No engine matches | Aucune motorisation ne correspond |
| `versionOther` | Other | Autre |
| `missingEngine` | Engine missing? | Motorisation manquante ? |

## Edge cases

- Generations overlap (Clio II was sold until 2012, beside Clio III): both
  show their years, so the person picks by name or year.
- A model typed by hand that is a generation's name ("Clio IV" from
  v0.1.0) is now in the list: the editor shows it, and See it online opens
  the Clio's page.
- A restored backup: nothing changes, models are text.
- Engines are attached by year of sale, so a version sold beside a newer
  generation may show in both (the Golf VI cabriolet, sold until 2016,
  shows its engines under Golf VII). **Other** covers what is missing.
- A few ADEME lines carry a wrong fuel code ("BlueHDi" as petrol): a name
  keeps the fuel most lines give.

## Acceptance criteria

- [x] **AC1.** R1 and R2 for the Corsa and the Mégane, in `revizo_core`
  tests.
- [x] **AC2.** Every family of the list exists in spec 0009's list, names
  are unique within a make, years are in order.
- [x] **AC3.** Choosing "308 II (2013–2021)" stores "308 II"; changing the
  make clears it (widget test).
- [x] **AC4.** "Corsa D" opens the Corsa's pages on L'argus.
- [x] **AC5.** The script's cleaning, fuel codes, overlap rule and sort,
  in `tool` tests, with descriptions from the files.
- [x] **AC6.** Every generation of the engine data is in the list, names
  are unique within a generation (`revizo_core` test).
- [x] **AC7.** Choosing "dCi 90 ch" for a Clio IV stores it with Diesel;
  Other and Engine missing? work; a typed version is kept; a generation
  without engines keeps the text field (widget tests).

## Open questions

None.

## Decisions

The maintainer was away; the agent decided with the recommendations of #48
and #49 (2026-12-18, agent).

- **#48 Q1, shape**: one entry per generation in the model list.
- **#48 Q2, names**: French Wikipedia's, which are mostly the makers'.
  Roman numerals for Volkswagen (Golf VII), although people also say
  "Golf 7": searching "golf" lists them all, with their years.
- **#48 Q3, years**: yes, on each entry.
- **#48 Q4, scope**: the most common families first (41), checked one by
  one; the rest through requests.
- **#48 Q5, cars already saved**: kept as typed.
- **No "Corsa" without a generation** (agent): the family name is not
  offered next to its generations. The years make the choice easy; a car
  saved as "Corsa" keeps it (R6).
- **#49, Q1, source**: ADEME, cleaned by the script, then requests for
  the gaps (Other and Engine missing?).
- **#49, Q2, shape**: the engine with its power ("1.5 dCi 90 ch"); the
  years are those of the generation, already chosen.
- **#49, Q3**: the engine fills the fuel.
- **#49, Q4**: one spec with the generations.
- **Engines before 2012** (agent): left out rather than adding a
  dependency to read Excel 97 files; the generations sold only before
  2012 keep a text field.
- First published without engines in v0.3.0 (they were wrongly judged
  unusable); added after the release, for the next one.

## Implementation notes

- `CarMake.choices`, `choicesMatching`, `generation` and `familyOf` in
  `packages/revizo_core/lib/src/car_makes.dart`.
- `showNamePicker` takes a `label` to show "name (years)".
- `CarMake.enginesOf`, `CarEngine`, and the generated
  `packages/revizo_core/lib/src/car_engines.dart`.
- `tool/lib/car_engines.dart` (the cleaning, tested) and
  `tool/bin/car_engines.dart` (reads the files, writes the Dart file).
