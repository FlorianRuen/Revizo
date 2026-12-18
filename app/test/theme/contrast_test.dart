// Spec 0003, R3: every text and icon colour of the themes meets WCAG 2.1
// AA contrast on the backgrounds it is used on, in light and dark.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo/src/theme/app_theme.dart';

/// WCAG 2.1 contrast ratio, from 1 to 21.
double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final (light, dark) = la > lb ? (la, lb) : (lb, la);
  return (light + 0.05) / (dark + 0.05);
}

const text = 4.5;
const largeTextAndIcons = 3.0;

void main() {
  for (final theme in [AppTheme.light(), AppTheme.dark()]) {
    final c = theme.colorScheme;
    final revizo = theme.extension<RevizoColors>()!;
    final name = theme.brightness.name;

    void check(String what, Color fg, Color bg, double minimum) {
      final ratio = contrast(fg, bg);
      expect(
        ratio,
        greaterThanOrEqualTo(minimum),
        reason: '$name: $what is ${ratio.toStringAsFixed(2)}:1',
      );
    }

    final backgrounds = {
      'surface': c.surface,
      'card': c.surfaceContainerLow,
      'field': c.surfaceContainerHigh,
    };

    group('$name theme', () {
      test('text on surfaces', () {
        for (final MapEntry(key: bgName, value: bg) in backgrounds.entries) {
          check('onSurface on $bgName', c.onSurface, bg, text);
          check('onSurfaceVariant on $bgName', c.onSurfaceVariant, bg, text);
          check('primary on $bgName', c.primary, bg, text);
        }
      });

      test('filled buttons and chips', () {
        check('onPrimary on primary', c.onPrimary, c.primary, text);
        check(
          'onPrimaryContainer on primaryContainer',
          c.onPrimaryContainer,
          c.primaryContainer,
          text,
        );
      });

      test('errors', () {
        check('onError on error', c.onError, c.error, text);
        check('error on surface', c.error, c.surface, text);
        check('error on card', c.error, c.surfaceContainerLow, text);
      });

      test('plate badge', () {
        check('plate ink', revizo.plateInk, revizo.plateBackground, text);
        check('band letter', revizo.onPlateBand, revizo.plateBand, text);
      });
    });
  }
}
