# 0003. Vehicles, maintenance entries and part references in a local SQLite database

- Status: Accepted (agent's decision, to review after testing)
- Date: 2026-12-17

## Context

Revizo stores, on the phone only: the cars, the maintenance done on each
one, and the part references that fit each one. The same model and year
can take different references (a change of supplier in 03/2019, a
different engine), so references belong to a car, not to a model. Nothing
is synced in v0.1.0; a backup file moves the data between phones
([ADR 0007](0007-json-backups.md)).

## Options

1. **SQLite with drift**, as Envelo: typed queries, reactive streams,
   generated and tested migrations.
2. **A JSON file rewritten on each change.** Simple, but no migrations,
   no queries, and a crash in the middle of a write loses everything.

## Decision

- **SQLite with drift**, one database file in the app's private storage.
- Tables:
  - `vehicles`: plate and its format (French or other), nickname, make,
    model, version (engine), fuel, first registration date, VIN, current
    mileage, creation time.
  - `maintenance_entries`: vehicle, date, mileage, free text, cost (cents,
    optional), who did it (a garage, with its name, or "myself"), notes.
  - `maintenance_operations`: the operations of an entry, from the
    catalogue (oil change, brake pads…), in the order chosen.
  - `part_references`: vehicle, part type from the catalogue, brand,
    reference, notes, and optionally the maintenance entry where it was
    fitted.
- **IDs are UUIDs** (v7), never auto-increments, so a restored backup keeps
  every link.
- **The catalogue of operations and part types is code**, in
  `revizo_core`, stored by stable names (`oil_change`, `brake_pads`). A
  name is never renamed or reused; an unknown name read from a newer
  backup is kept as "other".
- **The car's mileage is stored**: the person types it, and it is raised
  automatically when a maintenance entry has a higher mileage. It is never
  lowered automatically (editing or deleting an entry does not change it).
- **Derived values are computed, never stored**: the order of the history,
  the last time an operation was done, totals.
- Deleting a car deletes its entries and references; deleting an entry
  keeps the references that were fitted then, without the link.

## Consequences

- Schema changes need a migration and a new schema version, tested by
  drift's generated tests (CONTRIBUTING.md).
- Adding an operation to the catalogue is a code change, with its icon and
  its names in both languages, and no migration.
