import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo_core/revizo_core.dart';
import 'package:revizo_data/revizo_data.dart';

import '../../../l10n/app_localizations.dart';
import '../../brand/revizo_mark.dart';
import '../../data/providers.dart';
import '../../formatting/formats.dart';
import '../../routing/router.dart';
import '../../theme/tokens.dart';
import '../../widgets/common.dart';
import '../../widgets/plate_badge.dart';

/// Home: the cars, in the order they were added (spec 0005).
class GarageScreen extends ConsumerWidget {
  const GarageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final garage = ref.watch(garageProvider).value;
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
          padding: const EdgeInsets.fromLTRB(
            Space.screen,
            Space.s,
            Space.screen,
            96,
          ),
          itemCount: garage.vehicles.length,
          separatorBuilder: (context, index) => const SizedBox(height: Space.m),
          itemBuilder: (context, index) {
            final vehicle = garage.vehicles[index];
            return VehicleCard(
              vehicle: vehicle,
              last: garage.timelineOf(vehicle.id).firstOrNull,
            );
          },
        ),
      },
    );
  }
}

/// A car in the garage: plate, name, description, mileage, last
/// maintenance.
class VehicleCard extends StatelessWidget {
  const VehicleCard({super.key, required this.vehicle, this.last});

  final Vehicle vehicle;
  final MaintenanceEntry? last;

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
                  const Spacer(),
                  Flexible(
                    child: Text(
                      last == null
                          ? l10n.noMaintenanceYet
                          : l10n.lastMaintenance(
                              formatDate(context, last!.date),
                            ),
                      style: muted,
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
