# 0013. See a car online: HistoVec and L'argus

- Status: Implemented
- Roadmap: v0.3.0, "See a car online: HistoVec and L'argus"
- ADRs: [0006](../adr/0006-shop-links.md), [0010](../adr/0010-car-lookup-links.md)
- Specs: [0009](0009-makes-and-models.md) (makes and models), [0012](0012-car-screen.md) (the car's page, R7)
- Date: 2026-12-18

## Problem

A person wants to know more about their car than what they typed in: the
roadworthiness tests and the history (HistoVec), the engines and the
specifications, or what the car is worth (L'argus). Revizo cannot fetch
these (ADR 0010), so today the person has to find each site and search
for the car themselves.

## Goals

- From a car's page, open HistoVec and the L'argus pages of that make and
  model in the browser, in two taps.
- Keep the car's page readable: one row, not three buttons.

## Non-goals

- Filling in fields from these sites: not allowed without a licence (ADR
  0010).
- Sending the plate or the VIN: never (ADR 0010).
- Other sites (recalls from RappelConso: #12, a separate spec with an ADR
  for its network call).

## Behaviour

- **R1.** The **Details** card of a car's page (spec 0012, R7) ends with a
  row **See it online**, subtitle "HistoVec, L'argus". The card now
  always shows, even when the car has no fuel, first registration or VIN.
- **R2.** Tapping the row opens a sheet, **See it online**, with three
  choices and a note:
  - **HistoVec**: "History and roadworthiness tests, with your
    registration certificate". Opens `https://histovec.interieur.gouv.fr/`.
  - **L'argus: technical sheet**: "Engines and specifications of your
    Renault Clio". Opens the technical sheet of the make and model (R3).
  - **L'argus: price guide**: "Value of your Renault Clio". Opens the
    price guide of the make and model (R3).
  - The note: "Opens in your browser. These sites receive only the make
    and model, never your plate, and Revizo earns nothing."
- **R3.** The L'argus addresses are built from the car's make and model,
  as written in the list of spec 0009. Each name is URL-encoded, and a
  table in `revizo_core` corrects the names that L'argus spells
  differently:
  - technical sheet: `https://www.largus.fr/fiche-technique/{make}/{model}.html`;
  - price guide: `https://www.largus.fr/cote/voitures-particulieres/{make}/{model}.html`.
- **R4.** When the make is in the list but the model is not (typed with
  Other, or kept from v0.1.0), the technical sheet opens the make's page,
  `https://www.largus.fr/fiche-technique/{make}.html`, and the price guide
  opens `https://www.largus.fr/cote/voitures-particulieres.html`. When the
  make is not in the list, or is empty, both open their general page
  (`https://www.largus.fr/fiche-technique.html` and the price guide's
  above). The subtitles then drop the car: "Engines and specifications",
  "Car values".
- **R5.** Choosing one closes the sheet and opens the browser (ADR 0006).
  If no app can open it, the message of Buy shows: "No app could open the link.".
- **R6.** Nothing else goes in the addresses: no plate, no VIN, no
  mileage, no nickname, no tracking parameter (ADR 0010).
- **R7.** L'argus covers cars up to 15 years old (#69). When the car's
  first registration is more than 15 years ago (from the day after its
  15th anniversary), the sheet does not offer the two L'argus choices and
  shows instead: "L'argus covers cars up to 15 years old: yours was first
  registered in 2009." The row's subtitle is then "HistoVec". When the
  first registration is unknown, nothing changes. Computed each time from
  today's date, never stored.

### Examples

- Renault Clio (make and model from the list): the technical sheet opens
  `https://www.largus.fr/fiche-technique/Renault/Clio.html`, and the price
  guide opens `https://www.largus.fr/cote/voitures-particulieres/Renault/Clio.html`.
- Citroën C3: `https://www.largus.fr/fiche-technique/Citro%C3%ABn/C3.html`.
- Peugeot "308 SW" typed with Other: the technical sheet opens
  `https://www.largus.fr/fiche-technique/Peugeot.html`.
- A car with only a plate: the card shows only **See it online**, and
  both L'argus choices open their general pages.
- Today 2026-12-19: a Clio first registered on 2011-12-19 still has
  L'argus (15 years to the day); one registered on 2011-12-18, or on
  2009-03-02, has only HistoVec and the line of R7. One registered on
  29 February 2012 keeps L'argus until 28 February 2027.

## Data

Nothing stored. The addresses are computed from the car's make and model
each time.

## Screens and text

The car's page, Details card (spec 0012): a last row with
`Icons.travel_explore`, the title, the subtitle and a chevron. Then a
bottom sheet with a title, three list tiles (`Icons.history` for
HistoVec, `Icons.description_outlined` for the technical sheet,
`Icons.euro` for the price guide, each with `Icons.open_in_new` at the
end), and the note in small text.

| Key | English | French |
| --- | --- | --- |
| `lookupTitle` | See it online | Voir en ligne |
| `lookupSites` | HistoVec, L'argus | HistoVec, L'argus |
| `lookupHistovec` | HistoVec | HistoVec |
| `lookupHistovecDetail` | History and roadworthiness tests, with your registration certificate | Historique et contrôles techniques, avec votre carte grise |
| `lookupArgusSheet` | L'argus: technical sheet | L'argus : fiche technique |
| `lookupArgusSheetDetail` | Engines and specifications of your {car} | Motorisations et caractéristiques de votre {car} |
| `lookupArgusSheetAny` | Engines and specifications | Motorisations et caractéristiques |
| `lookupArgusPrice` | L'argus: price guide | L'argus : cote |
| `lookupArgusPriceDetail` | Value of your {car} | Valeur de votre {car} |
| `lookupArgusPriceAny` | Car values | Cotes des voitures |
| `lookupArgusTooOld` | L'argus covers cars up to 15 years old: yours was first registered in {year}. | L'argus ne couvre que les voitures de 15 ans au plus : la vôtre a été immatriculée en {year}. |
| `lookupNotice` | Opens in your browser. These sites receive only the make and model, never your plate, and Revizo earns nothing. | S'ouvre dans votre navigateur. Ces sites ne reçoivent que la marque et le modèle, jamais votre plaque, et Revizo ne gagne rien. |

`{car}` is the make and model, "Renault Clio".

## Edge cases

- Offline: the browser shows its own error; Revizo does not check first.
- A name with an accent or a space: URL-encoded (Citroën, "Grand C4
  Picasso"); the table of R3 corrects the ones L'argus spells otherwise.
- A link that L'argus changes: people report it, and a release fixes the
  table or the address (ADR 0010).
- Foreign plates: no difference; the plate is never used.

## Acceptance criteria

- [x] **AC1.** On a car's page, Details ends with **See it online**, even
  for a car with only a plate (R1).
- [x] **AC2.** The sheet lists HistoVec, the technical sheet and the price
  guide, with the note (R2).
- [x] **AC3.** For a Renault Clio, the addresses are those of the
  examples; for Citroën C3, the make is URL-encoded (R3).
- [x] **AC4.** A model typed with Other opens the make's page; no make
  opens the general pages (R4).
- [x] **AC5.** No address contains the plate or the VIN (R6), checked in
  `revizo_core` tests.
- [x] **AC6.** When the link cannot open, "No app could open the link." shows
  (R5).
- [x] **AC7.** A car over 15 years old has no L'argus choice, and shows the
  line of R7; one 15 years old to the day keeps them; the 29 February
  case and an unknown date are tested in `revizo_core` (R7).

## Open questions

None.

## Decisions

- 2026-12-18 (maintainer, #50): both L'argus pages, the technical sheet
  and the price guide; no plate sent; one row with a menu, so that the
  car's page stays light; ADR approved.
- 2026-12-18 (maintainer, tested on a phone): L'argus' plate lookup does
  not take the plate in the address, and does not work for cars over 15
  years old: it is not used, even as a fallback.
- 2026-12-18 (agent): the row's title, subtitle, icons and note; the
  fallbacks of R4; the menu is a bottom sheet, like the pickers of spec
  0009.
- 2026-12-18 (agent, implementation): the message of R5 is Buy's own
  text, "No app could open the link." (`openLinkFailed`), not a new one.
  The table of corrected L'argus names starts empty: no name could be
  checked without opening L'argus, which ADR 0010 rules out for agents.
  The sample below is checked by the maintainer on a phone after the
  release (#57).

- 2026-12-19 (maintainer, after testing v0.3.1, #69): L'argus does not
  work for cars over 15 years old; hide it for them.
- 2026-12-19 (agent, #69): both L'argus choices are hidden, the
  technical sheet too, since the maintainer reported L'argus as a whole.
  "Over 15 years" starts the day after the 15th anniversary. The line
  names the year of first registration, so the person sees why.

## Implementation notes

- `revizo_core`: `CarLookup` (HistoVec's address, the two L'argus
  addresses from a make and a model, the table of corrected names), with
  tests for every example and AC5.
- `app`: the row in `_Details`, the sheet, the strings, a widget test with
  a fake `openLinkProvider`.
- Before merging the implementation, the maintainer opens a sample on a
  phone: Renault Clio, Peugeot 208, Citroën C3, Volkswagen Golf, Škoda
  Octavia, DS 7, Mercedes-Benz Classe A, Land Rover Range Rover Evoque.
  Wrong names go in the table. Revizo, and the agents, do not crawl
  L'argus to check (ADR 0010).
