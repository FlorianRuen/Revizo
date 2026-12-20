import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo_core/revizo_core.dart';

import '../../../l10n/app_localizations.dart';
import '../../catalogue/catalogue_visuals.dart';
import '../../data/providers.dart';
import '../../formatting/formats.dart';
import '../../notifications/local_notifications.dart';
import '../../notifications/reminder_scheduler.dart';
import '../../notifications/reminder_settings.dart';
import '../../theme/tokens.dart';
import '../../widgets/common.dart';
import '../maintenance/entry_tile.dart';
import '../reminders/next_maintenance.dart';
import '../reminders/reminder_form.dart';

/// The label of a reminder delay (spec 0017, R8).
String reminderDelayLabel(AppLocalizations l10n, ReminderDelay delay) =>
    switch (delay) {
      ReminderDelay.sixMonths => l10n.reminderDelay6m,
      ReminderDelay.threeMonths => l10n.reminderDelay3m,
      ReminderDelay.twoMonths => l10n.reminderDelay2m,
      ReminderDelay.oneMonth => l10n.reminderDelay1m,
      ReminderDelay.twoWeeks => l10n.reminderDelay2w,
      ReminderDelay.oneWeek => l10n.reminderDelay1w,
      ReminderDelay.threeDays => l10n.reminderDelay3d,
      ReminderDelay.oneDay => l10n.reminderDelay1d,
      ReminderDelay.sameDay => l10n.reminderDelay0d,
    };

/// Reminders (spec 0017, R7 to R9).
class RemindersScreen extends ConsumerWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final settings = ref.watch(reminderSettingsProvider);
    final controller = ref.read(reminderSettingsProvider.notifier);
    final blocked = ref.watch(notificationsBlockedProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.remindersTitle)),
      body: ListView(
        padding: withBottomInset(
          context,
          const EdgeInsets.only(bottom: Space.xxl),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Space.screen,
              0,
              Space.screen,
              Space.m,
            ),
            child: Text(
              l10n.remindersExplain,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          GroupCard(
            children: [
              SwitchListTile(
                key: const Key('remindersSwitch'),
                secondary: const Icon(Icons.notifications_outlined),
                title: Text(l10n.remindersNotifications),
                value: settings.enabled,
                onChanged: (on) =>
                    on ? controller.turnOn() : controller.turnOff(),
              ),
              if (blocked && !settings.enabled) ...[
                ListTile(
                  key: const Key('remindersBlocked'),
                  leading: Icon(Icons.block, color: theme.colorScheme.error),
                  title: Text(l10n.remindersBlocked),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Space.l,
                    0,
                    Space.l,
                    Space.m,
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: OutlinedButton(
                      key: const Key('remindersOpenSettings'),
                      onPressed: () =>
                          ref.read(localNotificationsProvider).openSettings(),
                      child: Text(l10n.remindersOpenSettings),
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (settings.enabled) ...[
            // Spec 0018, R8.
            SectionLabel(l10n.remindersTestWhen),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.screen),
              child: Wrap(
                spacing: Space.s,
                runSpacing: Space.s,
                children: [
                  for (final delay in ReminderDelay.values)
                    FilterChip(
                      key: Key('delay-${delay.key}'),
                      label: Text(reminderDelayLabel(l10n, delay)),
                      selected: settings.delays.contains(delay),
                      onSelected: (on) => controller.setDelay(delay, on: on),
                    ),
                ],
              ),
            ),
          ],
          // Spec 0018, R9.
          SectionLabel(l10n.remindersSet),
          const _RemindersSet(),
        ],
      ),
    );
  }
}

/// The reminders set, for every car (spec 0018, R9): the roadworthiness
/// tests turned on, then the maintenance reminders.
class _RemindersSet extends ConsumerWidget {
  const _RemindersSet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final garage = ref.watch(garageProvider).value;
    final today = ref.watch(clockProvider)();
    if (garage == null) return const SizedBox.shrink();
    final tests = [
      for (final vehicle in garage.vehicles)
        // Spec 0020, R6: not scheduled on Don't show.
        if (vehicle.remindRoadworthiness &&
            vehicle.roadworthinessRuleInForce != RoadworthinessRule.none)
          vehicle,
    ];
    final dues = [
      for (final vehicle in garage.vehicles)
        for (final due in MaintenanceDue.of(
          vehicle,
          garage.timelineOf(vehicle.id),
          today,
          tests: garage.testsOf(vehicle.id),
        ))
          (vehicle, due),
    ];
    if (tests.isEmpty && dues.isEmpty) {
      return GroupCard(
        children: [
          ListTile(
            key: const Key('remindersNone'),
            leading: const Icon(Icons.notifications_none),
            title: Text(l10n.remindersNone),
          ),
        ],
      );
    }
    return GroupCard(
      children: [
        for (final vehicle in tests)
          SwitchListTile(
            key: Key('reminderTest-${vehicle.id}'),
            secondary: Icon(CatalogueItem.roadworthinessTest.icon),
            title: Text(
              l10n.notificationTitle(
                vehicle.displayName,
                CatalogueItem.roadworthinessTest.label(l10n),
              ),
            ),
            subtitle: switch (RoadworthinessDue.of(
              vehicle,
              garage.testsOf(vehicle.id),
              today,
            )) {
              final RoadworthinessDate due => Text(
                l10n.dueByDate(formatDateIn(locale, due.date)),
              ),
              _ => null,
            },
            value: true,
            onChanged: (_) => ref
                .read(repositoryProvider)
                .saveVehicle(vehicle.copyWith(remindRoadworthiness: false)),
          ),
        for (final (vehicle, due) in dues)
          ListTile(
            key: Key('reminder-${due.entry.id}'),
            leading: due.operations.isEmpty
                ? const Icon(Icons.build_outlined)
                : CatalogueIcon(due.operations.first),
            title: Text(
              l10n.notificationTitle(
                vehicle.displayName,
                entrySummary(due.entry, l10n),
              ),
            ),
            subtitle: Text(
              dueText(l10n, locale, due),
              style: TextStyle(color: dueColor(theme, due.state)),
            ),
            trailing: const Icon(Icons.tune),
            onTap: () => editReminder(context, ref, due.entry),
          ),
      ],
    );
  }
}
