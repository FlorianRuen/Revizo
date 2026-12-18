# 0011. Garage names suggested: the ones used before, then the chains

- Status: Implemented
- Roadmap: v0.2.0, "Garage suggestions" (#32)
- ADRs: [0003](../adr/0003-data-model.md) (maintenance entries)
- Specs: [0006](0006-maintenance.md) (maintenance editor)
- Date: 2026-12-18

## Problem

When a garage does a maintenance, its name is typed by hand each time,
though most people go back to the same one, or to a national chain
(Norauto, Feu Vert, Midas). Suggesting these names saves typing and
keeps the same spelling from one entry to the next.

## Goals

- The garage name field suggests the garages already used, then the
  national chains.
- Any name can still be typed, for a small independent garage.

## Non-goals

- Addresses, phone numbers, maps or opening hours of the garages.
- Garages in other countries than France: the chain list is French for
  now; any name can be typed.
- A list of garages to manage (rename, merge): a later idea if needed.

## Behaviour

- **R1.** In the maintenance editor, when **Done by** is **A garage**
  (spec 0006, R1), **Garage name** stays a text field, with suggestions
  below it while it has the focus.
- **R2.** The suggestions, in this order:
  1. the garage names of this person's entries, on any car, most
     recently used first (by entry date), at most 5;
  2. the chains of the list (Data), alphabetical, without those already
     in group 1.
  With the field empty, group 1 shows, then the chains. As the person
  types, both groups keep only the names that contain the text, case,
  accents, spaces and dashes ignored ("feu" finds Feu Vert, "norauto"
  finds "Norauto Rennes Cesson").
- **R3.** Tapping a suggestion fills the field with it and closes the
  suggestions; the person may keep typing ("Norauto" then " Cesson").
- **R4.** Names used before that differ only by case or accents
  ("norauto", "Norauto") show once, with the most recent spelling.
- **R5.** Nothing typed has to match a suggestion: "Garage Martin" is
  saved as typed, and becomes a suggestion for the next entries.

### Examples

- First entry ever, Done by A garage, tap the field: the chains, from
  AD to Vulco. Type `nor`: Norauto. Tap it, type ` Cesson`, save.
- Next entry, on another car: tap the field: "Norauto Cesson" first,
  then the chains.
- Entries at "Garage Martin" (2 March 2026) and "Norauto Cesson"
  (10 January 2026): the field suggests Garage Martin, then Norauto
  Cesson, then the chains (Norauto itself among them).

## Data

No schema change: the `garage_name` text field of
`maintenance_entries` (ADR 0003) stores the name. The garages already
used are computed from the entries, never stored. The chains are code in
`revizo_core` (a constant). First version:

AD, Bosch Car Service, Carglass, Carter-Cash, Euromaster, Eurorepar,
Feu Vert, First Stop, Midas, Motrio, Norauto, Point S, Profil Plus, Roady,
Speedy, Top Garage, Vulco.

## Screens and text

The maintenance editor keeps its layout; the suggestions show under
**Garage name**, as a list of at most 8 lines that scrolls. Each line of
group 1 has a history icon, each chain a shop icon, so the two groups are
told apart without a heading.

No new string.

## Edge cases

- No entry yet: only the chains.
- Done by Myself: no garage field, no suggestions (spec 0006).
- A very long name (40 characters and more): one line with an ellipsis
  in the suggestions.
- Small screens and the keyboard: the suggestions stay above the
  keyboard; the editor scrolls to keep the field visible.
- A restored backup brings its garage names, which become suggestions.

## Acceptance criteria

- [ ] **AC1.** With the field empty, the garages used before come first,
      most recent first, then the chains (R2).
- [ ] **AC2.** Typing `feu` shows Feu Vert; typing `martin` shows
      "Garage Martin" (R2).
- [ ] **AC3.** "norauto" and "Norauto" used before show once (R4).
- [ ] **AC4.** A name that matches nothing is saved as typed (R5).
- [ ] **AC5.** The chain list has no duplicate (a `revizo_core` test).

## Open questions

None: the maintainer agreed with the proposal in #32 (2026-12-18). The
details below are the agent's, to change in this pull request if needed.

## Decisions

- 2026-12-18 (maintainer, #32): garages used before first, then the
  chains, free text kept, one field (chain and town together).
- 2026-12-18 (agent): at most 5 garages used before; the chain list of
  Data; no "dealer" entry, since a dealer is named by its town or its
  make ("Renault Rennes"), which free text already allows.
- 2026-12-18 (agent, implementation): the chains were checked against the
  networks listed by idgarages.com; "Profil+" is written "Profil Plus",
  the network's name. The limit of 5 garages used before applies after
  the filter, so typing still finds an older garage. The suggestions open
  towards the side with the most room (above the field when the keyboard
  leaves little room below).

## Implementation notes

- The chain list and the matching (shared with spec 0009) in
  `revizo_core`; the list of garages used, computed from the garage, in
  `revizo_core` too. The field in `app/`. One pull request.
