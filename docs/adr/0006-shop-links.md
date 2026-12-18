# 0006. "Buy" opens a shop's search in the browser, with url_launcher, no affiliation

- Status: Accepted (agent's decision, to review after testing); its list of shops is superseded by [0009](0009-shop-list.md)
- Date: 2026-12-17

## Context

A part reference is useful when buying the part. People in France buy
online from shops such as Oscaro, Autodoc or Mister Auto. Revizo must not
earn money from it, track it, or call those shops itself.

## Options

1. **Open the shop's search page in the browser**, with the reference in
   the address. Revizo sends nothing; the browser does, when the person
   asks.
2. **Query the shops from the app** (prices, availability): needs APIs
   that do not exist publicly, and network calls from Revizo.
3. **Only copy the reference**: works everywhere, but one more step.

## Decision

- **Option 1, with option 3 beside it.** A reference has a **Buy** button
  that opens the search of the preferred shop; a menu next to it lists the
  other shops and **Copy the reference**.
- Links open with **`url_launcher`** (BSD-3-Clause, maintained by the
  Flutter team), in `LaunchMode.externalApplication`: the browser, never a
  WebView inside Revizo, as Envelo's
  [ADR 0012](https://github.com/FlorianRuen/Envelo/blob/main/docs/adr/0012-opening-links.md).
- **No affiliation, no tracking**: the address is the shop's public search
  with the reference, and nothing else (no `utm_`, no partner id, nothing
  about the car).
- The shops of v0.1.0 and their search addresses, `{q}` being the
  reference, URL-encoded:

  | Shop | Search address |
  | --- | --- |
  | Oscaro (default) | `https://www.oscaro.com/search?q={q}` |
  | Autodoc | `https://www.auto-doc.fr/search?keyword={q}` |
  | Mister Auto | `https://www.mister-auto.com/nwsearch/?q={q}` |
  | Amazon | `https://www.amazon.fr/s?k={q}` |
  | eBay | `https://www.ebay.fr/sch/i.html?_nkw={q}` |

  **Not verified**: the shops refuse automated requests from the build
  machine (HTTP 403), so these addresses could not be opened there. The
  maintainer checks each one on a phone; a wrong one is a one-line fix in
  `revizo_core`.
- The preferred shop is a device setting (Oscaro by default).

## Consequences

- A shop that changes its search address breaks its link until a release
  fixes it; Copy the reference still works.
- `<queries>` in the Android manifest declares the `https` VIEW intent,
  needed by `canLaunchUrl` on Android 11 and later.
