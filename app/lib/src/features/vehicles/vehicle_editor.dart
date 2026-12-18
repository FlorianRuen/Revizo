import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo_core/revizo_core.dart';
import 'package:revizo_data/revizo_data.dart';

import '../../../l10n/app_localizations.dart';
import '../../brand/revizo_mark.dart';
import '../../catalogue/catalogue_visuals.dart';
import '../../data/providers.dart';
import '../../formatting/formats.dart';
import '../../routing/router.dart';
import '../../theme/tokens.dart';

/// Adds or edits a car (spec 0005). With [welcome], it is the quick start's
/// "Add your first car" (spec 0004).
class VehicleEditor extends ConsumerStatefulWidget {
  const VehicleEditor({super.key, this.vehicleId, this.welcome = false});

  final String? vehicleId;
  final bool welcome;

  @override
  ConsumerState<VehicleEditor> createState() => _VehicleEditorState();
}

class _VehicleEditorState extends ConsumerState<VehicleEditor> {
  final _form = GlobalKey<FormState>();
  final _plate = TextEditingController();
  final _nickname = TextEditingController();
  final _make = TextEditingController();
  final _model = TextEditingController();
  final _version = TextEditingController();
  final _vin = TextEditingController();
  final _mileage = TextEditingController();
  PlateFormat _format = PlateFormat.french;
  bool _formatChosen = false;
  Fuel? _fuel;
  CalendarDate? _firstRegistration;
  Vehicle? _editing;
  bool _loaded = false;
  bool _duplicate = false;
  bool _saving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    final id = widget.vehicleId;
    if (id == null) return;
    final vehicle = ref.read(garageProvider).value?.vehicle(id);
    if (vehicle == null) return;
    _editing = vehicle;
    _plate.text = vehicle.plate.value;
    _format = vehicle.plate.format;
    _formatChosen = true;
    _nickname.text = vehicle.nickname;
    _make.text = vehicle.make;
    _model.text = vehicle.model;
    _version.text = vehicle.version;
    _vin.text = vehicle.vin;
    _mileage.text = formatMileageInput(context, vehicle.mileage);
    _fuel = vehicle.fuel;
    _firstRegistration = vehicle.firstRegistration;
  }

  @override
  void dispose() {
    for (final controller in [
      _plate,
      _nickname,
      _make,
      _model,
      _version,
      _vin,
      _mileage,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  String? _plateError(String? input, AppLocalizations l10n) {
    if (_duplicate) return l10n.errorPlateDuplicate;
    return switch (Plate.parse(input ?? '', _format).error) {
      null => null,
      PlateError.empty => l10n.errorPlateEmpty,
      PlateError.frenchShape => l10n.errorPlateFrenchShape,
      PlateError.frenchNotIssued => l10n.errorPlateNotIssued,
      PlateError.otherShape => l10n.errorPlateOtherShape,
    };
  }

  /// Until the person chooses a format, it follows what is typed (spec
  /// 0004): a French plate reads as French, anything else as Other.
  void _onPlateChanged(String text) {
    if (_duplicate) setState(() => _duplicate = false);
    if (_formatChosen || text.trim().length < 7) return;
    final guess = Plate.guessFormat(text);
    if (guess != _format) setState(() => _format = guess);
  }

  Future<void> _pickFirstRegistration() async {
    final now = DateTime.now();
    final initial = _firstRegistration;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial == null
          ? DateTime(now.year - 5, now.month, now.day)
          : DateTime(initial.year, initial.month, initial.day),
      firstDate: DateTime(1900),
      lastDate: now,
      initialEntryMode: DatePickerEntryMode.calendarOnly,
    );
    if (picked != null) {
      setState(() => _firstRegistration = CalendarDate.fromDateTime(picked));
    }
  }

  Future<void> _save() async {
    setState(() => _duplicate = false);
    if (!_form.currentState!.validate() || _saving) return;
    final plate = Plate.parse(_plate.text, _format).plate!;
    final vehicle = Vehicle(
      id: _editing?.id ?? RevizoIds.newId(),
      plate: plate,
      mileage: Mileage.tryParse(_mileage.text)!,
      nickname: _nickname.text.trim(),
      make: _make.text.trim(),
      model: _model.text.trim(),
      version: _version.text.trim(),
      fuel: _fuel,
      firstRegistration: _firstRegistration,
      vin: Vin.normalize(_vin.text),
    );
    setState(() => _saving = true);
    try {
      await ref.read(repositoryProvider).saveVehicle(vehicle);
    } on DuplicatePlateException {
      setState(() {
        _saving = false;
        _duplicate = true;
      });
      _form.currentState!.validate();
      return;
    }
    if (!mounted) return;
    if (widget.welcome) {
      context.go(Routes.garage);
    } else if (_editing == null) {
      context.pushReplacement(Routes.vehicle(vehicle.id));
    } else {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final fields = <Widget>[
      if (widget.welcome) ...[
        const Center(child: RevizoLogo(size: 72)),
        const SizedBox(height: Space.l),
        Text(
          l10n.welcomeTitle,
          style: theme.textTheme.headlineMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: Space.s),
        Text(
          l10n.welcomeBody,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: Space.xl),
      ],
      SegmentedButton<PlateFormat>(
        segments: [
          ButtonSegment(
            value: PlateFormat.french,
            label: Text(l10n.plateFormatFrench),
          ),
          ButtonSegment(
            value: PlateFormat.other,
            label: Text(l10n.plateFormatOther),
          ),
        ],
        selected: {_format},
        showSelectedIcon: false,
        onSelectionChanged: (selection) => setState(() {
          _format = selection.single;
          _formatChosen = true;
          _duplicate = false;
        }),
      ),
      const SizedBox(height: Space.m),
      TextFormField(
        key: const Key('plate'),
        controller: _plate,
        textCapitalization: TextCapitalization.characters,
        autofocus: widget.welcome,
        decoration: InputDecoration(
          labelText: l10n.fieldPlate,
          hintText: _format == PlateFormat.french
              ? l10n.plateHintFrench
              : l10n.plateHintOther,
          errorMaxLines: 3,
        ),
        onChanged: _onPlateChanged,
        validator: (value) => _plateError(value, l10n),
      ),
      const SizedBox(height: Space.m),
      TextFormField(
        key: const Key('nickname'),
        controller: _nickname,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          labelText: l10n.fieldNickname,
          hintText: l10n.nicknameHint,
          helperText: l10n.optional,
        ),
      ),
      const SizedBox(height: Space.m),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: TextFormField(
              key: const Key('make'),
              controller: _make,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: l10n.fieldMake,
                hintText: l10n.makeHint,
              ),
            ),
          ),
          const SizedBox(width: Space.m),
          Expanded(
            child: TextFormField(
              key: const Key('model'),
              controller: _model,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: l10n.fieldModel,
                hintText: l10n.modelHint,
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: Space.m),
      TextFormField(
        key: const Key('mileage'),
        controller: _mileage,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: l10n.fieldMileage,
          suffixText: 'km',
          errorMaxLines: 2,
        ),
        validator: (value) =>
            Mileage.tryParse(value ?? '') == null ? l10n.errorMileage : null,
      ),
      if (!widget.welcome) ...[
        const SizedBox(height: Space.m),
        TextFormField(
          key: const Key('version'),
          controller: _version,
          decoration: InputDecoration(
            labelText: l10n.fieldVersion,
            hintText: l10n.versionHint,
          ),
        ),
        const SizedBox(height: Space.m),
        DropdownButtonFormField<Fuel?>(
          key: const Key('fuel'),
          initialValue: _fuel,
          decoration: InputDecoration(labelText: l10n.fieldFuel),
          items: [
            DropdownMenuItem(value: null, child: Text(l10n.notSet)),
            for (final fuel in Fuel.values)
              DropdownMenuItem(value: fuel, child: Text(fuel.label(l10n))),
          ],
          onChanged: (fuel) => setState(() => _fuel = fuel),
        ),
        const SizedBox(height: Space.m),
        InputDecorator(
          decoration: InputDecoration(
            labelText: l10n.fieldFirstRegistration,
            suffixIcon: _firstRegistration == null
                ? const Icon(Icons.calendar_today_outlined)
                : IconButton(
                    tooltip: l10n.clearDate,
                    icon: const Icon(Icons.close),
                    onPressed: () => setState(() => _firstRegistration = null),
                  ),
          ),
          child: InkWell(
            onTap: _pickFirstRegistration,
            child: Text(
              _firstRegistration == null
                  ? l10n.notSet
                  : formatDate(context, _firstRegistration!),
            ),
          ),
        ),
        const SizedBox(height: Space.m),
        TextFormField(
          key: const Key('vin'),
          controller: _vin,
          textCapitalization: TextCapitalization.characters,
          decoration: InputDecoration(
            labelText: l10n.fieldVin,
            helperText: l10n.vinHint,
            helperMaxLines: 2,
            errorMaxLines: 2,
          ),
          validator: (value) =>
              Vin.isValidOrEmpty(value ?? '') ? null : l10n.errorVin,
        ),
      ],
      const SizedBox(height: Space.xl),
      FilledButton(
        key: const Key('saveVehicle'),
        onPressed: _saving ? null : _save,
        child: Text(widget.welcome ? l10n.addCar : l10n.save),
      ),
      if (widget.welcome) ...[
        const SizedBox(height: Space.s),
        TextButton(
          onPressed: () => context.go(Routes.garage),
          child: Text(l10n.welcomeLater),
        ),
      ],
    ];
    return Scaffold(
      appBar: widget.welcome
          ? null
          : AppBar(
              title: Text(
                _editing == null ? l10n.vehicleNewTitle : l10n.vehicleEditTitle,
              ),
            ),
      body: SafeArea(
        child: Form(
          key: _form,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Space.screen),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: fields,
            ),
          ),
        ),
      ),
    );
  }
}
