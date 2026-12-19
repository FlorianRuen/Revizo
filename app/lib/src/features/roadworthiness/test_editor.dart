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

/// Logs a roadworthiness test or the re-inspection of a failed one, or
/// edits one (spec 0019, R1, R3). Give [vehicleId] to add a test, with
/// [reinspectionOf] for a re-inspection; [testId] to edit.
class TestEditor extends ConsumerStatefulWidget {
  const TestEditor({
    super.key,
    this.vehicleId,
    this.testId,
    this.reinspectionOf,
  });

  final String? vehicleId;
  final String? testId;
  final String? reinspectionOf;

  @override
  ConsumerState<TestEditor> createState() => _TestEditorState();
}

class _TestEditorState extends ConsumerState<TestEditor> {
  final _form = GlobalKey<FormState>();
  final _mileage = TextEditingController();
  final _centre = TextEditingController();
  final _location = TextEditingController();
  final _cost = TextEditingController();
  final _notes = TextEditingController();
  late CalendarDate _date;
  RoadworthinessResult _result = RoadworthinessResult.passed;

  /// Spec 0018, R6: the car's roadworthiness test reminder.
  bool _remind = false;
  bool _loaded = false;
  bool _saving = false;
  Vehicle? _vehicle;
  RoadworthinessTest? _editing;

  /// The failed test a re-inspection belongs to.
  String? _reinspectionOf;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    final garage = ref.read(garageProvider).value;
    _date = ref.read(clockProvider)();
    final test = widget.testId == null ? null : garage?.test(widget.testId!);
    _editing = test;
    _vehicle = garage?.vehicle(test?.vehicleId ?? widget.vehicleId ?? '');
    _reinspectionOf = test?.reinspectionOf ?? widget.reinspectionOf;
    if (test != null) {
      _date = test.date;
      _mileage.text = formatMileageInput(context, test.mileage);
      _result = test.result;
      _centre.text = test.centre;
      _location.text = test.location;
      if (test.cost != null) _cost.text = formatMoneyInput(context, test.cost!);
      _notes.text = test.notes;
    } else if (_vehicle != null) {
      _mileage.text = formatMileageInput(context, _vehicle!.mileage);
      // R3: a re-inspection is usually at the same centre.
      final failed = _reinspectionOf == null
          ? null
          : garage?.test(_reinspectionOf!);
      if (failed != null) {
        _centre.text = failed.centre;
        _location.text = failed.location;
      }
    }
    _remind = _vehicle?.remindRoadworthiness ?? false;
    _mileage.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    for (final controller in [_mileage, _centre, _location, _cost, _notes]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(_date.year, _date.month, _date.day),
      firstDate: DateTime(1900),
      // A test is never in the future, like a maintenance (spec 0006).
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
    if (!_form.currentState!.validate() || _saving) return;
    final vehicle = _vehicle!;
    final test = RoadworthinessTest(
      id: _editing?.id ?? RevizoIds.newId(),
      vehicleId: vehicle.id,
      date: _date,
      mileage: Mileage.tryParse(_mileage.text)!,
      result: _result,
      centre: _centre.text.trim(),
      location: _location.text.trim(),
      cost: _parsedCost(),
      notes: _notes.text.trim(),
      reinspectionOf: _reinspectionOf,
    );
    setState(() => _saving = true);
    final repository = ref.read(repositoryProvider);
    // The car's setting first: saving the test then raises its mileage (R4).
    if (_remind != vehicle.remindRoadworthiness) {
      final saved = ref.read(garageProvider).value?.vehicle(vehicle.id);
      await repository.saveVehicle(
        (saved ?? vehicle).copyWith(remindRoadworthiness: _remind),
      );
    }
    await repository.saveTest(test);
    if (mounted) context.pop();
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final test = _editing!;
    final confirmed = await confirmDelete(
      context,
      title: test.isReinspection
          ? l10n.reinspectionDeleteConfirm
          : l10n.testDeleteConfirm,
      body: '',
    );
    if (!confirmed || !mounted) return;
    final repository = ref.read(repositoryProvider);
    context.pop();
    await repository.deleteTest(test.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final vehicle = _vehicle;
    if (vehicle == null) {
      return GoneScreen(
        widget.testId == null ? l10n.vehicleNotFound : l10n.testNotFound,
      );
    }
    final mileage = Mileage.tryParse(_mileage.text);
    final lower = mileage != null && mileage < vehicle.mileage;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _reinspectionOf != null
              ? l10n.reinspectionNew
              : _editing == null
              ? l10n.testNew
              : l10n.testEdit,
        ),
        actions: [
          if (_editing != null)
            PopupMenuButton<void>(
              key: const Key('testMenu'),
              itemBuilder: (context) => [
                PopupMenuItem(
                  key: const Key('testDelete'),
                  onTap: _delete,
                  child: Text(l10n.delete),
                ),
              ],
            ),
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
                          key: const Key('testDate'),
                          onTap: _pickDate,
                          child: Text(formatDate(context, _date)),
                        ),
                      ),
                    ),
                    const SizedBox(width: Space.m),
                    Expanded(
                      child: TextFormField(
                        key: const Key('testMileage'),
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
                SectionLabelInline(l10n.testResult),
                RadioGroup<RoadworthinessResult>(
                  groupValue: _result,
                  onChanged: (result) {
                    if (result != null) setState(() => _result = result);
                  },
                  child: Column(
                    children: [
                      for (final result in RoadworthinessResult.values)
                        RadioListTile<RoadworthinessResult>(
                          key: Key('testResult-${result.key}'),
                          contentPadding: EdgeInsets.zero,
                          value: result,
                          title: Text(result.label(l10n)),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: Space.m),
                TextFormField(
                  key: const Key('testCentre'),
                  controller: _centre,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: l10n.testCentre,
                    helperText: l10n.optional,
                  ),
                ),
                const SizedBox(height: Space.m),
                TextFormField(
                  key: const Key('testLocation'),
                  controller: _location,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: l10n.testLocation,
                    hintText: l10n.testLocationHint,
                    helperText: l10n.optional,
                  ),
                ),
                const SizedBox(height: Space.m),
                TextFormField(
                  key: const Key('testCost'),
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
                const SizedBox(height: Space.m),
                TextFormField(
                  key: const Key('testNotes'),
                  controller: _notes,
                  textCapitalization: TextCapitalization.sentences,
                  maxLines: null,
                  decoration: InputDecoration(labelText: l10n.fieldNotes),
                ),
                const SizedBox(height: Space.s),
                // Spec 0018, R6: the same setting as in the car's editor.
                SwitchListTile(
                  key: const Key('remindTest'),
                  contentPadding: EdgeInsets.zero,
                  secondary: const Icon(Icons.notifications_outlined),
                  title: Text(l10n.remindRoadworthiness),
                  value: _remind,
                  onChanged: (on) => setState(() => _remind = on),
                ),
                const SizedBox(height: Space.xl),
                FilledButton(
                  key: const Key('saveTest'),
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
