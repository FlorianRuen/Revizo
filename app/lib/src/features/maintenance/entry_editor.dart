import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo_core/revizo_core.dart';

import '../../../l10n/app_localizations.dart';
import '../../catalogue/catalogue_visuals.dart';
import '../../data/providers.dart';
import '../../formatting/formats.dart';
import '../../theme/tokens.dart';
import '../../widgets/common.dart';
import '../reminders/reminder_form.dart';
import 'garage_name_field.dart';

/// Adds a maintenance to a car, or edits one (spec 0006, spec 0023). Give
/// [vehicleId] to add, [entryId] to edit.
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

  /// Spec 0023, R2: the operations, in the order chosen.
  final _operations = <Operation>[];

  /// R3: the jobs of each operation, in the order chosen.
  final _jobs = <Operation, List<Job>>{};

  /// R3: the operations with Other chosen; the operation Other always.
  final _otherOn = <Operation>{};
  final _otherText = <Operation, TextEditingController>{};

  /// R6: the reminder of each chosen job, by [_rowId].
  final _reminders =
      <String, ({TextEditingController months, TextEditingController km})>{};

  /// R4: the operations shown with "Choose what was done".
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
  bool _showEmptyError = false;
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
      _operations.addAll(entry.operations);
      for (final job in entry.allJobs) {
        _addJob(job);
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
    if (job.job case final chosen?) {
      _jobs.putIfAbsent(job.operation, () => []).add(chosen);
    } else {
      _otherOn.add(job.operation);
      _otherController(job.operation).text = job.other;
    }
  }

  TextEditingController _otherController(Operation operation) =>
      _otherText.putIfAbsent(operation, TextEditingController.new);

  /// The jobs chosen, in order, without reminders: by operation, then as
  /// tapped, Other last (R3).
  List<JobDone> get _chosen => [
    for (final operation in _operations) ...[
      for (final job in _jobs[operation] ?? const <Job>[]) JobDone(job),
      if (_otherOn.contains(operation) || operation == Operation.other)
        JobDone.other(operation, _otherController(operation).text.trim()),
    ],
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
  /// (R7, R8); the switch on when one ends a reminder (spec 0018, R3).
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

  void _toggleOperation(Operation operation, bool selected) => setState(() {
    if (selected) {
      _operations.add(operation);
    } else {
      // R4: removing an operation removes its jobs.
      _operations.remove(operation);
      _jobs.remove(operation);
      _otherOn.remove(operation);
      _otherText.remove(operation)?.dispose();
      _missing.remove(operation);
    }
    _showEmptyError = false;
    _jobsChanged();
  });

  void _toggleJob(Operation operation, Job job, bool selected) => setState(() {
    final jobs = _jobs.putIfAbsent(operation, () => []);
    if (selected) {
      jobs.add(job);
    } else {
      jobs.remove(job);
    }
    _jobsChanged();
  });

  void _toggleOther(Operation operation, bool selected) => setState(() {
    if (selected) {
      _otherOn.add(operation);
    } else {
      _otherOn.remove(operation);
      _otherText.remove(operation)?.dispose();
    }
    _jobsChanged();
  });

  @override
  void dispose() {
    for (final controller in [
      _mileage,
      _cost,
      _garage,
      _notes,
      ..._otherText.values,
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

  Future<void> _save() async {
    final chosen = _chosen;
    final empty = _operations.isEmpty;
    final missing = JobsRule.missing(_operations, chosen).toSet();
    final jobs = [
      for (final job in chosen)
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
    // R6: at least one job with a reminder, or the switch off.
    final reminderMissing =
        _remind && jobs.every((job) => job.reminder == null);
    setState(() {
      _showEmptyError = empty;
      _missing = missing;
      _showReminderError = reminderMissing;
    });
    if (!_form.currentState!.validate() ||
        empty ||
        missing.isNotEmpty ||
        reminderMissing ||
        _saving) {
      return;
    }
    final vehicle = _vehicle!;
    final entry = MaintenanceEntry(
      id: _editing?.id ?? RevizoIds.newId(),
      vehicleId: vehicle.id,
      date: _date,
      mileage: Mileage.tryParse(_mileage.text)!,
      jobs: jobs,
      // R5, R13: the text of an old maintenance stays; no field edits it.
      description: _editing?.description ?? '',
      cost: _parsedCost(),
      performer: _performer,
      garageName: _performer == Performer.garage ? _garage.text.trim() : '',
      notes: _notes.text.trim(),
    );
    setState(() => _saving = true);
    final repository = ref.read(repositoryProvider);
    await repository.saveEntry(entry);
    if (mounted) context.pop();
  }

  /// R3, R4: the jobs of [operation], its Other and the error.
  List<Widget> _workDone(Operation operation) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final name = operation.label(l10n);
    final chosen = _jobs[operation] ?? const <Job>[];
    final otherOn =
        _otherOn.contains(operation) || operation == Operation.other;
    return [
      SectionLabelInline(l10n.workDoneLabel(name)),
      if (operation != Operation.other)
        Wrap(
          spacing: Space.s,
          runSpacing: Space.s,
          children: [
            for (final job in operation.jobs)
              FilterChip(
                key: Key('job-${job.key}'),
                label: Text(job.label(l10n)),
                selected: chosen.contains(job),
                onSelected: (selected) => _toggleJob(operation, job, selected),
              ),
            FilterChip(
              key: Key('job-${operation.key}-other'),
              label: Text(l10n.jobOther),
              selected: otherOn,
              onSelected: (selected) => _toggleOther(operation, selected),
            ),
          ],
        ),
      if (otherOn) ...[
        const SizedBox(height: Space.m),
        TextField(
          key: Key('otherText-${operation.key}'),
          controller: _otherController(operation),
          textCapitalization: TextCapitalization.sentences,
          maxLines: null,
          decoration: InputDecoration(labelText: l10n.workDoneOtherLabel(name)),
          onChanged: (_) => setState(_jobsChanged),
        ),
      ],
      if (_missing.contains(operation))
        Padding(
          padding: const EdgeInsets.only(top: Space.s),
          child: Text(
            l10n.workDoneRequired,
            key: Key('workDoneRequired-${operation.key}'),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ),
    ];
  }

  /// R6: a row per chosen job, every … months and every … km.
  List<Widget> _reminderRows() {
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
                  onChanged: (_) => setState(() => _showReminderError = false),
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
                  onChanged: (_) => setState(() => _showReminderError = false),
                ),
              ),
            ],
          ),
        ],
      if (_showReminderError)
        Padding(
          padding: const EdgeInsets.only(top: Space.s),
          child: Text(
            l10n.reminderEmpty,
            key: const Key('reminderEmptyError'),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ),
      const SizedBox(height: Space.s),
      Text('${l10n.reminderJobsHint} ${l10n.reminderHint}', style: muted),
    ];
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
    final mileage = Mileage.tryParse(_mileage.text);
    final lower = mileage != null && mileage < vehicle.mileage;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _editing == null ? l10n.entryNewTitle : l10n.entryEditTitle,
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _form,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Space.screen),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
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
                SectionLabelInline(l10n.operationsLabel),
                Wrap(
                  spacing: Space.s,
                  runSpacing: Space.s,
                  children: [
                    for (final operation in Operation.values)
                      FilterChip(
                        key: Key('op-${operation.key}'),
                        avatar: Icon(
                          operation.icon,
                          size: 18,
                          color: _operations.contains(operation)
                              ? theme.colorScheme.onPrimary
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                        label: Text(operation.label(l10n)),
                        selected: _operations.contains(operation),
                        onSelected: (selected) =>
                            _toggleOperation(operation, selected),
                      ),
                  ],
                ),
                if (_showEmptyError)
                  Padding(
                    padding: const EdgeInsets.only(top: Space.s),
                    child: Text(
                      l10n.errorEntryEmpty,
                      key: const Key('entryEmptyError'),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ),
                for (final operation in _operations) ..._workDone(operation),
                if (_operations.isNotEmpty) ...[
                  const SizedBox(height: Space.s),
                  // Spec 0018, R1; spec 0023, R6.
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
                  if (_remind) ..._reminderRows(),
                ],
                const SizedBox(height: Space.l),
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
                    entries:
                        ref.watch(garageProvider).value?.entries ?? const [],
                  ),
                ],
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
                const SizedBox(height: Space.xl),
                FilledButton(
                  key: const Key('saveEntry'),
                  onPressed: _saving ? null : _save,
                  child: Text(l10n.save),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
