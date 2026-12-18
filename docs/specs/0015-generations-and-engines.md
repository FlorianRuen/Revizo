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
- Keep the cars already saved as they are.

## Non-goals

- **Engines from a list (#49)**: left out, see "The engines" below.
  **Version** stays free text.
- Generations of every family of every make: the list starts with the
  41 most common families in France and grows through requests (spec 0009,
  R8).

## The engines

The source named by #49 is ADEME's open data, under Licence Ouverte (Etalab;
v1.0 for the yearly files, v2.0 for Car Labelling), read on 2026-12-18:

- **"Émissions de CO2 et de polluants des véhicules commercialisés en
  France"** (data.gouv.fr): one file per year from 2001 to 2015, from the
  UTAC. Columns `lib_mrq_doss` (make), `lib_mod_doss` (model, "CLIO"),
  `dscom` (commercial description), `energ` (fuel: `ES`, `GO`, `EL`…),
  `puiss_max` (kW), `typ_boite_nb_rapp`. The descriptions carry the
  engine and power, written in many ways: "CLIO dCi (90ch) eco² 90g",
  "CLIO Energy TCe (90ch) eco²", "MEGANE Estate BusinESEnergy dCi (110ch)
  eco2", "208 5P. 1.6 e_Hdi FAP BVM5 BLUE LION".
- **"ADEME - Car Labelling"**: only the cars on sale today. Its
  "Description Commerciale" has no engine name: "CLIO (101ch)",
  "208 (130ch)".
- Nothing covers 2016 to the cars on sale today.
- Neither names the generation: "CLIO" is a Clio II, III or IV.

So a list of engines per generation cannot be built from them without
guessing: the generation of each line would come from its year (wrong at
every changeover), the names would need rewriting by hand line by line, and
ten years would be missing. #49 stays open with this explanation. A
hand-made list for the most common generations, growing through requests,
is the way left; it is for the maintainer to decide.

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

### Examples

- New car: make Opel, tap **Model**, type `corsa`: Corsa A (1982–1993),
  Corsa B (1993–2000), Corsa C (2000–2006), Corsa D (2006–2014),
  Corsa E (2014–2019), Corsa F (2019–). Tap Corsa D: the garage reads
  "Opel Corsa D".
- A Clio saved with v0.2.0 as "Clio" still reads "Renault Clio"; its
  editor's list offers Clio I to Clio VI.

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

The model list of spec 0009 shows "name (years)"; no new string.

## Edge cases

- Generations overlap (Clio II was sold until 2012, beside Clio III): both
  show their years, so the person picks by name or year.
- A model typed by hand that is a generation's name ("Clio IV" from
  v0.1.0) is now in the list: the editor shows it, and See it online opens
  the Clio's page.
- A restored backup: nothing changes, models are text.

## Acceptance criteria

- [x] **AC1.** R1 and R2 for the Corsa and the Mégane, in `revizo_core`
  tests.
- [x] **AC2.** Every family of the list exists in spec 0009's list, names
  are unique within a make, years are in order.
- [x] **AC3.** Choosing "308 II (2013–2021)" stores "308 II"; changing the
  make clears it (widget test).
- [x] **AC4.** "Corsa D" opens the Corsa's pages on L'argus.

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
- **#49, engines**: not built; ADEME does not name the generation, its
  names are irregular, and 2016 onwards is missing (see "The engines").

## Implementation notes

- `CarMake.choices`, `choicesMatching`, `generation` and `familyOf` in
  `packages/revizo_core/lib/src/car_makes.dart`.
- `showNamePicker` takes a `label` to show "name (years)".
