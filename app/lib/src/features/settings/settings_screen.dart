import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo_core/revizo_core.dart';

import '../../../l10n/app_localizations.dart';
import '../../data/providers.dart';
import '../../routing/router.dart';
import '../../settings/app_settings.dart';
import '../../theme/tokens.dart';
import '../../widgets/common.dart';

/// Settings (spec 0008).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  /// The languages Revizo is translated into, by code.
  static const languages = {'en': 'English', 'fr': 'Français'};

  Future<void> _reset(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await confirmDelete(
      context,
      title: l10n.resetTitle,
      body: l10n.resetBody,
      confirm: l10n.resetConfirm,
    );
    if (!confirmed) return;
    await ref.read(repositoryProvider).eraseEverything();
    for (final reset in ref.read(resetHooksProvider)) {
      await reset(ref);
    }
    // Last: the intro comes back and the router leaves this screen.
    await ref.read(appSettingsProvider.notifier).reset();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(appSettingsProvider);
    final controller = ref.read(appSettingsProvider.notifier);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: Space.xxl),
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
                leading: const Icon(Icons.storefront_outlined),
                title: Text(l10n.settingsShop),
                subtitle: Text(l10n.settingsShopHint),
                trailing: DropdownButton<PartShop>(
                  key: const Key('shop'),
                  value: settings.shop,
                  underline: const SizedBox.shrink(),
                  items: [
                    for (final shop in PartShop.values)
                      DropdownMenuItem(
                        value: shop,
                        child: Text(shop.displayName),
                      ),
                  ],
                  onChanged: (shop) {
                    if (shop != null) controller.setShop(shop);
                  },
                ),
              ),
            ],
          ),
          ...ref.watch(settingsExtraSectionsProvider),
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
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(Routes.about),
              ),
              const Divider(indent: Space.l, endIndent: Space.l),
              ListTile(
                key: const Key('reset'),
                leading: Icon(
                  Icons.delete_forever_outlined,
                  color: theme.colorScheme.error,
                ),
                title: Text(
                  l10n.settingsReset,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
                onTap: () => _reset(context, ref),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Sections added to Settings by other features (the updater), between
/// App and Your data.
final settingsExtraSectionsProvider = Provider<List<Widget>>((ref) => const []);

/// What Reset everything also erases, besides the garage and the app
/// settings (the updater's answer).
final resetHooksProvider = Provider<List<Future<void> Function(WidgetRef)>>(
  (ref) => const [],
);
