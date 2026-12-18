# Roadmap

## Now

_Last updated: 2026-12-18._ Update this section in every pull request that
changes it, as it will be once the pull request is merged.

- **State**: v0.1.0 is released
  ([GitHub release](https://github.com/FlorianRuen/Revizo/releases/tag/v0.1.0)):
  4 APKs signed with the release key (arm64 certificate checked),
  `SHA256SUMS`, notes in English and French, signed tag `v0.1.0` on the
  merge of #28. Every decision in it is the agent's, to review (#25).
- **Next, maintainer**, in this order:
  1. Install `revizo-0.1.0-arm64-v8a.apk` from the v0.1.0 release (or the
     universal APK) and delete the draft "v0.1.0 debug build".
  2. Try, on the phone:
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
  4. Say in #26 which shop links do not open a search for the
     reference.
- **Next, agents**: fix what the phone test finds (one issue each), then
  plan v0.2.0 from the `Later` ideas the maintainer picks.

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
