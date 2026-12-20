import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo_core/revizo_core.dart';

import '../../../l10n/app_localizations.dart';
import '../../catalogue/catalogue_visuals.dart';
import '../../data/providers.dart';
import '../../formatting/formats.dart';
import '../../routing/router.dart';
import '../../theme/tokens.dart';
import '../../widgets/common.dart';
import '../parts/part_tile.dart';
import 'entry_tile.dart';

/// A maintenance entry, whole (spec 0006).
class EntryScreen extends ConsumerWidget {
  const EntryScreen({super.key, required this.entryId});

  final String entryId;

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    MaintenanceEntry entry,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await confirmDelete(
      context,
      title: l10n.entryDeleteTitle,
      body: l10n.entryDeleteBody,
    );
    if (!confirmed || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    context.pop();
    await ref.read(repositoryProvider).deleteEntry(entry.id);
    messenger.showSnackBar(SnackBar(content: Text(l10n.entryDeleted)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final garage = ref.watch(garageProvider).value;
    if (garage == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final entry = garage.entry(entryId);
    if (entry == null) return GoneScreen(l10n.entryNotFound);
    final vehicle = garage.vehicle(entry.vehicleId)!;
    final parts = garage.partsFittedDuring(entry.id);
    return Scaffold(
      appBar: AppBar(
        title: Text(formatDate(context, entry.date)),
        actions: [
          IconButton(
            tooltip: l10n.edit,
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push(Routes.editEntry(entry.id)),
          ),
          PopupMenuButton<void>(
            itemBuilder: (context) => [
              PopupMenuItem(
                onTap: () => _delete(context, ref, entry),
                child: Text(l10n.delete),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: withBottomInset(
          context,
          const EdgeInsets.only(bottom: Space.xxl),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.screen),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  vehicle.displayName,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: Space.xs),
                Text(
                  formatMileage(context, entry.mileage),
                  style: theme.textTheme.headlineMedium,
                ),
                Text(entryPerformer(entry, l10n)),
                if (entry.cost != null)
                  Text(
                    formatMoney(context, entry.cost!),
                    style: theme.textTheme.titleMedium,
                  ),
              ],
            ),
          ),
          if (entry.operations.isNotEmpty) ...[
            SectionLabel(l10n.operationsLabel),
            GroupCard(
              children: [
                // Spec 0023, R11: one line per operation, with its jobs.
                for (final done in entry.done)
                  ListTile(
                    key: Key('done-${done.operation.key}'),
                    leading: CatalogueIcon(done.operation),
                    title: Text(done.operation.label(l10n)),
                    subtitle: done.jobs.isEmpty
                        ? null
                        : Text(
                            [for (final job in done.jobs) job.label(l10n)]
                                .join(', '),
                          ),
                  ),
              ],
            ),
          ],
          if (entry.description.trim().isNotEmpty) ...[
            SectionLabel(l10n.fieldDescription),
            GroupCard(
              children: [
                Padding(
                  padding: const EdgeInsets.all(Space.l),
                  child: SelectableText(entry.description.trim()),
                ),
              ],
            ),
          ],
          if (entry.notes.trim().isNotEmpty) ...[
            SectionLabel(l10n.fieldNotes),
            GroupCard(
              children: [
                Padding(
                  padding: const EdgeInsets.all(Space.l),
                  child: SelectableText(entry.notes.trim()),
                ),
              ],
            ),
          ],
          SectionLabel(l10n.partsFitted),
          GroupCard(
            children: [
              for (final part in parts) PartTile(part: part),
              // Spec 0024, R6: the parts are chosen in the editor.
              ListTile(
                key: const Key('entryEditParts'),
                leading: const Icon(Icons.edit_outlined),
                title: Text(l10n.edit),
                onTap: () => context.push(Routes.editEntry(entry.id)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
