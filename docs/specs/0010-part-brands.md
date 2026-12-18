# 0010. Part brands chosen from a list, or Other

- Status: Implemented
- Roadmap: v0.2.0, "Part brands from a list" (#31)
- ADRs: [0003](../adr/0003-data-model.md) (part references)
- Specs: [0007](0007-part-references.md) (part editor)
- Date: 2026-12-18

## Problem

The brand of a part reference is typed by hand each time ("Purflux",
"purflux", "PURFLUX"). The common brands are few; choosing them from a
list is faster and keeps the same spelling, which also groups the parts
correctly (spec 0007 sorts them by brand).

## Goals

- The brand is chosen from a list of the best-known part brands.
- **Other** lets the person type a brand that is not in the list.
- The brands that fit the part's type come first.

## Non-goals

- Checking that a reference exists for a brand, or looking up references
  online.
- Logos of the brands.

## Behaviour

- **R1.** In the part editor (spec 0007, R2), **Brand** is no longer a
  text field. It shows the chosen brand, or "Choose" when there is none,
  and opens a list when tapped. It stays optional, with a cross to clear.
- **R2.** The list is a sheet with a search field on top, then:
  1. **For this part**: the brands that make the chosen type (for an oil
     filter: Bosch, Champion, Fram, Hengst, Knecht, Mahle, Mann-Filter,
     Purflux, UFI…), in alphabetical order;
  2. **Already used**: the brands typed with **Other** on this person's
     parts, any car, not in the list, alphabetical;
  3. **All brands**: the others, alphabetical;
  4. **Other**, last.
  Above the groups, when the car has a make, one line
  "Renault (original part)" (R6).
  Typing filters every group as in spec 0009, R2 (case, accents, spaces
  and dashes do not count). An empty group is not shown.
- **R3.** **Other** opens a text field, "Brand", 40 characters at most,
  with **Cancel** and **OK**. OK stores the text as typed, spaces
  trimmed. An empty text is refused ("Type the brand.").
- **R4.** If the text typed with Other matches a listed brand once case,
  accents, spaces and dashes are ignored ("mann filter"), the listed
  name is stored ("Mann-Filter").
- **R5.** Changing the part's type does not change the brand.
- **R6.** The line "{make} (original part)" stores the car's make as
  the brand: "Renault" for a Clio with make Renault. It is a brand like
  any other afterwards. A car without a make has no such line.
- **R7.** A part with a brand typed in v0.1.0 keeps it as it is, shown
  everywhere; it appears in **Already used** unless it matches a listed
  brand (R4's rule).

### Examples

- New part, type Oil filter: tap **Brand**, the first group lists the
  filter brands; tap Purflux. The part reads "Purflux LS 973".
- Type Brake pads, brand not in the list: tap **Other**, type
  `Bendix`, OK. Next time, Bendix is under **Already used**.
- Other, `mann filter`: stored as "Mann-Filter".

## Data

No schema change: the `brand` text field of `part_references` (ADR 0003)
stores the name. The list is code in `revizo_core` (a constant), each
brand with the part types it makes. "Already used" is computed from the
person's parts, never stored. First version:

| Part types | Brands |
| --- | --- |
| Filters (oil, air, cabin, fuel) | Bosch, Champion, Fram, Hengst, Knecht, Mahle, Mann-Filter, Purflux, UFI, Valeo |
| Brake pads and discs | ATE, Bosch, Brembo, Delphi, Ferodo, Jurid, Mintex, Textar, TRW, Valeo, Zimmermann |
| Tyres | BFGoodrich, Bridgestone, Continental, Dunlop, Falken, Firestone, Goodyear, Hankook, Kléber, Kumho, Michelin, Nexen, Nokian, Pirelli, Toyo, Uniroyal, Vredestein, Yokohama |
| Engine oil, coolant | Castrol, Elf, Liqui Moly, Mobil, Motul, Shell, TotalEnergies, Valvoline |
| Shock absorbers | Bilstein, KYB, Koni, Monroe, Sachs |
| Timing belt | Continental, Dayco, Gates, INA, SKF |
| Battery | Banner, Bosch, Exide, Fulmen, Varta, Yuasa |
| Spark plugs | Beru, Bosch, Champion, Denso, NGK |
| Air conditioning | Denso, Mahle, Nissens, Valeo |
| Wipers | Bosch, Champion, Valeo |
| Bulbs | Bosch, Narva, Osram, Philips |
| Clutch | Aisin, Exedy, LuK, Sachs, Valeo |
| Other | Febi Bilstein, Meyle, SKF, Hella, Magneti Marelli |

A brand that makes several types is in the list once, with all its
types.

## Screens and text

The part editor keeps its layout; **Brand** changes as R1 says. The
sheet: search field, the groups of R2, Other.

| Key | English | French |
| --- | --- | --- |
| `brandsForPart` | For this part | Pour cette pièce |
| `brandsUsed` | Already used | Déjà utilisées |
| `brandsAll` | All brands | Toutes les marques |
| `brandOther` | Other | Autre |
| `brandOriginal` | {make} (original part) | {make} (pièce d’origine) |
| `searchBrand` | Search a brand | Rechercher une marque |
| `noBrandMatches` | No brand matches | Aucune marque ne correspond |
| `errorBrandEmpty` | Type the brand. | Saisissez la marque. |

`chooseValue` and `clearValue` come from spec 0009. `brandHint` is no
longer used and is removed.

## Edge cases

- Part type Other: the first group is empty, so the sheet starts with
  **Already used**, then **All brands**.
- Search with no match: "No brand matches", then **Other**, so a missing
  brand is one tap away.
- A brand of 40 characters: one line with an ellipsis in the part tile;
  whole on the part screen.
- A backup from v0.1.0: R7.

## Acceptance criteria

- [ ] **AC1.** Brand opens a list; the brands of the part's type come
      first (R1, R2).
- [ ] **AC2.** Other stores a typed brand; an empty one is refused (R3).
- [ ] **AC3.** `mann filter` typed with Other is stored "Mann-Filter"
      (R4).
- [ ] **AC4.** A brand typed with Other shows under **Already used**
      in the next part's list (R2).
- [ ] **AC5.** Every brand of the Data section is in the list once, and
      every part type except Other has at least one brand (a
      `revizo_core` test).
- [ ] **AC6.** For a Clio of make Renault, "Renault (original part)"
      stores "Renault"; a car without a make has no such line (R6).
- [ ] **AC7.** The screenshots of the part editor are updated.

## Open questions

None.

## Decisions

- 2026-12-18 (maintainer, #31): a list of the best-known brands, with
  **Other** to type one.
- 2026-12-18 (maintainer, #34), Q1: the brands typed with Other come
  back under **Already used** (R2).
- 2026-12-18 (maintainer, #34), Q2: a line for the car maker's original
  part (R6).
- 2026-12-18 (agent, implementation): a second review against the makers'
  sites and Oscaro's listings wrote Kleber without an accent, as
  Michelin does, and added Blue Print, Filtron, Hutchinson, Mannol,
  Mecafilter and Record, plus brake pads for Champion and bulbs for
  Hella. Shops' own brands (Norauto, Oscaro) are not listed: Other
  covers them. **Other** starts with what was typed in the search.

## Implementation notes

- The list and the matching in `revizo_core`, with tests; the sheet in
  `app/`, sharing its search and layout with spec 0009's pickers. One
  pull request, after spec 0009's or with it.
