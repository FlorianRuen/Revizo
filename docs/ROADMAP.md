# Roadmap

## Now

_Last updated: 2026-12-18._ Update this section in every pull request that
changes it, as it will be once the pull request is merged.

- **State**: v0.3.1 is released
  ([GitHub release](https://github.com/FlorianRuen/Revizo/releases/tag/v0.3.1)),
  signed with the same key as v0.1.0 to v0.3.0. It adds the engines of a
  generation, from a list built from ADEME's open data (#49, spec 0015),
  to v0.3.0
  ([release](https://github.com/FlorianRuen/Revizo/releases/tag/v0.3.0)):
  the roadworthiness test due date, the generations of the most common
  models, See it online (HistoVec, L'argus), the garage chosen from a
  list, the shorter add buttons, and the fix for lists hidden under the
  navigation bar.
- **To test on a phone** (maintainer): update from 0.2.0 through the
  in-app updater, or install `revizo-0.3.0-arm64-v8a.apk`, then check:
  - the end of a car's page (Details, See it online) scrolls above the
    navigation bar, and so do Settings, About and a long history;
  - the roadworthiness test line in the car's summary, for a car with a
    French plate: with a test logged, with only the first registration,
    and with neither (the hint in Details);
  - **See it online**: HistoVec opens, and the L'argus technical sheet
    and price guide open the right page for your car. Check the sample
    of #57 and report a wrong address there;
  - **Model**: type `corsa` or `clio`, pick a generation by its years;
    your saved cars keep their model;
  - **Version**, for a Clio IV, 208 I or Golf VII: the list of engines by
    fuel; choosing one fills **Fuel**; **Other** and **Engine missing?**
    work; a version typed before stays;
  - a new maintenance: **Garage** opens a list (Already used, Chains,
    Other…), and its search works with the keyboard open;
  - the buttons **+ Maintenance** and **+ Part** on one line.
- **Decisions to review** (maintainer): the agent's choices of v0.3.0
  (#63), v0.2.0 (#44) and v0.1.0 (#25); the per-car choice for the
  roadworthiness test (#59); licence-free cars (#37).
- **Next, maintainer**: the tests above and #57; then the decisions;
  then present Revizo to testers with [the launch plan](LAUNCH.md).
- **Next, agents**: v0.4.0 (milestone `v0.4.0`): L'argus for old cars
  (#69), the roadworthiness test section (#70, spec 0016) and the
  reminders (#13, spec 0017, ADR 0011) are done; then the repository's
  presentation (#71), and the release.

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
| See it online: no L'argus for cars over 15 years old | `done` | [0013](specs/0013-car-lookup-links.md), R7 | #69 | #72 |
| Roadworthiness test section | `done` | [0016](specs/0016-roadworthiness-tests.md) | #70 | #73 |
| Reminders and notifications | `done` | [0017](specs/0017-reminders.md) ([ADR 0011](adr/0011-local-notifications.md)) | #13 | #74 |
| Present the repository: screenshot gallery, badges | `ready`, no spec needed | – | #71 | – |
| Release v0.4.0 | `to spec` | 0002 | – | – |

## Later

Ideas, not planned (milestone `Later`). The maintainer chooses.

- Look up a car by its plate (#12)
- Photos of invoices (#14)
- PDF export of a car's history (#15)
- iOS (#16), desktop and web (#17)
- Miles (#18), other currencies (#19)
- Custom operations and part types (#20)
- Drawn icons for every operation (#21)
- IzzyOnDroid and F-Droid (#22)
- Costs per car and per year (#23)
