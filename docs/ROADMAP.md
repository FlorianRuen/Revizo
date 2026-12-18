# Roadmap

## Now

_Last updated: 2026-12-18._ Update this section in every pull request that
changes it, as it will be once the pull request is merged.

- **State**: all of v0.1.0 is built, in one pull request, #27: domain,
  storage, every screen, the updater, specs 0001 to 0008, the user guide,
  rendered screenshots and icons. Every check of CI passes locally (149
  tests, the analyzer, the format, the generated code, the screenshots).
  The workflows (CI, changelog check, release) are installed by #27
  itself, once the token got the `workflow` scope (#24). **It is not
  merged and not released yet.**
- **Next, maintainer**, in this order:
  1. Add the signing secrets (`REVIZO_KEYSTORE_BASE64`,
     `REVIZO_KEYSTORE_PASSWORD`, `REVIZO_KEY_ALIAS`, `REVIZO_KEY_PASSWORD`,
     [RELEASING.md](RELEASING.md)) and make `Format, analyze, test` and
     `Build Android` required checks on `main`.
  2. Install the debug APK attached to the draft release
     "v0.1.0 debug build" (linked in #24) and try, on the phone:
     - the intro (Skip, then the update question) and the quick start with
       your own plate;
     - a French plate with a typo (`AB-000-CD`, `AB-123-OU`), then an
       Other plate (`52-XKL-7`);
     - a maintenance with a higher mileage, then one with a lower mileage;
     - a part reference and **Buy**, then each shop of the menu (#26: the
       search URLs could not be checked);
     - Back up, Reset everything, then Restore the file;
     - light and dark, English and French.
  3. Review the agent's decisions (#25) and say which to change.
  4. Merge #27 once CI is green, then the release can be cut (#11,
     [RELEASING.md](RELEASING.md)): signing secrets, release notes pull
     request, signed tag `v0.1.0`.
- **Next, agents**: wait for #24; then rebase #27 if needed, fix what CI
  finds, and prepare the release notes pull request (#11).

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
| Foundations: workspace, docs, ADRs, CI, release workflow | `in progress` | – | #1 | #27 |
| Specs of v0.1.0 | `in progress` | 0001 to 0008 | #2 | #27 |
| Domain (`revizo_core`) | `in progress` | 0005 to 0007 | #3 | #27 |
| Storage and JSON backups (`revizo_data`) | `in progress` | 0008 | #4 | #27 |
| Identity: colours, logo, app icon, operation icons | `in progress` | 0003 | #5 | #27 |
| Intro slides and quick start | `in progress` | 0004 | #6 | #27 |
| Vehicles | `in progress` | 0005 | #7 | #27 |
| Maintenance log | `in progress` | 0006 | #8 | #27 |
| Part references and Buy | `in progress` | 0007 | #9 | #27 |
| Settings, backup, About, opt-in update check | `in progress` | 0008 | #10 | #27 |
| Release v0.1.0 | `blocked` (#24) | 0002 | #11 |  |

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
