# Roadmap

## Now

_Last updated: 2026-12-30._ Update this section in every pull request that
changes it, as it will be once the pull request is merged.

- **State**: v0.10.0 is released
  ([GitHub release](https://github.com/FlorianRuen/Revizo/releases/tag/v0.10.0)),
  signed with the same key as every version since v0.1.0: automatic backup
  to a folder (#143), no copy of the cars in the phone's Google backup
  (#142), and Revizo opens again on Android 8 to 10 (#155). Nothing stored
  changes: schema 8, backups version 8, as in v0.8.0. Nothing of it was
  tried on a phone before the release, as the maintainer chose. The
  keyboard workaround (#132) goes with Flutter 3.52 stable (#133): the
  latest stable is 3.50.4.
- The READMEs have a banner and a shorter text (#136, #137).
- **To test on a phone** (maintainer), v0.10.0 first:
  - update from 0.9.1 to 0.10.0 with the app's own update, after a backup by
    hand: the cars are still there;
  - a Google Drive folder: "Last backup" shows, the file is on
    drive.google.com and is not empty; with **Only the latest**, a change
    then leaving the app replaces the file; after a restart, a backup
    without choosing the folder again; without network, then with it;
  - a folder of the phone; restore a `revizo-auto-…` file;
  - AC8 of spec 0030, to check: still written to after two weeks, and
    Nextcloud;
  - Android 8 to 10, if a phone is at hand: Revizo opens (#155);
  - a direct transfer to a new phone brings the cars (#142);
  - the keyboard (#132, v0.9.1), on the Galaxy S26: open it in a field and close it,
    then open the car's page, which takes the whole screen; the same after
    switching to another app with the keyboard open and coming back;
  - add a reference while logging a maintenance (v0.9.0): **Add the
    reference** in view above the real keyboard; **Brand** opens the list
    without the keyboard; a swipe down with a finger, and Android's back
    gesture, ask "Drop this reference?" once something is typed;
  - the drawn icons (v0.9.0), the smallest ones in the history, in light
    and in dark;
  - the mileage chart of the car with 202,325, 202,500 and 245,000 km on
    one day (v0.9.0): a message, no square;
  - update from 0.6.0: a part fitted during a maintenance still shows
    under it and lists it under **Fitted during**;
  - log a maintenance (v0.8.0): **Add an operation**, the grid, the
    jobs in the same sheet and its back arrow; the last part fitted
    checked under its job; the tyre size prefilled in a new reference; a
    card opens its jobs without back arrow (spec 0027,
    Q5); Save greyed out until an operation is added; the reminder line;
  - add tyres (size `205/55r16` becomes `205/55 R16`), an engine oil, a
    bulb, wiper blades, a battery; **Buy** searches for them; the car's
    details show the tyre size;
  - a licence-free car (an Aixam with a French plate): the rule
    **Licence-free car** by default, the first test 5 years after the
    first registration (v0.8.0);
  - **Buy** on a filter searches `Purflux LS 973` (v0.8.0);
  - restore a 0.6.0 and a 0.7.0 backup;
  - v0.6.0's and v0.5.0's checks, not done yet.
- **Waiting for the maintainer**:
  - Renovate merges its green pull requests by itself (#149): look only at
    the red ones, and check that the first one that changes a `pubspec.yaml`
    goes through without an approval, now that a GitHub App commits its
    `pubspec.lock` (#162, see
    [CONTRIBUTING.md](../CONTRIBUTING.md#dependencies));
  - #145: whether the defects of a roadworthiness test are logged;
  - upload `docs/brand/social-preview.png` in **Settings → General →
    Social preview** (#136);
  - #76 (a repository setting, `Later`), #22 (IzzyOnDroid rejects apps
    written with generative AI tools; no request made);
- **In flight**: #139, an outside contribution for #127 (names cut in the
  operation grid with text at 200 %); changes asked on 2026-12-30.
- **Known problem of v0.9.1**: it crashes at launch on Android 8, 9 and 10
  (#155), found in the bytecode, not on a phone. The app cannot update
  itself there: install v0.10.0 over it by hand, without uninstalling.
- **Next**: the tests above. If Google Drive does not work, open a `bug`
  issue: it comes before anything else.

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

## v0.4.1 and v0.5.0: reminders asked for, the roadworthiness test apart, costs and PDF

v0.5.0 released on 2026-12-20 ([v0.5.0](https://github.com/FlorianRuen/Revizo/releases/tag/v0.5.0), #96).

| Item | Status | Spec | Issue | PR |
| --- | --- | --- | --- | --- |
| Settings: Reminders in the App card | `done`, released in v0.4.1 | [0017](specs/0017-reminders.md), R7 | #80 | #81 |
| Reminders asked for, per maintenance and per car | `done`, released in v0.4.1 | [0018](specs/0018-reminders-opt-in.md) | #82 | #84 |
| Roadworthiness test as its own record | `done`, released in v0.5.0 | [0019](specs/0019-roadworthiness-record.md) | #86 | #89 |
| Roadworthiness rule per car: old plates and collection cars | `done`, released in v0.5.0 | [0020](specs/0020-roadworthiness-rule.md) | #59 | #94 |
| Licence-free cars (VSP) in the list of makes | `done`, released in v0.5.0, no spec needed | [0009](specs/0009-makes-and-models.md), Decisions | #37 | #93 |
| Costs per car and per year | `done`, released in v0.5.0 | [0021](specs/0021-costs.md) | #23 | #92 |
| Export a car's history as a PDF | `done`, released in v0.5.0 | [0022](specs/0022-pdf-history.md) | #15 | #95 |
| Release v0.5.0 | `done`, released 2026-12-20 | 0002 | – | #96 |

## v0.6.0: operations in two levels

v0.6.0 released on 2026-12-20 ([v0.6.0](https://github.com/FlorianRuen/Revizo/releases/tag/v0.6.0), #101).

| Item | Status | Spec | Issue | PR |
| --- | --- | --- | --- | --- |
| Operations in two levels: the part of the car, then what was done | `done`, released in v0.6.0 | [0023](specs/0023-operations-and-tasks.md) | #98 | #100 |
| Release v0.6.0 | `done`, released 2026-12-20 | 0002 | – | #101 |

## v0.7.0: parts fitted, part details, a compact editor

v0.7.0 released on 2026-12-20 ([v0.7.0](https://github.com/FlorianRuen/Revizo/releases/tag/v0.7.0), #108).

| Item | Status | Spec | Issue | PR |
| --- | --- | --- | --- | --- |
| Parts fitted picked from the car's references | `done`, released in v0.7.0 | [0024](specs/0024-parts-fitted.md) | #103 | #107 |
| Tyres and other parts get their own fields | `done`, released in v0.7.0 | [0025](specs/0025-part-details.md) | #104 | #107 |
| Maintenance editor: compact operations and jobs | `done`, released in v0.7.0 | [0026](specs/0026-compact-maintenance-editor.md) | #105 | #107 |
| Release v0.7.0 | `done`, released 2026-12-20 | 0002 | – | #108 |

## v0.8.0: a lighter maintenance editor

v0.8.0 released on 2026-12-21 ([v0.8.0](https://github.com/FlorianRuen/Revizo/releases/tag/v0.8.0), #118).

| Item | Status | Spec | Issue | PR |
| --- | --- | --- | --- | --- |
| One sheet for an operation, parts under each job | `done`, released in v0.8.0 | [0027](specs/0027-one-sheet-editor.md) | #110 | #112 |
| Roadworthiness test of licence-free cars: 5 years, then every 3 years | `done`, released in v0.8.0 | [0028](specs/0028-licence-free-cars.md) | #91 | #115 |
| Answers to the questions of #100 and #107: Buy searches brand + reference | `done`, released in v0.8.0 | [0023](specs/0023-operations-and-tasks.md), [0025](specs/0025-part-details.md) | #114 | #117 |
| Release v0.8.0 | `done`, released 2026-12-21 | 0002 | – | #118 |

## v0.9.0: a clearer sheet, drawn icons

v0.9.0 released on 2026-12-22 ([v0.9.0](https://github.com/FlorianRuen/Revizo/releases/tag/v0.9.0), #130).

| Item | Status | Spec | Issue | PR |
| --- | --- | --- | --- | --- |
| Add a reference without the wrong button | `done`, released in v0.9.0 | [0029](specs/0029-add-reference-button.md) | #121 | #128 |
| Mileage chart: one point per day, no line for a single date | `done`, released in v0.9.0 | [0012](specs/0012-car-screen.md), Decisions | #122 | #125 |
| Drawn icons for the operations and the roadworthiness test | `done`, released in v0.9.0 | [0003](specs/0003-identity.md), R12 | #21 | #126 |
| French store description under 3,500 characters | `done`, released in v0.9.0 | – | #119 | #129 |
| Release v0.9.0 | `done`, released 2026-12-22 | 0002 | – | #130 |

## v0.9.1: the space left by the keyboard

v0.9.1 released on 2026-12-23 ([v0.9.1](https://github.com/FlorianRuen/Revizo/releases/tag/v0.9.1), #135).

| Item | Status | Spec | Issue | PR |
| --- | --- | --- | --- | --- |
| No empty space once the keyboard is closed | `done`, released in v0.9.1 | – | #132 | #134 |
| Clearer READMEs, banners and a social preview | `in progress`: the image is to upload | – | #136 | #137 |
| Release v0.9.1 | `done`, released 2026-12-23 | 0002 | – | #135 |

## v0.10.0: the automatic backup

v0.10.0 released on 2026-12-30 ([v0.10.0](https://github.com/FlorianRuen/Revizo/releases/tag/v0.10.0), #161).

| Item | Status | Spec | Issue | PR |
| --- | --- | --- | --- | --- |
| Automatic backup to a folder | `done`, released in v0.10.0; AC8 to check on a phone | [0030](specs/0030-automatic-backup.md) ([ADR 0012](adr/0012-folder-chosen-by-the-person.md)) | #143 | #147, #153, #154, #157 |
| Fix: 0.9.1 crashes at launch on Android 8 to 10 | `done`, released in v0.10.0 | – | #155 | #156 |
| No copy of the cars in the phone's Google backup; direct transfer to a new phone kept, from Android 9 | `done`, released in v0.10.0; to check on a phone | – | #142 | #158 |
| Release v0.10.0 | `done`, released 2026-12-30 | 0002 | – | #161 |

## Later

Ideas, not planned (milestone `Later`). The maintainer chooses.

- Look up a car by its plate (#12): first the VIN read offline, a HistoVec link
- Check the L'argus links on a phone (#57)
- Photos of invoices (#14)
- Backups encrypted with a password, optional (#148): before the sync (#144)
- Sync between devices, optional, without a server (#144): [ADR 0013](adr/0013-sync-through-the-folder.md)
  accepted; needs a try on two devices, then a spec
- Defects of a roadworthiness test, as things to do (#145)
- Fill in a roadworthiness test from the report's PDF (#146)
- iOS (#16), desktop and web (#17)
- Miles (#18), other currencies (#19)
- Custom operations and part types (#20)
- Search in the history (#116): by operation, job, Other text, part or
  note (was spec 0023, R12)
- IzzyOnDroid and F-Droid (#22): IzzyOnDroid rejects apps written with
  generative AI tools
