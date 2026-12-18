import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/tokens.dart';
import 'common.dart';

/// A group of names in a [showNamePicker] sheet, under an optional
/// heading. An empty group is not shown.
typedef NameGroup = ({String? title, List<String> names});

/// A sheet with a search field and lists of names to choose from (specs
/// 0009 and 0010). Returns the name chosen, or `null` when closed.
///
/// [groups] gives the groups for what is typed. [footer] is shown below
/// them, with `choose` to close the sheet with a value. [label] writes a
/// name as shown, "Corsa D (2006–2014)"; the name itself is returned.
Future<String?> showNamePicker(
  BuildContext context, {
  required String searchHint,
  required String noMatch,
  required List<NameGroup> Function(String query) groups,
  PickerExtra? header,
  PickerExtra? footer,
  String Function(String name)? label,
}) => showModalBottomSheet<String>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (context) => _NamePicker(
    searchHint: searchHint,
    noMatch: noMatch,
    groups: groups,
    header: header,
    footer: footer,
    label: label,
  ),
);

/// A line above or below the groups of [showNamePicker], given what is
/// typed and `choose`, which closes the sheet with a value. `null` hides
/// it.
typedef PickerExtra = Widget? Function(
  BuildContext context,
  String query,
  void Function(String name) choose,
);

class _NamePicker extends StatefulWidget {
  const _NamePicker({
    required this.searchHint,
    required this.noMatch,
    required this.groups,
    required this.header,
    required this.footer,
    required this.label,
  });

  final String searchHint;
  final String noMatch;
  final List<NameGroup> Function(String query) groups;
  final PickerExtra? header;
  final PickerExtra? footer;
  final String Function(String name)? label;

  @override
  State<_NamePicker> createState() => _NamePickerState();
}

class _NamePickerState extends State<_NamePicker> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    void choose(String name) => Navigator.of(context).pop(name);
    final groups = [
      for (final group in widget.groups(_query))
        if (group.names.isNotEmpty) group,
    ];
    final header = widget.header?.call(context, _query, choose);
    final footer = widget.footer?.call(context, _query, choose);
    return FractionallySizedBox(
      heightFactor: 0.85,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.screen,
                0,
                Space.screen,
                Space.s,
              ),
              child: TextField(
                key: const Key('pickerSearch'),
                autofocus: false,
                decoration: InputDecoration(
                  hintText: widget.searchHint,
                  prefixIcon: const Icon(Icons.search),
                ),
                onChanged: (text) => setState(() => _query = text),
              ),
            ),
            Expanded(
              child: ListView(
                children: [
                  ?header,
                  if (groups.isEmpty && header == null)
                    Padding(
                      padding: const EdgeInsets.all(Space.screen),
                      child: Text(
                        widget.noMatch,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  for (final group in groups) ...[
                    if (group.title != null) SectionLabel(group.title!),
                    for (final name in group.names)
                      ListTile(
                        key: Key('pick-$name'),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: Space.screen,
                        ),
                        title: Text(widget.label?.call(name) ?? name),
                        onTap: () => choose(name),
                      ),
                  ],
                  ?footer,
                  const SizedBox(height: Space.l),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A form field that shows a chosen name, or "Choose", and opens a list
/// when tapped (specs 0009 and 0010). Not a text field: nothing is typed.
class PickerField extends StatelessWidget {
  const PickerField({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
    required this.onClear,
    this.disabledText,
  });

  final String label;

  /// The name shown; empty when none is chosen.
  final String value;
  final VoidCallback onTap;
  final VoidCallback onClear;

  /// When set, the field is greyed out and says this instead.
  final String? disabledText;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final enabled = disabledText == null;
    final empty = value.isEmpty;
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(4),
      child: InputDecorator(
        isEmpty: false,
        decoration: InputDecoration(
          labelText: label,
          enabled: enabled,
          suffixIcon: enabled && !empty
              ? IconButton(
                  tooltip: l10n.clearValue,
                  icon: const Icon(Icons.close),
                  onPressed: onClear,
                )
              : const Icon(Icons.arrow_drop_down),
        ),
        child: Text(
          disabledText ?? (empty ? l10n.chooseValue : value),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: !enabled || empty
                ? theme.colorScheme.onSurfaceVariant
                : theme.colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}
