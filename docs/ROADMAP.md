# Roadmap

## Now

_Last updated: 2026-12-18._ Update this section in every pull request that
changes it, as it will be once the pull request is merged.

- **State**: v0.1.0 is released
  ([GitHub release](https://github.com/FlorianRuen/Revizo/releases/tag/v0.1.0)).
  The maintainer tested it on a phone (2026-12-18): Oscaro and Autodoc
  open, Mister Auto answers 404; their feedback is v0.2.0 below. Every
  decision of v0.1.0 is the agent's, to review (#25).
- **Next, maintainer**:
  1. Answer the open questions of specs 0009, 0010 and 0012 in their
     pull request, and merge it.
  2. Send, in #26, the search address of Mister Auto, Piecesauto24 and
     Carter-Cash, read from the phone's address bar after a search.
  3. Review the agent's decisions (#25).
- **Next, agents**: the shop list (#26) once the addresses are known
  (Amazon and eBay removed, a new ADR supersedes ADR 0006's list); then
  specs 0011, 0009, 0010 and 0012, one pull request each, as they become
  `ready`.

## Statuses

| Status | Meaning | Next step |
| --- | --- | --- |
| `to spec` | Planned, nothing written yet. | Write a spec ([docs/specs](specs/README.md)). |
| `spec draft` | Spec in a pull request, or with open questions. | The maintainer answers the questions and merges the spec. |
| `ready` | Spec `Accepted` and merged, or no spec needed. | Implement it. |
| `in progress` | Implementation pull request open. | Review, merge. |
| `done` | Merged. The release that ships it is noted when there is one. | – |
| `blocked` | Cannot move; the reason is in the notes. | Remove the blocker. |

Rules:

- Only a `ready` item can be implemented.
- Every item links its issue, its spec and its pull requests as soon as
  they exist. The issue is where the item is discussed and followed; this
  page is the overview.
- Ideas that are not planned stay under [Later](#later), without a status.

## v0.1.0: first release

| Item | Status | Spec | Issue | PR |
| --- | --- | --- | --- | --- |
| Foundations: workspace, docs, ADRs, CI, release workflow | `done`, released in v0.1.0 | – | #1 | #27 |
| Specs of v0.1.0 | `done`, released in v0.1.0 | 0001 to 0008 | #2 | #27 |
| Domain (`revizo_core`) | `done`, released in v0.1.0 | 0005 to 0007 | #3 | #27 |
| Storage and JSON backups (`revizo_data`) | `done`, released in v0.1.0 | 0008 | #4 | #27 |
| Identity: colours, logo, app icon, operation icons | `done`, released in v0.1.0 | 0003 | #5 | #27 |
| Intro slides and quick start | `done`, released in v0.1.0 | 0004 | #6 | #27 |
| Vehicles | `done`, released in v0.1.0 | 0005 | #7 | #27 |
| Maintenance log | `done`, released in v0.1.0 | 0006 | #8 | #27 |
| Part references and Buy | `done`, released in v0.1.0 | 0007 | #9 | #27 |
| Settings, backup, About, opt-in update check | `done`, released in v0.1.0 | 0008 | #10 | #27 |
| Release v0.1.0 | `done`, released in v0.1.0 | 0002 | #11 | #28 |

## v0.2.0: feedback from the first tests

| Item | Status | Spec | Issue | PR |
| --- | --- | --- | --- | --- |
| Shops: car-parts specialists only, fix Mister Auto | `blocked`: waiting for the search addresses | – (new ADR) | #26 | – |
| Garage suggestions | `ready` once the spec PR is merged | [0011](specs/0011-garage-suggestions.md) | #32 | – |
| Make and model from a list | `spec draft` | [0009](specs/0009-makes-and-models.md) | #30 | – |
| Part brands from a list | `spec draft` | [0010](specs/0010-part-brands.md) | #31 | – |
| Redesign the car screen | `spec draft` | [0012](specs/0012-car-screen.md) | #33 | – |

## Later

Ideas, not planned (milestone `Later`). The maintainer chooses.

- Look up a car by its plate (#12)
- Reminders by mileage or date (#13)
- Photos of invoices (#14)
- PDF export of a car's history (#15)
- iOS (#16), desktop and web (#17)
- Miles (#18), other currencies (#19)
- Custom operations and part types (#20)
- Drawn icons for every operation (#21)
- IzzyOnDroid and F-Droid (#22)
- Costs per car and per year (#23)
