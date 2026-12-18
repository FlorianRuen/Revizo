import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo_core/revizo_core.dart';

import '../../../l10n/app_localizations.dart';
import '../../catalogue/catalogue_visuals.dart';
import '../../formatting/formats.dart';
import '../../routing/router.dart';
import '../../theme/tokens.dart';

/// What an entry says it did: its operations' names, then its text.
String entrySummary(MaintenanceEntry entry, AppLocalizations l10n) {
  final names = [for (final item in entry.operations) item.label(l10n)];
  final text = entry.description.trim();
  return [
    if (names.isNotEmpty) names.join(', '),
    if (text.isNotEmpty) text,
  ].join(' · ');
}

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
        ? const [CatalogueItem.other]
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
