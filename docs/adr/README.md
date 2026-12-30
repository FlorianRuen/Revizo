# Architecture Decision Records

Each file records one decision: the context, what was decided and what it
implies. When a decision changes, add a new record that supersedes the old
one instead of rewriting history.

The decisions of v0.1.0 were made by the agent that built it, overnight,
with the maintainer's advance agreement: they are **accepted, to review
after testing**. Each says so in its status.

| # | Decision | Status |
|---|---|---|
| [0001](0001-flutter-monorepo.md) | Flutter, Android first, pub workspace | Accepted |
| [0002](0002-units-money-dates-mileage.md) | Costs in cents, dates without time, mileage in whole kilometres | Accepted |
| [0003](0003-data-model.md) | Vehicles, maintenance entries and part references in a local SQLite database | Accepted |
| [0004](0004-distribution-and-updates.md) | GitHub Releases, and an in-app update check only once the person agreed | Accepted |
| [0005](0005-license.md) | GPL-3.0-only | Accepted |
| [0006](0006-shop-links.md) | "Buy" opens a shop's search in the browser, with url_launcher, no affiliation | Accepted, list of shops superseded by 0009 |
| [0007](0007-json-backups.md) | Backups are one JSON file, and restoring replaces everything | Accepted |
| [0008](0008-number-plates.md) | French plates validated and normalised, other plates free; no lookup by plate | Accepted |
| [0009](0009-shop-list.md) | Buy offers car-parts specialists only | Accepted |
| [0010](0010-car-lookup-links.md) | A car's page links to HistoVec and L'argus in the browser, with no plate | Accepted |
| [0011](0011-local-notifications.md) | Reminders are local notifications, with flutter_local_notifications, off until turned on | Accepted |
| [0012](0012-folder-chosen-by-the-person.md) | Automatic backups go to a folder the person chooses, with Android's folder picker | Accepted |
| [0013](0013-sync-through-the-folder.md) | Phones sync through the chosen folder: one file per phone, merged record by record | Accepted, to build later |

To add one, copy [TEMPLATE.md](TEMPLATE.md) and take the next number. What
a single feature does goes in a [spec](../specs/README.md) instead.
