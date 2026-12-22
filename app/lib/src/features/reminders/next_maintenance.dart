import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo_core/revizo_core.dart';

import '../../../l10n/app_localizations.dart';
import '../../catalogue/catalogue_visuals.dart';
import '../../catalogue/drawn_icons.dart';
import '../../notifications/reminder_scheduler.dart';
import '../../widgets/common.dart';
import '../maintenance/entry_tile.dart';
import 'reminder_form.dart';

/// The colour of a due reminder's line (spec 0017, R4).
Color? dueColor(ThemeData theme, DueState state) => switch (state) {
  DueState.ok => null,
  DueState.soon => theme.colorScheme.tertiary,
  DueState.late => theme.colorScheme.error,
};

/// The Next maintenance card of a car's page: the reminders asked for
/// (spec 0018, R4).
class NextMaintenance extends ConsumerWidget {
  const NextMaintenance({
    super.key,
    required this.vehicle,
    required this.entries,
    this.tests = const [],
    required this.today,
  });

  final Vehicle vehicle;
  final List<MaintenanceEntry> entries;

  /// Mileage readings too (spec 0019, R4).
  final List<RoadworthinessTest> tests;
  final CalendarDate today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final dues = MaintenanceDue.of(vehicle, entries, today, tests: tests);
    return GroupCard(
      children: [
        if (dues.isEmpty)
          ListTile(
            key: const Key('nextMaintenanceEmpty'),
            leading: const Icon(Icons.event_note_outlined),
            title: Text(l10n.nextMaintenanceEmpty),
          ),
        for (final due in dues)
          ListTile(
            key: Key('due-${due.id}'),
            leading: switch (due.operation) {
              final operation? => CatalogueIcon(operation),
              null => const OperationIcon(Operation.other),
            },
            title: Text(dueTitle(due, l10n)),
            subtitle: Text(
              dueText(l10n, locale, due),
              style: TextStyle(color: dueColor(theme, due.state)),
            ),
            trailing: const Icon(Icons.tune),
            onTap: () => editReminder(context, ref, due),
          ),
      ],
    );
  }
}
