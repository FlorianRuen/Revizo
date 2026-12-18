# 0009. Buy offers car-parts specialists only

- Status: Accepted (maintainer's decision, #26)
- Date: 2026-12-18
- Supersedes: the list of shops in [0006](0006-shop-links.md); the rest of 0006 stands

## Context

ADR 0006 listed five shops for **Buy**: Oscaro, Autodoc, Mister Auto,
Amazon and eBay. Their addresses could not be checked from the build
machine. Tested on a phone with v0.1.0 (2026-12-18), Oscaro and Autodoc
open a search for the reference, and Mister Auto answers 404: its search
address had changed. The maintainer wants only shops that specialise in
car parts. Amazon and eBay sell everything, and their results for a
reference are mostly noise.

## Options

1. **Keep the five shops** and fix Mister Auto.
2. **Car-parts specialists only**: Oscaro, Autodoc, Mister Auto,
   Piecesauto24 and Carter-Cash.

## Decision

Option 2. The shops and their search addresses, `{q}` being the
reference, URL-encoded, are now:

| Shop | Search address |
| --- | --- |
| Oscaro (default) | `https://www.oscaro.com/search?q={q}` |
| Autodoc | `https://www.auto-doc.fr/search?keyword={q}` |
| Mister Auto | `https://www.mister-auto.com/rechercher/?q={q}` |
| Piecesauto24 | `https://www.piecesauto24.com/rechercher?keyword={q}` |
| Carter-Cash | `https://www.carter-cash.com/recherche?query={q}` |

The maintainer checked each address in a phone's browser with a filter
reference (2026-12-18). Everything else in ADR 0006 is unchanged: the
browser opens the page, there is no affiliation and no tracking, and
**Copy the reference** sits beside Buy.

## Consequences

- A person whose preferred shop was Amazon or eBay goes back to Oscaro,
  the default. The setting stores a shop's key, and an unknown key
  already reads as the default.
- A shop that changes its address again breaks its link until a release
  fixes it; **Copy the reference** still works.
