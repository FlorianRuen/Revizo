# 0014. When the next roadworthiness test is due

- Status: Implemented; extended by [0016](0016-roadworthiness-tests.md) (the result of a test, the re-inspection's date); R6, R7 and the non-goal on collection cars replaced by [0020](0020-roadworthiness-rule.md) (the rule per car)
- Roadmap: v0.3.0, "Roadworthiness test due date"
- ADRs: [0002](../adr/0002-units-money-dates-mileage.md) (dates), [0003](../adr/0003-data-model.md) (computed, not stored)
- Specs: [0005](0005-vehicles.md) (first registration), [0006](0006-maintenance.md) (the "Roadworthiness test" operation), [0012](0012-car-screen.md) (the car's page)
- Date: 2026-12-18

## Problem

In France a car must pass a roadworthiness test (contrôle technique)
before a date set by law. Nobody sends a reminder: the date is on a sticker
and on the registration certificate, and people forget it. Revizo already
knows the car's first registration and the tests logged, so it can say when
the next one is due. This is a first step towards reminders (#13).

## Goals

- Show on a car's page the last day to have its next test done, from the
  law and what is logged.
- Say it plainly when it is close or late.
- Say what is missing when the date cannot be computed.

## Non-goals

- Notifications and reminders: #13, later.
- Other countries' rules, motorbikes (their own rule), vans' pollution
  check between tests, cars used as taxis or VTC (1 year).
- Collection cars (5 years): Revizo does not know whether the registration
  certificate says "collection". See Decisions, Q5.
- The result of a test (passed, failed): not stored. R3 tells a
  re-inspection from its date.

## The law

Checked on 2026-12-18.

- **First test**: "Le 1er contrôle technique doit être réalisé au cours des
  6 mois avant le 4e anniversaire de la 1re mise en circulation du
  véhicule." Example of the page: put on the road on 1 October 2022, tested
  between 1 April 2026 and 30 September 2026.
- **Then every 2 years**: a passed test "est valable 2 ans pour un véhicule
  de catégorie M1". Example: tested on 14 May 2025, valid until
  13 May 2027; the next test is due by 13 May 2027.
- **Failed test**: a re-inspection (contre-visite) "doit être réalisée dans
  le délai de 2 mois". A passed re-inspection "a une validité de 2 ans à
  compter de la date du contrôle technique périodique" that failed.
  Example: failed on 5 June 2026, re-inspected on 4 July 2026, valid until
  4 June 2028.
- **Collection cars**: tested every 5 years when the registration
  certificate says "collection"; put on the road before 1960, exempt. A car
  over 30 years old that is not registered as a collection car is tested
  every 2 years.
- **New since 2026**: the test also checks serious recalls (Takata airbags,
  "stop drive"), Décret n° 2025-1180 of 8 December 2025. It changes what is
  checked, not when. A 3-year period for cars driven less than
  10,000 km in 2 years was only proposed (bill n° 311, 16th legislature),
  never adopted.

Sources:

- Code de la route,
  [article R323-22](https://www.legifrance.gouv.fr/codes/article_lc/LEGIARTI000034075663)
  (Légifrance): the 4 years, then 2 years. Légifrance refuses automated
  reads, so the article was read through the pages below, which cite it,
  and through its copy by
  [OPPBTP](https://content.preventionbtp.fr/pdf/droit_de_la_prevention/article-r323-22-du-code-de-la-route-controle-technique-des-vehicules-legers.pdf).
- service-public.gouv.fr,
  [F33354](https://www.service-public.gouv.fr/particuliers/vosdroits/F33354)
  (passenger cars, checked on 1 January 2026; quotes and examples above),
  [F328](https://www.service-public.gouv.fr/particuliers/vosdroits/F328)
  (collection cars, 1 January 2026),
  [F2880](https://www.service-public.gouv.fr/particuliers/vosdroits/F2880)
  (exemptions, 23 January 2026).

## Behaviour

- **R1.** With no test logged, the first test is due by the day before the
  4th anniversary of the first registration. Registered on 1 Oct 2022: by
  30 Sep 2026. Registered on 29 Feb 2024: by 28 Feb 2028.
- **R2.** With tests logged, the next one is due by the day before the
  2nd anniversary of the last test that counts (R3). Tested on 14 May 2025:
  by 13 May 2027. A test is an entry with the "Roadworthiness test"
  operation. A logged test counts even without a first registration date.
- **R3.** A test dated within the 2 months after a counted one (until the
  day before the 2-month mark) is its re-inspection: it does not move the
  date. Tests on 14 May 2026 and 13 July 2026: the second is a
  re-inspection. On 14 May 2026 and 14 July 2026: both count.
- **R4.** The date is "soon" from 2 months before it, the day itself
  included, and "late" from the day after it. Due by 13 May 2027: soon from
  13 Mar 2027, late from 14 May 2027.
- **R5.** When it cannot be computed:
  - no test and no first registration: a hint in Details, "Add the first
    registration date to know when the roadworthiness test is due", which
    opens the car's editor;
  - no test and the first test's date has passed: "Log your last
    roadworthiness test to know when the next one is due", in the summary.
- **R6.** Nothing shows for a car whose plate is not in the French format:
  the French rule may not apply.
- **R7.** Nothing shows for a car put on the road before 1960: exempt when
  registered as a collection car, the usual case at that age.

### Examples

| First registration | Tests logged | Today | Shown |
| --- | --- | --- | --- |
| 1 Oct 2022 | none | 15 Jan 2026 | First roadworthiness test by 30 Sep 2026 |
| 2 Mar 2019 | 20 Apr 2023, 14 May 2025 | 18 Dec 2026 | Next roadworthiness test by 13 May 2027 |
| none | 5 Jun 2026, 4 Jul 2026 | 18 Dec 2026 | Next roadworthiness test by 4 Jun 2028 |
| 2 Mar 2019 | 14 May 2025 | 20 Apr 2027 | the same, in amber |
| 2 Mar 2019 | 14 May 2025 | 20 May 2027 | Roadworthiness test overdue: due by 13 May 2027, in red |
| 2 Mar 2020 | none | 18 Dec 2026 | Log your last roadworthiness test… |
| none | none | any | the hint in Details |

## Data

Nothing stored. The date is computed from the car's first registration,
its plate format and its entries (ADR 0003), by `RoadworthinessDue.of` in
`revizo_core`, with today's date passed in.

## Screens and text

The car's page (spec 0012):

- **Summary**: under the mileage, a line with a checklist icon (key
  `roadworthiness`). Normal colour, amber (`tertiary`) when soon, red
  (`error`) when late.
- **Details**: the hint of R5, with the chevron of a link (key
  `roadworthinessHint`), opens the car's editor. The Details card shows
  for it even when it has nothing else.

| Key | English | French |
| --- | --- | --- |
| `roadworthinessFirst` | First roadworthiness test by {date} | Premier contrôle technique au plus tard le {date} |
| `roadworthinessNext` | Next roadworthiness test by {date} | Prochain contrôle technique au plus tard le {date} |
| `roadworthinessLate` | Roadworthiness test overdue: due by {date} | Contrôle technique en retard : à faire au plus tard le {date} |
| `roadworthinessLogLast` | Log your last roadworthiness test to know when the next one is due | Ajoutez votre dernier contrôle technique pour connaître la date du prochain |
| `roadworthinessHint` | Add the first registration date to know when the roadworthiness test is due | Ajoutez la date de première immatriculation pour connaître l'échéance du contrôle technique |

## Edge cases

- A test logged in the future (a mistake, or a booking): it counts like
  any other.
- Two tests on the same day: the same date, counted once.
- A first registration in the future: the date is 4 years after it.
- 29 February: the anniversary of a date that does not exist falls on
  28 February (dates are clamped), and the date is the day before.
- A car registered before 2009 keeps its old plate (`123 ABC 75`), which
  Revizo files as "other": nothing shows (R6). See Decisions, Q4.
- A restored backup: nothing to restore, it is computed.

## Acceptance criteria

- [x] **AC1.** R1 to R4 and R7 with the dates above, in `revizo_core`
  tests.
- [x] **AC2.** The summary shows the date, in amber when soon and in red
  when late.
- [x] **AC3.** Without dates, the hint shows in Details and opens the
  editor; over 4 years with no test, the summary asks for the last test.
- [x] **AC4.** Nothing shows for a foreign plate.

## Open questions

None.

## Decisions

The maintainer was away; the agent decided with the recommendations of
#54 (2026-12-18, agent). The maintainer reviews them; a change goes in
a new issue.

- **Q1. Where it shows.** A line in the summary, amber within 2 months,
  red when late.
- **Q2. No date and no test.** A hint in Details that opens the editor.
- **Q3. Over 4 years with no test.** "Log your last roadworthiness test…",
  not a date counted from the registration: that date would almost always
  be wrong (the car was tested since).
- **Q4. Foreign plates.** Shown only for French-format plates: it needs
  nothing stored. The cost: cars that kept a pre-2009 plate show nothing.
  A per-car switch would cover them; it needs a stored field, so it is
  left to the maintainer (#59).
- **Q5. Collection cars.** No switch in this version (the same stored
  field as Q4, #59). Cars from before 1960 show nothing (R7).
- **Re-inspections** (agent): told apart by their date (R3), since the
  result of a test is not stored.

## Implementation notes

- `packages/revizo_core/lib/src/roadworthiness.dart`: `RoadworthinessDue`.
- The car's page reads today from `clockProvider`, which the screenshots
  fix to their demo date, and computes the date once for the summary and
  Details.
