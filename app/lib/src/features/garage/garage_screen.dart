import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo_core/revizo_core.dart';
import 'package:revizo_data/revizo_data.dart';

import '../../../l10n/app_localizations.dart';
import '../../backup/automatic_backup.dart';
import '../../brand/revizo_mark.dart';
import '../../data/providers.dart';
import '../../formatting/formats.dart';
import '../../routing/router.dart';
import '../../settings/app_settings.dart';
import '../../settings/favourite.dart';
import '../../theme/tokens.dart';
import '../../widgets/common.dart';
import '../../widgets/plate_badge.dart';

/// Home: the cars, the favourite first, then in the order they were added
/// (specs 0005 and 0012).
class GarageScreen extends ConsumerWidget {
  const GarageScreen({super.key});

  /// At launch, opens the favourite car above the garage, so that Back
  /// leads here (spec 0012, R11).
  void _openFavouriteAtLaunch(
    BuildContext context,
    WidgetRef ref,
    Garage garage,
  ) {
    final settings = ref.read(appSettingsProvider);
    final firstFavourite =
        !settings.favouriteChosen && garage.vehicles.isNotEmpty;
    if (!ref.read(openFavouriteAtLaunchProvider) && !firstFavourite) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!context.mounted) return;
      // A garage that never had a favourite, such as one from v0.1.0:
      // its first car becomes it (spec 0012, Decisions).
      if (firstFavourite && !ref.read(appSettingsProvider).favouriteChosen) {
        await ref
            .read(appSettingsProvider.notifier)
            .setFavourite(garage.vehicles.first.id);
      }
      if (!context.mounted || !ref.read(openFavouriteAtLaunchProvider)) {
        return;
      }
      ref.read(openFavouriteAtLaunchProvider.notifier).done();
      final favourite = ref.read(favouriteVehicleProvider);
      if (favourite != null) await context.push(Routes.vehicle(favourite));
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final garage = ref.watch(garageProvider).value;
    final favourite = ref.watch(favouriteVehicleProvider);
    if (garage != null) _openFavouriteAtLaunch(context, ref, garage);
    final backup = ref.watch(automaticBackupProvider);
    // Spec 0030, R12: an error above the cars.
    final missingSince = backup.isLate(ref.read(clockProvider)())
        ? backup.missingSince
        : null;
    final lines = missingSince == null ? 0 : 1;
    final vehicles = [
      ...?garage?.vehicles.where((vehicle) => vehicle.id == favourite),
      ...?garage?.vehicles.where((vehicle) => vehicle.id != favourite),
    ];
    return Scaffold(
      appBar: AppBar(
        titleSpacing: Space.screen,
        title: Row(
          children: [
            const RevizoLogo(size: 32),
            const SizedBox(width: Space.m),
            Text(l10n.garageTitle),
          ],
        ),
        actions: [
          IconButton(
            tooltip: l10n.settingsTooltip,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(Routes.settings),
          ),
          const SizedBox(width: Space.xs),
        ],
      ),
      floatingActionButton: garage == null || garage.vehicles.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: () => context.push(Routes.newVehicle),
              icon: const Icon(Icons.add),
              label: Text(l10n.addCar),
            ),
      body: switch (garage) {
        null => const Center(child: CircularProgressIndicator()),
        Garage(vehicles: []) => EmptyState(
          icon: Icons.directions_car_outlined,
          title: l10n.garageEmptyTitle,
          body: l10n.garageEmptyBody,
          action: FilledButton.icon(
            onPressed: () => context.push(Routes.newVehicle),
            icon: const Icon(Icons.add),
            label: Text(l10n.addCar),
          ),
        ),
        final garage => ListView.separated(
          padding: withBottomInset(
            context,
            const EdgeInsets.fromLTRB(Space.screen, Space.s, Space.screen, 96),
          ),
          itemCount: vehicles.length + lines,
          separatorBuilder: (context, index) => const SizedBox(height: Space.m),
          itemBuilder: (context, index) {
            if (index < lines) return BackupLateCard(since: missingSince!);
            final vehicle = vehicles[index - lines];
            final isFavourite = vehicle.id == favourite;
            return VehicleCard(
              vehicle: vehicle,
              last: garage.timelineOf(vehicle.id).firstOrNull,
              favourite: isFavourite,
              // R12: one tap, without opening the car.
              onStar: () => ref
                  .read(appSettingsProvider.notifier)
                  .setFavourite(isFavourite ? null : vehicle.id),
            );
          },
        ),
      },
    );
  }
}

/// "No backup since 30 December 2026": the automatic backup stopped working
/// (spec 0030, R12). Opens **Data and backup**.
class BackupLateCard extends StatelessWidget {
  const BackupLateCard({super.key, required this.since});

  final CalendarDate since;

  @override
  Widget build(BuildContext context) {
    final error = Theme.of(context).colorScheme.error;
    return Card(
      child: ListTile(
        key: const Key('backupLate'),
        leading: Icon(Icons.sync_problem, color: error),
        title: Text(
          AppLocalizations.of(context)
              .autoBackupLate(formatLongDate(context, since)),
          style: TextStyle(color: error),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push(Routes.data),
      ),
    );
  }
}

/// A car in the garage: plate, name, description, mileage, last
/// maintenance.
class VehicleCard extends StatelessWidget {
  const VehicleCard({
    super.key,
    required this.vehicle,
    this.last,
    this.favourite = false,
    this.onStar,
  });

  final Vehicle vehicle;
  final MaintenanceEntry? last;

  /// Whether this is the favourite car: a filled star (spec 0012, R12).
  final bool favourite;
  final VoidCallback? onStar;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final description = vehicle.description;
    return Card(
      child: InkWell(
        onTap: () => context.push(Routes.vehicle(vehicle.id)),
        child: Padding(
          padding: const EdgeInsets.all(Space.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      vehicle.displayName,
                      style: theme.textTheme.titleLarge,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: Space.s),
                  PlateBadge(vehicle.plate),
                  if (onStar != null)
                    FavouriteStar(
                      key: Key('star-${vehicle.id}'),
                      name: vehicle.displayName,
                      favourite: favourite,
                      onPressed: onStar!,
                    ),
                ],
              ),
              if (description.isNotEmpty &&
                  description != vehicle.displayName) ...[
                const SizedBox(height: Space.xs),
                Text(description, style: muted),
              ],
              const SizedBox(height: Space.m),
              Row(
                children: [
                  Icon(
                    Icons.speed,
                    size: 20,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: Space.s),
                  Text(
                    formatMileage(context, vehicle.mileage),
                    style: theme.textTheme.titleMedium,
                  ),
                ],
              ),
              const SizedBox(height: Space.xs),
              Text(
                last == null
                    ? l10n.noMaintenanceYet
                    : l10n.lastMaintenance(formatDate(context, last!.date)),
                style: muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The star of the favourite car: filled on it, outlined on the others
/// (spec 0012, R10 and R12).
class FavouriteStar extends StatelessWidget {
  const FavouriteStar({
    super.key,
    required this.name,
    required this.favourite,
    required this.onPressed,
  });

  final String name;
  final bool favourite;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return IconButton(
      tooltip: favourite ? l10n.favouriteRemove : l10n.favouriteMake(name),
      isSelected: favourite,
      icon: const Icon(Icons.star_outline),
      selectedIcon: Icon(Icons.star, color: theme.colorScheme.tertiary),
      onPressed: onPressed,
    );
  }
}
