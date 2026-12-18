# 0010. A car's page links to HistoVec and L'argus in the browser, with no plate

- Status: Accepted (approved by the maintainer on 2026-12-18, #50)
- Date: 2026-12-18

## Context

People want more about their car than what they type in: its history, the
roadworthiness tests, its engines, its value. #12 and #49 looked for
sources:

- The registration file (SIV) can be queried only with a paid licence from
  the Ministry of the Interior, and Revizo has no server to hold a key.
- HistoVec (Ministry of the Interior) has no API. The owner gets a report
  with the plate, the holder's name and the registration certificate's
  number.
- L'argus has no public API. Its terms forbid reusing its data and any
  automated collection, without a written agreement. Its plate lookup
  does not take the plate in the address, and does not work for cars over
  15 years old (tested by the maintainer).

ADR 0006 already lets **Buy** open a shop's page in the browser. Revizo
makes no call there and keeps no data.

## Options

1. **Links opened in the browser**, like Buy: HistoVec's home page, and
   the L'argus pages of the car's make and model. The person reads them.
2. **Fetch the data from the app**: impossible without a licence (SIV,
   L'argus), and against the terms (L'argus).
3. **Nothing**: the person searches the sites themselves.

## Decision

- **Option 1.** A car's page offers links to:
  - HistoVec's home page;
  - L'argus' technical sheet for the car's make and model;
  - L'argus' price guide (Cote Argus) for the car's make and model.
- They open as ADR 0006 says: `url_launcher`, in the browser
  (`LaunchMode.externalApplication`), never in a WebView.
- **Nothing about the person goes in the address**: never the plate, the
  VIN, the mileage or the nickname. The L'argus links carry only the make
  and model, which are not personal. HistoVec's link is its bare home
  page.
- **No affiliation, no tracking**: no `utm_`, no partner id.
- **Revizo never reads these sites**: no request, no scraping, no reuse
  of their data, not even to check the links. A broken link is reported
  by people and fixed in a release.
- The addresses live in `revizo_core`, with the shops. A new site of the
  same kind needs a spec, not a new ADR, if it follows these rules.

## Consequences

- Opening the links makes no network call from Revizo; the privacy rule
  of AGENTS.md is unchanged.
- An L'argus address can break when the site changes, or when its spelling
  of a make or model differs from Revizo's list. A table of exceptions in
  `revizo_core` corrects such names.
- Nothing is filled in automatically: the person types what they read.
  Filling in fields from these sites would need a licence and a new ADR.
