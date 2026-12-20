import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo_core/revizo_core.dart';

import '../../../l10n/app_localizations.dart';
import '../../data/providers.dart';
import '../../formatting/formats.dart';
import '../../theme/tokens.dart';
import '../maintenance/entry_tile.dart';

/// The frequency of a maintenance reminder: every … months, every … km,
/// at least one (spec 0018, R1, R5).
class ReminderFields extends StatelessWidget {
  const ReminderFields({
    super.key,
    required this.months,
    required this.km,
    this.showEmptyError = false,
    this.onChanged,
  });

  final TextEditingController months;
  final TextEditingController km;
  final bool showEmptyError;
  final VoidCallback? onChanged;

  /// The frequency typed, or `null` when both are empty or zero.
  static ServiceInterval? read(
    TextEditingController months,
    TextEditingController km,
  ) {
    int? value(TextEditingController controller) {
      final value = Mileage.tryParse(controller.text);
      return value == null || value <= 0 ? null : value;
    }

    final m = value(months);
    final k = value(km);
    return m == null && k == null ? null : ServiceInterval(km: k, months: m);
  }

  /// Fills both fields with [interval].
  static void fill(
    BuildContext context,
    TextEditingController months,
    TextEditingController km,
    ServiceInterval? interval,
  ) {
    months.text = interval?.months?.toString() ?? '';
    km.text = interval?.km == null
        ? ''
        : formatMileageInput(context, interval!.km!);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          key: const Key('reminderMonths'),
          controller: months,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            labelText: l10n.reminderEveryMonths,
            errorText: showEmptyError ? l10n.reminderEmpty : null,
            errorMaxLines: 2,
          ),
          onChanged: (_) => onChanged?.call(),
        ),
        const SizedBox(height: Space.m),
        TextField(
          key: const Key('reminderKm'),
          controller: km,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: l10n.reminderEveryKm,
            suffixText: 'km',
          ),
          onChanged: (_) => onChanged?.call(),
        ),
        const SizedBox(height: Space.s),
        Text(
          l10n.reminderHint,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// Opens a maintenance reminder to change its frequency or delete it
/// (spec 0018, R5): a job's, or a maintenance's logged before v0.6.0
/// (spec 0023, R9).
Future<void> editReminder(
  BuildContext context,
  WidgetRef ref,
  MaintenanceDue due,
) async {
  final result = await showDialog<_Choice>(
    context: context,
    builder: (context) => _ReminderDialog(due: due),
  );
  if (result == null) return;
  final entry = due.entry;
  await ref.read(repositoryProvider).saveEntry(switch (due.jobIndex) {
    final index? => entry.withJobReminder(index, result.interval),
    null => entry.withReminder(result.interval),
  });
}

/// The dialog's answer: a new frequency, or `null` to delete.
final class _Choice {
  const _Choice(this.interval);

  final ServiceInterval? interval;
}

class _ReminderDialog extends StatefulWidget {
  const _ReminderDialog({required this.due});

  final MaintenanceDue due;

  @override
  State<_ReminderDialog> createState() => _ReminderDialogState();
}

class _ReminderDialogState extends State<_ReminderDialog> {
  final _months = TextEditingController();
  final _km = TextEditingController();
  var _filled = false;
  var _error = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_filled) return;
    _filled = true;
    ReminderFields.fill(context, _months, _km, widget.due.interval);
  }

  @override
  void dispose() {
    _months.dispose();
    _km.dispose();
    super.dispose();
  }

  void _confirm() {
    final interval = ReminderFields.read(_months, _km);
    if (interval == null) {
      setState(() => _error = true);
      return;
    }
    Navigator.of(context).pop(_Choice(interval));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return AlertDialog(
      title: Text(dueTitle(widget.due, l10n)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.reminderOf(formatDate(context, widget.due.entry.date)),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: Space.m),
            ReminderFields(
              months: _months,
              km: _km,
              showEmptyError: _error,
              onChanged: () => setState(() => _error = false),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          key: const Key('reminderDelete'),
          onPressed: () => Navigator.of(context).pop(const _Choice(null)),
          child: Text(l10n.reminderDelete),
        ),
        TextButton(
          key: const Key('reminderOk'),
          onPressed: _confirm,
          child: Text(l10n.ok),
        ),
      ],
    );
  }
}
