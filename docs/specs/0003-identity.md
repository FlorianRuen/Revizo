# 0003. Identity: name, colours, type, mark, plate badge, catalogue icons

- Status: Implemented
- Roadmap: v0.1.0, "Identity: colours, logo, app icon, operation icons" (#5)
- ADRs: [0003](../adr/0003-data-model.md) (the catalogue), [0005](../adr/0005-license.md), [0008](../adr/0008-number-plates.md) (plates)
- Specs: [0001](0001-generated-screenshots.md) (the check that renders the images)
- Date: 2026-12-17

Decisions of the agent, accepted in advance by the maintainer, to review after testing (2026-12-17).

## Problem

A new app with Flutter's default icon and colours looks unfinished, and
nothing on the home screen of a phone says it is about cars. Inside the
app, a list of operations and parts in plain text is slow to read in a
garage, phone in one hand.

## Goals

- A name, colours, a typeface and a mark of its own, readable in light and
  dark.
- The Android icon in every form the system asks for, and the brand images
  of the repository, all from one drawing.
- A plate badge that makes a car recognisable at a glance.
- One icon per catalogue item, so that a history reads by its icons.

## Non-goals

- Icons drawn for Revizo for each catalogue item: later (#21, now R12).
  v0.1.0 uses Flutter's Material icons.
- Icons for iOS, desktop and the web: with those builds (#16, #17).
- Plates of other countries with their own badge (bands, colours): other
  plates show plain (R8).

## Behaviour

- **R1. Name.** "Revizo", the same in every language, never translated.
- **R2. Colours.**

  | Role | Light | Dark |
  | --- | --- | --- |
  | Brand (the mark's background) | `#0D3B44` deep petrol | `#0D3B44` |
  | Primary (buttons, links, selection) | `#0F5260` | `#7CCAD6` |
  | Highlight (the mark's dial, what needs attention) | `#F2A93B` amber | `#F2A93B` |
  | Surface (screen background) | `#F3F1EC` | `#0B1113` |

  Amber is the colour of an engine warning light; it is used sparingly.
- **R3. Contrast.** Every pair of text and background colours of both
  themes meets WCAG AA (4.5:1 for text, 3:1 for large text and icons),
  checked by a test.
- **R4. Type.** Archivo (SIL Open Font License), bundled with the app: no
  download, the same on every phone.
- **R5. Shapes.** Cards and dialogs have a 26 dp radius; buttons are pills
  (fully round ends); every touch target is at least 48 × 48 dp.
- **R6. Themes.** Light and dark, following the system unless the person
  chooses one (spec 0008).
- **R7. The mark.** A gauge seen from the front, like an odometer's dial:
  an amber arc of about 270°, open at the bottom, with tick marks, and an
  amber needle from the centre, on a deep petrol rounded square. Flat
  shapes, no gradient, no text. It is drawn in code (a `CustomPainter` in
  `app/lib/src/brand/`), and every image of R9 comes from that drawing.
- **R8. Plate badge.** A car's plate is shown as a small plate: white,
  black letters, rounded corners, in both themes. A French plate
  (`AB-123-CD`) has a blue band on the left with a white "F". An Other
  plate shows the same badge without the band. A screen reader reads
  "Plate AB-123-CD".
- **R9. Images.** The Screenshots check (spec 0001, R10) renders, from the
  drawing of R7:
  - the Android adaptive icon: foreground (the dial, inside the central
    66 dp circle of 108 dp, so no launcher mask cuts it) on a petrol
    background, and a monochrome layer for themed icons (Android 13+);
  - legacy PNG icons for every density (mdpi to xxxhdpi);
  - the launch screen mark, on the surface colour of the system theme;
  - `docs/brand/`: the mark, and the wordmark (mark and "Revizo" in
    Archivo) for light and dark backgrounds;
  - the 512 × 512 icon of the fastlane metadata.
- **R10. In the app.** The mark is shown above "Revizo" on the quick start
  (spec 0004) and in About (spec 0008), as a picture labelled "Revizo"
  for screen readers, never a button.
- **R11. Catalogue icons.** Each catalogue item has one icon, used
  wherever the item appears (chips, history, parts), always next to its
  name, never alone. Proposed Material icons:

  | Item (stored name) | Icon | English | French |
  | --- | --- | --- | --- |
  | `oil_change` | `oil_barrel` | Oil change | Vidange |
  | `oil_filter` | `filter_alt` | Oil filter | Filtre à huile |
  | `air_filter` | `air` | Air filter | Filtre à air |
  | `cabin_filter` | `airline_seat_recline_normal` | Cabin filter | Filtre d’habitacle |
  | `fuel_filter` | `local_gas_station` | Fuel filter | Filtre à carburant |
  | `brake_pads` | `stop_circle` | Brake pads | Plaquettes de frein |
  | `brake_discs` | `album` | Brake discs | Disques de frein |
  | `tyres` | `tire_repair` | Tyres | Pneus |
  | `shock_absorbers` | `compress` | Shock absorbers | Amortisseurs |
  | `timing_belt` | `loop` | Timing belt | Courroie de distribution |
  | `battery` | `battery_charging_full` | Battery | Batterie |
  | `spark_plugs` | `bolt` | Spark plugs | Bougies |
  | `air_conditioning` | `ac_unit` | Air conditioning | Climatisation |
  | `coolant` | `thermostat` | Coolant | Liquide de refroidissement |
  | `wipers` | `water_drop` | Wipers | Essuie-glaces |
  | `bulbs` | `lightbulb` | Bulbs | Ampoules |
  | `clutch` | `adjust` | Clutch | Embrayage |
  | `roadworthiness_test` | `fact_check` | Roadworthiness test | Contrôle technique |
  | `other` | `build` | Other | Autre |

  The implementation may pick a closer Material icon for an item; the
  screenshots show the choice.
- **R12. Drawn icons** (amendment of 2026-12-22, #21). The 15 operations
  (spec 0023) and the roadworthiness test have icons drawn for Revizo, in
  place of their Material icons, everywhere those showed. The sources are
  the 16 SVG files of [docs/design/icons](../design/icons/README.md): 2 px
  stroke on a 24 px grid, no fill, one colour, the one the Material icon
  had in that place. They scale with the size asked for and add no
  dependency. A part shows its operation's icon, as today, so the drawn
  one. Jobs have no icon of their own (spec 0023): none is drawn.

### Examples

- A Pixel with a round mask: a petrol disc, the amber dial and needle in
  the middle, nothing cut. With themed icons on and a green wallpaper, the
  dial takes the system's green tones.
- The garage lists the Clio with the badge `[F| AB-123-CD]` and a Dutch
  car with `[52-XKL-7]`, no band.
- An entry "Oil change, Oil filter" shows the barrel and filter icons
  before the two names.

## Data

None. The catalogue's stored names are in `revizo_core` (ADR 0003); icons
and names are in the app.

## Screens and text

| Key | English | French |
| --- | --- | --- |
| `appLogoLabel` | Revizo | Revizo |
| `plateLabel` | Plate {plate} | Plaque {plate} |
| `catalogueOilChange` … `catalogueOther` | the names of R11 | the names of R11 |

## Edge cases

- Launchers without adaptive icons: the legacy PNGs, from the same drawing.
- Android 8 to 12: no themed icon, the monochrome layer is ignored.
- Dark mode: the launcher icon does not change; the launch screen follows
  the system theme.
- A long Other plate (15 characters): the badge grows; in a list it may
  cut the end with an ellipsis, never the start.
- An item read from a newer backup with an unknown name shows as "Other"
  (ADR 0003).
- Large text (200 %): the badge's letters grow with the text.

## Acceptance criteria

- [ ] **AC1.** The themes use the colours of R2 and Archivo; a test checks
  every text and background pair against WCAG AA in both themes (R3).
- [ ] **AC2.** Cards have a 26 dp radius, buttons are pills, touch targets
  are at least 48 dp (R5).
- [ ] **AC3.** The icon shows the mark of R7 under round, squircle and
  square masks, nothing cut; the monochrome layer works on Android 13+.
- [ ] **AC4.** Every image of R9 is rendered by the Screenshots check and
  committed; the check fails when one no longer matches the drawing.
- [ ] **AC5.** French plates show the blue "F" band, others none; a screen
  reader reads "Plate …" (R8).
- [ ] **AC6.** Every catalogue item has an icon and its English and French
  names (R11); a test fails when an item has none.
- [x] **AC8.** Every operation and the roadworthiness test show their drawn
  icon wherever they had a Material one, in light and dark; a test fails
  when an operation has no drawing (R12).
- [ ] **AC7.** No new dependency for the icon or the launch screen.

## Open questions

None.

## Decisions

- 2026-12-17: the name, colours, typeface and mark of R1, R2, R4 and R7.
  The gauge says "car" and "mileage" without drawing a car, and cannot be
  taken for a fuel or parking app.
- 2026-12-17: Material icons for the catalogue in v0.1.0 (R11); drawn
  icons later (#21).
- 2026-12-17: the plate badge shows only the "F" band of French plates,
  without the regional band on the right, which Revizo does not know.
- 2026-12-18: implemented in #27. The catalogue icons are Material icons chosen in `catalogue_visuals.dart`, close to but not always those listed here.
- 2026-12-22 (maintainer, #21): R12. The style and 12 drawings approved
  as first shown; Cooling, Ignition and Wipers redrawn, the roadworthiness
  test added, all approved in version 2 of the board. No icons for the
  jobs. Drawn in code from the paths of the SVG files
  (`app/lib/src/catalogue/drawn_icons.dart`); a test checks that both are
  the same.

## Implementation notes

- Port of Envelo spec 0005: one painter, a test in `app/test_screenshots/`
  that writes the Android resources and the brand images, Android
  resources written by hand (`mipmap-anydpi-v26/ic_launcher.xml`,
  `launch_background.xml` and `values-night`), no
  `flutter_launcher_icons`.
- Colours and radii live in `app/lib/src/theme/`; the contrast test in
  `app/test/theme/`.
