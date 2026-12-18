# 0004. Intro slides and quick start

- Status: Implemented
- Roadmap: v0.1.0, "Intro slides and quick start" (#6)
- ADRs: [0004](../adr/0004-distribution-and-updates.md) (the update question), [0008](../adr/0008-number-plates.md) (plates)
- Specs: [0003](0003-identity.md) (the mark), [0005](0005-vehicles.md) (the car's fields and checks), [0008](0008-settings.md) (Updates, Reset everything), [0001](0001-generated-screenshots.md) (screenshots)
- Date: 2026-12-17

Decisions of the agent, accepted in advance by the maintainer, to review after testing (2026-12-17).

## Problem

Someone who installs Revizo from a GitHub link does not know yet what it
does or what makes it different: no account, nothing leaving the phone,
updates without a store. Then an empty garage tells them nothing about
where to start.

## Goals

- On the first launch, four short slides say what Revizo does, and ask
  whether to look for new versions (ADR 0004).
- Then one screen adds the first car, in under a minute.
- Everything can be skipped; nothing is required to reach the garage.

## Non-goals

- A guided tour of the screens, a demo garage.
- Restoring a backup from the quick start: Settings → Data and backup
  does it (spec 0008), reachable from the empty garage.
- Looking up the car by its plate (#12).
- An account or sync: there is none.

## Behaviour

```
Slides 1 ─> 2 ─> 3 ─> 4 ──> Add your first car ──Save──> Garage (with the car)
 (Skip on 1-3 goes to 4)          └──Later──> Garage (empty)
```

- **R1. When.** The slides are shown the first time Revizo opens on a
  phone, and again after Reset everything (spec 0008). Once slide 4 is
  left, the device setting `intro.seen` is set and they never come back.
  Closing the app before that starts them again at slide 1.
- **R2. The slides**, one idea each, a picture drawn by the app at the
  top, a title and one or two sentences:
  1. **Every car, its history**: the maintenance log.
  2. **The right part, every time**: part references and Buy.
  3. **Yours, offline**: no account, no ads, no tracking; the data stays
     on the phone, and a backup is a file you keep.
  4. **Free and up to date**: free and open source; can look for new
     versions on GitHub.
- **R3. Moving.** Swipe right to left, or **Next**, goes forward; swipe
  back or the phone's back button goes back. A row of four dots shows the
  position; a screen reader reads "Slide 2 of 4".
- **R4. Skip.** Slides 1 to 3 have **Skip**, which goes to slide 4, so
  that the update question is always seen.
- **R5. Slide 4, update question.** In builds with the updater, slide 4
  asks "Look for new versions once a day on GitHub?" with two buttons of
  the same size, **Not now** and **Turn on**. Both store the answer and
  open the quick start. Turn on sets automatic checks on; the first check
  is at the next launch, never during the intro. Not now leaves them off.
  In builds without the updater, slide 4 has no question and a
  **Continue** button.
- **R6. Quick start.** "Add your first car", under the mark (spec 0003):
  - **plate**, with its format (French / Other), guessed from what is
    typed until the person chooses one (R7);
  - **nickname**, **make**, **model**, optional;
  - **current mileage**, required.
  The fields are checked as in the vehicle editor (spec 0005). **Save**
  creates the car and opens the garage with it. **Later** opens the empty
  garage. Neither comes back: the next launch opens the garage.
- **R7. Format guess.** While the person has not tapped a format, French
  is selected when what is typed reads as a French plate
  (`ab 123 cd` → French, shown `AB-123-CD` once saved), Other otherwise.
  Tapping a format keeps it whatever is typed.
- **R8. Language.** Slides and quick start are in the phone's language
  (French on a French phone, English otherwise); Settings changes it.

### Examples

- Léa installs Revizo, swipes through the slides, taps **Turn on**, types
  `ab123cd`, "Clio", "Renault", "Clio", `84 200`, **Save**: the garage
  shows the Clio, `AB-123-CD`, 84,200 km. No call to GitHub that day; the
  next day's launch checks once.
- Karim taps **Skip** on slide 1: slide 4; **Not now**, then **Later**:
  the empty garage with "Add a car". Revizo never contacts GitHub.
- Sam types `52-XKL-7`: Other is selected; Save keeps `52-XKL-7`.
- Alex closes the app on slide 2: the next launch shows slide 1 again.

## Data

- Device settings, not in backups: `intro.seen`; the update answer
  (automatic checks on or off), as spec 0008 describes.
- The car is stored as any car (spec 0005). No schema change.

## Screens and text

| Key | English | French |
| --- | --- | --- |
| `introHistoryTitle` | Every car, its history | Chaque voiture, son historique |
| `introHistoryBody` | Note each maintenance: date, mileage, what was done, the cost. The whole history of your car, in your pocket. | Notez chaque entretien : date, kilométrage, ce qui a été fait, le prix. Tout l’historique de votre voiture, dans votre poche. |
| `introPartsTitle` | The right part, every time | La bonne pièce, à chaque fois |
| `introPartsBody` | Keep the part references that fit your car. Buy opens a shop's search for one in your browser. | Gardez les références des pièces de votre voiture. Acheter ouvre la recherche d’une boutique dans votre navigateur. |
| `introPrivateTitle` | Yours, offline | À vous, hors ligne |
| `introPrivateBody` | No account, no ads, no tracking. Your data stays on your phone, and a backup is a file you keep. | Pas de compte, pas de pub, aucun pistage. Vos données restent sur votre téléphone, et une sauvegarde est un fichier que vous gardez. |
| `introUpdatesTitle` | Free and up to date | Libre et à jour |
| `introUpdatesBody` | Revizo is free and open source. It can tell you when a new version is out and install it, no store needed. | Revizo est gratuit et open source. Il peut vous prévenir quand une nouvelle version sort et l’installer, sans passer par un store. |
| `updatesQuestion` | Look for new versions once a day? Revizo then asks GitHub, where its versions are published, and sends nothing else. | Rechercher les nouvelles versions une fois par jour ? Revizo interroge alors GitHub, où ses versions sont publiées, et n’envoie rien d’autre. |
| `updatesNotNow` | Not now | Pas maintenant |
| `updatesTurnOn` | Turn on | Activer |
| `introNext` | Next | Suivant |
| `introSkip` | Skip | Passer |
| `introContinue` | Continue | Continuer |
| `introSlideLabel` | Slide {current} of {count} | Diapositive {current} sur {count} |
| `quickStartTitle` | Add your first car | Ajoutez votre première voiture |
| `quickStartBody` | You can add the details and other cars later. | Vous pourrez compléter et ajouter d’autres voitures plus tard. |
| `quickStartLater` | Later | Plus tard |

The fields' labels and errors are those of spec 0005; **Save** is
`actionSave`.

## Edge cases

- Large text (200 %): the slide's text scrolls, the picture shrinks first,
  the buttons stay visible; on slide 4 the two buttons stack, Turn on
  first.
- Animations off (Android's "remove animations"): pictures show still,
  slides change without sliding.
- Offline: nothing changes; no call is made during the intro.
- A duplicate plate cannot happen on the first car; after Reset
  everything the garage is empty too.
- A plate that fails its check (`AB-123-OU` in French): the error of spec
  0005 shows under the field, and Save does nothing until it is fixed or
  the format is changed.

## Acceptance criteria

- [ ] **AC1.** On a new install, the four slides come first, in the order
  of R2; Skip on slides 1 to 3 goes to slide 4 (R4).
- [ ] **AC2.** Swipe, Next, swipe back and the back button move as R3; a
  screen reader reads "Slide n of 4".
- [ ] **AC3.** Slide 4 in an updater build asks the question; each answer
  is stored; no request to GitHub is made before the next launch (R5),
  checked with a fake update service that counts calls.
- [ ] **AC4.** Without the updater, slide 4 shows Continue and no
  question.
- [ ] **AC5.** Save on the quick start creates the car and shows it in the
  garage; Later opens the empty garage (R6).
- [ ] **AC6.** The format is guessed as R7 until chosen by hand.
- [ ] **AC7.** The next launch opens the garage; after Reset everything,
  the slides again (R1).
- [ ] **AC8.** Every string exists in English and French; screenshots
  `intro-1` to `intro-4` and `onboarding-vehicle` exist (spec 0001).

## Open questions

None.

## Decisions

- 2026-12-17: Skip on slides 1 to 3, going to slide 4 rather than past it,
  so that the update question (ADR 0004) is never skipped by accident
  (R4).
- 2026-12-17: the quick start asks only plate, nickname, make, model and
  mileage; the rest is in the vehicle editor (R6).
- 2026-12-17: the quick start is shown once, right after the slides;
  closing the app there opens the garage next time (R6).
- 2026-12-17: the update question's text and buttons follow Envelo spec
  0020; no migration rule, since no earlier Revizo checked for updates.
- 2026-12-18: implemented in #27. The string keys and a few wordings differ from the table; `app_en.arb` and `app_fr.arb` are the reference. The slide position is shown by dots, without the "Slide 2 of 4" label yet.

## Implementation notes

- A route before the garage while `intro.seen` is not set. A `PageView`,
  pictures drawn with widgets and painters, no animation package.
- The quick start reuses the vehicle editor's fields and checks.
