import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo_core/revizo_core.dart';

import '../../../l10n/app_localizations.dart';
import '../../catalogue/catalogue_visuals.dart';
import '../../routing/router.dart';
import '../../theme/tokens.dart';

/// A part reference in a list (spec 0007): how it reads (spec 0025, R4),
/// its notes.
class PartTile extends StatelessWidget {
  const PartTile({super.key, required this.part});

  final PartReference part;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final title = part.reads(AppLocalizations.of(context));
    return InkWell(
      onTap: () => context.push(Routes.part(part.id)),
      child: Padding(
        padding: const EdgeInsets.all(Space.l),
        child: Row(
          children: [
            CatalogueIcon(part.type.operation),
            const SizedBox(width: Space.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleSmall),
                  if (part.notes.trim().isNotEmpty)
                    Text(
                      part.notes.trim(),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
