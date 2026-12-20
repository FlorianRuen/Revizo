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

/// What was done in one operation of a maintenance being edited (spec
/// 0023, R3), and the parts fitted under each job (spec 0024, R2).
@immutable
final class JobsChoice {
  const JobsChoice({
    this.jobs = const [],
    this.other = false,
    this.otherText = '',
    this.parts = const {},
  });

  /// The jobs checked, in the order checked.
  final List<Job> jobs;

  /// Whether **Other** is checked; the operation Other always has it.
  final bool other;
  final String otherText;

  /// The ids of the parts fitted, by job.
  final Map<Job, List<String>> parts;

  /// The jobs done, without reminders: Other last, with its text.
  List<JobDone> jobsDone(Operation operation) => [
    for (final job in jobs) JobDone(job),
    if (other || operation == Operation.other)
      JobDone.other(operation, otherText.trim()),
  ];

  /// The parts of the jobs checked (spec 0024: a job unchecked loses
  /// its parts), each once.
  List<String> get partIds => [
    ...{for (final job in jobs) ...?parts[job]},
  ];

  JobsChoice copyWith({
    List<Job>? jobs,
    bool? other,
    String? otherText,
    Map<Job, List<String>>? parts,
  }) => JobsChoice(
    jobs: jobs ?? this.jobs,
    other: other ?? this.other,
    otherText: otherText ?? this.otherText,
    parts: parts ?? this.parts,
  );
}

/// The jobs sheet of [operation] (spec 0026, R3, R4): its jobs with check
/// boxes, Other with its text, the parts fitted, and **Done**. `null`
/// when closed another way.
Future<JobsChoice?> showJobsSheet(
  BuildContext context, {
  required Operation operation,
  required String vehicleId,
  required JobsChoice initial,
}) => showModalBottomSheet<JobsChoice>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (context) =>
      _JobsSheet(operation: operation, vehicleId: vehicleId, initial: initial),
);

class _JobsSheet extends ConsumerStatefulWidget {
  const _JobsSheet({
    required this.operation,
    required this.vehicleId,
    required this.initial,
  });

  final Operation operation;
  final String vehicleId;
  final JobsChoice initial;

  @override
  ConsumerState<_JobsSheet> createState() => _JobsSheetState();
}

class _JobsSheetState extends ConsumerState<_JobsSheet> {
  late JobsChoice _choice = widget.initial;
  late final _otherText = TextEditingController(text: widget.initial.otherText);
  bool _showMissing = false;

  Operation get _operation => widget.operation;

  @override
  void dispose() {
    _otherText.dispose();
    super.dispose();
  }

  void _toggle(Job job, bool on) => setState(() {
    _showMissing = false;
    _choice = _choice.copyWith(
      jobs: on
          ? [..._choice.jobs, job]
          : [..._choice.jobs.where((chosen) => chosen != job)],
    );
  });

  Future<void> _pickParts(Job job) async {
    final picked = await showPartPicker(
      context,
      vehicleId: widget.vehicleId,
      job: job,
      initial: _choice.parts[job] ?? const [],
    );
    if (picked == null || !mounted) return;
    setState(
      () => _choice = _choice.copyWith(parts: {..._choice.parts, job: picked}),
    );
  }

  void _done() {
    final choice = _choice.copyWith(otherText: _otherText.text.trim());
    // Spec 0023, R4: at least one job, or a text under Other.
    if (JobsRule.missing([
      _operation,
    ], choice.jobsDone(_operation)).isNotEmpty) {
      setState(() => _showMissing = true);
      return;
    }
    Navigator.of(context).pop(
      choice.copyWith(
        parts: {
          for (final job in choice.jobs)
            if (choice.parts[job] case final ids? when ids.isNotEmpty) job: ids,
        },
      ),
    );
  }

  /// R4: under a checked job that can be a part, its parts, or **Choose
  /// the part fitted**.
  Widget _parts(Job job, List<PartReference> carParts) {
    final l10n = AppLocalizations.of(context);
    final ids = _choice.parts[job] ?? const [];
    final parts = [
      for (final id in ids)
        ?carParts.where((part) => part.id == id).firstOrNull,
    ];
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: 56,
        end: Space.screen,
        bottom: Space.s,
      ),
      child: Wrap(
        spacing: Space.s,
        runSpacing: Space.s,
        children: [
          if (parts.isEmpty)
            InputChip(
              key: Key('choosePart-${job.key}'),
              avatar: const Icon(Icons.add, size: 18),
              label: Text(l10n.partFittedChoose),
              onPressed: () => _pickParts(job),
            ),
          for (final part in parts)
            InputChip(
              key: Key('chosenPart-${job.key}-${part.id}'),
              avatar: const Icon(Icons.inventory_2_outlined, size: 18),
              label: Text(part.reads(l10n)),
              onPressed: () => _pickParts(job),
              onDeleted: () => setState(
                () => _choice = _choice.copyWith(
                  parts: {
                    ..._choice.parts,
                    job: [...ids.where((id) => id != part.id)],
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final carParts = [
      for (final part
          in ref.watch(garageProvider).value?.parts ?? const <PartReference>[])
        if (part.vehicleId == widget.vehicleId) part,
    ];
    final otherOn = _choice.other || _operation == Operation.other;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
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
                  Icon(_operation.icon, color: theme.colorScheme.primary),
                  const SizedBox(width: Space.m),
                  Expanded(
                    child: Text(
                      l10n.jobsSheetTitle(_operation.label(l10n)),
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: Space.s),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final job in _operation.jobs) ...[
                      CheckboxListTile(
                        key: Key('job-${job.key}'),
                        controlAffinity: ListTileControlAffinity.leading,
                        title: Text(job.label(l10n)),
                        value: _choice.jobs.contains(job),
                        onChanged: (on) => _toggle(job, on ?? false),
                      ),
                      if (job.isPart && _choice.jobs.contains(job))
                        _parts(job, carParts),
                    ],
                    if (_operation != Operation.other)
                      CheckboxListTile(
                        key: Key('job-${_operation.key}-other'),
                        controlAffinity: ListTileControlAffinity.leading,
                        title: Text(l10n.jobOther),
                        value: _choice.other,
                        onChanged: (on) => setState(() {
                          _showMissing = false;
                          _choice = _choice.copyWith(other: on ?? false);
                        }),
                      ),
                    if (otherOn)
                      Padding(
                        padding: EdgeInsetsDirectional.only(
                          start: _operation == Operation.other
                              ? Space.screen
                              : 56,
                          end: Space.screen,
                          top: Space.s,
                        ),
                        child: TextField(
                          key: Key('otherText-${_operation.key}'),
                          controller: _otherText,
                          autofocus: _operation == Operation.other,
                          textCapitalization: TextCapitalization.sentences,
                          maxLines: null,
                          decoration: InputDecoration(
                            labelText: l10n.workDoneOtherLabel(
                              _operation.label(l10n),
                            ),
                          ),
                          onChanged: (_) =>
                              setState(() => _showMissing = false),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (_showMissing)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Space.screen,
                  Space.s,
                  Space.screen,
                  0,
                ),
                child: Text(
                  l10n.workDoneRequired,
                  key: Key('workDoneRequired-${_operation.key}'),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(Space.screen),
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: FilledButton(
                  key: const Key('jobsDone'),
                  onPressed: _done,
                  child: Text(l10n.jobsDone),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The picker of the parts fitted under [job] (spec 0024, R2): the car's
/// references of the job, the last fitted first, **Show all**, **New
/// reference**. Returns the ids checked, or `null` when closed another
/// way.
Future<List<String>?> showPartPicker(
  BuildContext context, {
  required String vehicleId,
  required Job job,
  required List<String> initial,
}) => showModalBottomSheet<List<String>>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (context) =>
      _PartPicker(vehicleId: vehicleId, job: job, initial: initial),
);

class _PartPicker extends ConsumerStatefulWidget {
  const _PartPicker({
    required this.vehicleId,
    required this.job,
    required this.initial,
  });

  final String vehicleId;
  final Job job;
  final List<String> initial;

  @override
  ConsumerState<_PartPicker> createState() => _PartPickerState();
}

class _PartPickerState extends ConsumerState<_PartPicker> {
  late final _checked = [...widget.initial];
  bool? _showAll;

  void _toggle(String id, bool on) => setState(() {
    if (on) {
      if (!_checked.contains(id)) _checked.add(id);
    } else {
      _checked.remove(id);
    }
  });

  /// R2.3: the part editor with the job as type; saved, it comes back
  /// checked.
  Future<void> _newReference() async {
    final id = await context.push<String>(
      Routes.newPart(widget.vehicleId, job: widget.job),
    );
    if (id == null || !mounted) return;
    setState(() => _checked.add(id));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final garage = ref.watch(garageProvider).value;
    final parts = [
      for (final part in garage?.parts ?? const <PartReference>[])
        if (part.vehicleId == widget.vehicleId) part,
    ];
    final entries = [
      for (final entry in garage?.entries ?? const <MaintenanceEntry>[])
        if (entry.vehicleId == widget.vehicleId) entry,
    ];
    final own = PartsFitted.forJob(widget.job, parts, entries);
    final others = PartsFitted.others(widget.job, parts);
    // Open from the start when a part of another job is checked.
    final showAll =
        _showAll ??
        others.any(
          (group) => group.parts.any((part) => _checked.contains(part.id)),
        );

    Widget tile(PartReference part) {
      final last = PartsFitted.entriesOf(part, entries).firstOrNull;
      return CheckboxListTile(
        key: Key('pickPart-${part.id}'),
        controlAffinity: ListTileControlAffinity.leading,
        title: Text(part.reads(l10n)),
        subtitle: last == null
            ? null
            : Text(
                l10n.fittedDuringEntry(
                  formatDate(context, last.date),
                  formatMileage(context, last.mileage),
                ),
              ),
        value: _checked.contains(part.id),
        onChanged: (on) => _toggle(part.id, on ?? false),
      );
    }

    return ConstrainedBox(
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
                  Icons.inventory_2_outlined,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: Space.m),
                Expanded(
                  child: Text(
                    '${l10n.partFittedLabel} · ${widget.job.label(l10n)}',
                    style: theme.textTheme.titleLarge,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Space.s),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final part in own) tile(part),
                  if (others.isNotEmpty && !showAll)
                    ListTile(
                      key: const Key('partFittedShowAll'),
                      leading: const Icon(Icons.expand_more),
                      title: Text(l10n.partFittedShowAll),
                      onTap: () => setState(() => _showAll = true),
                    ),
                  if (showAll)
                    for (final group in others) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          Space.screen,
                          Space.l,
                          Space.screen,
                          Space.xs,
                        ),
                        child: Text(
                          group.type.label(l10n).toUpperCase(),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      for (final part in group.parts) tile(part),
                    ],
                  ListTile(
                    key: const Key('partFittedNew'),
                    leading: const Icon(Icons.add),
                    title: Text(l10n.partFittedNew),
                    onTap: _newReference,
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(Space.screen),
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: FilledButton(
                key: const Key('partsDone'),
                onPressed: () => Navigator.of(context).pop(_checked),
                child: Text(l10n.jobsDone),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
