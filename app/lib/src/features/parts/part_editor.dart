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
  CatalogueItem? _type;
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
      _type = part.type;
      _brand.text = part.brand;
      _reference.text = part.reference;
      _notes.text = part.notes;
      _maintenanceId = part.maintenanceId;
    } else if (widget.entryId != null) {
      _maintenanceId = widget.entryId;
      // Suggest the first part type of the maintenance.
      final entry = garage?.entry(widget.entryId!);
      _type = entry?.operations.where((item) => item.isPart).firstOrNull;
    }
  }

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
      type: _type!,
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
                DropdownButtonFormField<CatalogueItem>(
                  key: const Key('partType'),
                  initialValue: _type,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l10n.fieldPartType),
                  items: [
                    for (final item in CatalogueItem.parts)
                      DropdownMenuItem(
                        value: item,
                        child: Row(
                          children: [
                            Icon(item.icon, size: 20),
                            const SizedBox(width: Space.m),
                            Flexible(child: Text(item.label(l10n))),
                          ],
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
                TextFormField(
                  key: const Key('partBrand'),
                  controller: _brand,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: l10n.fieldBrand,
                    hintText: l10n.brandHint,
                    helperText: l10n.optional,
                  ),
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
