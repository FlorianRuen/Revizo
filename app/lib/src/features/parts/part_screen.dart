import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo_core/revizo_core.dart';

import '../../../l10n/app_localizations.dart';
import '../../catalogue/catalogue_visuals.dart';
import '../../data/providers.dart';
import '../../formatting/formats.dart';
import '../../links/links.dart';
import '../../routing/router.dart';
import '../../settings/app_settings.dart';
import '../../theme/tokens.dart';
import '../../widgets/common.dart';

/// A part reference, with Buy (spec 0007, ADR 0006).
class PartScreen extends ConsumerWidget {
  const PartScreen({super.key, required this.partId});

  final String partId;

  Future<void> _open(
    BuildContext context,
    WidgetRef ref,
    PartShop shop,
    PartReference part,
  ) async {
    final failed = AppLocalizations.of(context).openLinkFailed;
    // Spec 0025, R5: the brand, then the model or product, then the size…
    final opened = await ref.read(openLinkProvider)(
      shop.searchUri(PartText.search(part)),
    );
    if (!opened && context.mounted) showMessage(context, failed);
  }

  Future<void> _copy(BuildContext context, PartReference part) async {
    final copied = AppLocalizations.of(context).referenceCopied;
    await Clipboard.setData(ClipboardData(text: PartText.search(part)));
    if (context.mounted) showMessage(context, copied);
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    PartReference part,
    int fitted,
  ) async {
    final l10n = AppLocalizations.of(context);
    // Spec 0024, R7: says how many maintenances lose it.
    final confirmed = await confirmDelete(
      context,
      title: fitted == 0 ? l10n.partDeleteTitle : l10n.partDeleteFitted(fitted),
      body: part.reads(l10n),
    );
    if (!confirmed || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    context.pop();
    await ref.read(repositoryProvider).deletePart(part.id);
    messenger.showSnackBar(SnackBar(content: Text(l10n.partDeleted)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final garage = ref.watch(garageProvider).value;
    if (garage == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final part = garage.part(partId);
    if (part == null) return GoneScreen(l10n.partNotFound);
    final vehicle = garage.vehicle(part.vehicleId)!;
    final fitted = garage.fittedDuring(part.id);
    // Spec 0025, R4: how it reads, in large type; a part with no fields of
    // its kind reads as before, its reference large (R7).
    final details = PartText.hasDetails(part);
    final preferred = ref.watch(appSettingsProvider).shop;
    return Scaffold(
      appBar: AppBar(
        title: Text(part.type.label(l10n)),
        actions: [
          IconButton(
            tooltip: l10n.edit,
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push(Routes.editPart(part.id)),
          ),
          PopupMenuButton<void>(
            itemBuilder: (context) => [
              PopupMenuItem(
                onTap: () => _delete(context, ref, part, fitted.length),
                child: Text(l10n.delete),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: withBottomInset(context, const EdgeInsets.all(Space.screen)),
        children: [
          Row(
            children: [
              CatalogueIcon(part.type.operation, size: 56),
              const SizedBox(width: Space.l),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!details && part.brand.trim().isNotEmpty)
                      Text(
                        part.brand.trim(),
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    SelectableText(
                      details ? part.reads(l10n) : part.reference,
                      key: const Key('partReads'),
                      style: theme.textTheme.headlineSmall,
                    ),
                    if (details && part.reference.trim().isNotEmpty)
                      SelectableText(
                        part.reference.trim(),
                        style: theme.textTheme.bodyMedium,
                      ),
                    if (details && part.oilStandard.trim().isNotEmpty)
                      Text(
                        part.oilStandard.trim(),
                        style: theme.textTheme.bodyMedium,
                      ),
                    Text(
                      vehicle.displayName,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Space.xl),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  key: const Key('buy'),
                  onPressed: () => _open(context, ref, preferred, part),
                  icon: const Icon(Icons.shopping_cart_outlined),
                  label: Text(l10n.buyAt(preferred.displayName)),
                ),
              ),
              const SizedBox(width: Space.s),
              PopupMenuButton<VoidCallback>(
                key: const Key('otherShops'),
                tooltip: l10n.otherShops,
                icon: const Icon(Icons.more_horiz),
                onSelected: (action) => action(),
                itemBuilder: (context) => [
                  for (final shop in PartShop.values)
                    if (shop != preferred)
                      PopupMenuItem(
                        value: () => _open(context, ref, shop, part),
                        child: Text(l10n.searchAt(shop.displayName)),
                      ),
                  const PopupMenuDivider(),
                  PopupMenuItem(
                    value: () => _copy(context, part),
                    child: Text(l10n.copyReference),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: Space.s),
          Text(
            l10n.shopsNotice,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (part.notes.trim().isNotEmpty) ...[
            const SizedBox(height: Space.xl),
            Text(l10n.fieldNotes, style: theme.textTheme.labelLarge),
            const SizedBox(height: Space.xs),
            SelectableText(part.notes.trim()),
          ],
          // Spec 0024, R5: every maintenance with it, newest first.
          const SizedBox(height: Space.xl),
          Text(l10n.fieldFittedDuring, style: theme.textTheme.labelLarge),
          const SizedBox(height: Space.xs),
          Card(
            child: Column(
              children: [
                if (fitted.isEmpty)
                  ListTile(
                    key: const Key('partFittedNone'),
                    leading: const Icon(Icons.build_circle_outlined),
                    title: Text(l10n.partFittedNone),
                  ),
                for (final entry in fitted)
                  ListTile(
                    key: Key('fitted-${entry.id}'),
                    leading: CatalogueIcon(
                      entry.operations.firstOrNull ?? Operation.other,
                    ),
                    title: Text(
                      [
                        formatDate(context, entry.date),
                        formatMileage(context, entry.mileage),
                        if (entry.operations.isNotEmpty)
                          entry.operations
                              .map((operation) => operation.label(l10n))
                              .join(', '),
                      ].join(' · '),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push(Routes.entry(entry.id)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
