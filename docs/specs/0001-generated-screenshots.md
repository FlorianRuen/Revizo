# 0001. Screenshots generated from the app

- Status: Implemented
- Roadmap: v0.1.0, "Identity: colours, logo, app icon, operation icons" (#5)
- ADRs: [0001](../adr/0001-flutter-monorepo.md), [0004](../adr/0004-distribution-and-updates.md)
- Specs: [0002](0002-release-notes-changelog.md) (the "Screens" part of the release notes), [0003](0003-identity.md) (icon and brand images, rendered by the same check)
- Date: 2026-12-17

Decisions of the agent, accepted in advance by the maintainer, to review after testing (2026-12-17).

## Problem

Nobody can see what Revizo looks like without installing it, and agents
working on the app cannot run it on a phone. A pull request that changes a
screen can only be reviewed by building the app. Screenshots taken by hand
would be stale at the first change.

## Goals

- Pictures of the main screens, rendered from the real app code with a
  made-up garage, in light and dark, in English and French.
- A screen that changes without its pictures being updated is caught in
  the pull request.
- The changed pictures are visible in the pull request (before and after)
  and in the release notes of the version that changed them.

## Non-goals

- A gallery in the READMEs: later, from the same images.
- Store screenshots (fastlane `phoneScreenshots`): with IzzyOnDroid and
  F-Droid (#22), from the same images.
- Device frames, captions, promotional graphics.
- Tablet, desktop and web sizes.
- Deciding whether a change is right: the check catches changes, people
  judge them.

## Behaviour

- **R1.** The 14 screens listed in "Screens and text" are rendered, each in
  light and dark, in English and French: 56 images. One phone size: 1080 ×
  2400 pixels at a 2.625 pixel ratio (about 411 × 914 logical pixels).
- **R2.** The data is a made-up garage, the same in every image, with no
  real person in it:
  - "Clio", a Renault Clio 1.0 TCe 90, petrol, `AB-123-CD`, first
    registration 14 May 2019, 84,200 km;
  - a Peugeot 308 SW 1.5 BlueHDi 130 without nickname, diesel,
    `GH-456-JK`, 121,500 km;
  - a Dutch car with an Other plate, `52-XKL-7`, 37,800 km.
  The Clio has entries over three years, among them "2 March 2026,
  84,200 km, oil change and oil filter, Garage Martin, 89 €" and
  "14 May 2024, 61,000 km, timing belt, 650 €", and part references such as
  Purflux `LS 973` (oil filter) and Bosch `0 986 494 096` (brake pads).
  Garage names, plates and VIN are invented.
- **R3.** "Today" is fixed, 12 December 2026, so that dates and default
  values never change between runs.
- **R4.** Rendering is deterministic: the same code gives the same pixels.
  The real fonts (Archivo, Material icons) are loaded, never the test
  placeholder font.
- **R5.** The images are committed under
  `docs/screenshots/<language>/<theme>/<screen>.png`, `<language>` being
  `en` or `fr`, `<theme>` `light` or `dark`, with the stable names of the
  table.
- **R6.** CI's **Screenshots** job renders the images on every pull request
  that touches `app/`, `packages/` or the fonts, and compares them with the
  committed ones. When any differs, the job fails, names the screens that
  changed, and uploads the new images as the `screenshots` artifact. The
  author commits the artifact's images in the pull request.
- **R7.** The job is not a required check in v0.1.0. Once it has run on a
  few pull requests without a random failure, it is proposed to the
  maintainer as a required check of `main`.
- **R8.** Because the images are committed, GitHub's "Files changed" view
  shows each changed screen before and after. Nothing else is needed.
- **R9.** When a release is published, its notes end with a "Screens" part
  showing the English images that changed since the previous tag, linked at
  the tag (spec 0002, R10).
- **R10.** The same job renders the icon and brand images of spec 0003
  and fails the same way when they differ.

### Examples

- A pull request changes the corner radius of the cards. The Screenshots
  job fails: "Screenshots out of date: garage, vehicle-history,
  vehicle-parts… (en/fr, light/dark)". The author downloads the artifact,
  commits the images, the job passes, and the reviewer sees the old and new
  cards in "Files changed".
- `v0.1.1` only fixes a mileage rule: no image changed, no "Screens" part
  in its notes.

## Data

None in the app: nothing stored, no setting. The demo garage only exists in
the code that renders the images. 56 images of about 100 to 200 KB each,
compressed losslessly before they are committed.

## Screens and text

| File | Screen | State shown |
| --- | --- | --- |
| `intro-1.png` to `intro-4.png` | Intro slides (spec 0004) | First launch; slide 4 with the update question |
| `onboarding-vehicle.png` | Quick start, "Add your first car" (spec 0004) | The Clio typed |
| `garage.png` | Garage (spec 0005) | The three cars |
| `vehicle-history.png` | The Clio, History tab (spec 0006) | Entries of 2026 and 2025 |
| `vehicle-parts.png` | The Clio, Parts tab (spec 0007) | Its references |
| `maintenance-editor.png` | New maintenance (spec 0006) | Oil change and oil filter chosen, 89 € |
| `maintenance.png` | Maintenance detail (spec 0006) | The oil change of 2 March 2026, with its parts |
| `part.png` | Part reference (spec 0007) | The Purflux oil filter, Buy on Oscaro |
| `settings.png` | Settings (spec 0008) | Default settings |
| `data-backup.png` | Data and backup (spec 0008) | Default |
| `about.png` | About (spec 0008) | Version `0.1.0` |

No new string in the app.

## Edge cases

- A change that affects every screen (theme, font): all 56 images change.
  The pull request is large in images but the check works the same.
- The Updates tile needs the network: rendered in its state before any
  check, without network access.
- Animations: captured once settled.
- Images that differ from one run to the next by invisible pixels would
  make the check fail at random: R4 forbids it; such a failure is fixed
  before the check becomes required (R7).
- Images rendered on another system may differ slightly: the committed
  images always come from CI's artifact.
- A pull request from a fork: the author commits the artifact's images,
  as anyone else.

## Acceptance criteria

- [ ] **AC1.** The 14 screens are rendered in English and French, light
  and dark, with the garage of R2 and the date of R3.
- [ ] **AC2.** Real fonts and icons appear; no placeholder boxes.
- [ ] **AC3.** Two runs on the same commit give identical files.
- [ ] **AC4.** A pull request that changes a screen without its images
  fails the Screenshots job, which names the screens and uploads the
  `screenshots` artifact.
- [ ] **AC5.** A pull request that changes no screen passes the job.
- [ ] **AC6.** The release notes have a "Screens" part only when English
  images changed since the previous tag (R9).
- [ ] **AC7.** No real person, plate or VIN appears in any image.
- [ ] **AC8.** `docs/screenshots/README.md` explains how the images are
  made and how to update them.

## Open questions

None.

## Decisions

- 2026-12-17: the 14 screens of the table, and Envelo's phone size
  (1080 × 2400 at 2.625×), so that the two projects' images compare.
- 2026-12-17: all images committed, compressed losslessly.
- 2026-12-17: not a required check in v0.1.0 (R7); the README gallery and
  store screenshots come later (Non-goals).
- 2026-12-18: implemented in #27, rendered on the build machine; CI's first run may need its artifact committed (fonts).
- 2026-12-18 (spec 0012): `vehicle-history.png` is replaced by `vehicle.png`, the car's dashboard; `vehicle-parts.png` shows the parts page. Specs 0009 and 0010 add `vehicle-model-picker.png` and `part-brand-picker.png`.

## Implementation notes

- Rendered by widget tests in `app/test_screenshots/`, apart from the
  normal tests, so that `flutter test` stays fast and the job can run
  alone. Locally: `(cd app && flutter test test_screenshots
  --update-goldens)`.
- The fixed date goes through the app's clock; the demo garage is built
  in the test, with the repository of `revizo_data` on an in-memory
  database.
- Same approach as Envelo spec 0001, ported.
