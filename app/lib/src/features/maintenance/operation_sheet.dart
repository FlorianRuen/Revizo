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

  /// The job whose **New reference** form is open (R9), one at a time.
  Job? _formJob;

  /// The jobs that got a new reference here: they show the line of R10.
  final _added = <Job>{};

  /// R4: opened from a card, the operation cannot be changed.
  bool get _fixed => widget.operation != null;

  @override
  void dispose() {
    _otherText.dispose();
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

  /// R2: back to the grid; the operation not validated is dropped, and
  /// an open form with it (R12).
  void _back() => setState(() {
    _operation = null;
    _choice = const JobsChoice();
    _otherText.clear();
    _showMissing = false;
    _formJob = null;
    _added.clear();
  });

  /// R6: a job checked starts with its last fitted reference.
  void _toggle(Job job, bool on) => setState(() {
    _showMissing = false;
    if (!on && _formJob == job) _formJob = null;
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

  /// R10: the new reference, checked in place of the one before.
  void _newReference(Job job, String id) => setState(() {
    _formJob = null;
    _added.add(job);
    _choice = _choice.copyWith(
      parts: {
        ..._choice.parts,
        job: [id],
      },
    );
  });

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
    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: SizedBox(
        // R1: nearly the screen's height, the same for both steps.
        height: (media.size.height - media.viewInsets.bottom) * 0.9,
        child: _operation == null ? _grid(context) : _jobs(context),
      ),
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
          child: GridView.count(
            crossAxisCount: 3,
            mainAxisSpacing: Space.s,
            crossAxisSpacing: Space.s,
            childAspectRatio: 1.05,
            padding: const EdgeInsets.fromLTRB(
              Space.screen,
              0,
              Space.screen,
              Space.l,
            ),
            children: [
              for (final operation in operations)
                Material(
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
                ),
            ],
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
        Padding(
          padding: EdgeInsetsDirectional.only(
            start: _fixed ? Space.screen : Space.s,
            end: Space.screen,
          ),
          child: Row(
            children: [
              if (!_fixed)
                IconButton(
                  key: const Key('operationBack'),
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  icon: const Icon(Icons.arrow_back),
                  onPressed: _back,
                ),
              OperationIcon(operation, color: theme.colorScheme.primary),
              const SizedBox(width: Space.m),
              Expanded(
                child: Text(
                  operation.label(l10n),
                  style: theme.textTheme.titleLarge,
                ),
              ),
            ],
          ),
        ),
        if (!_fixed)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Space.screen,
              Space.xs,
              Space.screen,
              0,
            ),
            child: Text(
              l10n.operationPath(operation.label(l10n)),
              key: const Key('operationPath'),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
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
              if (_formJob != job)
                offered.isEmpty
                    ? ActionChip(
                        key: Key('partNew-${job.key}'),
                        avatar: const Icon(Icons.add, size: 18),
                        label: Text(l10n.partFittedNew),
                        onPressed: () => setState(() => _formJob = job),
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
                          onPressed: () => setState(() => _formJob = job),
                        ),
                      ),
            ],
          ),
          if (_formJob == job)
            Padding(
              padding: const EdgeInsets.only(top: Space.s),
              child: _NewPartForm(
                key: Key('newPart-${job.key}'),
                vehicleId: widget.vehicleId,
                job: job,
                onCancel: () => setState(() => _formJob = null),
                onAdded: (id) => _newReference(job, id),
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

/// R9 to R12: the short form of a new reference of [job], in place.
class _NewPartForm extends ConsumerStatefulWidget {
  const _NewPartForm({
    super.key,
    required this.vehicleId,
    required this.job,
    required this.onCancel,
    required this.onAdded,
  });

  final String vehicleId;
  final Job job;
  final VoidCallback onCancel;
  final ValueChanged<String> onAdded;

  @override
  ConsumerState<_NewPartForm> createState() => _NewPartFormState();
}

class _NewPartFormState extends ConsumerState<_NewPartForm> {
  final _form = GlobalKey<FormState>();
  final _brand = TextEditingController();
  final _first = TextEditingController();
  final _second = TextEditingController();
  final _third = TextEditingController();
  bool _saving = false;

  PartKind get _kind => PartKind.of(widget.job);

  @override
  void initState() {
    super.initState();
    _brand.addListener(() => setState(() {}));
    // R11: a tyre starts with the car's size for that axle.
    if (_kind == PartKind.tyre) {
      final garage = ref.read(garageProvider).value;
      final size = CarTyres.sizeFor(
        widget.job,
        [
          for (final part in garage?.parts ?? const <PartReference>[])
            if (part.vehicleId == widget.vehicleId) part,
        ],
        [
          for (final entry in garage?.entries ?? const <MaintenanceEntry>[])
            if (entry.vehicleId == widget.vehicleId) entry,
        ],
      );
      if (size != null) _first.text = size;
    }
  }

  @override
  void dispose() {
    for (final controller in [_brand, _first, _second, _third]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _add() async {
    if (_saving || !_form.currentState!.validate()) return;
    final kind = _kind;
    String text(TextEditingController controller) => controller.text.trim();
    int? number(TextEditingController controller) =>
        int.tryParse(text(controller));
    final brand = text(_brand);
    final part = PartReference(
      id: RevizoIds.newId(),
      vehicleId: widget.vehicleId,
      type: PartType.job(widget.job),
      brand: brand.isEmpty ? '' : PartBrands.normalize(brand),
      reference: kind == PartKind.other ? text(_first) : '',
      tyreSize: kind == PartKind.tyre
          ? TyreSize.normalize(_first.text) ?? ''
          : '',
      model: kind == PartKind.tyre ? text(_second) : '',
      product: kind == PartKind.engineOil ? text(_first) : '',
      viscosity: kind == PartKind.engineOil
          ? PartValues.listedOr(_second.text, PartValues.viscosities)
          : '',
      bulbType: kind == PartKind.bulb
          ? PartValues.listedOr(_first.text, PartValues.bulbTypes)
          : '',
      length: kind == PartKind.wiperBlade ? number(_first) : null,
      secondLength: widget.job == Job.frontWiperBlades ? number(_second) : null,
      capacity: kind == PartKind.battery ? number(_first) : null,
    );
    setState(() => _saving = true);
    await ref.read(repositoryProvider).savePart(part);
    if (mounted) widget.onAdded(part.id);
  }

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
  String? Function(String) _whole(int min, int max, {bool required = false}) {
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
  List<Widget> _kindFields(AppLocalizations l10n) => switch (_kind) {
    PartKind.tyre => [
      _field(
        'partTyreSize',
        _first,
        l10n.fieldTyreSize,
        hint: l10n.tyreSizeHint,
        capitalization: TextCapitalization.characters,
        validator: (text) => text.isEmpty
            ? l10n.errorRequired
            : TyreSize.normalize(text) == null
            ? l10n.errorTyreSize
            : null,
      ),
      _field('partModel', _second, l10n.fieldModel, hint: 'CrossClimate 2'),
    ],
    PartKind.engineOil => [
      _field('partProduct', _first, l10n.fieldProduct, hint: 'Quartz Ineo ECS'),
      _field(
        'partViscosity',
        _second,
        l10n.fieldViscosity,
        hint: '5W-30',
        capitalization: TextCapitalization.characters,
        validator: _required(l10n),
      ),
    ],
    PartKind.bulb => [
      _field(
        'partBulbType',
        _first,
        l10n.fieldBulbType,
        hint: 'H7',
        capitalization: TextCapitalization.characters,
        validator: _required(l10n),
      ),
    ],
    PartKind.wiperBlade => [
      _field(
        'partLength',
        _first,
        l10n.fieldLength,
        suffix: 'mm',
        number: true,
        validator: _whole(
          PartValues.lengthMin,
          PartValues.lengthMax,
          required: true,
        ),
      ),
      if (widget.job == Job.frontWiperBlades)
        _field(
          'partSecondLength',
          _second,
          l10n.fieldPassengerLength,
          suffix: 'mm',
          number: true,
          validator: _whole(PartValues.lengthMin, PartValues.lengthMax),
        ),
    ],
    PartKind.battery => [
      _field(
        'partCapacity',
        _first,
        l10n.fieldCapacity,
        suffix: 'Ah',
        number: true,
        validator: _whole(
          PartValues.capacityMin,
          PartValues.capacityMax,
          required: true,
        ),
      ),
    ],
    PartKind.other => [
      _field(
        'partReference',
        _first,
        l10n.fieldReference,
        hint: l10n.referenceHint,
        capitalization: TextCapitalization.characters,
        validator: (text) => text.isEmpty ? l10n.errorReference : null,
      ),
    ],
  };

  /// Decisions, Q3: before typing, the original part and the brands for
  /// this part; typing, the brands of the list that match.
  List<({String name, String label})> _brands(AppLocalizations l10n) {
    final garage = ref.watch(garageProvider).value;
    final make = garage?.vehicle(widget.vehicleId)?.make ?? '';
    final query = _brand.text.trim();
    // Not the brands already used: no parts given.
    final groups = PartBrands.groups(
      job: widget.job,
      parts: const [],
      query: query,
    );
    // Before typing, only the brands for this part (Decisions, Q3).
    final names = [...groups.forPart, if (query.isNotEmpty) ...groups.others];
    if (query.isNotEmpty && names.any((name) => name == query)) return [];
    return [
      if (make.isNotEmpty && NameSearch.matches(make, query))
        (name: make, label: l10n.brandOriginal(make)),
      for (final name in names.take(8)) (name: name, label: name),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final brands = _brands(l10n);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(Space.m),
      ),
      child: Padding(
        padding: const EdgeInsets.all(Space.m),
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.partFittedNew, style: theme.textTheme.titleSmall),
              _field(
                'newPartBrand',
                _brand,
                l10n.fieldBrand,
                capitalization: TextCapitalization.words,
              ),
              if (brands.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: Space.s),
                  child: Wrap(
                    spacing: Space.s,
                    runSpacing: Space.s,
                    children: [
                      for (final brand in brands)
                        ActionChip(
                          key: Key('brand-${brand.name}'),
                          label: Text(brand.label),
                          onPressed: () {
                            _brand.text = brand.name;
                            _brand.selection = TextSelection.collapsed(
                              offset: brand.name.length,
                            );
                          },
                        ),
                    ],
                  ),
                ),
              ..._kindFields(l10n),
              const SizedBox(height: Space.s),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    key: const Key('newPartCancel'),
                    onPressed: widget.onCancel,
                    child: Text(l10n.cancel),
                  ),
                  const SizedBox(width: Space.s),
                  FilledButton(
                    key: const Key('newPartAdd'),
                    onPressed: _saving ? null : _add,
                    child: Text(l10n.partFittedAdd),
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
