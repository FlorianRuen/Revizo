import 'package:material_ui/material_ui.dart';
import 'package:revizo_core/revizo_core.dart';

import '../theme/app_theme.dart';

/// A number plate as it looks on the car (spec 0003): white, black
/// letters, and for French plates the blue European band with "F".
class PlateBadge extends StatelessWidget {
  const PlateBadge(this.plate, {super.key, this.large = false});

  final Plate plate;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final colors = RevizoColors.of(context);
    final outline = Theme.of(context).colorScheme.outline;
    final height = large ? 40.0 : 28.0;
    final fontSize = large ? 20.0 : 14.0;
    final french = plate.format == PlateFormat.french;
    return Semantics(
      label: plate.value,
      excludeSemantics: true,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: colors.plateBackground,
          borderRadius: BorderRadius.circular(height * 0.18),
          border: Border.all(color: outline.withValues(alpha: 0.6)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (french)
              Container(
                width: height * 0.55,
                color: colors.plateBand,
                alignment: Alignment.bottomCenter,
                padding: EdgeInsets.only(bottom: height * 0.08),
                child: Text(
                  'F',
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    color: colors.onPlateBand,
                    fontWeight: FontWeight.w700,
                    fontSize: fontSize * 0.62,
                    height: 1,
                  ),
                ),
              ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: height * 0.3),
              child: Text(
                plate.value,
                maxLines: 1,
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  color: colors.plateInk,
                  fontWeight: FontWeight.w700,
                  fontSize: fontSize,
                  letterSpacing: 1,
                  height: 1,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
