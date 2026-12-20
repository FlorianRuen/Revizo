import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo_core/revizo_core.dart';
import 'package:revizo_data/revizo_data.dart';

import '../../../l10n/app_localizations.dart';
import '../../catalogue/catalogue_visuals.dart';
import '../../data/providers.dart';
import '../../formatting/formats.dart';
import '../../theme/tokens.dart';
import '../../widgets/common.dart';
import '../reminders/reminder_form.dart';
import 'garage_name_field.dart';
import 'jobs_sheet.dart';

/// Adds a maintenance to a car, or edits one (spec 0006, spec 0023), as
/// the list of what was done (spec 0026). Give [vehicleId] to add,
/// [entryId] to edit.
class EntryEditor extends ConsumerStatefulWidget {
  const EntryEditor({super.key, this.vehicleId, this.entryId});

  final String? vehicleId;
  final String? entryId;

  @override
  ConsumerState<EntryEditor> createState() => _EntryEditorState();
}

class _EntryEditorState extends ConsumerState<EntryEditor> {
  final _form = GlobalKey<FormState>();
  final _mileage = TextEditingController();
  final _cost = TextEditingController();
  final _garage = TextEditingController();
  final _notes = TextEditingController();

  /// Spec 0026, R1: the operations, in the order chosen, each with what
  /// was done (spec 0023, R3) and the parts fitted (spec 0024, R2).
  final _operations = <Operation>[];
  final _done = <Operation, JobsChoice>{};

  /// Parts fitted of a maintenance being edited that no chosen job takes:
  /// kept as they were.
  final _looseParts = <String>[];

  /// Spec 0023, R6: the reminder of each chosen job, by [_rowId].
  final _reminders =
      <String, ({TextEditingController months, TextEditingController km})>{};

  /// Spec 0023, R4: the operations shown with "Choose what was done".
  var _missing = <Operation>{};

  /// Spec 0018, R1; spec 0023, R6: the reminder of the next one.
  bool _remind = false;

  /// Touched by the person: the jobs no longer change it (spec 0018, R3).
  bool _remindTouched = false;
  bool _showReminderError = false;

  /// The reminder of a maintenance logged before v0.6.0, being edited:
  /// the jobs chosen start with its frequency.
  ServiceInterval? _legacyReminder;
  late CalendarDate _date;
  Performer _performer = Performer.garage;
  Vehicle? _vehicle;
  MaintenanceEntry? _editing;
  bool _loaded = false;
  bool _saving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    final garage = ref.read(garageProvider).value;
    _date = ref.read(clockProvider)();
    final entry = widget.entryId == null
        ? null
        : garage?.entry(widget.entryId!);
    _editing = entry;
    _vehicle = garage?.vehicle(entry?.vehicleId ?? widget.vehicleId ?? '');
    if (entry != null) {
      _date = entry.date;
      _mileage.text = formatMileageInput(context, entry.mileage);
      // Spec 0023, R13: an old maintenance shows its old operations as
      // operations and jobs; R4 applies when it is saved.
      for (final operation in entry.operations) {
        _operations.add(operation);
        _done[operation] = const JobsChoice();
      }
      for (final job in entry.allJobs) {
        _addJob(job);
      }
      for (final id in entry.partIds) {
        if (garage?.part(id) case final part?) _placePart(part);
      }
      // A job's row starts with its reminder, empty when it has none.
      for (final job in entry.jobs) {
        final row = _row(job);
        ReminderFields.fill(context, row.months, row.km, job.reminder);
      }
      _legacyReminder = entry.reminder;
      if (entry.cost != null) {
        _cost.text = formatMoneyInput(context, entry.cost!);
      }
      _performer = entry.performer;
      _garage.text = entry.garageName;
      _notes.text = entry.notes;
      _remind =
          entry.reminder != null ||
          entry.jobs.any((job) => job.reminder != null);
      _remindTouched = true;
      _jobsChanged();
    } else if (_vehicle != null) {
      _mileage.text = formatMileageInput(context, _vehicle!.mileage);
    }
    _mileage.addListener(() => setState(() {}));
  }

  /// Puts [job] in the editor, without its reminder.
  void _addJob(JobDone job) {
    if (!_operations.contains(job.operation)) _operations.add(job.operation);
    final choice = _done[job.operation] ?? const JobsChoice();
    _done[job.operation] = switch (job.job) {
      final chosen? when !choice.jobs.contains(chosen) => choice.copyWith(
        jobs: [...choice.jobs, chosen],
      ),
      null => choice.copyWith(other: true, otherText: job.other),
      _ => choice,
    };
  }

  /// Puts a part fitted under the job it is of; else under a job of its
  /// operation, else under the first job that can be a part.
  void _placePart(PartReference part) {
    final jobs = [
      for (final operation in _operations)
        for (final job in _done[operation]!.jobs)
          if (job.isPart) job,
    ];
    final job =
        jobs.where((job) => job == part.type.job).firstOrNull ??
        jobs.where((job) => job.operation == part.type.operation).firstOrNull ??
        jobs.firstOrNull;
    if (job == null) {
      _looseParts.add(part.id);
      return;
    }
    final choice = _done[job.operation]!;
    _done[job.operation] = choice.copyWith(
      parts: {
        ...choice.parts,
        job: [...?choice.parts[job], part.id],
      },
    );
  }

  /// The jobs chosen, in order, without reminders: by operation, then as
  /// checked, Other last (spec 0023, R3).
  List<JobDone> get _chosen => [
    for (final operation in _operations)
      ..._done[operation]!.jobsDone(operation),
  ];

  static String _rowId(JobDone job) => '${job.operation.key}-${job.key}';

  ({TextEditingController months, TextEditingController km}) _row(
    JobDone job,
  ) => _reminders.putIfAbsent(
    _rowId(job),
    () => (months: TextEditingController(), km: TextEditingController()),
  );

  /// The car's other entries.
  List<MaintenanceEntry> get _carEntries => [
    for (final entry
        in ref.read(garageProvider).value?.entries ??
            const <MaintenanceEntry>[])
      if (entry.vehicleId == _vehicle?.id && entry.id != _editing?.id) entry,
  ];

  /// After a change of operations or jobs: a row per chosen job, a new
  /// one prefilled with the reminder it ends or the job's common value
  /// (spec 0023, R7, R8); the switch on when one ends a reminder (spec
  /// 0018, R3).
  void _jobsChanged() {
    final chosen = _chosen;
    final ids = {for (final job in chosen) _rowId(job)};
    for (final id in [..._reminders.keys]) {
      if (ids.contains(id)) continue;
      final row = _reminders.remove(id)!;
      row.months.dispose();
      row.km.dispose();
    }
    final entries = _carEntries;
    for (final job in chosen) {
      if (_reminders.containsKey(_rowId(job))) continue;
      final row = _row(job);
      ReminderFields.fill(
        context,
        row.months,
        row.km,
        _legacyReminder ?? ServiceIntervals.prefill(job, entries),
      );
    }
    _missing = _missing.intersection(
      JobsRule.missing(_operations, chosen).toSet(),
    );
    if (_remindTouched) return;
    _remind = chosen.any((job) => ServiceIntervals.ended(job, entries) != null);
  }

  /// Turned on: the rows left empty get the job's frequency (R7, R8).
  void _prefillEmptyRows() {
    final entries = _carEntries;
    for (final job in _chosen) {
      final row = _row(job);
      if (ReminderFields.read(row.months, row.km) != null) continue;
      ReminderFields.fill(
        context,
        row.months,
        row.km,
        _legacyReminder ?? ServiceIntervals.prefill(job, entries),
      );
    }
  }

  /// Spec 0026, R2: the operations not chosen yet, then the jobs of the
  /// one picked, at once.
  Future<void> _addOperation() async {
    final l10n = AppLocalizations.of(context);
    final operation = await showModalBottomSheet<Operation>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.only(bottom: Space.l),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.screen,
                0,
                Space.screen,
                Space.s,
              ),
              child: Text(
                l10n.addOperation,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            for (final operation in Operation.values)
              if (!_operations.contains(operation))
                ListTile(
                  key: Key('addOp-${operation.key}'),
                  leading: CatalogueIcon(operation, size: 36),
                  title: Text(operation.label(l10n)),
                  onTap: () => Navigator.of(context).pop(operation),
                ),
          ],
        ),
      ),
    );
    if (operation == null || !mounted) return;
    // R3: closing the jobs sheet another way drops a new operation.
    await _openJobs(operation, isNew: true);
  }

  /// Spec 0026, R3, R4: what was done in [operation], and its parts.
  Future<void> _openJobs(Operation operation, {bool isNew = false}) async {
    final vehicle = _vehicle!;
    final result = await showJobsSheet(
      context,
      operation: operation,
      vehicleId: vehicle.id,
      initial: _done[operation] ?? const JobsChoice(),
    );
    if (result == null || !mounted) return;
    setState(() {
      if (isNew) _operations.add(operation);
      _done[operation] = result;
      _jobsChanged();
    });
  }

  void _removeOperation(Operation operation) => setState(() {
    // Spec 0023, R4: removing an operation removes its jobs.
    _operations.remove(operation);
    _done.remove(operation);
    _missing.remove(operation);
    _jobsChanged();
  });

  @override
  void dispose() {
    for (final controller in [
      _mileage,
      _cost,
      _garage,
      _notes,
      for (final row in _reminders.values) ...[row.months, row.km],
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(_date.year, _date.month, _date.day),
      firstDate: DateTime(1900),
      // A maintenance is never in the future (spec 0006).
      lastDate: () {
        final today = ref.read(clockProvider)();
        return DateTime(today.year, today.month, today.day);
      }(),
    );
    if (picked != null) {
      setState(() => _date = CalendarDate.fromDateTime(picked));
    }
  }

  Money? _parsedCost() {
    final text = _cost.text.trim();
    if (text.isEmpty) return null;
    final money = Money.tryParse(text, Currency.eur);
    return money == null || money.minor < 0 ? null : money;
  }

  /// The jobs with their reminders, as they will be saved.
  List<JobDone> get _jobsWithReminders => [
    for (final job in _chosen)
      if (!job.isOther || job.other.isNotEmpty)
        job.withReminder(
          _remind
              ? ReminderFields.read(
                  _reminders[_rowId(job)]!.months,
                  _reminders[_rowId(job)]!.km,
                )
              : null,
        ),
  ];

  Future<void> _save() async {
    final chosen = _chosen;
    final missing = JobsRule.missing(_operations, chosen).toSet();
    final jobs = _jobsWithReminders;
    // Spec 0023, R6: at least one job with a reminder, or the switch off.
    final reminderMissing =
        _remind && jobs.every((job) => job.reminder == null);
    setState(() {
      _missing = missing;
      _showReminderError = reminderMissing;
    });
    if (!_form.currentState!.validate() ||
        _operations.isEmpty ||
        missing.isNotEmpty ||
        reminderMissing ||
        _saving) {
      return;
    }
    final vehicle = _vehicle!;
    final entry =
        MaintenanceEntry(
          id: _editing?.id ?? RevizoIds.newId(),
          vehicleId: vehicle.id,
          date: _date,
          mileage: Mileage.tryParse(_mileage.text)!,
          jobs: jobs,
          // Spec 0023, R5, R13: the text of an old maintenance stays; no field
          // edits it.
          description: _editing?.description ?? '',
          cost: _parsedCost(),
          performer: _performer,
          garageName: _performer == Performer.garage ? _garage.text.trim() : '',
          notes: _notes.text.trim(),
        ).withParts([
          // Spec 0024: the parts of the jobs still checked, each once.
          for (final operation in _operations) ..._done[operation]!.partIds,
          ..._looseParts,
        ]);
    setState(() => _saving = true);
    await ref.read(repositoryProvider).saveEntry(entry);
    if (mounted) context.pop();
  }

  /// Spec 0026, R8: "Engine oil, oil filter: 12 months or 15,000 km",
  /// the jobs with the same frequency together; `null` when none has one.
  String? _reminderSummary(AppLocalizations l10n) {
    final groups = <ServiceInterval, List<String>>{};
    for (final job in _chosen) {
      if (job.isOther && job.other.isEmpty) continue;
      final row = _reminders[_rowId(job)];
      if (row == null) continue;
      final interval = ReminderFields.read(row.months, row.km);
      if (interval == null) continue;
      groups.putIfAbsent(interval, () => []).add(job.label(l10n));
    }
    if (groups.isEmpty) return null;
    String every(ServiceInterval interval) {
      final months = interval.months == null
          ? null
          : l10n.reminderEveryMonthsValue(interval.months!);
      final km = interval.km == null
          ? null
          : formatMileage(context, interval.km!);
      return months != null && km != null
          ? l10n.reminderEveryBoth(months, km)
          : (months ?? km)!;
    }

    return [
      for (final MapEntry(key: interval, value: names) in groups.entries)
        l10n.reminderSummary(
          [
            names.first,
            for (final name in names.skip(1)) inSentence(name),
          ].join(', '),
          every(interval),
        ),
    ].join(' · ');
  }

  /// Spec 0026, R8: the reminder rows of spec 0023, R6, in a sheet.
  Future<void> _openReminders() async {
    final l10n = AppLocalizations.of(context);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.85,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Space.screen),
                  child: Row(
                    children: [
                      Icon(
                        Icons.notifications_outlined,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: Space.m),
                      Expanded(
                        child: Text(
                          l10n.reminderSwitch,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    padding: const EdgeInsets.symmetric(
                      horizontal: Space.screen,
                    ),
                    children: _reminderRows(
                      onChanged: () => setSheetState(() {}),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(Space.screen),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton(
                      key: const Key('remindersDone'),
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(l10n.jobsDone),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (mounted) setState(() => _showReminderError = false);
  }

  /// Spec 0023, R6: a row per chosen job, every … months and every … km.
  List<Widget> _reminderRows({required VoidCallback onChanged}) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return [
      for (final job in _chosen)
        if (!job.isOther || job.other.isNotEmpty) ...[
          const SizedBox(height: Space.m),
          Text(
            job.operation == Operation.other
                ? job.label(l10n)
                : l10n.operationJobs(
                    job.operation.label(l10n),
                    job.label(l10n),
                  ),
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: Space.s),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextField(
                  key: Key('reminderMonths-${_rowId(job)}'),
                  controller: _reminders[_rowId(job)]!.months,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    labelText: l10n.reminderEveryMonths,
                  ),
                  onChanged: (_) => onChanged(),
                ),
              ),
              const SizedBox(width: Space.m),
              Expanded(
                child: TextField(
                  key: Key('reminderKm-${_rowId(job)}'),
                  controller: _reminders[_rowId(job)]!.km,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: l10n.reminderEveryKm,
                    suffixText: 'km',
                  ),
                  onChanged: (_) => onChanged(),
                ),
              ),
            ],
          ),
        ],
      const SizedBox(height: Space.s),
      Text('${l10n.reminderJobsHint} ${l10n.reminderHint}', style: muted),
    ];
  }

  /// Spec 0026, R5: the operation's icon and name, its jobs, each part
  /// fitted on its own line, and a cross to remove it.
  Widget _card(Operation operation, Garage? garage) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final choice = _done[operation]!;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final names = [
      for (final job in choice.jobsDone(operation))
        if (!job.isOther || job.other.isNotEmpty) job.label(l10n),
    ];
    final jobs = [
      ?names.firstOrNull,
      for (final name in names.skip(1)) inSentence(name),
    ].join(', ');
    final parts = [for (final id in choice.partIds) ?garage?.part(id)];
    return Card(
      key: Key('card-${operation.key}'),
      margin: const EdgeInsets.only(bottom: Space.s),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openJobs(operation),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            Space.l,
            Space.m,
            Space.xs,
            Space.m,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(operation.icon, color: theme.colorScheme.primary),
              ),
              const SizedBox(width: Space.l),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      operation.label(l10n),
                      style: theme.textTheme.titleMedium,
                    ),
                    if (jobs.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          jobs,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    for (final part in parts)
                      Padding(
                        padding: const EdgeInsets.only(top: Space.xs),
                        child: Row(
                          children: [
                            Icon(
                              Icons.inventory_2_outlined,
                              size: 14,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: Space.xs),
                            Expanded(
                              child: Text(
                                part.readsWithType(l10n),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (_missing.contains(operation))
                      Padding(
                        padding: const EdgeInsets.only(top: Space.xs),
                        child: Text(
                          l10n.workDoneRequired,
                          key: Key('workDoneRequired-${operation.key}'),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.error,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                key: Key('removeOp-${operation.key}'),
                tooltip: l10n.removeOperation(operation.label(l10n)),
                icon: const Icon(Icons.close),
                onPressed: () => _removeOperation(operation),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final vehicle = _vehicle;
    if (vehicle == null) {
      return GoneScreen(
        widget.entryId == null ? l10n.vehicleNotFound : l10n.entryNotFound,
      );
    }
    final garage = ref.watch(garageProvider).value;
    final mileage = Mileage.tryParse(_mileage.text);
    final lower = mileage != null && mileage < vehicle.mileage;
    final started = _operations.isNotEmpty;
    final summary = _remind ? _reminderSummary(l10n) : null;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _editing == null ? l10n.entryNewTitle : l10n.entryEditTitle,
        ),
        actions: [
          // R6: greyed out until an operation is chosen.
          TextButton(
            key: const Key('saveEntry'),
            onPressed: started && !_saving ? _save : null,
            child: Text(l10n.save),
          ),
          const SizedBox(width: Space.s),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _form,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Space.screen),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // R1: date and mileage side by side.
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: l10n.fieldDate,
                          suffixIcon: const Icon(Icons.calendar_today_outlined),
                        ),
                        child: InkWell(
                          key: const Key('entryDate'),
                          onTap: _pickDate,
                          child: Text(formatDate(context, _date)),
                        ),
                      ),
                    ),
                    const SizedBox(width: Space.m),
                    Expanded(
                      child: TextFormField(
                        key: const Key('entryMileage'),
                        controller: _mileage,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: l10n.fieldEntryMileage,
                          suffixText: 'km',
                          errorMaxLines: 3,
                        ),
                        validator: (value) =>
                            Mileage.tryParse(value ?? '') == null
                            ? l10n.errorMileage
                            : null,
                      ),
                    ),
                  ],
                ),
                if (lower)
                  Padding(
                    padding: const EdgeInsets.only(top: Space.s),
                    child: Text(
                      l10n.entryMileageLower(
                        formatMileage(context, vehicle.mileage),
                      ),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                SectionLabelInline(l10n.fieldDescription),
                for (final operation in _operations) _card(operation, garage),
                // Edge case: all 15 chosen, nothing left to add.
                if (_operations.length < Operation.values.length)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: OutlinedButton.icon(
                      key: const Key('addOperation'),
                      onPressed: _addOperation,
                      icon: const Icon(Icons.add),
                      label: Text(l10n.addOperation),
                    ),
                  ),
                if (!started)
                  Padding(
                    padding: const EdgeInsets.only(top: Space.m),
                    child: Text(
                      l10n.addOperationFirst,
                      key: const Key('addOperationFirst'),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                // R7: once something was done.
                if (started) ...[
                  const SizedBox(height: Space.xl),
                  TextFormField(
                    key: const Key('entryCost'),
                    controller: _cost,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: l10n.fieldCost,
                      helperText: l10n.optional,
                      suffixText: '€',
                    ),
                    validator: (value) =>
                        (value ?? '').trim().isNotEmpty && _parsedCost() == null
                        ? l10n.errorCost
                        : null,
                  ),
                  SectionLabelInline(l10n.doneBy),
                  SegmentedButton<Performer>(
                    segments: [
                      ButtonSegment(
                        value: Performer.garage,
                        icon: const Icon(Icons.store_outlined),
                        label: Text(l10n.performerGarage),
                      ),
                      ButtonSegment(
                        value: Performer.myself,
                        icon: const Icon(Icons.handyman_outlined),
                        label: Text(l10n.performerMyself),
                      ),
                    ],
                    selected: {_performer},
                    showSelectedIcon: false,
                    onSelectionChanged: (selection) =>
                        setState(() => _performer = selection.single),
                  ),
                  if (_performer == Performer.garage) ...[
                    const SizedBox(height: Space.m),
                    GarageNameField(
                      controller: _garage,
                      entries: garage?.entries ?? const [],
                    ),
                  ],
                  const SizedBox(height: Space.s),
                  // Spec 0018, R1; spec 0023, R6; R8: a one-line summary.
                  SwitchListTile(
                    key: const Key('remindNext'),
                    contentPadding: EdgeInsets.zero,
                    secondary: const Icon(Icons.notifications_outlined),
                    title: Text(l10n.reminderSwitch),
                    value: _remind,
                    onChanged: (on) => setState(() {
                      _remind = on;
                      _remindTouched = true;
                      _showReminderError = false;
                      if (on) _prefillEmptyRows();
                    }),
                  ),
                  if (_remind)
                    ListTile(
                      key: const Key('reminderSummary'),
                      contentPadding: const EdgeInsetsDirectional.only(
                        start: 40,
                      ),
                      title: Text(
                        summary ?? l10n.reminderEmpty,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: summary == null
                              ? theme.colorScheme.onSurfaceVariant
                              : null,
                        ),
                      ),
                      subtitle: _showReminderError
                          ? Text(
                              l10n.reminderEmpty,
                              key: const Key('reminderEmptyError'),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.error,
                              ),
                            )
                          : null,
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _openReminders,
                    ),
                  const SizedBox(height: Space.m),
                  TextFormField(
                    key: const Key('entryNotes'),
                    controller: _notes,
                    textCapitalization: TextCapitalization.sentences,
                    maxLines: null,
                    decoration: InputDecoration(
                      labelText: l10n.fieldNotes,
                      hintText: l10n.entryNotesHint,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
