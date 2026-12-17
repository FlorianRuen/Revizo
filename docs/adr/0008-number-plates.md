# 0008. French plates validated and normalised, other plates free; no lookup by plate

- Status: Accepted (agent's decision, to review after testing)
- Date: 2026-12-17

## Context

People know their car by its plate. In France, plates since 2009 follow
the SIV format `AA-123-AA`, typed in many ways (`aa123aa`, `AA 123 AA`).
Cars from elsewhere, or older French plates (`123 ABC 45`), have other
formats. Looking up a car's make and model from its plate would save
typing, but no free, open API offers it.

## Decision

- Each car has a **plate** and a **plate format**: **French (SIV)** or
  **Other**.
- **French**: the input is upper-cased, spaces and dashes are removed, and
  it must be two letters, three digits, two letters. Letters I, O and U are
  not used; `SS` is not used as the first or last pair, nor `WW` as the
  first pair (temporary plates); `000` is not used. It is stored and shown
  as `AA-123-AA`.
- **Other**: upper-cased, spaces collapsed, 1 to 15 letters, digits,
  spaces or dashes.
- Two cars cannot have the same normalised plate.
- **No lookup by plate** in v0.1.0: make, model, engine, fuel, first
  registration and VIN are typed by hand. A later lookup is an issue.
- The VIN is optional; when given it must be 17 characters, letters and
  digits without I, O and Q.

## Consequences

- A French plate is always written the same way, so it can be compared.
- Older French plates are entered as "Other".
