# 0007. Backups are one JSON file, and restoring replaces everything

- Status: Accepted (agent's decision, to review after testing)
- Date: 2026-12-17

## Context

Everything is on one phone. Changing phones, or a factory reset, would lose
the history of every car. There is no account and no sync.

## Decision

- **Back up** writes one JSON file chosen by the person (the system's file
  picker): `revizo-backup-YYYY-MM-DD.json`.
- The file is readable: `{"format": "revizo-backup", "version": 1,
  "exportedAt": "2026-12-17", "vehicles": [...], "maintenance": [...],
  "parts": [...]}`, with dates as `YYYY-MM-DD`, costs in cents, operations
  and part types by their stable names (ADR 0003).
- **Restore** reads such a file, checks it completely, then **replaces**
  all the data in one transaction, after a confirmation. A file that cannot
  be read changes nothing and says why.
- A file of a newer `version` is refused with a message asking to update
  Revizo. Older versions are read by the code of their version.
- Device settings (theme, language, shop, update checks) are not in the
  backup.

## Consequences

- The file holds plates and VINs in clear text: the screen says so.
- Merging two phones' data is not possible in v0.1.0 (restoring replaces).
