# 0007. Part references and Buy

- Status: Implemented
- Roadmap: v0.1.0, "Part references and Buy" (#9)
- ADRs: [0003](../adr/0003-data-model.md) (part references), [0006](../adr/0006-shop-links.md) (shops, url_launcher)
- Specs: [0003](0003-identity.md) (catalogue icons), [0005](0005-vehicles.md) (Parts tab), [0006](0006-maintenance.md) (entries), [0008](0008-settings.md) (preferred shop)
- Date: 2026-12-17

Decisions of the agent, accepted in advance by the maintainer, to review after testing (2026-12-17).

## Problem

The same model can take different parts depending on its engine or its
date of manufacture, and the right reference is written on an old invoice
or on the old part. Each time, people search again, in a shop's catalogue
that guesses from the model, and sometimes buy the wrong one.

## Goals

- Keep, per car, the references that fit it, with the brand and a note
  ("from 03/2019").
- From a reference, open a shop's search for it in one tap, or copy it.
- Link a reference to the maintenance where the part was fitted.

## Non-goals

- Prices, availability or any call from Revizo to a shop (ADR 0006).
- Affiliation or tracking of any kind (ADR 0006).
- A shared catalogue of references by model: references belong to a car.
- Custom part types (#20).

## Behaviour

- **R1. Parts tab.** The car's references, grouped by type in catalogue
  order (spec 0003), then by brand and reference. Each group has the
  type's icon and name; each row shows the brand, the reference, and the
  notes on one line. With no reference: "No part references yet" and
  **Add a part**.
- **R2. Editor.** Fields:
  - **Type**, required: the catalogue without Roadworthiness test, with
    icons;
  - **Brand**, optional ("Purflux");
  - **Reference**, required, kept as typed, trimmed ("LS 973",
    "0 986 494 096");
  - **Notes**, optional ("from 03/2019, VIN from VF1RJA00…");
  - **Fitted during**, optional: none, or one of the car's entries, shown
    "2 March 2026 · 84,200 km · Oil change".
- **R3.** "Add a part" on an entry's detail (spec 0006, R7) opens the
  editor with **Fitted during** set to that entry; the type is not
  guessed.
- **R4. Part screen.** The type with its icon, the brand, the reference
  in large type, the notes, and "Fitted during" linking to the entry.
  **Edit** and **Delete** (confirmation "Delete this reference?" with
  **Cancel** and **Delete** in red).
- **R5. Buy.** A filled button "Buy on Oscaro", named after the preferred
  shop (spec 0008), opens that shop's search for the reference in the
  browser (`url_launcher`, external application, never inside Revizo).
  Next to it, a menu lists the four other shops ("Search on Autodoc"…)
  and **Copy the reference**, which copies it and says "Reference
  copied".
- **R6. Addresses.** The search address of each shop (ADR 0006), with
  the reference trimmed, spaces collapsed, URL-encoded, and nothing else:

  | Shop | Search address |
  | --- | --- |
  | Oscaro (default) | `https://www.oscaro.com/search?q={q}` |
  | Autodoc | `https://www.auto-doc.fr/search?keyword={q}` |
  | Mister Auto | `https://www.mister-auto.com/nwsearch/?q={q}` |
  | Amazon | `https://www.amazon.fr/s?k={q}` |
  | eBay | `https://www.ebay.fr/sch/i.html?_nkw={q}` |

  These addresses could not be opened from the build machine (the shops
  refuse automated requests); they are checked on a phone.
- **R7.** When no app can open the link, a message says "No app on this
  phone can open this link." The reference can still be copied.

### Examples

- The Clio's oil filter: type Oil filter, brand Purflux, reference
  `LS 973`, notes "from 03/2019", fitted during the oil change of
  2 March 2026. **Buy on Oscaro** opens
  `https://www.oscaro.com/search?q=LS+973`.
- Brake pads Bosch `0 986 494 096`: **Search on eBay** in the menu opens
  `https://www.ebay.fr/sch/i.html?_nkw=0+986+494+096`.
- With Autodoc as the preferred shop, the button reads "Buy on Autodoc",
  and Oscaro moves into the menu.

## Data

The `part_references` table of ADR 0003, unchanged: car, type by stable
name, brand, reference, notes, and the entry where it was fitted, or none.
Deleting the entry clears the link; deleting the car deletes its
references. The preferred shop is a device setting (spec 0008). No schema
change.

## Screens and text

| Key | English | French |
| --- | --- | --- |
| `partsEmpty` | No part references yet | Aucune référence de pièce pour l’instant |
| `partAdd` | Add a part | Ajouter une pièce |
| `partNew` | New part reference | Nouvelle référence |
| `partEdit` | Edit the reference | Modifier la référence |
| `partType` | Type | Type |
| `partBrand` | Brand | Marque |
| `partReference` | Reference | Référence |
| `partNotes` | Notes | Notes |
| `partFittedDuring` | Fitted during | Posée lors de |
| `partFittedNone` | Not linked | Aucun entretien |
| `errorReferenceEmpty` | Type the reference. | Saisissez la référence. |
| `partBuyOn` | Buy on {shop} | Acheter sur {shop} |
| `partSearchOn` | Search on {shop} | Rechercher sur {shop} |
| `partCopy` | Copy the reference | Copier la référence |
| `partCopied` | Reference copied | Référence copiée |
| `partDeleteTitle` | Delete this reference? | Supprimer cette référence ? |
| `linkCannotOpen` | No app on this phone can open this link. | Aucune app de ce téléphone ne peut ouvrir ce lien. |

Shop names are the same in every language.

## Edge cases

- A reference with spaces or slashes is encoded in the address; the shop
  may find nothing: Copy the reference still works.
- A shop that changes its search address breaks its link until a release
  fixes it (ADR 0006).
- Offline: the browser opens and shows its own error.
- Two references of the same type (front and rear pads): both listed,
  sorted by brand, then reference.
- A car with no entry: "Fitted during" offers only "Not linked".
- A part type unknown to this version (from a newer backup) shows under
  Other.

## Acceptance criteria

- [ ] **AC1.** The Parts tab groups and sorts as R1, with the empty
  state.
- [ ] **AC2.** The editor has the fields of R2; Roadworthiness test is not
  offered; an empty reference shows its error.
- [ ] **AC3.** Add a part from an entry pre-fills "Fitted during" (R3).
- [ ] **AC4.** Buy opens the preferred shop's address of R6 in the
  browser; the menu opens the other four and copies the reference (R5).
  Tested with a fake launcher.
- [ ] **AC5.** The addresses contain only the search and the reference
  (a test in `revizo_core`).
- [ ] **AC6.** The maintainer opens each shop's link on a phone once and
  confirms it finds the reference.

## Open questions

None.

## Decisions

- 2026-12-17: the shops and addresses of ADR 0006, unverified from the
  build machine; AC6 checks them on a phone.
- 2026-12-17: the button names the preferred shop ("Buy on Oscaro"), so
  that people know where it goes before tapping.
- 2026-12-17: Add a part from an entry does not guess the type from the
  entry's operations.
- 2026-12-18 (maintainer, #26): the shops are now those of [ADR 0009](../adr/0009-shop-list.md), car-parts specialists only; the table of R6 is kept for history.
- 2026-12-18: implemented in #27. Adding a part from a maintenance suggests its first part type (the spec said no guess): to review in #25. The string keys and some wordings differ; the ARB files are the reference.

## Implementation notes

- `PartShop.searchUri` in `revizo_core` builds the addresses; the app
  opens them with `url_launcher` in `LaunchMode.externalApplication`;
  `<queries>` in the manifest declares the `https` VIEW intent.
