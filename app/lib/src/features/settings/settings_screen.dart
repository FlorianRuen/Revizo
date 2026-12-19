import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo_core/revizo_core.dart';

import '../../../l10n/app_localizations.dart';
import '../../notifications/reminder_settings.dart';
import '../../routing/router.dart';
import '../../settings/app_settings.dart';
import '../../theme/tokens.dart';
import '../../updates/updates.dart';
import '../../widgets/common.dart';
import 'reminders_screen.dart';

/// Settings (spec 0008).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  /// The languages Revizo is translated into, by code.
  static const languages = {'en': 'English', 'fr': 'Français'};

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(appSettingsProvider);
    final controller = ref.read(appSettingsProvider.notifier);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: withBottomInset(
          context,
          const EdgeInsets.only(bottom: Space.xxl),
        ),
        children: [
          SectionLabel(l10n.sectionApp),
          GroupCard(
            children: [
              Padding(
                padding: const EdgeInsets.all(Space.l),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.settingsTheme, style: theme.textTheme.titleSmall),
                    const SizedBox(height: Space.s),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<ThemeMode>(
                        segments: [
                          ButtonSegment(
                            value: ThemeMode.system,
                            label: Text(l10n.themeSystem),
                          ),
                          ButtonSegment(
                            value: ThemeMode.light,
                            label: Text(l10n.themeLight),
                          ),
                          ButtonSegment(
                            value: ThemeMode.dark,
                            label: Text(l10n.themeDark),
                          ),
                        ],
                        selected: {settings.themeMode},
                        showSelectedIcon: false,
                        onSelectionChanged: (selection) =>
                            controller.setThemeMode(selection.single),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(indent: Space.l, endIndent: Space.l),
              ListTile(
                leading: const Icon(Icons.translate),
                title: Text(l10n.settingsLanguage),
                trailing: DropdownButton<String?>(
                  key: const Key('language'),
                  value: settings.locale?.languageCode,
                  underline: const SizedBox.shrink(),
                  items: [
                    DropdownMenuItem(
                      value: null,
                      child: Text(l10n.languageSystem),
                    ),
                    for (final MapEntry(:key, :value) in languages.entries)
                      DropdownMenuItem(value: key, child: Text(value)),
                  ],
                  onChanged: (code) =>
                      controller.setLocale(code == null ? null : Locale(code)),
                ),
              ),
              const Divider(indent: Space.l, endIndent: Space.l),
              ListTile(
                key: const Key('shop'),
                leading: const Icon(Icons.storefront_outlined),
                title: Text(l10n.settingsShop),
                subtitle: Text(settings.shop.displayName),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  final shop = await _chooseShop(context, settings.shop);
                  if (shop != null) await controller.setShop(shop);
                },
              ),
              // Spec 0017, R7: a preference of the app, in its card (#80).
              const Divider(indent: Space.l, endIndent: Space.l),
              ListTile(
                key: const Key('reminders'),
                leading: const Icon(Icons.notifications_outlined),
                title: Text(l10n.remindersTitle),
                subtitle: Text(() {
                  final reminders = ref.watch(reminderSettingsProvider);
                  if (!reminders.enabled) return l10n.remindersSubtitleOff;
                  return l10n.remindersSubtitleOn(
                    [
                      for (final delay in ReminderDelay.values)
                        if (reminders.delays.contains(delay))
                          reminderDelayLabel(l10n, delay),
                    ].join(', '),
                  );
                }()),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(Routes.reminders),
              ),
            ],
          ),
          if (ref.watch(updaterEnabledProvider)) ...[
            SectionLabel(l10n.updateTitle),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: Space.screen),
              child: UpdateTile(),
            ),
          ],
          SectionLabel(l10n.sectionData),
          GroupCard(
            children: [
              ListTile(
                leading: const Icon(Icons.save_outlined),
                title: Text(l10n.settingsData),
                subtitle: Text(l10n.settingsDataHint),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(Routes.data),
              ),
              const Divider(indent: Space.l, endIndent: Space.l),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: Text(l10n.settingsAbout),
                subtitle: Text(
                  l10n.aboutVersion(ref.watch(currentVersionProvider)),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(Routes.about),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The list of shops, with the one Buy opens selected (ADR 0009).
Future<PartShop?> _chooseShop(BuildContext context, PartShop current) {
  final l10n = AppLocalizations.of(context);
  return showDialog<PartShop>(
    context: context,
    builder: (context) => SimpleDialog(
      title: Text(l10n.settingsShop),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
          child: Text(l10n.settingsShopHint),
        ),
        RadioGroup<PartShop>(
          groupValue: current,
          onChanged: (shop) => Navigator.of(context).pop(shop),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final shop in PartShop.values)
                RadioListTile<PartShop>(
                  key: Key('shop-${shop.key}'),
                  value: shop,
                  title: Text(shop.displayName),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}
