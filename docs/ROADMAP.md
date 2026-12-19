# Roadmap

## Now

_Last updated: 2026-12-19._ Update this section in every pull request that
changes it, as it will be once the pull request is merged.

- **State**: v0.4.0 is released
  ([GitHub release](https://github.com/FlorianRuen/Revizo/releases/tag/v0.4.0)),
  signed with the same key as v0.1.0 to v0.3.1. It adds the reminders
  (#13, spec 0017, ADR 0011): a **Next maintenance** card on each car and
  local notifications before a maintenance or the roadworthiness test is
  due. It also adds the **Roadworthiness test** section with each test's
  result and the re-inspection (#70, spec 0016), and hides L'argus for
  cars over 15 years old (#69). The README has a gallery, badges and a
  link to the latest APK; the store listing has screenshots; a workflow
  opens a pull request when the screens change on `main` (#71).
- **To test on a phone** (maintainer): update from 0.3.1 through the
  in-app updater, or install `revizo-0.4.0-arm64-v8a.apk`, then check:
  - **Notifications**: Settings → Reminders, turn on, and **refuse** the
    permission: the page says notifications are blocked, and **Open the
    phone's settings** opens Revizo's notification settings. Allow them
    there, come back: the switch can be turned on and stays on;
  - choose **The day itself** in **When**, and log an oil change dated
    one year ago tomorrow (on 19 Dec 2026, date it 20 Dec 2025): it is
    due tomorrow, so a notification "<car>: Oil change, By 20 Dec 2026 …"
    comes tomorrow at 9:00. Tapping it opens the car, also when Revizo
    was closed;
  - **after a restart** of the phone, the reminders planned before still
    arrive (the plugin restores them at boot);
  - a car's switch off in Reminders: no notification for it;
  - **Next maintenance** on a car: the dates and mileages, amber and red;
    tap one to change its interval, **Default** and **Off**; **Add a
    reminder** for brake pads;
  - the **Roadworthiness test** section: log a test with each result; a
    failed test shows the re-inspection's date (2 months, minus a day),
    critical defects a warning line; a passed re-inspection puts the next
    test 2 years after the failed test;
  - **See it online** on a car first registered more than 15 years ago:
    no L'argus choices, and the line saying why; HistoVec still there.
- **Decisions to review** (maintainer): the agent's choices of v0.4.0
  (#78), v0.3.0 (#63), v0.2.0 (#44) and v0.1.0 (#25); the per-car choice
  for the roadworthiness test (#59); licence-free cars (#37); the L'argus
  links (#57); whether Actions may open the screenshot pull request (#76).
  All are in milestone `v0.5.0`.
- **Next, maintainer**: the phone tests above, then the decisions; then
  present Revizo to testers with [the launch plan](LAUNCH.md).
- **Next, agents**: spec 0018 (#82) is built: reminders asked for when
  logging a maintenance, the roadworthiness test reminder per car, and
  the Reminders page listing them. Nothing else planned for v0.5.0 yet.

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

## v0.5.0: reminders asked for

| Item | Status | Spec | Issue | PR |
| --- | --- | --- | --- | --- |
| Settings: Reminders in the App card | `done` | [0017](specs/0017-reminders.md), R7 | #80 | #81 |
| Reminders asked for, per maintenance and per car | `done` | [0018](specs/0018-reminders-opt-in.md) | #82 | #84 |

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
