import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo_core/revizo_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Device preferences (spec 0008): how the app looks on this phone, and
/// the preferred shop. Not part of the garage, not in backups (ADR 0007).
@immutable
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.locale,
    this.shop = PartShop.preferredByDefault,
    this.introSeen = false,
    this.favouriteVehicle,
  });

  final ThemeMode themeMode;

  /// `null` follows the device language.
  final Locale? locale;

  /// The shop **Buy** opens (ADR 0006).
  final PartShop shop;

  /// Whether the intro slides were seen on this phone (spec 0004).
  final bool introSeen;

  /// The ID of the favourite car, which the app opens on (spec 0012,
  /// R10). May name a car that no longer exists: see
  /// `favouriteVehicleProvider`.
  final String? favouriteVehicle;

  AppSettings copyWith({
    ThemeMode? themeMode,
    Locale? Function()? locale,
    PartShop? shop,
    bool? introSeen,
    String? Function()? favouriteVehicle,
  }) => AppSettings(
    themeMode: themeMode ?? this.themeMode,
    locale: locale != null ? locale() : this.locale,
    shop: shop ?? this.shop,
    introSeen: introSeen ?? this.introSeen,
    favouriteVehicle: favouriteVehicle != null
        ? favouriteVehicle()
        : this.favouriteVehicle,
  );
}

/// Loaded in `main()` before the first frame, then overridden in the
/// [ProviderScope].
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Override in ProviderScope'),
);

final appSettingsProvider =
    NotifierProvider<AppSettingsController, AppSettings>(
      AppSettingsController.new,
    );

class AppSettingsController extends Notifier<AppSettings> {
  static const themeKey = 'settings.themeMode';
  static const localeKey = 'settings.locale';
  static const shopKey = 'settings.shop';
  static const introKey = 'intro.seen';
  static const favouriteKey = 'settings.favouriteVehicle';

  /// Every key of this controller, erased by Reset everything.
  static const keys = [themeKey, localeKey, shopKey, introKey, favouriteKey];

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  AppSettings build() {
    final theme = ThemeMode.values.asNameMap()[_prefs.getString(themeKey)];
    final localeTag = _prefs.getString(localeKey);
    return AppSettings(
      themeMode: theme ?? ThemeMode.system,
      locale: localeTag == null ? null : Locale(localeTag),
      shop: PartShop.fromKey(_prefs.getString(shopKey)),
      introSeen: _prefs.getBool(introKey) ?? false,
      favouriteVehicle: _prefs.getString(favouriteKey),
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _prefs.setString(themeKey, mode.name);
  }

  /// [locale] `null` follows the device language.
  Future<void> setLocale(Locale? locale) async {
    state = state.copyWith(locale: () => locale);
    if (locale == null) {
      await _prefs.remove(localeKey);
    } else {
      await _prefs.setString(localeKey, locale.languageCode);
    }
  }

  Future<void> setShop(PartShop shop) async {
    state = state.copyWith(shop: shop);
    await _prefs.setString(shopKey, shop.key);
  }

  /// Makes [vehicleId] the favourite car, or none with `null` (spec 0012,
  /// R10).
  Future<void> setFavourite(String? vehicleId) async {
    state = state.copyWith(favouriteVehicle: () => vehicleId);
    if (vehicleId == null) {
      await _prefs.remove(favouriteKey);
    } else {
      await _prefs.setString(favouriteKey, vehicleId);
    }
  }

  Future<void> markIntroSeen() async {
    state = state.copyWith(introSeen: true);
    await _prefs.setBool(introKey, true);
  }

  /// Back to a new install's settings (Reset everything, spec 0008).
  Future<void> reset() async {
    for (final key in keys) {
      await _prefs.remove(key);
    }
    state = const AppSettings();
  }
}
