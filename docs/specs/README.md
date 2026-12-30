# Feature specifications

A spec says exactly what a feature does before anyone builds it: the
behaviour people see, the data it stores, the edge cases, and how
we will know it works. It is written for the maintainer, who decides, and
for whoever implements it, possibly another agent in another session.

## Spec or ADR?

| | ADR ([docs/adr](../adr/README.md)) | Spec (here) |
| --- | --- | --- |
| Answers | *Why* this approach, among others | *What* the feature does, precisely |
| Scope | A decision that shapes several features | One roadmap item |
| Example | "Backups are one JSON file" | "Settings: back up and restore, screens, errors" |
| Changes | Never rewritten; superseded by a new ADR | Updated while `Draft`; after that, a new spec or a dated amendment |

A spec follows the ADRs. If writing it shows that an ADR is wrong or
missing, stop and raise it: the ADR comes first.

## When a spec is needed

For any feature that changes what people see, what is stored, or the
maintenance rules. Not for bug fixes, refactors without behaviour change,
tests, CI, dependency updates or documentation.

## Lifecycle

| Status | Meaning |
| --- | --- |
| `Draft` | Being written, or waiting for answers. Cannot be implemented. |
| `Accepted` | No open questions left, merged by the maintainer. Can be implemented. |
| `Implemented` | Its last implementation pull request is merged. |
| `Superseded by NNNN` | Replaced by another spec. Kept for history. |

- A spec goes in with its own pull request (`docs/spec-NNNN-<topic>`),
  before the code. The roadmap item moves to `spec draft`.
- Open questions are listed in the spec and asked to the maintainer. Their
  answers move to "Decisions", dated. A spec with open questions stays
  `Draft`.
- When the last question is answered, the spec becomes `Accepted` in the
  same pull request; the maintainer's merge confirms it. The roadmap item
  becomes `ready`.
- The implementation pull request that completes the spec sets it to
  `Implemented`. A deviation found while implementing is written in the
  spec, in "Decisions", with the maintainer's agreement, in that pull
  request.

## Files

- One file per spec: `NNNN-short-name.md`, numbered from `0001`, separate
  from ADR numbers. Take the next free number.
- Start from [TEMPLATE.md](TEMPLATE.md) and keep its sections in that
  order. A section that does not apply says "None" rather than
  disappearing, so that it is clear it was considered.
- Add the spec to the index below and link it from its roadmap item.

## Writing a good spec

Do:

- Describe behaviour from the person's side first: what they do, what they
  see, what happens to their cars' data.
- Number the rules (R1, R2…) and the acceptance criteria (AC1, AC2…) so
  pull requests, tests and reviews can refer to them.
- Give concrete examples with real numbers: "Clio at 80,000 km, oil change
  on 2 March at 84,200 km for 89 €: the Clio shows 84,200 km".
- Cover the edge cases: empty states, first launch, offline, errors,
  several cars, foreign plates, a lower mileage, very long texts.
- Say what is stored and what is computed, and the migration if the
  schema changes.
- List every new user-facing string in English and French.
- Write acceptance criteria that a test or a person can check, one by one.
- Link the ADRs it relies on.

Don't:

- Decide a product question yourself: write it as an open question.
- Re-open what an ADR or an accepted spec already settles.
- Describe the implementation in detail: class names and file layout
  belong in the pull request. "Implementation notes" only records
  constraints and how to split the work.
- Grow the scope: what is left out goes in "Non-goals", or in the roadmap's
  "Later".
- Use vague words ("fast", "simple", "intuitive") without saying what they
  mean in that case.

## Index

| # | Spec | Status | Roadmap item |
| --- | --- | --- | --- |
| 0001 | [Screenshots generated from the app](0001-generated-screenshots.md) | Implemented | v0.1.0, Identity (#5) |
| 0002 | [Release notes from a changelog](0002-release-notes-changelog.md) | Accepted | v0.1.0, Release v0.1.0 (#11) |
| 0003 | [Identity: name, colours, type, mark, plate badge, catalogue icons](0003-identity.md) | Implemented | v0.1.0, Identity (#5) |
| 0004 | [Intro slides and quick start](0004-intro-and-quick-start.md) | Implemented | v0.1.0, Intro slides and quick start (#6) |
| 0005 | [Vehicles](0005-vehicles.md) | Implemented | v0.1.0, Vehicles (#7) |
| 0006 | [Maintenance log](0006-maintenance.md) | Implemented | v0.1.0, Maintenance log (#8) |
| 0007 | [Part references and Buy](0007-part-references.md) | Implemented | v0.1.0, Part references and Buy (#9) |
| 0008 | [Settings: appearance, shop, backup, updates, About, reset](0008-settings.md) | Implemented | v0.1.0, Settings, backup, About, opt-in update check (#10) |
| 0009 | [Make and model chosen from a list](0009-makes-and-models.md) | Implemented | v0.2.0, Make and model from a list (#30) |
| 0010 | [Part brands chosen from a list, or Other](0010-part-brands.md) | Implemented | v0.2.0, Part brands from a list (#31) |
| 0011 | [Garage names suggested](0011-garage-suggestions.md) | Implemented | v0.2.0, Garage suggestions (#32) |
| 0012 | [The car screen: a dashboard of its maintenance](0012-car-screen.md) | Implemented | v0.2.0, Redesign the car screen (#33) |
| 0013 | [See a car online: HistoVec and L'argus](0013-car-lookup-links.md) | Implemented | v0.3.0, See a car online (#50) |
| 0014 | [When the next roadworthiness test is due](0014-roadworthiness-due-date.md) | Implemented | v0.3.0, Roadworthiness test due date (#54) |
| 0015 | [Generations of the models, and engines](0015-generations-and-engines.md) | Implemented | v0.3.0, Model generations; engines from a list (#48, #49) |
| 0016 | [Roadworthiness tests and their result](0016-roadworthiness-tests.md) | Implemented | v0.4.0, Roadworthiness test section (#70) |
| 0017 | [Reminders: next maintenance and roadworthiness test](0017-reminders.md) | Implemented, partly replaced by 0018 | v0.4.0, Reminders and notifications (#13) |
| 0018 | [Reminders asked for: per maintenance and per car](0018-reminders-opt-in.md) | Implemented | v0.5.0, Reminders asked for (#82) |
| 0019 | [The roadworthiness test, its own record](0019-roadworthiness-record.md) | Implemented | v0.5.0, Roadworthiness test as its own record (#86) |
| 0020 | [Which roadworthiness rule applies to a car](0020-roadworthiness-rule.md) | Implemented | v0.5.0, Roadworthiness rule per car (#59) |
| 0021 | [What a car costs, per year](0021-costs.md) | Implemented | v0.5.0, Costs per car and per year (#23) |
| 0022 | [A car's history as a PDF](0022-pdf-history.md) | Implemented | v0.5.0, Export a car's history as a PDF (#15) |
| 0023 | [Operations in two levels](0023-operations-and-tasks.md) | Implemented | v0.6.0, Operations in two levels (#98) |
| 0024 | [Parts fitted: picked from the car's references](0024-parts-fitted.md) | Implemented | v0.7.0, Parts fitted (#103) |
| 0025 | [Part details: tyres, oil, bulbs, wiper blades, battery](0025-part-details.md) | Implemented | v0.7.0, Part details (#104) |
| 0026 | [A compact maintenance editor](0026-compact-maintenance-editor.md) | Implemented | v0.7.0, Compact maintenance editor (#105) |
| 0027 | [One sheet for an operation, parts picked under each job](0027-one-sheet-editor.md) | Implemented | v0.8.0, One sheet for an operation (#110) |
| 0028 | [The roadworthiness test of licence-free cars](0028-licence-free-cars.md) | Implemented | v0.8.0, Roadworthiness test of licence-free cars (#91) |
| 0029 | [Adding a reference without the wrong button](0029-add-reference-button.md) | Implemented | v0.9.0, Add a reference without the wrong button (#121) |
| 0030 | [Automatic backup to a folder](0030-automatic-backup.md) | Accepted | Next version, Automatic backup to a folder (#143) |
