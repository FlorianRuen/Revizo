# Roadmap

## Now

_Last updated: 2026-12-20._ Update this section in every pull request that
changes it, as it will be once the pull request is merged.

- **State**: v0.4.1 is released
  ([GitHub release](https://github.com/FlorianRuen/Revizo/releases/tag/v0.4.1)),
  signed with the same key as every version since v0.1.0. It replaces
  v0.4.0's reminders with the ones people ask for (#82, spec 0018): a
  maintenance reminder set when logging it, the roadworthiness test
  reminder per car, and Settings → Reminders listing them. It also puts
  the Reminders row in the App card of Settings (#80).
- **To test on a phone** (maintainer): update from 0.4.0, then check:
  - intervals changed by hand in 0.4.0 became reminders (Next
    maintenance on the car), and nothing else is reminded;
  - log an oil change with **Remind me of the next one**: the values are
    prefilled; log the next one: the reminder is offered again;
  - **Remind me of the roadworthiness test** in the car's editor, then
    Settings → Reminders lists it with the maintenance reminders;
  - notifications: permission refused then allowed, one arriving at 9:00
    and opening the car, and after a restart.
- **Decisions** (maintainer, 2026-12-20): #59 (a rule per car), #37
  (licence-free cars), #23 (costs) and #15 (PDF) go in v0.5.0, specs 0020
  to 0022. #57 (L'argus links), #12 (VIN, HistoVec), #14 (invoices), #20,
  #16 and #17 wait (`Later`). #22: ask IzzyOnDroid first. #76 waits for
  the maintainer (a repository setting).
- **Done, not released** (v0.5.0): the roadworthiness test as its own
  record (#86, spec 0019): its own editor, re-inspections, out of the
  history; schema 5 and backups version 4 move the tests logged as
  maintenance. To test on a phone after the update: the tests moved, the
  history without them, logging a re-inspection.
  Licence-free cars in the list of makes (#37): Aixam, Chatenet, Ligier,
  Microcar. Their own roadworthiness rule is a question (#91).
  What a car costs, per year (#23, spec 0021): a Costs section on the
  car's page. To test on a phone: the totals of a car with costs, the
  section absent on a car without any.
  The roadworthiness rule per car (#59, spec 0020): schema 6 and backups
  version 5. To test on a phone: a car with an old plate (`123 ABC 75`)
  set to **French rule** shows its due date; **Collection car** shows 5
  years after the last test; **Don't show** hides the section and the
  reminder switch; an existing car keeps its date after the update.
  A car's history as a PDF (#15, spec 0022): **Export as PDF** in the
  car's menu. To test on a phone: export a car with and without
  **Include costs**, open the PDF in a reader, check the accents, the
  pages and, with costs, the costs per year at the end.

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

Released on 2026-12-18 ([v0.2.0](https://github.com/FlorianRuen/Revizo/releases/tag/v0.2.0), #43).

| Item | Status | Spec | Issue | PR |
| --- | --- | --- | --- | --- |
| Shops: car-parts specialists only, fix Mister Auto | `done`, released in v0.2.0 | – ([ADR 0009](adr/0009-shop-list.md)) | #26 | #35 |
| Garage suggestions | `done`, released in v0.2.0 | [0011](specs/0011-garage-suggestions.md) | #32 | #36 |
| Make and model from a list | `done`, released in v0.2.0 | [0009](specs/0009-makes-and-models.md) | #30 | #38 |
| Part brands from a list | `done`, released in v0.2.0 | [0010](specs/0010-part-brands.md) | #31 | #39 |
| Redesign the car screen | `done`, released in v0.2.0 | [0012](specs/0012-car-screen.md) | #33 | #40, #41 |
| README and launch plan | `done`, released in v0.2.0 | – | – | #42 |
| Release v0.2.0 | `done`, released in v0.2.0 | 0002 | – | #43, #45 |

## v0.3.0: more from the tests

| Item | Status | Spec | Issue | PR |
| --- | --- | --- | --- | --- |
| Shorter add buttons on a car's page | `done`, released in v0.3.0 | – (0012, Decisions) | #51 | #52 |
| Fix: garage search; the garage chosen from a list | `done`, released in v0.3.0 | [0011](specs/0011-garage-suggestions.md) | #47 | #56 |
| See a car online: HistoVec and L'argus | `done`, released in v0.3.0 | [0013](specs/0013-car-lookup-links.md) ([ADR 0010](adr/0010-car-lookup-links.md)) | #50 | #58 |
| Roadworthiness test due date | `done`, released in v0.3.0 | [0014](specs/0014-roadworthiness-due-date.md) | #54 | #60 |
| Model generations, with their years | `done`, released in v0.3.0 | [0015](specs/0015-generations-and-engines.md) | #48 | #61 |
| Engines from a list, per generation | `done`, released in v0.3.1 | [0015](specs/0015-generations-and-engines.md) | #49 | #65 |
| Fix: lists hidden under the navigation bar | `done`, released in v0.3.0 | – | #46 | #55 |
| Release v0.3.0 | `done`, released in v0.3.0 | 0002 | – | #62, #64 |

## v0.4.0: reminders and the roadworthiness test

| Item | Status | Spec | Issue | PR |
| --- | --- | --- | --- | --- |
| See it online: no L'argus for cars over 15 years old | `done`, released in v0.4.0 | [0013](specs/0013-car-lookup-links.md), R7 | #69 | #72 |
| Roadworthiness test section | `done`, released in v0.4.0 | [0016](specs/0016-roadworthiness-tests.md) | #70 | #73 |
| Reminders and notifications | `done`, released in v0.4.0 | [0017](specs/0017-reminders.md) ([ADR 0011](adr/0011-local-notifications.md)) | #13 | #74 |
| Present the repository: screenshot gallery, badges | `done`, released in v0.4.0, no spec needed | – | #71 | #75 |
| Release v0.4.0 | `done`, released 2026-12-19 | 0002 | – | #77 |

## v0.4.1 and v0.5.0: reminders asked for, the roadworthiness test apart

| Item | Status | Spec | Issue | PR |
| --- | --- | --- | --- | --- |
| Settings: Reminders in the App card | `done`, released in v0.4.1 | [0017](specs/0017-reminders.md), R7 | #80 | #81 |
| Reminders asked for, per maintenance and per car | `done`, released in v0.4.1 | [0018](specs/0018-reminders-opt-in.md) | #82 | #84 |
| Roadworthiness test as its own record | `done` | [0019](specs/0019-roadworthiness-record.md) | #86 | #89 |
| Roadworthiness rule per car: old plates and collection cars | `done` | [0020](specs/0020-roadworthiness-rule.md) | #59 | #94 |
| Licence-free cars (VSP) in the list of makes | `done`, no spec needed | [0009](specs/0009-makes-and-models.md), Decisions | #37 | #93 |
| Costs per car and per year | `done` | [0021](specs/0021-costs.md) | #23 | #92 |
| Export a car's history as a PDF | `done` | [0022](specs/0022-pdf-history.md) | #15 | #95 |

## Later

Ideas, not planned (milestone `Later`). The maintainer chooses.

- Look up a car by its plate (#12): first the VIN read offline, a HistoVec link
- Check the L'argus links on a phone (#57)
- Photos of invoices (#14)
- iOS (#16), desktop and web (#17)
- Miles (#18), other currencies (#19)
- Custom operations and part types (#20)
- Drawn icons for every operation (#21)
- IzzyOnDroid and F-Droid (#22)
