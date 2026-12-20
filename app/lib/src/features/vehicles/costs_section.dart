import 'package:material_ui/material_ui.dart';
import 'package:revizo_core/revizo_core.dart';

import '../../../l10n/app_localizations.dart';
import '../../formatting/formats.dart';
import '../../theme/tokens.dart';
import '../../widgets/common.dart';

/// What the car cost, per year (spec 0021): nothing when no cost was
/// entered (R1).
class CostsSection extends StatelessWidget {
  const CostsSection({super.key, required this.entries, required this.tests});

  final List<MaintenanceEntry> entries;
  final List<RoadworthinessTest> tests;

  @override
  Widget build(BuildContext context) {
    final summary = CostSummary.of(entries, tests);
    if (summary == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final secondary = theme.colorScheme.onSurfaceVariant;
    final small = theme.textTheme.bodySmall?.copyWith(color: secondary);
    Widget line(String label, Money amount, {Key? key}) => Padding(
      key: key,
      padding: const EdgeInsets.only(top: Space.xs),
      child: Row(
        children: [
          Expanded(child: Text(label, style: small)),
          Text(formatMoney(context, amount), style: small),
        ],
      ),
    );
    return Column(
      key: const Key('costsSection'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionLabel(l10n.costsTitle),
        GroupCard(
          children: [
            Padding(
              padding: const EdgeInsets.all(Space.l),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // R2.
                  Row(
                    key: const Key('costsTotal'),
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Expanded(
                        child: Text(
                          l10n.costsTotal(formatMoney(context, summary.total)),
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      Text(
                        l10n.costsSince('${summary.firstYear}'),
                        style: small,
                      ),
                    ],
                  ),
                  // R3.
                  for (final year in summary.years)
                    Padding(
                      key: Key('costsYear-${year.year}'),
                      padding: const EdgeInsets.only(top: Space.l),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${year.year}',
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Text(
                                formatMoney(context, year.total),
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          if (year.maintenance case final amount?)
                            line(l10n.costsMaintenance, amount),
                          if (year.tests case final amount?)
                            line(l10n.costsTests, amount),
                        ],
                      ),
                    ),
                  // R4.
                  Padding(
                    padding: const EdgeInsets.only(top: Space.l),
                    child: Text(
                      [
                        l10n.costsNote,
                        if (summary.withoutCost > 0)
                          l10n.costsWithout(summary.withoutCost),
                      ].join(' '),
                      key: const Key('costsNote'),
                      style: small,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
