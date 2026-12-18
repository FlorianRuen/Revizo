# Session log

What each working session did, decided and left, newest first. Read it
with the roadmap's "Now" section when resuming. One entry per session; the
state of the project itself is in the roadmap, the issues and the pull
requests.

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
