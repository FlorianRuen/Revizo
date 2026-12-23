# Screenshots

The images of this folder are rendered by the app's own code, not taken by
hand (spec [0001](../specs/0001-generated-screenshots.md)):
`app/test_screenshots/screenshots_test.dart` draws 22 screens, in English
and French, light and dark, with a made-up garage and a fixed date
(12 December 2026). `app/test_screenshots/brand_test.dart` draws the icons
and brand images the same way (spec [0003](../specs/0003-identity.md)).

The **Screenshots** check of CI renders them again on every pull request and
compares them with the committed ones.

## When the check fails

The screens changed. Look at the difference, then:

1. Open the failed run of the check and download its `screenshots`
   artifact.
2. Copy its images over the committed ones (same paths), commit, push.
3. Say in the pull request what changed on screen.

Commit CI's images rather than images rendered on your computer: fonts are
drawn slightly differently from one system to another.

## When main is out of date

A pull request can be merged with its screenshots out of date: the check is
not required. After each push to `main` that touches the app, the
**Screenshots on main** workflow (`.github/workflows/screenshots.yml`)
renders them again. When they changed, it pushes the new images, with the
store copies in `fastlane/metadata/android/*/images/phoneScreenshots`
(garage, vehicle, next-maintenance, maintenance, part, reminders, light),
to the branch `chore/update-screenshots`, and opens a pull request
"docs: update the screenshots". CI does not run on a pull request opened by
a workflow: close and reopen it to run the checks, then merge it.

## Looking at a change locally

```sh
cd app
flutter test test_screenshots --update-goldens
git status ../docs ../fastlane android
```

| Folder | What |
| --- | --- |
| `en/light`, `en/dark`, `fr/light`, `fr/dark` | intro-1 to intro-4, onboarding-vehicle, vehicle-model-picker, engine-picker, garage, vehicle, next-maintenance, costs, vehicle-parts, part-brand-picker, garage-picker, car-lookup, maintenance-editor, maintenance-jobs, maintenance, part, settings, reminders, data-backup, about |
| [`../brand/`](../brand/) | the mark and the wordmark; the banners and the social preview, below |
| `app/android/app/src/main/res/` | launcher icons and launch screen mark |
| `fastlane/metadata/android/*/images/icon.png` | the 512 px store icon |

## The banners and the social preview

`docs/brand/banner-*.png` (top of the READMEs) and
`docs/brand/social-preview.png` (1280 × 640, shown when a link to the
repository is shared) are composed from these screenshots by
`app/test_screenshots/social_preview.dart`. CI does not check them: render
them again when the garage, a car's page or a part's page changes a lot.

```sh
cd app
flutter test test_screenshots/social_preview.dart --update-goldens
```

GitHub does not read the social preview from the repository: upload it in
**Settings → General → Social preview**.
