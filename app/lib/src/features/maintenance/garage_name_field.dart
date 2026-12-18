import 'package:material_ui/material_ui.dart';
import 'package:revizo_core/revizo_core.dart';

import '../../../l10n/app_localizations.dart';
import '../../widgets/name_picker.dart';

/// The garage's name, chosen from a list like the makes and the part
/// brands (spec 0011, #47): the garages used before, then the chains,
/// and Other to type any name.
class GarageNameField extends StatelessWidget {
  const GarageNameField({
    super.key,
    required this.controller,
    required this.entries,
  });

  /// Holds the name; empty when none is chosen (the name is optional).
  final TextEditingController controller;

  /// Every entry of the garage, on any car (R2).
  final List<MaintenanceEntry> entries;

  /// The longest name Other accepts.
  static const maxLength = 60;

  Future<void> _choose(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final name = await showNamePicker(
      context,
      searchHint: l10n.searchGarage,
      noMatch: l10n.noGarageMatches,
      groups: (query) {
        final suggestions = GarageSuggestions.forQuery(entries, query);
        return [
          (
            title: l10n.garagesUsed,
            names: [
              for (final s in suggestions)
                if (s.usedBefore) s.name,
            ],
          ),
          (
            title: l10n.garageChains,
            names: [
              for (final s in suggestions)
                if (!s.usedBefore) s.name,
            ],
          ),
        ];
      },
      // R5: any name, for a small independent garage.
      footer: (context, query, choose) => ListTile(
        key: const Key('garageOther'),
        leading: const Icon(Icons.edit_outlined),
        title: Text(l10n.garageOther),
        onTap: () async {
          final typed = await showDialog<String>(
            context: context,
            builder: (context) => _OtherGarageDialog(initial: query),
          );
          if (typed != null) {
            choose(GarageSuggestions.normalize(entries, typed));
          }
        },
      ),
    );
    if (name != null) controller.text = name;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, value, _) => PickerField(
        key: const Key('entryGarage'),
        label: l10n.fieldGarageName,
        value: value.text,
        onTap: () => _choose(context),
        onClear: controller.clear,
      ),
    );
  }
}

/// The dialog of Other: any garage name, 60 characters at most.
class _OtherGarageDialog extends StatefulWidget {
  const _OtherGarageDialog({required this.initial});

  final String initial;

  @override
  State<_OtherGarageDialog> createState() => _OtherGarageDialogState();
}

class _OtherGarageDialogState extends State<_OtherGarageDialog> {
  late final _text = TextEditingController(text: widget.initial.trim());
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
    Navigator.of(context).pop(_text.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.fieldGarageName),
      content: TextField(
        key: const Key('otherGarage'),
        controller: _text,
        autofocus: true,
        maxLength: GarageNameField.maxLength,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(
          labelText: l10n.fieldGarageName,
          errorText: _showError ? l10n.errorGarageEmpty : null,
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
          key: const Key('otherGarageOk'),
          onPressed: _confirm,
          child: Text(l10n.ok),
        ),
      ],
    );
  }
}
