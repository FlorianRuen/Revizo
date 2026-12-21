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
import '../../settings/app_settings.dart';
import '../../links/links.dart';
import '../../theme/tokens.dart';
import '../../widgets/name_picker.dart';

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

  /// Spec 0018, R6: off by default.
  bool _remindTest = false;

  /// Spec 0020, R2, R3: `null` until the person chooses a rule.
  RoadworthinessRule? _rule;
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
    _remindTest = vehicle.remindRoadworthiness;
    _rule = vehicle.roadworthinessRule;
  }

  /// The rule shown: the one chosen, else the default from the plate's
  /// format and the first registration as they are in the form (spec
  /// 0020, R2), and the make and model (spec 0028, R2).
  RoadworthinessRule get _ruleInForce =>
      _rule ??
      RoadworthinessRule.defaultFor(
        _format,
        _firstRegistration,
        make: _make.text,
        model: _model.text,
      );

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

  /// The line under the lists of makes and models (spec 0009, R8).
  Widget _missingLine(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListTile(
      key: const Key('missingMakeOrModel'),
      leading: const Icon(Icons.add_comment_outlined),
      title: Text(l10n.missingMakeOrModel),
      onTap: () => ref.read(openLinkProvider)(
        RevizoLinks.featureRequestTitled('Missing make or model: '),
      ),
    );
  }

  Future<void> _chooseMake() async {
    final l10n = AppLocalizations.of(context);
    final make = await showNamePicker(
      context,
      searchHint: l10n.searchMake,
      noMatch: l10n.noMakeMatches,
      groups: (query) => [
        (
          title: null,
          names: [for (final make in CarMakes.matching(query)) make.name],
        ),
      ],
      footer: (context, query, choose) => _missingLine(context),
    );
    if (make == null || !mounted) return;
    setState(() {
      if (make != _make.text) {
        // R4: another make clears the model, unless it has the same one.
        final listed = CarMakes.named(make);
        if (listed?.familyOf(_model.text) == null) _model.clear();
      }
      _make.text = make;
    });
  }

  Future<void> _chooseModel() async {
    final l10n = AppLocalizations.of(context);
    final make = CarMakes.named(_make.text);
    final model = await showNamePicker(
      context,
      searchHint: l10n.searchModel,
      noMatch: l10n.noModelMatches,
      groups: (query) => [
        (title: null, names: make?.choicesMatching(query) ?? const []),
      ],
      footer: (context, query, choose) => _missingLine(context),
      // Spec 0015, R1: a generation shows its years.
      label: (name) => switch (make?.generation(name)) {
        final generation? => '$name (${generation.years})',
        null => name,
      },
    );
    if (model == null || !mounted) return;
    setState(() => _model.text = model);
  }

  /// The engines of the chosen generation, or none (spec 0015, R8).
  List<CarEngine> get _engines =>
      CarMakes.named(_make.text)?.enginesOf(_model.text) ?? const [];

  Future<void> _chooseEngine() async {
    final l10n = AppLocalizations.of(context);
    final engines = _engines;
    final name = await showNamePicker(
      context,
      searchHint: l10n.searchEngine,
      noMatch: l10n.noEngineMatches,
      groups: (query) => [
        for (final fuel in Fuel.values)
          (
            title: fuel.label(l10n),
            names: [
              for (final engine in engines)
                if (engine.fuel == fuel &&
                    NameSearch.matches(engine.name, query))
                  engine.name,
            ],
          ),
      ],
      // R9: any version, and a way to ask for a missing one.
      footer: (context, query, choose) => Column(
        children: [
          ListTile(
            key: const Key('versionOther'),
            leading: const Icon(Icons.edit_outlined),
            title: Text(l10n.versionOther),
            onTap: () async {
              final typed = await showDialog<String>(
                context: context,
                builder: (context) => _OtherVersionDialog(initial: query),
              );
              if (typed != null) choose(typed.trim());
            },
          ),
          ListTile(
            key: const Key('missingEngine'),
            leading: const Icon(Icons.add_comment_outlined),
            title: Text(l10n.missingEngine),
            onTap: () => ref.read(openLinkProvider)(
              RevizoLinks.featureRequestTitled(
                'Missing engine: ${_make.text} ${_model.text} ',
              ),
            ),
          ),
        ],
      ),
    );
    if (name == null || !mounted) return;
    setState(() {
      _version.text = name;
      // R10: the engine fills the fuel.
      for (final engine in engines) {
        if (engine.name == name) _fuel = engine.fuel;
      }
    });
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
      remindRoadworthiness: _remindTest,
      roadworthinessRule: _rule,
    );
    setState(() => _saving = true);
    final first =
        _editing == null &&
        (ref.read(garageProvider).value?.vehicles.isEmpty ?? false);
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
    // Spec 0012, R13: the first car added becomes the favourite.
    if (first) {
      await ref.read(appSettingsProvider.notifier).setFavourite(vehicle.id);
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
            child: PickerField(
              key: const Key('make'),
              label: l10n.fieldMake,
              value: _make.text,
              onTap: _chooseMake,
              onClear: () => setState(() {
                _make.clear();
                _model.clear();
              }),
            ),
          ),
          const SizedBox(width: Space.m),
          Expanded(
            child: PickerField(
              key: const Key('model'),
              label: l10n.fieldModel,
              value: _model.text,
              disabledText: _make.text.isEmpty ? l10n.chooseMakeFirst : null,
              onTap: _chooseModel,
              onClear: () => setState(_model.clear),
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
        // Spec 0015, R8: a generation with engines offers them in a list.
        if (_engines.isEmpty)
          TextFormField(
            key: const Key('version'),
            controller: _version,
            decoration: InputDecoration(
              labelText: l10n.fieldVersion,
              hintText: l10n.versionHint,
            ),
          )
        else
          PickerField(
            key: const Key('version'),
            label: l10n.fieldVersion,
            value: _version.text,
            onTap: _chooseEngine,
            onClear: () => setState(_version.clear),
          ),
        const SizedBox(height: Space.m),
        // Rebuilt when an engine fills the fuel (spec 0015, R10).
        KeyedSubtree(
          key: ValueKey(_fuel),
          child: DropdownButtonFormField<Fuel?>(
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
        const SizedBox(height: Space.m),
        // Spec 0020, R1, R2: rebuilt when the default follows the plate or
        // the first registration.
        KeyedSubtree(
          key: ValueKey(_ruleInForce),
          child: DropdownButtonFormField<RoadworthinessRule>(
            key: const Key('roadworthinessRule'),
            initialValue: _ruleInForce,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.roadworthinessRule),
            items: [
              for (final rule in RoadworthinessRule.values)
                DropdownMenuItem(
                  value: rule,
                  child: Text(
                    _ruleLabel(rule, l10n),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (rule) => setState(() => _rule = rule),
          ),
        ),
        // Spec 0018, R6; spec 0020, R6: not on Don't show.
        if (_ruleInForce != RoadworthinessRule.none) ...[
          const SizedBox(height: Space.s),
          SwitchListTile(
            key: const Key('remindTest'),
            contentPadding: EdgeInsets.zero,
            secondary: const Icon(Icons.notifications_outlined),
            title: Text(l10n.remindRoadworthiness),
            value: _remindTest,
            onChanged: (on) => setState(() => _remindTest = on),
          ),
        ],
      ],
      const SizedBox(height: Space.xl),
      FilledButton(
        key: const Key('saveVehicle'),
        onPressed: _saving ? null : _save,
        child: Text(l10n.save),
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

/// The dialog of Other in the engine list: any version (spec 0015, R9).
class _OtherVersionDialog extends StatefulWidget {
  const _OtherVersionDialog({required this.initial});

  final String initial;

  @override
  State<_OtherVersionDialog> createState() => _OtherVersionDialogState();
}

class _OtherVersionDialogState extends State<_OtherVersionDialog> {
  late final _text = TextEditingController(text: widget.initial.trim());

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    void confirm() => Navigator.of(context).pop(_text.text);
    return AlertDialog(
      title: Text(l10n.fieldVersion),
      content: TextField(
        key: const Key('otherVersion'),
        controller: _text,
        autofocus: true,
        decoration: InputDecoration(
          labelText: l10n.fieldVersion,
          hintText: l10n.versionHint,
        ),
        onSubmitted: (_) => confirm(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        TextButton(
          key: const Key('otherVersionOk'),
          onPressed: confirm,
          child: Text(l10n.ok),
        ),
      ],
    );
  }
}

String _ruleLabel(RoadworthinessRule rule, AppLocalizations l10n) =>
    switch (rule) {
      RoadworthinessRule.french => l10n.roadworthinessRuleFrench,
      RoadworthinessRule.collection => l10n.roadworthinessRuleCollection,
      RoadworthinessRule.licenceFree => l10n.roadworthinessRuleLicenceFree,
      RoadworthinessRule.none => l10n.roadworthinessRuleNone,
    };
