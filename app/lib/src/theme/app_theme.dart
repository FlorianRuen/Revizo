import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// Revizo's themes, light and dark (spec 0003).
///
/// Deep petrol for actions and the mark, amber, the colour of an engine
/// warning light, for what needs attention and for the mark's needle.
/// Neutral surfaces: a warm off-white in light, a blue-black in dark. Every
/// pair of text and background colours is checked for contrast by
/// `test/theme/contrast_test.dart` (WCAG AA).
abstract final class AppTheme {
  /// The bundled typeface, declared in `pubspec.yaml`.
  static const fontFamily = 'Archivo';

  /// Deep petrol, the brand colour.
  static const petrol = Color(0xFF0D3B44);

  /// Amber, the engine warning light.
  static const amber = Color(0xFFF2A93B);

  static ThemeData light() => _build(_lightScheme, RevizoColors.light);
  static ThemeData dark() => _build(_darkScheme, RevizoColors.dark);

  static final _lightScheme =
      ColorScheme.fromSeed(
        seedColor: petrol,
        brightness: Brightness.light,
      ).copyWith(
        primary: const Color(0xFF0F5260),
        onPrimary: const Color(0xFFFFFFFF),
        primaryContainer: const Color(0xFFCFE6EA),
        onPrimaryContainer: const Color(0xFF062A31),
        secondary: const Color(0xFF4D5F63),
        onSecondary: const Color(0xFFFFFFFF),
        secondaryContainer: const Color(0xFFDCE5E7),
        onSecondaryContainer: const Color(0xFF162225),
        tertiary: const Color(0xFF8A5300),
        onTertiary: const Color(0xFFFFFFFF),
        tertiaryContainer: const Color(0xFFFFDDB0),
        onTertiaryContainer: const Color(0xFF2C1700),
        error: const Color(0xFFB3261E),
        onError: const Color(0xFFFFFFFF),
        errorContainer: const Color(0xFFF9DEDC),
        onErrorContainer: const Color(0xFF410E0B),
        surface: const Color(0xFFF3F1EC),
        onSurface: const Color(0xFF121A1C),
        onSurfaceVariant: const Color(0xFF55605F),
        surfaceContainerLowest: const Color(0xFFFFFFFF),
        surfaceContainerLow: const Color(0xFFFFFFFF),
        surfaceContainer: const Color(0xFFEEECE6),
        surfaceContainerHigh: const Color(0xFFE8E6E0),
        surfaceContainerHighest: const Color(0xFFE1DFD9),
        surfaceDim: const Color(0xFFDDDBD5),
        surfaceBright: const Color(0xFFF3F1EC),
        outline: const Color(0xFF79817F),
        outlineVariant: const Color(0xFFD8D9D3),
      );

  static final _darkScheme =
      ColorScheme.fromSeed(
        seedColor: petrol,
        brightness: Brightness.dark,
      ).copyWith(
        primary: const Color(0xFF7CCAD6),
        onPrimary: const Color(0xFF00343C),
        primaryContainer: const Color(0xFF134651),
        onPrimaryContainer: const Color(0xFFC6EDF3),
        secondary: const Color(0xFFB2C6CA),
        onSecondary: const Color(0xFF1D3236),
        secondaryContainer: const Color(0xFF283A3E),
        onSecondaryContainer: const Color(0xFFD3E4E7),
        tertiary: const Color(0xFFF5B54A),
        onTertiary: const Color(0xFF2E1A00),
        tertiaryContainer: const Color(0xFF5C3A00),
        onTertiaryContainer: const Color(0xFFFFDDB0),
        error: const Color(0xFFFFB4AB),
        onError: const Color(0xFF690005),
        errorContainer: const Color(0xFF93000A),
        onErrorContainer: const Color(0xFFFFDAD6),
        surface: const Color(0xFF0B1113),
        onSurface: const Color(0xFFECF1F2),
        onSurfaceVariant: const Color(0xFFA2B1B4),
        surfaceContainerLowest: const Color(0xFF080D0F),
        surfaceContainerLow: const Color(0xFF141C1F),
        surfaceContainer: const Color(0xFF1A2427),
        surfaceContainerHigh: const Color(0xFF212C30),
        surfaceContainerHighest: const Color(0xFF29363A),
        surfaceDim: const Color(0xFF0B1113),
        surfaceBright: const Color(0xFF2E3B3F),
        outline: const Color(0xFF7C8B8E),
        outlineVariant: const Color(0xFF2F3C40),
      );

  static ThemeData _build(ColorScheme colors, RevizoColors brand) {
    final text = _textTheme(colors);
    final fieldShape = OutlineInputBorder(
      borderRadius: BorderRadius.circular(Radii.field),
      borderSide: BorderSide.none,
    );
    const stadium = StadiumBorder();
    const buttonSize = Size(64, 48);

    return ThemeData(
      colorScheme: colors,
      brightness: colors.brightness,
      fontFamily: fontFamily,
      textTheme: text,
      scaffoldBackgroundColor: colors.surface,
      extensions: [brand],
      appBarTheme: AppBarTheme(
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        titleTextStyle: text.titleLarge,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        color: colors.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.card),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surfaceContainerHigh,
        border: fieldShape,
        enabledBorder: fieldShape,
        disabledBorder: fieldShape,
        focusedBorder: fieldShape.copyWith(
          borderSide: BorderSide(color: colors.primary, width: 2),
        ),
        errorBorder: fieldShape.copyWith(
          borderSide: BorderSide(color: colors.error),
        ),
        focusedErrorBorder: fieldShape.copyWith(
          borderSide: BorderSide(color: colors.error, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: Space.l,
          vertical: Space.m,
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: WidgetStateBorderSide.resolveWith(
          (states) => BorderSide(
            color: states.contains(WidgetState.selected)
                ? colors.primary
                : colors.outlineVariant,
            width: 1.5,
          ),
        ),
        color: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? colors.primary : null,
        ),
        labelStyle: text.labelLarge?.copyWith(
          color: WidgetStateColor.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? colors.onPrimary
                : colors.onSurface,
          ),
        ),
        iconTheme: IconThemeData(color: colors.onSurfaceVariant, size: 18),
        checkmarkColor: colors.onPrimary,
        showCheckmark: false,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          shape: const WidgetStatePropertyAll(StadiumBorder()),
          side: const WidgetStatePropertyAll(BorderSide.none),
          minimumSize: const WidgetStatePropertyAll(buttonSize),
          textStyle: WidgetStatePropertyAll(text.labelLarge),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? colors.primary
                : colors.surfaceContainerHigh,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? colors.onPrimary
                : colors.onSurfaceVariant,
          ),
          iconColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? colors.onPrimary
                : colors.onSurfaceVariant,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: stadium,
          minimumSize: buttonSize,
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: stadium,
          minimumSize: buttonSize,
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: stadium,
          minimumSize: buttonSize,
          textStyle: text.labelLarge,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        shape: stadium,
        elevation: 2,
        focusElevation: 2,
        hoverElevation: 3,
        highlightElevation: 3,
        extendedTextStyle: text.labelLarge,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.card)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.card),
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: colors.onSurface,
        unselectedLabelColor: colors.onSurfaceVariant,
        indicatorColor: colors.primary,
        labelStyle: text.labelLarge,
        unselectedLabelStyle: text.labelLarge,
        dividerColor: colors.outlineVariant,
      ),
      dividerTheme: DividerThemeData(
        color: colors.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: Space.screen),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.field),
        ),
      ),
    );
  }

  /// The type scale, in Archivo with tabular figures, so that mileages and
  /// costs line up.
  static TextTheme _textTheme(ColorScheme colors) {
    const tabular = [FontFeature.tabularFigures()];
    TextStyle style(
      double size,
      FontWeight weight, {
      double height = 1.35,
      double letterSpacing = 0,
    }) => TextStyle(
      fontFamily: fontFamily,
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: letterSpacing,
      fontFeatures: tabular,
      color: colors.onSurface,
    );

    return TextTheme(
      displayLarge: style(57, FontWeight.w700, height: 1.1, letterSpacing: -1),
      displayMedium: style(48, FontWeight.w700, height: 1.1, letterSpacing: -1),
      displaySmall: style(40, FontWeight.w800, height: 1.15, letterSpacing: -1),
      headlineLarge: style(
        34,
        FontWeight.w800,
        height: 1.15,
        letterSpacing: -1,
      ),
      headlineMedium: style(
        30,
        FontWeight.w800,
        height: 1.2,
        letterSpacing: -0.6,
      ),
      headlineSmall: style(24, FontWeight.w700, height: 1.25),
      titleLarge: style(22, FontWeight.w700, height: 1.25),
      titleMedium: style(17, FontWeight.w600),
      titleSmall: style(15, FontWeight.w600),
      bodyLarge: style(16, FontWeight.w400, height: 1.45),
      bodyMedium: style(15, FontWeight.w400, height: 1.45),
      bodySmall: style(13, FontWeight.w400, height: 1.4),
      labelLarge: style(14, FontWeight.w600, letterSpacing: 0.1),
      labelMedium: style(13, FontWeight.w500, letterSpacing: 0.1),
      labelSmall: style(12, FontWeight.w600, letterSpacing: 0.4),
    );
  }
}

/// Colours of Revizo's own widgets, tuned for each theme: the French
/// number plate and the amber of the mark.
@immutable
class RevizoColors extends ThemeExtension<RevizoColors> {
  const RevizoColors({
    required this.plateBackground,
    required this.plateInk,
    required this.plateBand,
    required this.onPlateBand,
    required this.accent,
  });

  static const light = RevizoColors(
    plateBackground: Color(0xFFFFFFFF),
    plateInk: Color(0xFF111111),
    plateBand: Color(0xFF1F3FA8),
    onPlateBand: Color(0xFFFFFFFF),
    accent: AppTheme.amber,
  );

  static const dark = RevizoColors(
    plateBackground: Color(0xFFF4F4F1),
    plateInk: Color(0xFF111111),
    plateBand: Color(0xFF2A4BB8),
    onPlateBand: Color(0xFFFFFFFF),
    accent: Color(0xFFF5B54A),
  );

  /// The plate's white, its letters, and the blue European band.
  final Color plateBackground;
  final Color plateInk;
  final Color plateBand;
  final Color onPlateBand;

  /// Amber, for the mark and small highlights; never for text on light
  /// surfaces.
  final Color accent;

  static RevizoColors of(BuildContext context) =>
      Theme.of(context).extension<RevizoColors>()!;

  @override
  RevizoColors copyWith({Color? accent}) => RevizoColors(
    plateBackground: plateBackground,
    plateInk: plateInk,
    plateBand: plateBand,
    onPlateBand: onPlateBand,
    accent: accent ?? this.accent,
  );

  @override
  RevizoColors lerp(RevizoColors? other, double t) {
    if (other == null) return this;
    return RevizoColors(
      plateBackground: Color.lerp(plateBackground, other.plateBackground, t)!,
      plateInk: Color.lerp(plateInk, other.plateInk, t)!,
      plateBand: Color.lerp(plateBand, other.plateBand, t)!,
      onPlateBand: Color.lerp(onPlateBand, other.onPlateBand, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
    );
  }
}
