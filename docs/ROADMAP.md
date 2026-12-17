# Roadmap

## Now

_Last updated: 2026-12-17._ Update this section in every pull request that
changes it, as it will be once the pull request is merged.

- **State**: v0.1.0 is being built overnight by an agent, on the
  maintainer's brief, one pull request per step. The foundations
  (workspace, docs, ADRs 0001 to 0008, CI and the release workflow) are
  merged with #1's pull request. Every decision of v0.1.0 is the agent's,
  accepted in advance, to review after testing.
- **Next, agents**: the specs of v0.1.0 (#2), then the domain (#3),
  storage (#4), the screens (#5 to #10) and the release (#11). Progress is
  logged in [SESSION_LOG.md](SESSION_LOG.md).
- **Next, maintainer**: nothing until the release.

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
| Foundations: workspace, docs, ADRs, CI, release workflow | `in progress` | – | #1 | |
| Specs of v0.1.0 | `to spec` | – | #2 | |
| Domain (`revizo_core`) | `to spec` | – | #3 | |
| Storage and JSON backups (`revizo_data`) | `to spec` | – | #4 | |
| Identity: colours, logo, app icon, operation icons | `to spec` | 0003 | #5 | |
| Intro slides and quick start | `to spec` | 0004 | #6 | |
| Vehicles | `to spec` | 0005 | #7 | |
| Maintenance log | `to spec` | 0006 | #8 | |
| Part references and Buy | `to spec` | 0007 | #9 | |
| Settings, backup, About, opt-in update check | `to spec` | 0008 | #10 | |
| Release v0.1.0 | `to spec` | – | #11 | |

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
