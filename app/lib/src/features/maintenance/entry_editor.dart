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
import 'garage_name_field.dart';

/// Adds a maintenance to a car, or edits one (spec 0006). Give
/// [vehicleId] to add, [entryId] to edit.
class EntryEditor extends ConsumerStatefulWidget {
  const EntryEditor({
    super.key,
    this.vehicleId,
    this.entryId,
    this.test = false,
  });

  final String? vehicleId;
  final String? entryId;

  /// A new roadworthiness test, passed (spec 0016, R2).
  final bool test;

  @override
  ConsumerState<EntryEditor> createState() => _EntryEditorState();
}

class _EntryEditorState extends ConsumerState<EntryEditor> {
  final _form = GlobalKey<FormState>();
  final _mileage = TextEditingController();
  final _description = TextEditingController();
  final _cost = TextEditingController();
  final _garage = TextEditingController();
  final _notes = TextEditingController();
  final _operations = <CatalogueItem>[];
  late CalendarDate _date;
  Performer _performer = Performer.garage;
  RoadworthinessResult? _testResult;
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
      _operations.addAll(entry.operations);
      _description.text = entry.description;
      if (entry.cost != null) {
        _cost.text = formatMoneyInput(context, entry.cost!);
      }
      _performer = entry.performer;
      _garage.text = entry.garageName;
      _notes.text = entry.notes;
      _testResult = entry.testResult;
    } else if (_vehicle != null) {
      _mileage.text = formatMileageInput(context, _vehicle!.mileage);
    }
    if (entry == null && widget.test) {
      _operations.add(CatalogueItem.roadworthinessTest);
      _testResult = RoadworthinessResult.passed;
    }
    _mileage.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    for (final controller in [_mileage, _description, _cost, _garage, _notes]) {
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
    final empty = _operations.isEmpty && _description.text.trim().isEmpty;
    setState(() => _showEmptyError = empty);
    if (!_form.currentState!.validate() || empty || _saving) return;
    final vehicle = _vehicle!;
    final entry = MaintenanceEntry(
      id: _editing?.id ?? RevizoIds.newId(),
      vehicleId: vehicle.id,
      date: _date,
      mileage: Mileage.tryParse(_mileage.text)!,
      operations: List.of(_operations),
      description: _description.text.trim(),
      cost: _parsedCost(),
      performer: _performer,
      garageName: _performer == Performer.garage ? _garage.text.trim() : '',
      notes: _notes.text.trim(),
      testResult: _operations.contains(CatalogueItem.roadworthinessTest)
          ? _testResult
          : null,
    );
    setState(() => _saving = true);
    await ref.read(repositoryProvider).saveEntry(entry);
    if (mounted) context.pop();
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
                    for (final item in CatalogueItem.values)
                      FilterChip(
                        key: Key('op-${item.key}'),
                        avatar: Icon(
                          item.icon,
                          size: 18,
                          color: _operations.contains(item)
                              ? theme.colorScheme.onPrimary
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                        label: Text(item.label(l10n)),
                        selected: _operations.contains(item),
                        onSelected: (selected) => setState(() {
                          if (selected) {
                            _operations.add(item);
                          } else {
                            _operations.remove(item);
                          }
                          // Spec 0016, R3: a new test is passed by default.
                          if (item == CatalogueItem.roadworthinessTest) {
                            _testResult = selected && _editing == null
                                ? RoadworthinessResult.passed
                                : selected
                                ? _testResult
                                : null;
                          }
                          _showEmptyError = false;
                        }),
                      ),
                  ],
                ),
                if (_operations.contains(CatalogueItem.roadworthinessTest)) ...[
                  const SizedBox(height: Space.l),
                  // Spec 0016, R3.
                  DropdownButtonFormField<RoadworthinessResult?>(
                    key: const Key('testResult'),
                    initialValue: _testResult,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: l10n.testResult),
                    items: [
                      DropdownMenuItem(
                        value: null,
                        child: Text(l10n.testResultNone),
                      ),
                      for (final result in RoadworthinessResult.values)
                        DropdownMenuItem(
                          value: result,
                          child: Text(result.label(l10n)),
                        ),
                    ],
                    onChanged: (result) => setState(() => _testResult = result),
                  ),
                ],
                const SizedBox(height: Space.l),
                TextFormField(
                  key: const Key('entryDescription'),
                  controller: _description,
                  textCapitalization: TextCapitalization.sentences,
                  maxLines: null,
                  decoration: InputDecoration(
                    labelText: l10n.fieldDescription,
                    hintText: l10n.descriptionHint,
                    errorText: _showEmptyError ? l10n.errorEntryEmpty : null,
                    errorMaxLines: 2,
                  ),
                  onChanged: (_) {
                    if (_showEmptyError) {
                      setState(() => _showEmptyError = false);
                    }
                  },
                ),
                const SizedBox(height: Space.m),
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
