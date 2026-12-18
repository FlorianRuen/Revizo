import 'package:material_ui/material_ui.dart';
import 'package:revizo_core/revizo_core.dart';

import '../../../l10n/app_localizations.dart';

/// The garage's name, with the garages used before and the chains
/// suggested below it (spec 0011). Anything can still be typed (R5).
class GarageNameField extends StatefulWidget {
  const GarageNameField({
    super.key,
    required this.controller,
    required this.entries,
  });

  final TextEditingController controller;

  /// Every entry of the garage, on any car (R2).
  final List<MaintenanceEntry> entries;

  @override
  State<GarageNameField> createState() => _GarageNameFieldState();
}

class _GarageNameFieldState extends State<GarageNameField> {
  final _focus = FocusNode();

  /// At most 8 lines are visible; the list scrolls (Screens and text).
  static const _visibleLines = 8;
  static const _lineHeight = 48.0;

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return RawAutocomplete<GarageSuggestion>(
      textEditingController: widget.controller,
      focusNode: _focus,
      optionsViewOpenDirection: OptionsViewOpenDirection.mostSpace,
      displayStringForOption: (suggestion) => suggestion.name,
      optionsBuilder: (value) =>
          GarageSuggestions.forQuery(widget.entries, value.text),
      fieldViewBuilder: (context, controller, focusNode, onSubmitted) =>
          TextFormField(
            key: const Key('entryGarage'),
            controller: controller,
            focusNode: focusNode,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: l10n.fieldGarageName,
              helperText: l10n.optional,
            ),
            onFieldSubmitted: (_) => onSubmitted(),
          ),
      optionsViewBuilder: (context, onSelected, options) {
        final theme = Theme.of(context);
        return Align(
          alignment: AlignmentDirectional.topStart,
          child: Material(
            elevation: 3,
            color: theme.colorScheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(12),
            clipBehavior: Clip.antiAlias,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxHeight: _visibleLines * _lineHeight,
              ),
              child: ListView.builder(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                itemCount: options.length,
                itemBuilder: (context, index) {
                  final suggestion = options.elementAt(index);
                  return ListTile(
                    key: Key('garageSuggestion-${suggestion.name}'),
                    dense: true,
                    leading: Icon(
                      suggestion.usedBefore
                          ? Icons.history
                          : Icons.storefront_outlined,
                    ),
                    title: Text(
                      suggestion.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: () => onSelected(suggestion),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
