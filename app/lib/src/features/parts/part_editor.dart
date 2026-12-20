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
import '../../widgets/name_picker.dart';

/// Adds a part reference to a car, or edits one (spec 0007). [entryId]
/// pre-fills "Fitted during" when adding from a maintenance.
class PartEditor extends ConsumerStatefulWidget {
  const PartEditor({super.key, this.vehicleId, this.partId, this.entryId});

  final String? vehicleId;
  final String? partId;
  final String? entryId;

  @override
  ConsumerState<PartEditor> createState() => _PartEditorState();
}

class _PartEditorState extends ConsumerState<PartEditor> {
  final _form = GlobalKey<FormState>();
  final _brand = TextEditingController();
  final _reference = TextEditingController();
  final _notes = TextEditingController();

  /// A job (spec 0023, R10); `null` until chosen, and for a reference
  /// logged before v0.6.0 whose type is not a job (R14).
  Job? _type;
  String? _maintenanceId;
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
      _maintenanceId = part.maintenanceId;
    } else if (widget.entryId != null) {
      _maintenanceId = widget.entryId;
      // Suggest the first job of the maintenance that is a part.
      final entry = garage?.entry(widget.entryId!);
      _type = entry?.allJobs
          .map((job) => job.job)
          .where((job) => job != null && job.isPart)
          .firstOrNull;
    }
  }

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
    _brand.dispose();
    _reference.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate() || _saving) return;
    final part = PartReference(
      id: _editing?.id ?? RevizoIds.newId(),
      vehicleId: _vehicleId!,
      type: PartType.job(_type!),
      reference: _reference.text.trim(),
      brand: _brand.text.trim(),
      notes: _notes.text.trim(),
      maintenanceId: _maintenanceId,
    );
    setState(() => _saving = true);
    await ref.read(repositoryProvider).savePart(part);
    if (mounted) context.pop();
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
    final entries = garage.timelineOf(vehicle.id);
    if (_maintenanceId != null && garage.entry(_maintenanceId!) == null) {
      _maintenanceId = null;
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
                                Icon(operation.icon, size: 20),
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
                              Icon(operation.icon, size: 20),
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
                const SizedBox(height: Space.m),
                TextFormField(
                  key: const Key('partReference'),
                  controller: _reference,
                  textCapitalization: TextCapitalization.characters,
                  decoration: InputDecoration(
                    labelText: l10n.fieldReference,
                    hintText: l10n.referenceHint,
                  ),
                  validator: (value) =>
                      (value ?? '').trim().isEmpty ? l10n.errorReference : null,
                ),
                const SizedBox(height: Space.m),
                PickerField(
                  key: const Key('partBrand'),
                  label: l10n.fieldBrand,
                  value: _brand.text,
                  onTap: _chooseBrand,
                  onClear: () => setState(_brand.clear),
                ),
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
                const SizedBox(height: Space.m),
                DropdownButtonFormField<String?>(
                  key: const Key('partEntry'),
                  initialValue: _maintenanceId,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: l10n.fieldFittedDuring,
                  ),
                  items: [
                    DropdownMenuItem(value: null, child: Text(l10n.fittedNone)),
                    for (final entry in entries)
                      DropdownMenuItem(
                        value: entry.id,
                        child: Text(
                          l10n.entryOn(
                            formatDate(context, entry.date),
                            formatMileage(context, entry.mileage),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (id) => setState(() => _maintenanceId = id),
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
