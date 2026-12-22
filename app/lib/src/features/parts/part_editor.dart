import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo_core/revizo_core.dart';

import '../../../l10n/app_localizations.dart';
import '../../catalogue/catalogue_visuals.dart';
import '../../catalogue/drawn_icons.dart';
import '../../data/providers.dart';
import '../../formatting/formats.dart';
import '../../theme/tokens.dart';
import '../../widgets/common.dart';
import '../../widgets/name_picker.dart';

/// Adds a part reference to a car, or edits one (spec 0007), with the
/// fields of its kind (spec 0025, R2). [job] sets the type when adding
/// from a maintenance (spec 0024, R2). Saved, it closes with the
/// reference's id.
class PartEditor extends ConsumerStatefulWidget {
  const PartEditor({super.key, this.vehicleId, this.partId, this.job});

  final String? vehicleId;
  final String? partId;
  final Job? job;

  @override
  ConsumerState<PartEditor> createState() => _PartEditorState();
}

class _PartEditorState extends ConsumerState<PartEditor> {
  final _form = GlobalKey<FormState>();
  final _brand = TextEditingController();
  final _reference = TextEditingController();
  final _notes = TextEditingController();
  final _tyreSize = TextEditingController();
  final _loadSpeed = TextEditingController();
  final _model = TextEditingController();
  final _product = TextEditingController();
  final _viscosity = TextEditingController();
  final _oilStandard = TextEditingController();
  final _bulbType = TextEditingController();
  final _length = TextEditingController();
  final _secondLength = TextEditingController();
  final _capacity = TextEditingController();
  final _coldCranking = TextEditingController();
  TyreSeason? _season;

  /// Whether the viscosity or bulb type is typed with **Other** (R3).
  bool _viscosityOther = false;
  bool _bulbOther = false;

  /// A job (spec 0023, R10); `null` until chosen, and for a reference
  /// logged before v0.6.0 whose type is not a job (R14).
  Job? _type;
  PartReference? _editing;
  String? _vehicleId;
  bool _loaded = false;
  bool _saving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    final garage = ref.read(garageProvider).value;
    final part = widget.partId == null ? null : garage?.part(widget.partId!);
    _editing = part;
    _vehicleId = part?.vehicleId ?? widget.vehicleId;
    if (part != null) {
      _type = part.type.job;
      _brand.text = part.brand;
      _reference.text = part.reference;
      _notes.text = part.notes;
      _tyreSize.text = part.tyreSize;
      _loadSpeed.text = part.loadSpeed;
      _model.text = part.model;
      _season = part.season;
      _product.text = part.product;
      _viscosity.text = part.viscosity;
      _viscosityOther =
          part.viscosity.isNotEmpty &&
          !PartValues.viscosities.contains(part.viscosity);
      _oilStandard.text = part.oilStandard;
      _bulbType.text = part.bulbType;
      _bulbOther =
          part.bulbType.isNotEmpty &&
          !PartValues.bulbTypes.contains(part.bulbType);
      _length.text = part.length?.toString() ?? '';
      _secondLength.text = part.secondLength?.toString() ?? '';
      _capacity.text = part.capacity?.toString() ?? '';
      _coldCranking.text = part.coldCranking?.toString() ?? '';
    } else if (widget.job case final job? when job.isPart) {
      _type = job;
    }
  }

  PartKind get _kind => PartKind.of(_type);

  /// The rows of the type list: each operation with parts, then its jobs
  /// that are parts (spec 0023, R10).
  static final List<(Operation, Job?)> _typeRows = [
    for (final operation in Operation.values)
      if (operation.jobs.any((job) => job.isPart)) ...[
        (operation, null),
        for (final job in operation.jobs)
          if (job.isPart) (operation, job),
      ],
  ];

  Future<void> _chooseBrand() async {
    final l10n = AppLocalizations.of(context);
    final garage = ref.read(garageProvider).value;
    final make = garage?.vehicle(_vehicleId ?? '')?.make ?? '';
    final parts = garage?.parts ?? const <PartReference>[];
    final brand = await showNamePicker(
      context,
      searchHint: l10n.searchBrand,
      noMatch: l10n.noBrandMatches,
      groups: (query) {
        // Spec 0025, R1: only the makers of the part, when it has some.
        final groups = PartBrands.groups(
          job: _type,
          parts: parts,
          query: query,
        );
        return [
          (title: l10n.brandsForPart, names: groups.forPart),
          (title: l10n.brandsUsed, names: groups.usedBefore),
          (title: l10n.brandsAll, names: groups.others),
        ];
      },
      // R6: the car maker's own part.
      header: (context, query, choose) =>
          make.isEmpty || !NameSearch.matches(make, query)
          ? null
          : ListTile(
              key: const Key('brandOriginal'),
              leading: const Icon(Icons.verified_outlined),
              title: Text(l10n.brandOriginal(make)),
              onTap: () => choose(make),
            ),
      // R3: a brand that is not listed.
      footer: (context, query, choose) => ListTile(
        key: const Key('brandOther'),
        leading: const Icon(Icons.edit_outlined),
        title: Text(l10n.brandOther),
        onTap: () async {
          final typed = await _typeBrand(context, query);
          if (typed != null) choose(typed);
        },
      ),
    );
    if (brand == null || !mounted) return;
    setState(() => _brand.text = brand);
  }

  /// The dialog of Other: a brand of 40 characters at most (R3), stored
  /// as the listed name when it reads as one (R4).
  Future<String?> _typeBrand(BuildContext context, String initial) =>
      showDialog<String>(
        context: context,
        builder: (context) => _OtherBrandDialog(initial: initial),
      );

  @override
  void dispose() {
    for (final controller in [
      _brand,
      _reference,
      _notes,
      _tyreSize,
      _loadSpeed,
      _model,
      _product,
      _viscosity,
      _oilStandard,
      _bulbType,
      _length,
      _secondLength,
      _capacity,
      _coldCranking,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate() || _saving) return;
    final kind = _kind;
    String only(PartKind of, TextEditingController text) =>
        kind == of ? text.text.trim() : '';
    int? number(PartKind of, TextEditingController text) =>
        kind == of ? int.tryParse(text.text.trim()) : null;
    final part = PartReference(
      id: _editing?.id ?? RevizoIds.newId(),
      vehicleId: _vehicleId!,
      type: PartType.job(_type!),
      // R2, R7: a tyre has no reference, unless one was kept from before.
      reference: kind.hasReference || _reference.text.trim().isNotEmpty
          ? _reference.text.trim()
          : '',
      brand: _brand.text.trim(),
      notes: _notes.text.trim(),
      tyreSize: kind == PartKind.tyre
          ? TyreSize.normalize(_tyreSize.text) ?? ''
          : '',
      loadSpeed: kind == PartKind.tyre
          ? LoadSpeedIndex.normalize(_loadSpeed.text) ?? ''
          : '',
      model: only(PartKind.tyre, _model),
      season: kind == PartKind.tyre ? _season : null,
      product: only(PartKind.engineOil, _product),
      viscosity: only(PartKind.engineOil, _viscosity),
      oilStandard: only(PartKind.engineOil, _oilStandard),
      bulbType: only(PartKind.bulb, _bulbType),
      length: number(PartKind.wiperBlade, _length),
      secondLength: _type == Job.frontWiperBlades
          ? number(PartKind.wiperBlade, _secondLength)
          : null,
      capacity: number(PartKind.battery, _capacity),
      coldCranking: number(PartKind.battery, _coldCranking),
    );
    setState(() => _saving = true);
    await ref.read(repositoryProvider).savePart(part);
    if (mounted) context.pop(part.id);
  }

  /// A text field of the part.
  Widget _text(
    String key,
    TextEditingController controller,
    String label, {
    String? hint,
    String? suffix,
    bool number = false,
    TextCapitalization capitalization = TextCapitalization.sentences,
    String? Function(String text)? validator,
  }) => Padding(
    padding: const EdgeInsets.only(top: Space.m),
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

  /// A whole number between [min] and [max] (R3), [required] or not.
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

  /// A value picked from [values], or typed with **Other** (R3).
  List<Widget> _listed({
    required String key,
    required String label,
    required List<String> values,
    required TextEditingController controller,
    required bool other,
    required ValueChanged<bool> onOther,
  }) {
    final l10n = AppLocalizations.of(context);
    const otherValue = '';
    final current = other
        ? otherValue
        : values.contains(controller.text)
        ? controller.text
        : null;
    return [
      const SizedBox(height: Space.m),
      DropdownButtonFormField<String>(
        key: Key(key),
        initialValue: current,
        isExpanded: true,
        decoration: InputDecoration(labelText: label),
        items: [
          for (final value in values)
            DropdownMenuItem(
              key: Key('$key-$value'),
              value: value,
              child: Text(value),
            ),
          DropdownMenuItem(
            key: Key('$key-other'),
            value: otherValue,
            child: Text(l10n.jobOther),
          ),
        ],
        validator: (_) => controller.text.trim().isEmpty && !other
            ? l10n.errorRequired
            : null,
        onChanged: (value) => setState(() {
          if (value == otherValue) {
            controller.clear();
            onOther(true);
          } else {
            controller.text = value ?? '';
            onOther(false);
          }
        }),
      ),
      if (other)
        _text(
          '$key-text',
          controller,
          label,
          capitalization: TextCapitalization.characters,
          validator: (text) => text.isEmpty ? l10n.errorRequired : null,
        ),
    ];
  }

  Widget _brandField(AppLocalizations l10n) => Padding(
    padding: const EdgeInsets.only(top: Space.m),
    child: PickerField(
      key: const Key('partBrand'),
      label: l10n.fieldBrand,
      value: _brand.text,
      onTap: _chooseBrand,
      onClear: () => setState(_brand.clear),
    ),
  );

  /// **Reference**: required for the kinds without fields of their own;
  /// shown for a tyre only when one was kept from before (R2, R7).
  Widget? _referenceField(AppLocalizations l10n) {
    final kind = _kind;
    if (!kind.hasReference && _reference.text.trim().isEmpty) return null;
    return _text(
      'partReference',
      _reference,
      l10n.fieldReference,
      hint: kind.requiresReference ? l10n.referenceHint : null,
      capitalization: TextCapitalization.characters,
      validator: kind.requiresReference
          ? (text) => text.isEmpty ? l10n.errorReference : null
          : null,
    );
  }

  /// The fields of the type's kind, after **Type** (R2).
  List<Widget> _kindFields(AppLocalizations l10n) {
    final reference = _referenceField(l10n);
    return switch (_kind) {
      PartKind.tyre => [
        _text(
          'partTyreSize',
          _tyreSize,
          l10n.fieldTyreSize,
          hint: l10n.tyreSizeHint,
          capitalization: TextCapitalization.characters,
          validator: (text) => text.isEmpty
              ? l10n.errorRequired
              : TyreSize.normalize(text) == null
              ? l10n.errorTyreSize
              : null,
        ),
        _text(
          'partLoadSpeed',
          _loadSpeed,
          l10n.fieldLoadSpeed,
          hint: '91V',
          capitalization: TextCapitalization.characters,
          validator: (text) =>
              text.isNotEmpty && LoadSpeedIndex.normalize(text) == null
              ? l10n.errorLoadSpeed
              : null,
        ),
        _brandField(l10n),
        _text('partModel', _model, l10n.fieldModel, hint: 'CrossClimate 2'),
        const SizedBox(height: Space.m),
        Text(l10n.fieldSeason, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: Space.s),
        SegmentedButton<TyreSeason>(
          key: const Key('partSeason'),
          segments: [
            for (final season in TyreSeason.values)
              ButtonSegment(value: season, label: Text(season.label(l10n))),
          ],
          selected: {?_season},
          emptySelectionAllowed: true,
          showSelectedIcon: false,
          onSelectionChanged: (selection) =>
              setState(() => _season = selection.firstOrNull),
        ),
        ?reference,
      ],
      PartKind.engineOil => [
        _brandField(l10n),
        _text(
          'partProduct',
          _product,
          l10n.fieldProduct,
          hint: 'Quartz Ineo ECS',
        ),
        ..._listed(
          key: 'partViscosity',
          label: l10n.fieldViscosity,
          values: PartValues.viscosities,
          controller: _viscosity,
          other: _viscosityOther,
          onOther: (other) => _viscosityOther = other,
        ),
        _text(
          'partOilStandard',
          _oilStandard,
          l10n.fieldOilStandard,
          hint: 'ACEA C3, VW 504 00',
          capitalization: TextCapitalization.characters,
        ),
        ?reference,
      ],
      PartKind.bulb => [
        ..._listed(
          key: 'partBulbType',
          label: l10n.fieldBulbType,
          values: PartValues.bulbTypes,
          controller: _bulbType,
          other: _bulbOther,
          onOther: (other) => _bulbOther = other,
        ),
        _brandField(l10n),
        ?reference,
      ],
      PartKind.wiperBlade => [
        _text(
          'partLength',
          _length,
          l10n.fieldLength,
          suffix: 'mm',
          number: true,
          validator: _whole(
            PartValues.lengthMin,
            PartValues.lengthMax,
            required: true,
          ),
        ),
        if (_type == Job.frontWiperBlades)
          _text(
            'partSecondLength',
            _secondLength,
            l10n.fieldPassengerLength,
            suffix: 'mm',
            number: true,
            validator: _whole(PartValues.lengthMin, PartValues.lengthMax),
          ),
        _brandField(l10n),
        ?reference,
      ],
      PartKind.battery => [
        _text(
          'partCapacity',
          _capacity,
          l10n.fieldCapacity,
          suffix: 'Ah',
          number: true,
          validator: _whole(
            PartValues.capacityMin,
            PartValues.capacityMax,
            required: true,
          ),
        ),
        _text(
          'partColdCranking',
          _coldCranking,
          l10n.fieldColdCranking,
          suffix: 'A',
          number: true,
          validator: _whole(
            PartValues.coldCrankingMin,
            PartValues.coldCrankingMax,
          ),
        ),
        _brandField(l10n),
        ?reference,
      ],
      PartKind.other => [?reference, _brandField(l10n)],
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final garage = ref.watch(garageProvider).value;
    final vehicle = garage?.vehicle(_vehicleId ?? '');
    if (garage == null || vehicle == null) {
      return GoneScreen(
        widget.partId == null ? l10n.vehicleNotFound : l10n.partNotFound,
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(_editing == null ? l10n.partNewTitle : l10n.partEditTitle),
      ),
      body: SafeArea(
        child: Form(
          key: _form,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Space.screen),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Spec 0023, R10: the jobs, grouped under their operation.
                DropdownButtonFormField<Job>(
                  key: const Key('partType'),
                  initialValue: _type,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l10n.fieldPartType),
                  // Chosen: the operation's icon, "Brakes: Front pads".
                  selectedItemBuilder: (context) => [
                    for (final (operation, job) in _typeRows)
                      job == null
                          ? const SizedBox.shrink()
                          : Row(
                              children: [
                                OperationIcon(operation, size: 20),
                                const SizedBox(width: Space.m),
                                Flexible(
                                  child: Text(
                                    l10n.operationJobs(
                                      operation.label(l10n),
                                      job.label(l10n),
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                  ],
                  items: [
                    for (final (operation, job) in _typeRows)
                      if (job == null)
                        DropdownMenuItem<Job>(
                          enabled: false,
                          child: Row(
                            children: [
                              OperationIcon(operation, size: 20),
                              const SizedBox(width: Space.m),
                              Flexible(
                                child: Text(
                                  operation.label(l10n),
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        DropdownMenuItem(
                          key: Key('partType-${job.key}'),
                          value: job,
                          child: Padding(
                            padding: const EdgeInsets.only(left: 20 + Space.m),
                            child: Text(job.label(l10n)),
                          ),
                        ),
                  ],
                  validator: (value) =>
                      value == null ? l10n.fieldPartType : null,
                  onChanged: (item) => setState(() => _type = item),
                ),
                ..._kindFields(l10n),
                const SizedBox(height: Space.m),
                TextFormField(
                  key: const Key('partNotes'),
                  controller: _notes,
                  maxLines: null,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: l10n.fieldNotes,
                    hintText: l10n.partNotesHint,
                  ),
                ),
                const SizedBox(height: Space.xl),
                FilledButton(
                  key: const Key('savePart'),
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

class _OtherBrandDialog extends StatefulWidget {
  const _OtherBrandDialog({required this.initial});

  final String initial;

  @override
  State<_OtherBrandDialog> createState() => _OtherBrandDialogState();
}

class _OtherBrandDialogState extends State<_OtherBrandDialog> {
  late final _text = TextEditingController(text: widget.initial);
  bool _showError = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _confirm() {
    if (_text.text.trim().isEmpty) {
      setState(() => _showError = true);
      return;
    }
    Navigator.of(context).pop(PartBrands.normalize(_text.text));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.fieldBrand),
      content: TextField(
        key: const Key('otherBrand'),
        controller: _text,
        autofocus: true,
        maxLength: 40,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(
          labelText: l10n.fieldBrand,
          errorText: _showError ? l10n.errorBrandEmpty : null,
        ),
        onChanged: (_) {
          if (_showError) setState(() => _showError = false);
        },
        onSubmitted: (_) => _confirm(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        TextButton(
          key: const Key('otherBrandOk'),
          onPressed: _confirm,
          child: Text(l10n.ok),
        ),
      ],
    );
  }
}
