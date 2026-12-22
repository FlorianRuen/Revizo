import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo_core/revizo_core.dart';

import '../../../l10n/app_localizations.dart';
import '../../catalogue/catalogue_visuals.dart';
import '../../catalogue/drawn_icons.dart';
import '../../data/providers.dart';
import '../../formatting/formats.dart';
import '../../routing/router.dart';
import '../../settings/app_settings.dart';
import '../../settings/favourite.dart';
import '../../theme/tokens.dart';
import '../../widgets/common.dart';
import '../../widgets/plate_badge.dart';
import '../garage/garage_screen.dart';
import '../maintenance/entry_tile.dart';
import '../parts/part_tile.dart';
import '../settings/data_screen.dart' show saveFileProvider;
import 'car_lookup_sheet.dart';
import 'costs_section.dart';
import 'history_pdf.dart';
import 'mileage_chart.dart';
import '../reminders/next_maintenance.dart';

/// A car's dashboard: its figures, how its mileage grew, its history
/// (spec 0012). The parts are on their own page.
class VehicleScreen extends ConsumerStatefulWidget {
  const VehicleScreen({super.key, required this.vehicleId});

  final String vehicleId;

  @override
  ConsumerState<VehicleScreen> createState() => _VehicleScreenState();
}

class _VehicleScreenState extends ConsumerState<VehicleScreen> {
  MileagePeriod _period = MileagePeriod.all;

  Future<void> _delete(Vehicle vehicle) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await confirmDelete(
      context,
      title: l10n.vehicleDeleteTitle(vehicle.displayName),
      body: l10n.vehicleDeleteBody,
    );
    if (!confirmed || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final repository = ref.read(repositoryProvider);
    final settings = ref.read(appSettingsProvider.notifier);
    // R13: deleting the favourite leaves none.
    if (ref.read(appSettingsProvider).favouriteVehicle == vehicle.id) {
      await settings.setFavourite(null);
    }
    if (!mounted) return;
    context.pop();
    await repository.deleteVehicle(vehicle.id);
    messenger.showSnackBar(SnackBar(content: Text(l10n.vehicleDeleted)));
  }

  /// Spec 0022: the history as a PDF, saved where the person chooses.
  Future<void> _exportPdf(Vehicle vehicle) async {
    final includeCosts = await showDialog<bool>(
      context: context,
      builder: (context) => const _PdfExportDialog(),
    );
    if (includeCosts == null || !mounted) return;
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    try {
      final garage = await ref.read(repositoryProvider).loadGarage();
      final today = ref.read(clockProvider)();
      final bytes = await buildHistoryPdf(
        report: HistoryReport.of(
          vehicle: garage.vehicle(vehicle.id) ?? vehicle,
          entries: garage.entries,
          tests: garage.tests,
          parts: garage.parts,
          includeCosts: includeCosts,
        ),
        l10n: l10n,
        locale: locale,
        today: today,
        font: await loadHistoryPdfFont(),
      );
      final saved = await ref.read(saveFileProvider)(
        title: l10n.pdfSaveTitle,
        fileName: HistoryReport.fileName(vehicle, today),
        bytes: bytes,
        mimeType: 'application/pdf',
      );
      if (saved && mounted) showMessage(context, l10n.pdfSaved);
    } on Object {
      if (mounted) showMessage(context, l10n.pdfFailed);
    }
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
    final tests = garage.testsOf(vehicle.id);
    final parts = garage.partsOf(vehicle.id);
    final today = ref.watch(clockProvider)();
    // Spec 0019, R4: the tests are mileage readings too.
    final points = History.chartPoints(
      entries,
      tests: tests,
      since: _period.since(today),
    );
    final due = RoadworthinessDue.of(vehicle, tests, today);
    return Scaffold(
      appBar: AppBar(
        title: Text(vehicle.displayName),
        actions: [
          FavouriteStar(
            key: const Key('vehicleStar'),
            name: vehicle.displayName,
            favourite: ref.watch(favouriteVehicleProvider) == vehicle.id,
            onPressed: () => ref
                .read(appSettingsProvider.notifier)
                .setFavourite(
                  ref.read(favouriteVehicleProvider) == vehicle.id
                      ? null
                      : vehicle.id,
                ),
          ),
          IconButton(
            tooltip: l10n.edit,
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push(Routes.editVehicle(vehicle.id)),
          ),
          PopupMenuButton<void>(
            itemBuilder: (context) => [
              PopupMenuItem(
                key: const Key('exportPdf'),
                onTap: () => _exportPdf(vehicle),
                child: Text(l10n.pdfExport),
              ),
              PopupMenuItem(
                onTap: () => _delete(vehicle),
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
          _Summary(vehicle: vehicle, entries: entries, tests: tests, due: due),
          _Actions(vehicle: vehicle),
          // Spec 0020, R6: no section on Don't show; the tests are kept.
          if (vehicle.roadworthinessRuleInForce != RoadworthinessRule.none) ...[
            SectionLabel(l10n.testsTitle),
            _Tests(vehicle: vehicle, tests: tests, today: today),
          ],
          SectionLabel(l10n.nextMaintenance),
          NextMaintenance(
            vehicle: vehicle,
            entries: entries,
            tests: tests,
            today: today,
          ),
          SectionLabel(l10n.mileageChartTitle),
          _ChartCard(
            points: points,
            period: _period,
            onPeriod: (period) => setState(() => _period = period),
          ),
          SectionLabel(l10n.tabHistory),
          _History(entries: entries),
          CostsSection(entries: entries, tests: tests),
          SectionLabel(l10n.tabParts),
          GroupCard(
            children: [
              ListTile(
                key: const Key('partsRow'),
                leading: const Icon(Icons.inventory_2_outlined),
                title: Text(l10n.tabParts),
                subtitle: Text(l10n.partsCount(parts.length)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(Routes.vehicleParts(vehicle.id)),
              ),
            ],
          ),
          _Details(
            vehicle: vehicle,
            due: due,
            today: today,
            tyres: CarTyres.of(parts, entries),
          ),
        ],
      ),
    );
  }
}

/// Spec 0022, R1: whether to include the costs, off each time. Pops
/// `true` or `false` on Export, `null` on Cancel.
class _PdfExportDialog extends StatefulWidget {
  const _PdfExportDialog();

  @override
  State<_PdfExportDialog> createState() => _PdfExportDialogState();
}

class _PdfExportDialogState extends State<_PdfExportDialog> {
  bool _includeCosts = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.pdfExportTitle),
      contentPadding: const EdgeInsets.symmetric(vertical: Space.l),
      content: SwitchListTile(
        key: const Key('pdfIncludeCosts'),
        title: Text(l10n.pdfIncludeCosts),
        value: _includeCosts,
        onChanged: (value) => setState(() => _includeCosts = value),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _includeCosts),
          child: Text(l10n.pdfExportButton),
        ),
      ],
    );
  }
}

/// The plate, the description, the mileage and the key figures (R2).
class _Summary extends StatelessWidget {
  const _Summary({
    required this.vehicle,
    required this.entries,
    required this.tests,
    required this.due,
  });

  final Vehicle vehicle;
  final List<MaintenanceEntry> entries;
  final List<RoadworthinessTest> tests;
  final RoadworthinessDue due;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final perYear = History.kmPerYear(entries, tests: tests);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.screen),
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
              _Roadworthiness(due),
              const SizedBox(height: Space.l),
              Wrap(
                spacing: Space.l,
                runSpacing: Space.m,
                children: [
                  _Figure(
                    key: const Key('figureLast'),
                    value: entries.isEmpty
                        ? l10n.figureNone
                        : formatDate(context, entries.first.date),
                    label: l10n.figureLastMaintenance,
                  ),
                  _Figure(
                    key: const Key('figureEntries'),
                    value: '${entries.length}',
                    label: l10n.figureEntries,
                  ),
                  _Figure(
                    key: const Key('figurePerYear'),
                    value: perYear == null
                        ? '–'
                        : formatMileage(context, perYear),
                    label: l10n.figurePerYear,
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

/// The roadworthiness tests, newest first, each with its re-inspections
/// and status, and a button to log one (spec 0019, R2).
class _Tests extends StatelessWidget {
  const _Tests({
    required this.vehicle,
    required this.tests,
    required this.today,
  });

  final Vehicle vehicle;
  final List<RoadworthinessTest> tests;
  final CalendarDate today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final counted =
        [
          for (final test in tests)
            if (!test.isReinspection) test,
        ]..sort((a, b) {
          final byDate = b.date.compareTo(a.date);
          return byDate != 0 ? byDate : b.id.compareTo(a.id);
        });
    Widget visit(RoadworthinessTest test, {bool indented = false}) => ListTile(
      key: Key('test-${test.id}'),
      contentPadding: EdgeInsetsDirectional.only(
        start: indented ? Space.xxl : Space.l,
        end: Space.l,
      ),
      leading: indented
          ? const Icon(Icons.subdirectory_arrow_right)
          : const RoadworthinessIcon(),
      title: Text(
        [
          if (indented) l10n.reinspectionNew,
          formatDate(context, test.date),
          formatMileage(context, test.mileage),
        ].join(' · '),
      ),
      subtitle: Text(
        [
          test.result.label(l10n),
          if (test.centre.isNotEmpty) test.centre,
        ].join(' · '),
        style: test.result.failed
            ? TextStyle(color: theme.colorScheme.error)
            : null,
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push(Routes.test(test.id)),
    );
    Widget status(Key key, IconData icon, String text, Color color) => Padding(
      key: key,
      padding: const EdgeInsetsDirectional.only(
        start: Space.xxl,
        end: Space.l,
        bottom: Space.s,
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: Space.s),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
    final children = <Widget>[
      if (counted.isEmpty)
        ListTile(
          key: const Key('testsEmpty'),
          leading: const RoadworthinessIcon(),
          title: Text(l10n.testsEmpty),
        ),
    ];
    for (final test in counted) {
      children.add(visit(test));
      if (!test.result.failed) continue;
      final reinspections = RoadworthinessDue.reinspectionsOf(test, tests);
      for (final reinspection in reinspections) {
        children.add(visit(reinspection, indented: true));
      }
      final passed = [
        for (final reinspection in reinspections)
          if (!reinspection.result.failed) reinspection,
      ];
      if (passed.isNotEmpty) {
        children.add(
          status(
            Key('reinspectionPassed-${test.id}'),
            Icons.check_circle_outline,
            l10n.reinspectionPassedOn(formatDate(context, passed.first.date)),
            theme.colorScheme.onSurfaceVariant,
          ),
        );
        continue;
      }
      // Only the last test's re-inspection is still due.
      if (test.id != counted.first.id) continue;
      final deadline = RoadworthinessDue.reinspectionDeadline(test.date);
      final day = formatDate(context, deadline);
      final late = today > deadline;
      children.add(
        status(
          Key('reinspectionDue-${test.id}'),
          Icons.event_outlined,
          late
              ? l10n.roadworthinessReinspectionLate(day)
              : l10n.roadworthinessReinspection(day),
          late ? theme.colorScheme.error : theme.colorScheme.tertiary,
        ),
      );
      final latest = reinspections.isEmpty ? test : reinspections.last;
      if (latest.result == RoadworthinessResult.failedCritical) {
        children.add(
          status(
            Key('reinspectionCritical-${test.id}'),
            Icons.warning_amber_rounded,
            l10n.roadworthinessCritical,
            theme.colorScheme.error,
          ),
        );
      }
      children.add(
        ListTile(
          key: Key('reinspectionLog-${test.id}'),
          contentPadding: const EdgeInsetsDirectional.only(
            start: Space.xxl,
            end: Space.l,
          ),
          leading: const Icon(Icons.add),
          title: Text(l10n.reinspectionLog),
          onTap: () => context.push(Routes.newTest(vehicle.id, of: test.id)),
        ),
      );
    }
    children.add(
      ListTile(
        key: const Key('testsLog'),
        leading: const Icon(Icons.add),
        title: Text(l10n.testsLog),
        onTap: () => context.push(Routes.newTest(vehicle.id)),
      ),
    );
    return GroupCard(children: children);
  }
}

/// When the next roadworthiness test is due (spec 0014).
class _Roadworthiness extends StatelessWidget {
  const _Roadworthiness(this.due);

  final RoadworthinessDue due;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final String text;
    var color = theme.colorScheme.onSurfaceVariant;
    var critical = false;
    switch (due) {
      case RoadworthinessNotShown() || RoadworthinessUnknown():
        return const SizedBox.shrink();
      case RoadworthinessNeedsLastTest():
        text = l10n.roadworthinessLogLast;
      case RoadworthinessDate(
        :final date,
        :final first,
        :final state,
        :final reinspection,
        critical: final isCritical,
      ):
        final day = formatDate(context, date);
        critical = isCritical;
        text = switch (state) {
          // Spec 0016, R4.
          RoadworthinessState.late when reinspection =>
            l10n.roadworthinessReinspectionLate(day),
          _ when reinspection => l10n.roadworthinessReinspection(day),
          RoadworthinessState.late => l10n.roadworthinessLate(day),
          _ when first => l10n.roadworthinessFirst(day),
          _ => l10n.roadworthinessNext(day),
        };
        color = switch (state) {
          RoadworthinessState.ok => color,
          RoadworthinessState.soon => theme.colorScheme.tertiary,
          RoadworthinessState.late => theme.colorScheme.error,
        };
    }
    Widget line(Key key, Widget icon, String text, Color color) => Padding(
      key: key,
      padding: const EdgeInsets.only(top: Space.s),
      child: Row(
        children: [
          icon,
          const SizedBox(width: Space.s),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
    final dueLine = line(
      const Key('roadworthiness'),
      RoadworthinessIcon(color: color),
      text,
      color,
    );
    if (!critical) return dueLine;
    // Spec 0016, R6.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        dueLine,
        line(
          const Key('roadworthinessCritical'),
          Icon(Icons.warning_amber_rounded, color: theme.colorScheme.error),
          l10n.roadworthinessCritical,
          theme.colorScheme.error,
        ),
      ],
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({super.key, required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 88),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: theme.textTheme.titleMedium),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Add a maintenance, add a part (R3). They stack when they do not fit.
class _Actions extends StatelessWidget {
  const _Actions({required this.vehicle});

  final Vehicle vehicle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // "+ Maintenance", "+ Part": the icon says "add" (#51). Screen
    // readers and the tooltip keep the whole action.
    Widget button({
      required Key key,
      required bool filled,
      required String label,
      required String action,
      required VoidCallback onPressed,
    }) {
      final text = Text(label, semanticsLabel: action);
      const icon = Icon(Icons.add);
      return Tooltip(
        message: action,
        excludeFromSemantics: true,
        child: filled
            ? FilledButton.icon(
                key: key,
                onPressed: onPressed,
                icon: icon,
                label: text,
              )
            : FilledButton.tonalIcon(
                key: key,
                onPressed: onPressed,
                icon: icon,
                label: text,
              ),
      );
    }

    final maintenance = button(
      key: const Key('addMaintenance'),
      filled: true,
      label: l10n.carActionMaintenance,
      action: l10n.addMaintenance,
      onPressed: () => context.push(Routes.newEntry(vehicle.id)),
    );
    final part = button(
      key: const Key('addPart'),
      filled: false,
      label: l10n.carActionPart,
      action: l10n.addPart,
      onPressed: () => context.push(Routes.newPart(vehicle.id)),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Space.screen,
        Space.l,
        Space.screen,
        0,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) =>
            constraints.maxWidth < 360 ||
                MediaQuery.textScalerOf(context).scale(1) > 1.3
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  maintenance,
                  const SizedBox(height: Space.s),
                  part,
                ],
              )
            : Row(
                children: [
                  Expanded(child: maintenance),
                  const SizedBox(width: Space.s),
                  Expanded(child: part),
                ],
              ),
      ),
    );
  }
}

/// The mileage chart with its period switcher (R4).
class _ChartCard extends StatelessWidget {
  const _ChartCard({
    required this.points,
    required this.period,
    required this.onPeriod,
  });

  final List<MileagePoint> points;
  final MileagePeriod period;
  final ValueChanged<MileagePeriod> onPeriod;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return GroupCard(
      children: [
        Padding(
          padding: const EdgeInsets.all(Space.l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<MileagePeriod>(
                key: const Key('chartPeriod'),
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: MileagePeriod.oneYear,
                    label: Text(l10n.periodOneYear),
                  ),
                  ButtonSegment(
                    value: MileagePeriod.threeYears,
                    label: Text(l10n.periodThreeYears),
                  ),
                  ButtonSegment(
                    value: MileagePeriod.all,
                    label: Text(l10n.periodAll),
                  ),
                ],
                selected: {period},
                onSelectionChanged: (selection) => onPeriod(selection.single),
              ),
              const SizedBox(height: Space.s),
              if (points.length < 2)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: Space.xl),
                  child: Text(
                    l10n.mileageChartEmpty,
                    key: const Key('chartEmpty'),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                )
              else
                MileageChart(points: points),
            ],
          ),
        ),
      ],
    );
  }
}

/// The car's entries grouped by year, newest first (R5).
class _History extends StatelessWidget {
  const _History({required this.entries});

  final List<MaintenanceEntry> entries;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    if (entries.isEmpty) {
      return GroupCard(
        children: [
          ListTile(
            key: const Key('historyEmpty'),
            leading: const Icon(Icons.build_circle_outlined),
            title: Text(l10n.noMaintenanceYet),
            subtitle: Text(l10n.historyEmptyBody),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, group) in History.byYear(entries).indexed) ...[
          Padding(
            padding: EdgeInsets.fromLTRB(
              Space.screen + Space.xs,
              index == 0 ? 0 : Space.l,
              Space.screen,
              Space.xs,
            ),
            child: Text(
              '${group.year}',
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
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
      ],
    );
  }
}

/// Fuel, first registration and VIN, when one is known (R7).
class _Details extends StatelessWidget {
  const _Details({
    required this.vehicle,
    required this.due,
    required this.today,
    required this.tyres,
  });

  final Vehicle vehicle;

  /// Spec 0025, R6: the tyres last fitted.
  final CarTyresText tyres;
  final RoadworthinessDue due;
  final CalendarDate today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final details = [
      if (vehicle.fuel != null)
        DetailRow(label: l10n.fieldFuel, value: vehicle.fuel!.label(l10n)),
      if (vehicle.firstRegistration != null)
        DetailRow(
          label: l10n.fieldFirstRegistration,
          value: formatDate(context, vehicle.firstRegistration!),
        ),
      if (vehicle.vin.isNotEmpty)
        GestureDetector(
          key: const Key('vin'),
          onLongPress: () async {
            await Clipboard.setData(ClipboardData(text: vehicle.vin));
            if (context.mounted) showMessage(context, l10n.vinCopied);
          },
          child: DetailRow(label: l10n.fieldVin, value: vehicle.vin),
        ),
      if (switch (tyres) {
            (front: final front?, rear: final rear?) when front != rear =>
              l10n.carTyresFrontRear(front, rear),
            (front: final front?, rear: _) => front,
            (front: null, rear: final rear?) => rear,
            _ => null,
          }
          case final text?)
        DetailRow(
          key: const Key('carTyres'),
          label: l10n.carTyres,
          value: text,
        ),
    ];
    // R1 of spec 0013: the card always shows, ending with See it online.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionLabel(l10n.vehicleDetails),
        GroupCard(
          children: [
            if (details.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: Space.s),
                child: Column(children: details),
              ),
            if (due is RoadworthinessUnknown)
              ListTile(
                key: const Key('roadworthinessHint'),
                leading: const RoadworthinessIcon(),
                title: Text(l10n.roadworthinessHint),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(Routes.editVehicle(vehicle.id)),
              ),
            ListTile(
              key: const Key('lookupOnline'),
              leading: const Icon(Icons.travel_explore),
              title: Text(l10n.lookupTitle),
              // R7: no L'argus for a car over 15 years old.
              subtitle: Text(
                CarLookup.argusCovers(
                      firstRegistration: vehicle.firstRegistration,
                      today: today,
                    )
                    ? l10n.lookupSites
                    : l10n.lookupHistovec,
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => showCarLookup(context, vehicle),
            ),
          ],
        ),
      ],
    );
  }
}

/// The car's part references, grouped by type (spec 0012, R8).
class VehiclePartsScreen extends ConsumerWidget {
  const VehiclePartsScreen({super.key, required this.vehicleId});

  final String vehicleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final garage = ref.watch(garageProvider).value;
    final vehicle = garage?.vehicle(vehicleId);
    if (garage == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (vehicle == null) return GoneScreen(l10n.vehicleNotFound);
    return Scaffold(
      appBar: AppBar(title: Text('${l10n.tabParts} · ${vehicle.displayName}')),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('partsAdd'),
        onPressed: () => context.push(Routes.newPart(vehicle.id)),
        icon: const Icon(Icons.add),
        label: Text(l10n.addPart),
      ),
      body: _Parts(parts: garage.partsOf(vehicle.id)),
    );
  }
}

class _Parts extends StatelessWidget {
  const _Parts({required this.parts});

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
    final byType = <PartType, List<PartReference>>{};
    for (final part in parts) {
      byType.putIfAbsent(part.type, () => []).add(part);
    }
    return ListView(
      padding: withBottomInset(context, const EdgeInsets.only(bottom: 96)),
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
