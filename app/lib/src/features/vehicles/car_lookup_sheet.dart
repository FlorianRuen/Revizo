import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo_core/revizo_core.dart';

import '../../../l10n/app_localizations.dart';
import '../../data/providers.dart';
import '../../links/links.dart';
import '../../theme/tokens.dart';
import '../../widgets/common.dart';

/// The See it online sheet of a car's page (spec 0013, ADR 0010):
/// HistoVec and L'argus, opened in the browser with nothing but the make
/// and model.
Future<void> showCarLookup(BuildContext context, Vehicle vehicle) async {
  final l10n = AppLocalizations.of(context);
  final container = ProviderScope.containerOf(context);
  final openLink = container.read(openLinkProvider);
  // R7: no L'argus for a car over 15 years old.
  final registered = vehicle.firstRegistration;
  final argus = CarLookup.argusCovers(
    firstRegistration: registered,
    today: container.read(clockProvider)(),
  );
  final make = vehicle.make.trim();
  final model = vehicle.model.trim();
  final listedMake = CarMakes.named(make);
  final listedModel = listedMake?.familyOf(model) != null;
  final car = '$make $model';
  final uri = await showModalBottomSheet<Uri>(
    context: context,
    showDragHandle: true,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (context) {
      final theme = Theme.of(context);
      Widget choice({
        required Key key,
        required IconData icon,
        required String title,
        required String detail,
        required Uri target,
      }) => ListTile(
        key: key,
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(detail),
        trailing: const Icon(Icons.open_in_new),
        onTap: () => Navigator.of(context).pop(target),
      );
      return SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Space.screen,
                  0,
                  Space.screen,
                  Space.s,
                ),
                child: Text(
                  l10n.lookupTitle,
                  style: theme.textTheme.titleLarge,
                ),
              ),
              choice(
                key: const Key('lookup-histovec'),
                icon: Icons.history,
                title: l10n.lookupHistovec,
                detail: l10n.lookupHistovecDetail,
                target: CarLookup.histovec,
              ),
              if (!argus)
                Padding(
                  key: const Key('lookup-argusTooOld'),
                  padding: const EdgeInsets.fromLTRB(
                    Space.screen,
                    Space.s,
                    Space.screen,
                    0,
                  ),
                  child: Text(
                    l10n.lookupArgusTooOld('${registered!.year}'),
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              if (argus) ...[
                choice(
                  key: const Key('lookup-argusSheet'),
                  icon: Icons.description_outlined,
                  title: l10n.lookupArgusSheet,
                  detail: listedMake == null
                      ? l10n.lookupArgusSheetAny
                      : l10n.lookupArgusSheetDetail(
                          listedModel ? car : listedMake.name,
                        ),
                  target: CarLookup.argusSheet(make: make, model: model),
                ),
                choice(
                  key: const Key('lookup-argusPrice'),
                  icon: Icons.euro,
                  title: l10n.lookupArgusPrice,
                  detail: listedModel
                      ? l10n.lookupArgusPriceDetail(car)
                      : l10n.lookupArgusPriceAny,
                  target: CarLookup.argusPrice(make: make, model: model),
                ),
              ],
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Space.screen,
                  Space.s,
                  Space.screen,
                  Space.l,
                ),
                child: Text(
                  l10n.lookupNotice,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
  if (uri == null) return;
  final opened = await openLink(uri);
  // R5: the message of Buy.
  if (!opened && context.mounted) showMessage(context, l10n.openLinkFailed);
}
