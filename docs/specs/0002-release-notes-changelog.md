# 0002. Release notes from a changelog, in English and French

- Status: Accepted
- Roadmap: v0.1.0, "Release v0.1.0" (#11)
- ADRs: [0004](../adr/0004-distribution-and-updates.md)
- Specs: [0001](0001-generated-screenshots.md) (R9), [0008](0008-settings.md) (Updates, What's new)
- Date: 2026-12-17

Decisions of the agent, accepted in advance by the maintainer, to review after testing (2026-12-17).

## Problem

Before updating, Revizo shows the release notes under "What's new"
([ADR 0004](../adr/0004-distribution-and-updates.md)). Notes written at
release time, from memory, are easy to forget or to write for developers,
and someone who reads French should not scroll past the English part.

## Goals

- One changelog for the people who use Revizo, in English and French,
  filled in by each pull request that changes something they see.
- The release workflow publishes the version's notes from it, and refuses
  to publish empty or incomplete notes.
- The app shows the notes in its language, as a title and a list, never as
  raw Markdown.

## Non-goals

- Notes for developers (the list of pull requests): GitHub's compare view
  gives it.
- Other languages than English and French.
- Pictures or links inside the app's "What's new": text only.
- "What's new" shown once after an update: later, if asked.
- Store listings' "What's new" (fastlane changelogs): with IzzyOnDroid and
  F-Droid (#22).

## Behaviour

### The changelog

- **R1.** Two files at the root: `CHANGELOG.md` in English and
  `CHANGELOG.fr.md` in French, with the same sections in the same order,
  saying the same things.
- **R2.** Each file starts with an `Unreleased` section (`Pas encore
  publié` in French), then one section per released version, newest
  first: `## 0.1.0 (2026-12-20)`.
- **R3.** A version's section has, in this order:
  1. a headline, one line, in lower case: "a maintenance log for your
     cars". Written in the release pull request (R7);
  2. the changes, one bullet each, written for people: what they can now
     do or see, with an example where it helps ("the car's mileage
     follows the last maintenance: '84,200 km'"). Fixes start with `Fix:`
     / `Correction :`;
  3. optionally, a paragraph for people already using Revizo ("Your cars
     and their history do not change.").
- **R4.** A pull request that changes something people see or do (a
  feature, a visible fix, a change of wording that matters, a new
  permission) adds its bullet under `Unreleased` in both files. Refactors,
  tests, CI, dependency updates and documentation add nothing.
- **R5.** Bullets hold plain text and `**bold**` only: no links, no
  images, no headings, no `---` line.
- **R6.** The **Changelog** check fails a pull request that changes
  `app/lib/` or `packages/*/lib/` without changing both files, unless it
  has the `no changelog` label. It always fails when only one of the two
  files changes. Its message says what to add and that the label exists.

### Publishing a release

- **R7.** Before the tag, a release pull request moves the `Unreleased`
  bullets of both files into `## X.Y.Z (date)`, adds the headline and, if
  needed, the paragraph, and leaves `Unreleased` empty. The maintainer
  reviews the notes there. The tag is pushed on its merge commit.
- **R8.** The release workflow builds the notes with
  `tool/bin/release_notes.dart` and publishes them in this shape:

  ```
  Revizo 0.1.0: <English headline>

  - <English bullets>

  <English paragraph, if any>

  ---

  Revizo 0.1.0 : <French headline>

  - <French bullets>

  <French paragraph, if any>
  ```

- **R9.** The workflow stops before building anything when a file has no
  section for the version, a section has no headline or no bullet, or the
  two files have different numbers of bullets. The error names the file
  and what is missing.
- **R10.** When English screenshots changed since the previous tag
  (spec 0001), the notes end with another `---` line and a `## Screens`
  part: the changed images, light theme (the dark one when only it
  changed), linked at the tag. None otherwise. The app never shows it.

### In the app

- **R11.** "What's new" (Settings → Updates, spec 0008) shows only the
  part in the app's language: the first for English, the second for
  French; the whole text when the notes have no `---`. The headline is a
  title, bullets a list, `**bold**` bold; any other Markdown shows as
  plain text, without its symbols. No Markdown package.
- **R12.** When versions were skipped (installed 0.1.0, latest 0.3.0),
  "What's new" shows the notes of every version after the installed one,
  newest first, each under "Version X.Y.Z", at most the 10 newest. With
  one version only, no heading.

### Examples

- PR "feat(app): part references" adds under `Unreleased`: "Keep the part
  references of each car and open a shop's search for one with **Buy**."
  and "Gardez les références de pièces de chaque voiture et ouvrez la
  recherche d'une boutique avec **Acheter**." in the French file.
- PR "chore(deps): update drift", which touches no `lib/`, adds nothing.
  PR "refactor(core): plate parsing" touches `packages/revizo_core/lib/`
  and nothing people see: it gets the `no changelog` label.
- A PR changes only `CHANGELOG.md`: the Changelog check fails, "add the
  same bullet to CHANGELOG.fr.md".
- Tag `v0.1.1` without a `0.1.1` section: the workflow fails at its first
  step with "CHANGELOG.md has no section for 0.1.1."; nothing is built.
- A phone in French on 0.1.0 finds 0.2.0: "What's new" shows "Revizo
  0.2.0 : <titre>" and the French bullets only.

## Data

Nothing stored in the app. The notes are read from GitHub at each check,
in the same single request (ADR 0004): the list of releases, so that R12
needs no other call. In the repository: the two changelog files.

## Screens and text

"What's new" dialog: title "What's new · 0.2.0", then per version (R12)
the heading, the headline in bold, the bullets, the paragraph. It scrolls
when long.

| Key | English | French |
| --- | --- | --- |
| `updateWhatsNew` | What's new · {version} | Nouveautés · {version} |
| `updateNotesVersion` | Version {version} | Version {version} |
| `updateNotesEmpty` | No release notes for this version. | Pas de notes pour cette version. |

In the files, not in the app:

| | English | French |
| --- | --- | --- |
| Unreleased section | `## Unreleased` | `## Pas encore publié` |
| Fix prefix | `Fix:` | `Correction :` |

## Edge cases

- Notes edited by hand on GitHub after publishing: the app shows them as
  they are, formatted as in R11. The fix is made in the changelogs too.
- Empty notes: "No release notes for this version."
- A pull request reverted before the release: the revert removes its
  bullet.
- A hotfix while `Unreleased` holds bullets for the next version: the
  release pull request moves only the bullets that ship.
- Rerunning the workflow for an existing tag reads the changelog at that
  tag: the same notes.
- English and French with the same number of bullets but different
  content: not caught by CI; caught in the release pull request's review.

## Acceptance criteria

- [ ] **AC1.** Both changelog files exist with their `Unreleased` section
  (R1, R2).
- [ ] **AC2.** `CONTRIBUTING.md`, `AGENTS.md` and the pull request
  template say when and how to add a bullet (R4, R5).
- [ ] **AC3.** The Changelog check behaves as R6 (a test of
  `tool/check_changelog.sh` or a run on sample pull requests).
- [ ] **AC4.** `release_notes.dart` builds exactly the text of R8 from
  sample files (tests in `tool/test`).
- [ ] **AC5.** It fails with the messages of R9 for a missing section, a
  missing headline, no bullet, and different counts.
- [ ] **AC6.** The "Screens" part follows R10.
- [ ] **AC7.** In French, "What's new" shows the French part only; in
  English the English part; no `#`, `**`, `- ` or `---` is visible
  (R11).
- [ ] **AC8.** Skipped versions show as in R12.
- [ ] **AC9.** `docs/RELEASING.md` describes the release pull request of
  R7.

## Open questions

None.

## Decisions

- 2026-12-17: Envelo spec 0007 ported as it is, with Revizo's names: the
  same files, the same shape of notes, the same check and label, so that
  the release workflow and its tests carry over.
- 2026-12-17: the "Screens" part uses the light images (R10).

## Implementation notes

- The script and its tests are in `tool/`; the check is
  `tool/check_changelog.sh`, run by the `Changelog` workflow.
- Picking the language part and formatting the subset is pure logic,
  tested without widgets; the dialog gets a widget test.
