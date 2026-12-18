# 0002. Costs in cents, dates without time, mileage in whole kilometres

- Status: Accepted (agent's decision, to review after testing)
- Date: 2026-12-17

## Context

A maintenance entry has a date, a mileage and, sometimes, a cost. Each is
easy to get subtly wrong: floating-point euros that do not add up, a
`DateTime` at midnight that moves to the day before in another time zone,
a mileage typed as "84 200" or "84.200".

## Decision

- **Costs are `Money`**: an integer number of cents and a currency (EUR in
  v0.1.0). Never `double`. Typed amounts are read by `Money.tryParse`
  (`89`, `89,90`, `1 234,50`).
- **Dates are `CalendarDate`**: a day, without time or time zone.
  Maintenance dates and first registrations are days.
- **Mileage is an `int` of kilometres**, from 0 to 2,000,000. Typed values
  accept spaces, dots and narrow spaces as thousands separators
  (`84 200`, `84.200`), never decimals. Miles are out of scope for v0.1.0
  (an issue).

## Consequences

- Totals of costs are exact.
- A date stored on one phone reads as the same day on any other.
- Countries using miles need a later change (a unit per car).
