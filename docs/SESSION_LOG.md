# Session log

What each working session did, decided and left, newest first. Read it
with the roadmap's "Now" section when resuming. One entry per session; the
state of the project itself is in the roadmap, the issues and the pull
requests.

## 2026-12-30: v0.10.0 built and released

- Automatic backup (#143, spec 0030): #153, #154, #157. A review before the
  merge found four ways to lose a backup, someone else's file or the
  folder; each is fixed and has a test.
- Google backup (#142): #158. Android 8 cannot tell the cloud from a direct
  transfer: both are blocked there. The maintainer was told and has not
  answered.
- Found: v0.9.1 crashes at launch on Android 8 to 10 (#155, #156), from the
  bytecode of its APK. CI now runs Android's lint; it first failed on a 429
  from Maven (#159, #160).
- v0.10.0: signed tag on d86091c (#161). 4 APKs and SHA256SUMS all OK;
  certificate unchanged (a77c84d9…); notes match the preview. The
  maintainer chose to release before trying Google Drive on the S26.
- Renovate: on #152, the lock file and CI pass but the pull request stays
  blocked (#162, #163). `download-artifact` v8 was tried with the inputs of
  `release.yml` and works.
- #139 (#127): nothing pushed since the review of 2026-12-30. #133 waits.
- After the release, the maintainer tried Google Drive on the S26: writing,
  reading back, deleting, a restart, no network and restoring all work. The
  update from 0.9.1 keeps the cars. The published notes still say that
  Google Drive was not tried: left as they are, as the maintainer chose.
- Sync between devices (#144): ADR 0013, to build later, after the
  encryption (#148) and a try on two devices.
- Not verified: the rest of AC8, Android 8 to 10 and a direct transfer.

## 2026-12-23: v0.9.1 released, READMEs

- v0.9.1: signed tag on 3587a85 (#135). 4 APKs and SHA256SUMS all OK;
  certificate unchanged (a77c84d9…); notes match the preview. It ships
  #134 alone, before any try on a phone, as the maintainer chose.
- READMEs rewritten with GymMane's as a model, banners and a social
  preview composed from the screenshots (#136, #137). No star or download
  count while they are low.
- #127 labelled `good first issue`, the first one.
- Left to the maintainer: test on the S26, upload the social preview.

## 2026-12-23: empty space after the keyboard closes (#132)

- Reported on v0.9.0 with a Galaxy S26. Likely cause: Flutter 3.50 sends
  the keyboard's old height when it closes (flutter#191156), fixed only in
  the 3.52 pre-release.
- Decided: a workaround in the Android code, staying on Flutter 3.50.3,
  rather than shipping a pre-release. #133 removes it with 3.52 stable.
- Not reproduced here: no phone. Merged before a try, as the maintainer
  chose: they test it on the S26 with the next release. If it is not
  enough: reopen #132 and try a build with 3.52.

## 2026-12-22: v0.9.0 built and released

- With go-aheads to merge, tag and release v0.9.0: #125 (chart, #122),
  #126 (drawn icons, #21), #128 (adding a reference, spec 0029, #121),
  #129 (French store description, 3,848 to 3,490 characters, #119), #130
  (notes).
- CI on `main` failed once on the commit to tag: Maven Central answered
  429 (too many requests) to the Android build. The failed job was run
  again on the same commit and passed before the tag was pushed.
- v0.9.0: signed tag on b94edea. 4 APKs and SHA256SUMS all OK;
  certificate unchanged (a77c84d9…); notes match the preview.
- Opened #127: names cut in the operation grid with text at 200 %, there
  since v0.8.0.
- Signing works with plain `git commit` and `git tag -a` again (SSH): the
  maintainer's global Git config was corrected.
- Not verified: anything on a phone.

## 2026-12-22: v0.9.0 prepared, no code

- Testing v0.8.0, the maintainer tapped **Done** instead of **Add** and
  lost references. Options drawn on a
  [canvas](https://claude.ai/artifact/UeFvH2wQ4Da8xxZp5Rq4YN); A + 1
  chosen: spec 0029 (#121, #123).
- Mileage chart with several readings on one day: two rules decided
  (#122).
- Icons (#21): version 2 of the board approved, sources in
  `docs/design/icons`, spec 0003 R12.
- Signing: the maintainer's global Git config has `gpg.format = openpgp`,
  while this repository signs with an SSH key. Commits need
  `git -c gpg.format=ssh`, or `gpg.format ssh` in the local config.

## 2026-12-21: v0.8.0, one sheet, licence-free cars, icon board

- The maintainer found v0.7.0's stacked sheets awkward. Three proposals,
  then full flows A and B, were drawn on a design canvas
  (https://claude.ai/artifact/QcH14JzA6BLZBWdu6FR4Mo); B was chosen.
  Spec 0027 (#111) records Q1 to Q6: the last fitted part checked, a
  short form, brands searched as one types, no Show all, a card opens
  its jobs, one reference per job.
- Then, working alone with go-aheads to merge and release:
  #112 (one sheet, #110); spec 0028 #113 and #115 (licence-free cars,
  option A of #91, backups version 8); #117 (Buy searches brand +
  reference; answers to the questions of #100 and #107 recorded, spec
  0023 R12 removed, #116 for a history search later).
- v0.8.0: notes #118 (also the store descriptions); signed tag on
  1f2eec5. 4 APKs and SHA256SUMS all OK; certificate unchanged
  (a77c84d9…); notes match the preview.
- #21: a board of drawn icons for the 15 operations, on the canvas's
  page "Icônes (#21)", with questions in the issue. No code.
- Opened #119: the French store description was already over 3,500
  characters.
- Not verified: nothing was tried on a phone.

## 2026-12-20 (evening): v0.7.0, parts fitted, part details, compact editor

- The maintainer asked for parts picked from the car's references (#103),
  fields of their own for tyres and other parts with a brand list of
  their makers only (#104), and a compact maintenance editor with the
  cost after the operation (#105). Answers in specs 0024 and 0025; for
  0026, three mockups rendered with the app's theme and fonts were
  approved.
- Built by an agent in #107: links table, part details, schema 8,
  backups version 7. Its open questions are in #107 and the roadmap's
  "Now".
- v0.7.0: notes #108 (also the store descriptions); signed tag on
  5625daf. 4 APKs and SHA256SUMS; arm64 checksum OK; certificate
  unchanged.

## 2026-12-20 (afternoon): v0.6.0, operations in two levels

- The maintainer asked for operations in two levels: the part of the car,
  then what was done from a list (#98). Lists proposed in the issue,
  answers Q1 to Q10 in spec 0023 (#99): reminders and part references
  per job, at least one job per operation, no conversion of old data,
  left and right separate for the lights, no job in two operations, no
  brake fluid default (only values true for most cars are prefilled),
  one reminder switch per maintenance.
- Built by an agent in #100: `Operation` and `Job` in revizo_core, schema
  7 (`maintenance_jobs`), backups version 6; old rows read as they were.
  Its open questions are in #100 and in the roadmap's "Now".
- v0.6.0: notes #101 (also the store descriptions); signed tag on
  ab558c4. 4 APKs and SHA256SUMS; arm64 checksum OK; certificate
  unchanged; notes match the preview.

## 2026-12-20: v0.5.0, the roadworthiness test apart, costs and PDF

- #89 (from the previous session) merged: the roadworthiness test as its
  own record, schema 5, backups version 4.
- The maintainer answered the `needs decision` issues: #59 option A, #37
  yes, #23 on the car's page only when costs were entered, #15 with costs
  as a choice, in v0.5.0; #57, #12, #14, #20, #16, #17 later; #76
  explained, waits for the maintainer.
- Specs 0020 (test rule per car), 0021 (costs), 0022 (PDF) in #90; built
  by three agents in parallel: #94 (schema 6, backups version 5), #92,
  #95 (the `pdf` package, Apache-2.0; the app's Archivo font embedded).
  #93: licence-free cars in the list of makes. Found on the way: their
  own test rule (5 years, then 3), #91, later.
- #22: IzzyOnDroid's inclusion policy, read on 2026-12-20, says
  "Vibe-coded apps will be rejected" and that the code should be free of
  generative AI output. No request made; the maintainer decides.
- v0.5.0: notes #96 (also the store descriptions and READMEs: 71 makes);
  signed tag on de1736b. 4 APKs and SHA256SUMS; arm64 checksum OK;
  certificate unchanged; notes match the preview, plus Screens.

## 2026-12-19 (evening): v0.4.1, reminders asked for

- The maintainer found the Reminders row stuck to the App card (#80):
  moved into it (#81).
- The maintainer found v0.4.0's reminders too broad: every logged
  operation with a default interval was reminded. Answers on #82; spec
  0018 (#83) and its build (#84): reminders asked for when logging a
  maintenance, the test reminder per car, schema 4, backups version 3.
- v0.4.1: notes #85; signed tag on 6556d75. The Release workflow failed
  once on a Gradle network error and passed on a rerun of the failed job,
  same tag. 4 APKs and SHA256SUMS; arm64 checksum OK; certificate
  unchanged; notes match the preview.
- The maintainer found the roadworthiness test treated as a maintenance
  (in the history, with parts fitted). #86 with the answers: its own
  record, centre, location and cost optional, the re-inspection a
  separate visit, no trace in the history. Next: spec 0019.

## 2026-12-19: v0.4.0, reminders and the roadworthiness test

Brief: build L'argus for old cars (#69), a roadworthiness test section
(#70), reminders with notifications (#13) and the repository's
presentation (#71), one PR each; release v0.4.0 with a signed tag; record
it. The maintainer was away: the agent decided what the specs left open
and listed it in #78.

- #72: L'argus hidden for cars over 15 years old, with the reason (spec
  0013 R7).
- #73: spec 0016; each test's result (schema 2, backup version 2); the
  re-inspection within 2 months, checked on service-public.fr (F33354).
- #74: ADR 0011 (flutter_local_notifications and timezone, BSD; the
  POST_NOTIFICATIONS and RECEIVE_BOOT_COMPLETED permissions) and spec
  0017; the Next maintenance card, intervals per car (schema 3, in
  backups), the Reminders page, notifications at 9:00 planned on the
  phone.
- #75: README gallery (light and dark), badges, latest-APK link, store
  screenshots, and the **Screenshots on main** workflow. The gh token now
  has the `workflow` scope. The repository does not let Actions open pull
  requests (#76), so the workflow pushes its branch and links to it. Its
  first run found nothing to update; the path that commits has not run
  yet.
- #77: notes; signed tag `v0.4.0` on its merge (86cd8fa); Release
  workflow green; 4 APKs and SHA256SUMS, not draft nor prerelease; arm64
  checksum OK, certificate identical to v0.3.1 (`a77c84d9…b2eceb476d0`);
  published notes match the preview, plus the Screens part.
- Milestone v0.4.0 has no open issue left (6 moved to v0.5.0); it is not
  closed.
- Left: the phone tests of the roadmap's "Now" (notifications, refusal,
  restart, the test section, L'argus on an old car), then the decisions.

## 2026-12-18 (night): v0.3.1, the engines

- The engines per generation (#49) were wrongly left out of v0.3.0:
  ADEME's 2012–2015 files do name them. Built in #65 after v0.3.0 was
  published (spec 0015 R8–R11; 609 engines for 74 generations).
- The maintainer chose to release them as v0.3.1 (#66, option A) rather
  than recreate v0.3.0. Notes in #67; signed tag `v0.3.1` on its merge;
  Release workflow green; 4 APKs and SHA256SUMS; arm64 checksum OK and
  certificate identical to v0.2.0 and v0.3.0
  (`a77c84d9…b2eceb476d0`); notes match the preview.
- Left: test the engines on a phone (roadmap "Now"); the decisions of
  #63 and the other issues for the maintainer.

## 2026-12-18 (evening): v0.3.0, built by an agent

Brief: merge #52 and #53; fix #46 and #47 test first; build spec 0013
(See it online), write and build spec 0014 (roadworthiness test due date)
and spec 0015 (generations, engines); release v0.3.0 with a signed tag;
record it. The maintainer was away: the agent decided what the specs left
open and listed it in #63.

- Shorter add buttons (#52); spec 0013 and ADR 0010 (#53); lists above
  the navigation bar on every screen (#55); the garage chosen from a list
  (#56); See it online (#58); roadworthiness test due date (#60);
  generations (#61); release notes (#62).
- Roadworthiness rule checked on service-public.gouv.fr (F33354, F328,
  F2880); Légifrance refuses automated reads, so R323-22 was read through
  the pages that cite it.
- Generations: 138 for 41 families, checked on French Wikipedia by three
  independent reads; about 30 values corrected.
- Engines (#49) not built: ADEME's data has no generation, irregular
  names, and nothing after 2015. Explained in spec 0015 and #49.
- A test helper fix: `tapIn` no longer scrolls a target already on
  screen, which had moved the page under test.
- v0.3.0 tagged (signed, annotated) on #62's merge (87f954f); the Release
  workflow passed; 4 APKs and SHA256SUMS; the arm64 APK's checksum is
  right and its certificate is v0.2.0's (SHA-256 `a77c84d9…b476d0`); the
  published notes match the preview.
- Left: phone tests and #57 (L'argus links), decisions #63, #59, #49,
  #44, #25, #37, all in milestone v0.4.0. Milestone v0.3.0 has no open
  issue and is not closed.

## 2026-12-18: v0.2.0, built by an agent

Brief: implement specs 0011, 0009, 0010 and 0012 in that order, one pull
request per step; bring the README to Envelo's level; release v0.2.0 with
a signed tag; record it. The maintainer was away: the agent decided what
the specs left open and listed it in #44.

- Shops fixed with ADR 0009 (#35); garage suggestions (#36); makes and
  models (#38); part brands (#39); the car's page (#40) and the favourite
  car (#41); README, README.fr and LAUNCH.md (#42); release notes (#43).
- Lists checked by agents against makers' sites, Wikipedia, L'argus,
  Oscaro and idgarages.com; each PR says how.
- After the update from 0.1.0, the first car becomes the favourite, as
  the maintainer asked; recorded in spec 0012.
- Repository description and topics updated with `gh repo edit` (allowed
  by the brief).
- v0.2.0 tagged (signed, annotated) on #43's merge; the Release workflow
  passed; the arm64 APK's checksum is right and its certificate is
  v0.1.0's (SHA-256 `a77c84d9…b476d0`).
- Left: phone tests and the decisions to review (roadmap "Now"), #25 moved
  to v0.3.0, #37 and #44 open.

## 2026-12-17 (night): v0.1.0, built by an agent

Brief: build and publish Revizo v0.1.0 overnight, alone, on the model of
Envelo; one pull request per step, merged when CI is green; every
decision accepted in advance, to review after testing.

- Labels, milestones (`v0.1.0`, `Later`) and issues #1 to #23 created.
- Foundations pull request (#1): workspace, docs, ADRs 0001 to 0008, CI,
  release workflow.
- The car-parts shops refuse automated requests from the build machine
  (HTTP 403): their search addresses (ADR 0006) are not verified.
- **Blocker**: the agent's GitHub token has no `workflow` scope, so no
  workflow file can be pushed (#24). Without CI there are no required
  checks, so nothing can merge and no release can be cut. Following the
  brief's fallback, the whole of v0.1.0 went into one pull request (#27)
  instead of one per step, with the workflows in
  `.github/workflows.pending/`.
- Built: `revizo_core` (plates, VIN, mileage, catalogue of 19 items, shops,
  history), `revizo_data` (drift schema 1, repository, JSON backups),
  every screen of specs 0004 to 0008, the updater ported from Envelo,
  specs 0001 to 0008, the user guide (EN, FR), fastlane texts, rendered
  screenshots (56) and brand images, contrast test.
- Found while testing: editors built with a lazy list lost their fields
  off-screen (now a plain scrolling column); the plate format guess turned
  a mistyped French plate into an Other plate (now French, so the error is
  explained).
- A debug APK, built locally (not by CI), is attached to the draft release
  "v0.1.0 debug build" for testing on a phone.
- Left: unblock CI (#24), test on a phone, review the decisions (#25),
  check the shop URLs (#26), merge #27, then the release (#11).
