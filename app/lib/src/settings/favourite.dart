import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/providers.dart';
import 'app_settings.dart';

/// The favourite car's ID, only when that car exists: deleted, or gone
/// after a restore, it means no favourite (spec 0012, R13).
final favouriteVehicleProvider = Provider<String?>((ref) {
  final id = ref.watch(
    appSettingsProvider.select((settings) => settings.favouriteVehicle),
  );
  final garage = ref.watch(garageProvider).value;
  if (id == null || garage == null) return null;
  return garage.vehicle(id) == null ? null : id;
});

/// Whether the app still has to open on the favourite car: once per
/// launch, and only when the intro was already done at launch, so that
/// the quick start still lands on the garage (spec 0012, R11).
final openFavouriteAtLaunchProvider =
    NotifierProvider<OpenFavouriteAtLaunch, bool>(OpenFavouriteAtLaunch.new);

class OpenFavouriteAtLaunch extends Notifier<bool> {
  @override
  bool build() => ref.read(appSettingsProvider).introSeen;

  void done() => state = false;
}
