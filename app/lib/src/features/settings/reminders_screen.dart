import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo_core/revizo_core.dart';

import '../../../l10n/app_localizations.dart';
import '../../data/providers.dart';
import '../../notifications/local_notifications.dart';
import '../../notifications/reminder_settings.dart';
import '../../theme/tokens.dart';
import '../../widgets/common.dart';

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
    final vehicles = ref.watch(garageProvider).value?.vehicles ?? const [];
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
            SectionLabel(l10n.remindersWhen),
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
            if (vehicles.isNotEmpty) ...[
              SectionLabel(l10n.remindersCars),
              GroupCard(
                children: [
                  for (final vehicle in vehicles)
                    SwitchListTile(
                      key: Key('reminderCar-${vehicle.id}'),
                      secondary: const Icon(Icons.directions_car_outlined),
                      title: Text(vehicle.displayName),
                      value: !settings.mutedVehicles.contains(vehicle.id),
                      onChanged: (on) =>
                          controller.setVehicle(vehicle.id, on: on),
                    ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }
}
