import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo_core/revizo_core.dart';

import '../../../l10n/app_localizations.dart';
import '../../catalogue/catalogue_visuals.dart';
import '../../formatting/formats.dart';
import '../../routing/router.dart';
import '../../theme/tokens.dart';

/// What an entry says it did: its operations, each with its jobs, then
/// the text of a maintenance logged before v0.6.0 (spec 0023, R11).
String entrySummary(MaintenanceEntry entry, AppLocalizations l10n) {
  final text = entry.description.trim();
  return [
    for (final done in entry.done) operationDoneText(done, l10n),
    if (text.isNotEmpty) text,
  ].join(' · ');
}

/// What a reminder is about: "Brakes: Brake fluid" for a job's (spec
/// 0023, R9), the maintenance for one logged before v0.6.0.
String dueTitle(MaintenanceDue due, AppLocalizations l10n) => switch (due.job) {
  final job? when job.operation == Operation.other => job.label(l10n),
  final job? => l10n.operationJobs(job.operation.label(l10n), job.label(l10n)),
  null => entrySummary(due.entry, l10n),
};

/// Who did an entry: "At Garage du Centre", "At a garage", "Done myself".
String entryPerformer(MaintenanceEntry entry, AppLocalizations l10n) =>
    switch (entry.performer) {
      Performer.myself => l10n.doneMyself,
      Performer.garage when entry.garageName.trim().isNotEmpty => l10n.atGarage(
        entry.garageName.trim(),
      ),
      Performer.garage => l10n.atAGarage,
    };

/// A maintenance entry in a car's history (spec 0006).
class EntryTile extends StatelessWidget {
  const EntryTile({super.key, required this.entry});

  final MaintenanceEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final icons = entry.operations.isEmpty
        ? const [Operation.other]
        : entry.operations;
    return InkWell(
      onTap: () => context.push(Routes.entry(entry.id)),
      child: Padding(
        padding: const EdgeInsets.all(Space.l),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CatalogueIcon(icons.first),
            const SizedBox(width: Space.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entrySummary(entry, l10n),
                    style: theme.textTheme.titleSmall,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: Space.xs),
                  Text(
                    '${formatDate(context, entry.date)} · '
                    '${formatMileage(context, entry.mileage)}',
                    style: muted,
                  ),
                  Text(entryPerformer(entry, l10n), style: muted),
                  if (icons.length > 1) ...[
                    const SizedBox(height: Space.s),
                    Wrap(
                      spacing: Space.xs,
                      runSpacing: Space.xs,
                      children: [
                        for (final item in icons.skip(1))
                          CatalogueIcon(item, size: 28),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            if (entry.cost != null) ...[
              const SizedBox(width: Space.s),
              Text(
                formatMoney(context, entry.cost!),
                style: theme.textTheme.titleSmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
