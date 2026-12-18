import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo_core/revizo_core.dart';
import 'package:revizo_data/revizo_data.dart';

import '../../../l10n/app_localizations.dart';
import '../../catalogue/catalogue_visuals.dart';
import '../../data/providers.dart';
import '../../formatting/formats.dart';
import '../../routing/router.dart';
import '../../theme/tokens.dart';
import '../../widgets/common.dart';
import '../../widgets/plate_badge.dart';
import '../maintenance/entry_tile.dart';
import '../parts/part_tile.dart';

/// A car: its details, its history and its parts (specs 0005 to 0007).
class VehicleScreen extends ConsumerStatefulWidget {
  const VehicleScreen({
    super.key,
    required this.vehicleId,
    this.initialTab = 0,
  });

  final String vehicleId;
  final int initialTab;

  @override
  ConsumerState<VehicleScreen> createState() => _VehicleScreenState();
}

class _VehicleScreenState extends ConsumerState<VehicleScreen>
    with SingleTickerProviderStateMixin {
  late final _tabs = TabController(
    length: 2,
    vsync: this,
    initialIndex: widget.initialTab,
  )..addListener(() => setState(() {}));

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _delete(Vehicle vehicle) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await confirmDelete(
      context,
      title: l10n.vehicleDeleteTitle(vehicle.displayName),
      body: l10n.vehicleDeleteBody,
    );
    if (!confirmed || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    context.pop();
    await ref.read(repositoryProvider).deleteVehicle(vehicle.id);
    messenger.showSnackBar(SnackBar(content: Text(l10n.vehicleDeleted)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final garage = ref.watch(garageProvider).value;
    final vehicle = garage?.vehicle(widget.vehicleId);
    if (garage == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (vehicle == null) return GoneScreen(l10n.vehicleNotFound);
    final entries = garage.timelineOf(vehicle.id);
    final parts = garage.partsOf(vehicle.id);
    final onHistory = _tabs.index == 0;
    return Scaffold(
      appBar: AppBar(
        title: Text(vehicle.displayName),
        actions: [
          IconButton(
            tooltip: l10n.edit,
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push(Routes.editVehicle(vehicle.id)),
          ),
          PopupMenuButton<void>(
            itemBuilder: (context) => [
              PopupMenuItem(
                onTap: () => _delete(vehicle),
                child: Text(l10n.delete),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('vehicleFab'),
        onPressed: () => context.push(
          onHistory ? Routes.newEntry(vehicle.id) : Routes.newPart(vehicle.id),
        ),
        icon: const Icon(Icons.add),
        label: Text(onHistory ? l10n.addMaintenance : l10n.addPart),
      ),
      body: NestedScrollView(
        headerSliverBuilder: (context, scrolled) => [
          SliverToBoxAdapter(child: _Header(vehicle: vehicle)),
          SliverPersistentHeader(
            pinned: true,
            delegate: _TabBarDelegate(
              TabBar(
                controller: _tabs,
                tabs: [
                  Tab(text: l10n.tabHistory),
                  Tab(text: l10n.tabParts),
                ],
              ),
              Theme.of(context).colorScheme.surface,
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabs,
          children: [
            _History(vehicle: vehicle, entries: entries),
            _Parts(garage: garage, parts: parts),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.vehicle});

  final Vehicle vehicle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final details = [
      if (vehicle.fuel != null)
        DetailRow(label: l10n.fieldFuel, value: vehicle.fuel!.label(l10n)),
      if (vehicle.firstRegistration != null)
        DetailRow(
          label: l10n.fieldFirstRegistration,
          value: formatDate(context, vehicle.firstRegistration!),
        ),
      if (vehicle.vin.isNotEmpty)
        DetailRow(label: l10n.fieldVin, value: vehicle.vin),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Space.screen,
        0,
        Space.screen,
        Space.m,
      ),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(Space.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PlateBadge(vehicle.plate, large: true),
              if (vehicle.description.isNotEmpty) ...[
                const SizedBox(height: Space.m),
                Text(vehicle.description, style: theme.textTheme.titleMedium),
              ],
              const SizedBox(height: Space.s),
              Row(
                children: [
                  Icon(Icons.speed, color: theme.colorScheme.primary),
                  const SizedBox(width: Space.s),
                  Text(
                    formatMileage(context, vehicle.mileage),
                    style: theme.textTheme.headlineSmall,
                  ),
                ],
              ),
              if (details.isNotEmpty) ...[
                const SizedBox(height: Space.s),
                Theme(
                  data: theme.copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    childrenPadding: EdgeInsets.zero,
                    title: Text(
                      l10n.vehicleDetails,
                      style: theme.textTheme.labelLarge,
                    ),
                    children: [for (final row in details) row],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  _TabBarDelegate(this.tabBar, this.background);

  final TabBar tabBar;
  final Color background;

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => ColoredBox(color: background, child: tabBar);

  @override
  bool shouldRebuild(_TabBarDelegate oldDelegate) =>
      oldDelegate.tabBar != tabBar || oldDelegate.background != background;
}

class _History extends StatelessWidget {
  const _History({required this.vehicle, required this.entries});

  final Vehicle vehicle;
  final List<MaintenanceEntry> entries;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    if (entries.isEmpty) {
      return EmptyState(
        icon: Icons.build_circle_outlined,
        title: l10n.noMaintenanceYet,
        body: l10n.historyEmptyBody,
      );
    }
    final total = History.totalCost(entries);
    return ListView(
      padding: const EdgeInsets.only(bottom: 96),
      children: [
        for (final group in History.byYear(entries)) ...[
          SectionLabel('${group.year}'),
          GroupCard(
            children: [
              for (final (index, entry) in group.entries.indexed) ...[
                if (index > 0)
                  const Divider(indent: Space.l, endIndent: Space.l),
                EntryTile(entry: entry),
              ],
            ],
          ),
        ],
        if (total != null)
          Padding(
            padding: const EdgeInsets.all(Space.screen),
            child: Text(
              l10n.totalCost(formatMoney(context, total)),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.end,
            ),
          ),
      ],
    );
  }
}

class _Parts extends StatelessWidget {
  const _Parts({required this.garage, required this.parts});

  final Garage garage;
  final List<PartReference> parts;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (parts.isEmpty) {
      return EmptyState(
        icon: Icons.inventory_2_outlined,
        title: l10n.partsEmptyTitle,
        body: l10n.partsEmptyBody,
      );
    }
    final byType = <CatalogueItem, List<PartReference>>{};
    for (final part in parts) {
      byType.putIfAbsent(part.type, () => []).add(part);
    }
    return ListView(
      padding: const EdgeInsets.only(bottom: 96),
      children: [
        for (final MapEntry(key: type, value: group) in byType.entries) ...[
          SectionLabel(type.label(l10n)),
          GroupCard(
            children: [
              for (final (index, part) in group.indexed) ...[
                if (index > 0)
                  const Divider(indent: Space.l, endIndent: Space.l),
                PartTile(part: part),
              ],
            ],
          ),
        ],
      ],
    );
  }
}
