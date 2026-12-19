import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo_core/revizo_core.dart';

import '../../../l10n/app_localizations.dart';
import '../../catalogue/catalogue_visuals.dart';
import '../../data/providers.dart';
import '../../notifications/reminder_scheduler.dart';
import '../../theme/tokens.dart';
import '../../widgets/common.dart';

/// The Next maintenance card of a car's page (spec 0017, R5, R6).
class NextMaintenance extends ConsumerWidget {
  const NextMaintenance({
    super.key,
    required this.vehicle,
    required this.entries,
    required this.intervals,
    required this.today,
  });

  final Vehicle vehicle;
  final List<MaintenanceEntry> entries;
  final List<VehicleInterval> intervals;
  final CalendarDate today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final dues = MaintenanceDue.of(vehicle, entries, intervals, today);
    // R6: the logged operations without an interval can get one.
    final logged = {for (final entry in entries) ...entry.operations}
      ..remove(CatalogueItem.roadworthinessTest);
    final without = [
      for (final item in CatalogueItem.values)
        if (logged.contains(item) && !dues.any((due) => due.item == item)) item,
    ];
    return GroupCard(
      children: [
        if (dues.isEmpty)
          ListTile(
            key: const Key('nextMaintenanceEmpty'),
            leading: const Icon(Icons.event_note_outlined),
            title: Text(l10n.nextMaintenanceEmpty),
          ),
        for (final due in dues)
          ListTile(
            key: Key('due-${due.item.key}'),
            leading: CatalogueIcon(due.item),
            title: Text(due.item.label(l10n)),
            subtitle: Text(
              dueText(l10n, locale, due),
              style: TextStyle(
                color: switch (due.state) {
                  DueState.ok => null,
                  DueState.soon => theme.colorScheme.tertiary,
                  DueState.late => theme.colorScheme.error,
                },
              ),
            ),
            trailing: const Icon(Icons.tune),
            onTap: () => _edit(context, ref, due.item, due.interval),
          ),
        if (without.isNotEmpty)
          ListTile(
            key: const Key('intervalAdd'),
            leading: const Icon(Icons.add_alarm_outlined),
            title: Text(l10n.intervalAdd),
            onTap: () async {
              final item = await showDialog<CatalogueItem>(
                context: context,
                builder: (context) => SimpleDialog(
                  title: Text(l10n.intervalAdd),
                  children: [
                    for (final item in without)
                      SimpleDialogOption(
                        key: Key('addInterval-${item.key}'),
                        onPressed: () => Navigator.of(context).pop(item),
                        child: Text(item.label(l10n)),
                      ),
                  ],
                ),
              );
              if (item != null && context.mounted) {
                await _edit(context, ref, item, null);
              }
            },
          ),
      ],
    );
  }

  /// R6: the interval of [item] for this car.
  Future<void> _edit(
    BuildContext context,
    WidgetRef ref,
    CatalogueItem item,
    ServiceInterval? current,
  ) async {
    final choice = await showDialog<_IntervalChoice>(
      context: context,
      builder: (context) => _IntervalDialog(
        item: item,
        current: current ?? ServiceIntervals.defaultFor(item),
        hasDefault: ServiceIntervals.defaultFor(item) != null,
      ),
    );
    if (choice == null) return;
    final repository = ref.read(repositoryProvider);
    switch (choice) {
      case _Save(:final interval):
        await repository.saveInterval(
          VehicleInterval(
            vehicleId: vehicle.id,
            item: item,
            interval: interval,
          ),
        );
      case _Default():
        await repository.resetInterval(vehicle.id, item);
      case _Off():
        await repository.saveInterval(
          VehicleInterval(vehicleId: vehicle.id, item: item, enabled: false),
        );
    }
  }
}

sealed class _IntervalChoice {
  const _IntervalChoice();
}

final class _Save extends _IntervalChoice {
  const _Save(this.interval);

  final ServiceInterval interval;
}

final class _Default extends _IntervalChoice {
  const _Default();
}

final class _Off extends _IntervalChoice {
  const _Off();
}

class _IntervalDialog extends StatefulWidget {
  const _IntervalDialog({
    required this.item,
    required this.current,
    required this.hasDefault,
  });

  final CatalogueItem item;
  final ServiceInterval? current;
  final bool hasDefault;

  @override
  State<_IntervalDialog> createState() => _IntervalDialogState();
}

class _IntervalDialogState extends State<_IntervalDialog> {
  late final _km = TextEditingController(
    text: widget.current?.km?.toString() ?? '',
  );
  late final _months = TextEditingController(
    text: widget.current?.months?.toString() ?? '',
  );
  var _error = false;

  @override
  void dispose() {
    _km.dispose();
    _months.dispose();
    super.dispose();
  }

  int? _value(TextEditingController controller) {
    final value = int.tryParse(controller.text.replaceAll(RegExp(r'\D'), ''));
    return value == null || value <= 0 ? null : value;
  }

  void _confirm() {
    final km = _value(_km);
    final months = _value(_months);
    if (km == null && months == null) {
      setState(() => _error = true);
      return;
    }
    Navigator.of(context).pop(_Save(ServiceInterval(km: km, months: months)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return AlertDialog(
      title: Text(widget.item.label(l10n)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.intervalTitle, style: theme.textTheme.titleSmall),
          const SizedBox(height: Space.m),
          TextField(
            key: const Key('intervalKm'),
            controller: _km,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              labelText: l10n.intervalKm,
              suffixText: 'km',
              errorText: _error ? l10n.intervalEmpty : null,
              errorMaxLines: 2,
            ),
            onChanged: (_) => setState(() => _error = false),
          ),
          const SizedBox(height: Space.m),
          TextField(
            key: const Key('intervalMonths'),
            controller: _months,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(labelText: l10n.intervalMonths),
            onChanged: (_) => setState(() => _error = false),
            onSubmitted: (_) => _confirm(),
          ),
          const SizedBox(height: Space.m),
          Text(
            l10n.intervalHint,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          key: const Key('intervalOff'),
          onPressed: () => Navigator.of(context).pop(const _Off()),
          child: Text(l10n.intervalOff),
        ),
        if (widget.hasDefault)
          TextButton(
            key: const Key('intervalDefault'),
            onPressed: () => Navigator.of(context).pop(const _Default()),
            child: Text(l10n.intervalDefault),
          ),
        TextButton(
          key: const Key('intervalOk'),
          onPressed: _confirm,
          child: Text(l10n.ok),
        ),
      ],
    );
  }
}
