import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo_core/revizo_core.dart';

import '../../../l10n/app_localizations.dart';
import '../../catalogue/catalogue_visuals.dart';
import '../../catalogue/drawn_icons.dart';
import '../../data/providers.dart';
import '../../formatting/formats.dart';
import '../../theme/tokens.dart';
import '../../widgets/name_picker.dart';

/// What was done in one operation of a maintenance being edited (spec
/// 0023, R3), and the part fitted under each job (spec 0024; spec 0027,
/// R5).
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

  /// The ids of the parts fitted, by job: one at most since spec 0027,
  /// several for a maintenance saved before.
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

/// An operation and what was done in it, as the sheet closes with **Done**.
typedef OperationChoice = ({Operation operation, JobsChoice choice});

/// The operation sheet (spec 0027): one sheet, from the grid of the
/// operations not in [chosen] to the jobs of the one picked (R1 to R3);
/// or, with [operation], straight on its jobs, without back arrow (R4).
/// `null` when closed another way.
Future<OperationChoice?> showOperationSheet(
  BuildContext context, {
  required String vehicleId,
  Set<Operation> chosen = const {},
  Operation? operation,
  JobsChoice initial = const JobsChoice(),
}) => showModalBottomSheet<OperationChoice>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (context) => _OperationSheet(
    vehicleId: vehicleId,
    chosen: chosen,
    operation: operation,
    initial: initial,
  ),
);

class _OperationSheet extends ConsumerStatefulWidget {
  const _OperationSheet({
    required this.vehicleId,
    required this.chosen,
    required this.operation,
    required this.initial,
  });

  final String vehicleId;
  final Set<Operation> chosen;
  final Operation? operation;
  final JobsChoice initial;

  @override
  ConsumerState<_OperationSheet> createState() => _OperationSheetState();
}

class _OperationSheetState extends ConsumerState<_OperationSheet> {
  /// `null` on the grid.
  late Operation? _operation = widget.operation;
  late JobsChoice _choice = widget.initial;
  late final _otherText = TextEditingController(text: widget.initial.otherText);
  bool _showMissing = false;

  /// The **New reference** form when open (R9), one at a time.
  _NewPart? _newPart;

  /// Whether the list of brands shows in place of the jobs (spec 0029,
  /// R6).
  bool _choosingBrand = false;
  bool _saving = false;

  /// The jobs that got a new reference here: they show the line of R10.
  final _added = <Job>{};

  /// R4: opened from a card, the operation cannot be changed.
  bool get _fixed => widget.operation != null;

  @override
  void dispose() {
    _otherText.dispose();
    _newPart?.dispose();
    super.dispose();
  }

  List<PartReference> get _carParts => [
    for (final part
        in ref.read(garageProvider).value?.parts ?? const <PartReference>[])
      if (part.vehicleId == widget.vehicleId) part,
  ];

  List<MaintenanceEntry> get _carEntries => [
    for (final entry
        in ref.read(garageProvider).value?.entries ??
            const <MaintenanceEntry>[])
      if (entry.vehicleId == widget.vehicleId) entry,
  ];

  /// R1: the jobs of [operation], in the same sheet.
  void _pick(Operation operation) => setState(() {
    _operation = operation;
    _choice = const JobsChoice();
    _otherText.clear();
  });

  /// R2: back to the grid; the operation not validated is dropped.
  void _backToGrid() => setState(() {
    _operation = null;
    _choice = const JobsChoice();
    _otherText.clear();
    _showMissing = false;
    _added.clear();
  });

  /// Spec 0029, R10: one step back, from the brands to the form, from the
  /// form to the jobs, from the jobs to the grid. `false` when the sheet
  /// is on its first step: back closes it.
  bool _back() {
    if (_choosingBrand) {
      setState(() => _choosingBrand = false);
    } else if (_newPart != null) {
      _dropThen(_closeForm);
    } else if (_operation != null && !_fixed) {
      _backToGrid();
    } else {
      return false;
    }
    return true;
  }

  /// Spec 0029, R11: does [action], which drops the form, after asking
  /// when something was typed in it.
  Future<void> _dropThen(VoidCallback action) async {
    if (_newPart?.typed ?? false) {
      final l10n = AppLocalizations.of(context);
      final drop = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.partDropTitle),
          content: Text(l10n.partDropBody),
          actions: [
            TextButton(
              key: const Key('partDropKeep'),
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.partDropKeep),
            ),
            TextButton(
              key: const Key('partDropConfirm'),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.partDropConfirm),
            ),
          ],
        ),
      );
      if (drop != true || !mounted) return;
    }
    action();
  }

  /// R9: opens the form of [job], in view above the bar.
  void _openForm(Job job) {
    final previous = _newPart;
    final form = _NewPart(
      job,
      // R11: a tyre starts with the car's size for that axle.
      size: PartKind.of(job) == PartKind.tyre
          ? CarTyres.sizeFor(job, _carParts, _carEntries)
          : null,
      // What is typed decides whether closing asks first.
      onChanged: () => setState(() {}),
    );
    setState(() => _newPart = form);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      previous?.dispose();
      final card = form.card.currentContext;
      if (card != null) {
        Scrollable.ensureVisible(
          card,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        );
      }
    });
  }

  /// Spec 0029, R4: the form and the keyboard close.
  void _closeForm() {
    final form = _newPart;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _newPart = null;
      _choosingBrand = false;
    });
    // Its fields are still on screen until the next frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => form?.dispose());
  }

  /// Spec 0029, R6.
  void _openBrands() {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _choosingBrand = true);
  }

  /// Spec 0029, R9.
  void _chooseBrand(String brand) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _newPart!.brand = brand;
      _choosingBrand = false;
    });
  }

  /// R10; spec 0029, R3: saves the reference, or scrolls to the first
  /// field to correct.
  Future<void> _addReference() async {
    final form = _newPart!;
    if (_saving) return;
    final invalid = form.form.currentState!.validateGranularly();
    if (invalid.isNotEmpty) {
      await Scrollable.ensureVisible(
        invalid.first.context,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      );
      return;
    }
    final part = form.part(widget.vehicleId);
    setState(() => _saving = true);
    try {
      await ref.read(repositoryProvider).savePart(part);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
    if (!mounted) return;
    setState(() {
      _added.add(form.job);
      // Checked in place of the one before.
      _choice = _choice.copyWith(
        parts: {
          ..._choice.parts,
          form.job: [part.id],
        },
      );
    });
    _closeForm();
  }

  /// Checks or unchecks [job]; unchecking the one with the form open
  /// drops the form.
  void _toggle(Job job, bool on) {
    if (!on && _newPart?.job == job) {
      _dropThen(() {
        _closeForm();
        _check(job, on);
      });
    } else {
      _check(job, on);
    }
  }

  /// R6: a job checked starts with its last fitted reference.
  void _check(Job job, bool on) => setState(() {
    _showMissing = false;
    var parts = _choice.parts;
    if (on && job.isPart && (parts[job] ?? const []).isEmpty) {
      final last = PartsFitted.lastFitted(job, _carParts, _carEntries);
      if (last != null) {
        parts = {
          ...parts,
          job: [last.id],
        };
      }
    }
    _choice = _choice.copyWith(
      jobs: on
          ? [..._choice.jobs, job]
          : [..._choice.jobs.where((chosen) => chosen != job)],
      parts: parts,
    );
  });

  /// R5: one reference at most per job.
  void _tapPart(Job job, String id) => setState(
    () => _choice = _choice.copyWith(
      parts: {
        ..._choice.parts,
        job: PartsFitted.tap(_choice.parts[job] ?? const [], id),
      },
    ),
  );

  void _done() {
    final operation = _operation!;
    final choice = _choice.copyWith(otherText: _otherText.text.trim());
    // Spec 0023, R4: at least one job, or a text under Other.
    if (JobsRule.missing([operation], choice.jobsDone(operation)).isNotEmpty) {
      setState(() => _showMissing = true);
      return;
    }
    Navigator.of(context).pop((
      operation: operation,
      choice: choice.copyWith(
        parts: {
          for (final job in choice.jobs)
            if (choice.parts[job] case final ids? when ids.isNotEmpty) job: ids,
        },
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    // Watched, so that a reference added here shows at once.
    ref.watch(garageProvider);
    final media = MediaQuery.of(context);
    // Spec 0029, R10: Android's back goes one step back. A tap outside and
    // a swipe down close the sheet: they go through the PopScope only.
    return BackButtonListener(
      onBackButtonPressed: () async =>
          (ModalRoute.isCurrentOf(context) ?? false) && _back(),
      child: PopScope(
        // Spec 0029, R11: closing asks first when it would lose something.
        canPop: !(_newPart?.typed ?? false),
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _dropThen(() => Navigator.of(context).pop());
        },
        child: Padding(
          padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
          child: SizedBox(
            // R1: nearly the screen's height, the same for every step.
            height: (media.size.height - media.viewInsets.bottom) * 0.9,
            child: _operation == null
                ? _grid(context)
                // The jobs stay behind the brands, where they were scrolled.
                : IndexedStack(
                    index: _choosingBrand ? 1 : 0,
                    sizing: StackFit.expand,
                    children: [
                      _jobs(context),
                      if (_choosingBrand) _brands(context),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  /// Spec 0029, R6 to R8: the brands for the job of the form.
  Widget _brands(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final job = _newPart!.job;
    final make =
        ref.read(garageProvider).value?.vehicle(widget.vehicleId)?.make ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _header(
          title: l10n.fieldBrand,
          path: l10n.brandPath(_operation!.label(l10n), job.label(l10n)),
          back: true,
        ),
        const SizedBox(height: Space.s),
        Expanded(
          child: NameList(
            searchHint: l10n.searchBrand,
            groups: (query) {
              // Not the brands already used: no parts given.
              final groups = PartBrands.groups(
                job: job,
                parts: const [],
                query: query,
              );
              return [
                (title: l10n.brandsForPart, names: groups.forPart),
                (title: l10n.brandsAll, names: groups.others),
              ];
            },
            // Spec 0010, R6: the car maker's own part.
            header: (context, query, choose) =>
                make.isEmpty || !NameSearch.matches(make, query)
                ? null
                : ListTile(
                    key: const Key('brandOriginal'),
                    leading: const Icon(Icons.verified_outlined),
                    title: Text(l10n.brandOriginal(make)),
                    onTap: () => choose(make),
                  ),
            footer: (context, query, choose) {
              // 40 characters at most, as in the part editor.
              final typed = query.trim().characters.take(40).string.trim();
              return ListTile(
                key: const Key('brandOther'),
                leading: const Icon(Icons.edit_outlined),
                title: Text(
                  typed.isEmpty
                      ? l10n.brandOtherHint
                      : l10n.brandOtherTyped(typed),
                  style: typed.isEmpty
                      ? TextStyle(color: theme.colorScheme.onSurfaceVariant)
                      : null,
                ),
                onTap: typed.isEmpty
                    ? null
                    : () => choose(PartBrands.normalize(typed)),
              );
            },
            onChosen: _chooseBrand,
          ),
        ),
      ],
    );
  }

  /// The top of a step: the back arrow, the title, and the path under it.
  Widget _header({
    required String title,
    required bool back,
    Widget? icon,
    String? path,
  }) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsetsDirectional.only(
            start: back ? Space.s : Space.screen,
            end: Space.screen,
          ),
          child: Row(
            children: [
              if (back)
                IconButton(
                  key: const Key('operationBack'),
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  icon: const Icon(Icons.arrow_back),
                  onPressed: _back,
                ),
              if (icon != null) ...[icon, const SizedBox(width: Space.m)],
              Expanded(child: Text(title, style: theme.textTheme.titleLarge)),
            ],
          ),
        ),
        if (path != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Space.screen,
              Space.xs,
              Space.screen,
              0,
            ),
            child: Text(
              path,
              key: const Key('operationPath'),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }

  /// R1: the operations not chosen yet, as a grid.
  Widget _grid(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final operations = [
      for (final operation in Operation.values)
        if (!widget.chosen.contains(operation)) operation,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            Space.screen,
            0,
            Space.screen,
            Space.m,
          ),
          child: Text(l10n.addOperation, style: theme.textTheme.titleLarge),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final textScaler = MediaQuery.textScalerOf(context);
              final scale = textScaler.scale(1.0);
              final crossAxisCount = scale >= 1.5 ? 2 : 3;
              final fontSize = theme.textTheme.bodySmall?.fontSize ?? 12;
              final lineHeight = theme.textTheme.bodySmall?.height ?? 1.33;
              final scaledLabelHeight =
                  textScaler.scale(fontSize) * lineHeight * 2;
              final minTileHeight =
                  Space.s * 2 + 36 + Space.s + scaledLabelHeight;
              final tileWidth =
                  (constraints.maxWidth -
                      Space.screen * 2 -
                      Space.s * (crossAxisCount - 1)) /
                  crossAxisCount;
              final tileHeight = math.max(tileWidth / 1.05, minTileHeight);

              return GridView.builder(
                padding: const EdgeInsets.fromLTRB(
                  Space.screen,
                  0,
                  Space.screen,
                  Space.l,
                ),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  mainAxisSpacing: Space.s,
                  crossAxisSpacing: Space.s,
                  mainAxisExtent: tileHeight,
                ),
                itemCount: operations.length,
                itemBuilder: (context, index) {
                  final operation = operations[index];
                  return Material(
                    color: theme.colorScheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(Space.m),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      key: Key('addOp-${operation.key}'),
                      onTap: () => _pick(operation),
                      child: Padding(
                        padding: const EdgeInsets.all(Space.s),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CatalogueIcon(operation, size: 36),
                            const SizedBox(height: Space.s),
                            Text(
                              operation.label(l10n),
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  /// R2, R3: the jobs of the operation, with the parts under them.
  Widget _jobs(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final operation = _operation!;
    final otherOn = _choice.other || operation == Operation.other;
    final carParts = _carParts;
    final entries = _carEntries;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _header(
          title: operation.label(l10n),
          icon: OperationIcon(operation, color: theme.colorScheme.primary),
          path: _fixed ? null : l10n.operationPath(operation.label(l10n)),
          back: !_fixed,
        ),
        const SizedBox(height: Space.s),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final job in operation.jobs) ...[
                  CheckboxListTile(
                    key: Key('job-${job.key}'),
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(job.label(l10n)),
                    value: _choice.jobs.contains(job),
                    onChanged: (on) => _toggle(job, on ?? false),
                  ),
                  if (job.isPart && _choice.jobs.contains(job))
                    _parts(context, job, carParts, entries),
                ],
                if (operation != Operation.other)
                  CheckboxListTile(
                    key: Key('job-${operation.key}-other'),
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
                      start: operation == Operation.other ? Space.screen : 56,
                      end: Space.screen,
                      top: Space.s,
                    ),
                    child: TextField(
                      key: Key('otherText-${operation.key}'),
                      controller: _otherText,
                      autofocus: operation == Operation.other,
                      textCapitalization: TextCapitalization.sentences,
                      maxLines: null,
                      decoration: InputDecoration(
                        labelText: l10n.workDoneOtherLabel(
                          operation.label(l10n),
                        ),
                      ),
                      onChanged: (_) => setState(() => _showMissing = false),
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
              key: Key('workDoneRequired-${operation.key}'),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.all(Space.screen),
          // Spec 0029, R1: one filled button, the one of what is open.
          child: Wrap(
            alignment: WrapAlignment.end,
            spacing: Space.s,
            runSpacing: Space.s,
            children: _newPart == null
                ? [
                    FilledButton(
                      key: const Key('jobsDone'),
                      onPressed: _done,
                      child: Text(l10n.jobsDone),
                    ),
                  ]
                : [
                    TextButton(
                      key: const Key('newPartCancel'),
                      // Spec 0029, R12: without asking.
                      onPressed: _closeForm,
                      child: Text(l10n.cancel),
                    ),
                    FilledButton(
                      key: const Key('newPartAdd'),
                      onPressed: _saving ? null : _addReference,
                      child: Text(l10n.partFittedAdd),
                    ),
                  ],
          ),
        ),
      ],
    );
  }

  /// R5 to R8, R10: under a checked job, the car's references of the job
  /// as chips, **+**, the form when open.
  Widget _parts(
    BuildContext context,
    Job job,
    List<PartReference> carParts,
    List<MaintenanceEntry> entries,
  ) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final checked = _choice.parts[job] ?? const <String>[];
    final own = PartsFitted.forJob(job, carParts, entries);
    // R8: a reference already linked under this job shows, whatever its
    // type.
    final linked = [
      for (final id in checked)
        if (!own.any((part) => part.id == id))
          ?carParts.where((part) => part.id == id).firstOrNull,
    ];
    final offered = [...linked, ...own];
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: 56,
        end: Space.screen,
        bottom: Space.s,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: Space.s,
            runSpacing: Space.s,
            children: [
              for (final part in offered)
                FilterChip(
                  key: Key('part-${job.key}-${part.id}'),
                  label: Text(
                    part.reads(l10n),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  selected: checked.contains(part.id),
                  // R5: checked, filled and with a tick.
                  showCheckmark: true,
                  onSelected: (_) => _tapPart(job, part.id),
                ),
              if (_newPart?.job != job)
                offered.isEmpty
                    ? ActionChip(
                        key: Key('partNew-${job.key}'),
                        avatar: const Icon(Icons.add, size: 18),
                        label: Text(l10n.partFittedNew),
                        onPressed: () => _dropThen(() => _openForm(job)),
                      )
                    // R7: "New reference" for screen readers.
                    : Tooltip(
                        message: l10n.partFittedNew,
                        child: ActionChip(
                          key: Key('partNew-${job.key}'),
                          label: const Icon(Icons.add, size: 18),
                          labelPadding: EdgeInsets.zero,
                          padding: const EdgeInsets.symmetric(
                            horizontal: Space.s,
                          ),
                          onPressed: () => _dropThen(() => _openForm(job)),
                        ),
                      ),
            ],
          ),
          if (_newPart case final form? when form.job == job)
            Padding(
              key: form.card,
              padding: const EdgeInsets.only(top: Space.s),
              child: _NewPartForm(
                key: Key('newPart-${job.key}'),
                part: form,
                onBrand: _openBrands,
                onClearBrand: () => setState(() => form.brand = ''),
              ),
            ),
          if (_added.contains(job))
            Padding(
              padding: const EdgeInsets.only(top: Space.s),
              child: Text(
                l10n.partFittedLater,
                key: Key('partFittedLater-${job.key}'),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The **New reference** form being filled (R9): kept by the sheet, so
/// that choosing a brand loses nothing (spec 0029, R9).
class _NewPart {
  _NewPart(this.job, {required this.onChanged, String? size})
    : _prefilled = size ?? '',
      first = TextEditingController(text: size) {
    first.addListener(onChanged);
    second.addListener(onChanged);
  }

  final Job job;
  final VoidCallback onChanged;

  /// The size filled in by the app (R11).
  final String _prefilled;

  final form = GlobalKey<FormState>();

  /// The form on screen, to scroll to it.
  final card = GlobalKey();

  /// Empty when none is chosen.
  String brand = '';

  /// The fields of [kind], in order.
  final TextEditingController first;
  final second = TextEditingController();

  PartKind get kind => PartKind.of(job);

  /// Spec 0029, R11, R12: whether something was typed or chosen; the size
  /// filled in by the app does not count.
  bool get typed =>
      brand.isNotEmpty ||
      first.text.trim() != _prefilled ||
      second.text.trim().isNotEmpty;

  /// The reference as filled, once the form is valid.
  PartReference part(String vehicleId) {
    String text(TextEditingController controller) => controller.text.trim();
    int? number(TextEditingController controller) =>
        int.tryParse(text(controller));
    return PartReference(
      id: RevizoIds.newId(),
      vehicleId: vehicleId,
      type: PartType.job(job),
      brand: brand,
      reference: kind == PartKind.other ? text(first) : '',
      tyreSize: kind == PartKind.tyre
          ? TyreSize.normalize(first.text) ?? ''
          : '',
      model: kind == PartKind.tyre ? text(second) : '',
      product: kind == PartKind.engineOil ? text(first) : '',
      viscosity: kind == PartKind.engineOil
          ? PartValues.listedOr(second.text, PartValues.viscosities)
          : '',
      bulbType: kind == PartKind.bulb
          ? PartValues.listedOr(first.text, PartValues.bulbTypes)
          : '',
      length: kind == PartKind.wiperBlade ? number(first) : null,
      secondLength: job == Job.frontWiperBlades ? number(second) : null,
      capacity: kind == PartKind.battery ? number(first) : null,
    );
  }

  void dispose() {
    first.dispose();
    second.dispose();
  }
}

/// R9 to R12: the short form of a new reference, in place. Its buttons are
/// in the sheet's bar (spec 0029, R1).
class _NewPartForm extends StatelessWidget {
  const _NewPartForm({
    super.key,
    required this.part,
    required this.onBrand,
    required this.onClearBrand,
  });

  final _NewPart part;
  final VoidCallback onBrand;
  final VoidCallback onClearBrand;

  /// A field of the form.
  Widget _field(
    String key,
    TextEditingController controller,
    String label, {
    String? hint,
    String? suffix,
    bool number = false,
    TextCapitalization capitalization = TextCapitalization.sentences,
    String? Function(String text)? validator,
  }) => Padding(
    padding: const EdgeInsets.only(top: Space.s),
    child: TextFormField(
      key: Key(key),
      controller: controller,
      keyboardType: number ? TextInputType.number : null,
      inputFormatters: number ? [FilteringTextInputFormatter.digitsOnly] : null,
      textCapitalization: capitalization,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        suffixText: suffix,
        errorMaxLines: 2,
      ),
      validator: validator == null
          ? null
          : (value) => validator((value ?? '').trim()),
    ),
  );

  String? Function(String) _required(AppLocalizations l10n) =>
      (text) => text.isEmpty ? l10n.errorRequired : null;

  /// A whole number between [min] and [max] (spec 0025, R3).
  String? Function(String) _whole(
    BuildContext context,
    int min,
    int max, {
    bool required = false,
  }) {
    final l10n = AppLocalizations.of(context);
    return (text) {
      if (text.isEmpty) return required ? l10n.errorRequired : null;
      return PartValues.whole(text, min, max) == null
          ? l10n.errorRange(
              formatWhole(context, min),
              formatWhole(context, max),
            )
          : null;
    };
  }

  /// Decisions, Q2: the fields that tell the reference apart.
  List<Widget> _kindFields(BuildContext context, AppLocalizations l10n) =>
      switch (part.kind) {
        PartKind.tyre => [
          _field(
            'partTyreSize',
            part.first,
            l10n.fieldTyreSize,
            hint: l10n.tyreSizeHint,
            capitalization: TextCapitalization.characters,
            validator: (text) => text.isEmpty
                ? l10n.errorRequired
                : TyreSize.normalize(text) == null
                ? l10n.errorTyreSize
                : null,
          ),
          _field(
            'partModel',
            part.second,
            l10n.fieldModel,
            hint: 'CrossClimate 2',
          ),
        ],
        PartKind.engineOil => [
          _field(
            'partProduct',
            part.first,
            l10n.fieldProduct,
            hint: 'Quartz Ineo ECS',
          ),
          _field(
            'partViscosity',
            part.second,
            l10n.fieldViscosity,
            hint: '5W-30',
            capitalization: TextCapitalization.characters,
            validator: _required(l10n),
          ),
        ],
        PartKind.bulb => [
          _field(
            'partBulbType',
            part.first,
            l10n.fieldBulbType,
            hint: 'H7',
            capitalization: TextCapitalization.characters,
            validator: _required(l10n),
          ),
        ],
        PartKind.wiperBlade => [
          _field(
            'partLength',
            part.first,
            l10n.fieldLength,
            suffix: 'mm',
            number: true,
            validator: _whole(
              context,
              PartValues.lengthMin,
              PartValues.lengthMax,
              required: true,
            ),
          ),
          if (part.job == Job.frontWiperBlades)
            _field(
              'partSecondLength',
              part.second,
              l10n.fieldPassengerLength,
              suffix: 'mm',
              number: true,
              validator: _whole(
                context,
                PartValues.lengthMin,
                PartValues.lengthMax,
              ),
            ),
        ],
        PartKind.battery => [
          _field(
            'partCapacity',
            part.first,
            l10n.fieldCapacity,
            suffix: 'Ah',
            number: true,
            validator: _whole(
              context,
              PartValues.capacityMin,
              PartValues.capacityMax,
              required: true,
            ),
          ),
        ],
        PartKind.other => [
          _field(
            'partReference',
            part.first,
            l10n.fieldReference,
            hint: l10n.referenceHint,
            capitalization: TextCapitalization.characters,
            validator: (text) => text.isEmpty ? l10n.errorReference : null,
          ),
        ],
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(Space.m),
      ),
      child: Padding(
        padding: const EdgeInsets.all(Space.m),
        child: Form(
          key: part.form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.partFittedNew, style: theme.textTheme.titleSmall),
              const SizedBox(height: Space.l),
              // Spec 0029, R5: a list, not a text field.
              PickerField(
                key: const Key('newPartBrand'),
                label: l10n.fieldBrand,
                value: part.brand,
                onTap: onBrand,
                onClear: onClearBrand,
              ),
              ..._kindFields(context, l10n),
            ],
          ),
        ),
      ),
    );
  }
}
