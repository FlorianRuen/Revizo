import 'package:material_ui/material_ui.dart';
import 'package:revizo_core/revizo_core.dart';

import '../../l10n/app_localizations.dart';

/// The icon and the name of each catalogue item (spec 0003). Material
/// Symbols for now; drawn icons later (#21).
extension CatalogueVisuals on CatalogueItem {
  IconData get icon => switch (this) {
    CatalogueItem.oilChange => Icons.oil_barrel_outlined,
    CatalogueItem.oilFilter => Icons.filter_alt_outlined,
    CatalogueItem.airFilter => Icons.air,
    CatalogueItem.cabinFilter => Icons.hvac,
    CatalogueItem.fuelFilter => Icons.local_gas_station_outlined,
    CatalogueItem.brakePads => Icons.disc_full_outlined,
    CatalogueItem.brakeDiscs => Icons.album_outlined,
    CatalogueItem.tyres => Icons.tire_repair,
    CatalogueItem.shockAbsorbers => Icons.compress,
    CatalogueItem.timingBelt => Icons.settings_backup_restore,
    CatalogueItem.battery => Icons.battery_charging_full,
    CatalogueItem.sparkPlugs => Icons.bolt,
    CatalogueItem.airConditioning => Icons.ac_unit,
    CatalogueItem.coolant => Icons.thermostat,
    CatalogueItem.wipers => Icons.water_drop_outlined,
    CatalogueItem.bulbs => Icons.lightbulb_outline,
    CatalogueItem.clutch => Icons.settings_outlined,
    CatalogueItem.roadworthinessTest => Icons.fact_check_outlined,
    CatalogueItem.other => Icons.build_outlined,
  };

  String label(AppLocalizations l10n) => switch (this) {
    CatalogueItem.oilChange => l10n.itemOilChange,
    CatalogueItem.oilFilter => l10n.itemOilFilter,
    CatalogueItem.airFilter => l10n.itemAirFilter,
    CatalogueItem.cabinFilter => l10n.itemCabinFilter,
    CatalogueItem.fuelFilter => l10n.itemFuelFilter,
    CatalogueItem.brakePads => l10n.itemBrakePads,
    CatalogueItem.brakeDiscs => l10n.itemBrakeDiscs,
    CatalogueItem.tyres => l10n.itemTyres,
    CatalogueItem.shockAbsorbers => l10n.itemShockAbsorbers,
    CatalogueItem.timingBelt => l10n.itemTimingBelt,
    CatalogueItem.battery => l10n.itemBattery,
    CatalogueItem.sparkPlugs => l10n.itemSparkPlugs,
    CatalogueItem.airConditioning => l10n.itemAirConditioning,
    CatalogueItem.coolant => l10n.itemCoolant,
    CatalogueItem.wipers => l10n.itemWipers,
    CatalogueItem.bulbs => l10n.itemBulbs,
    CatalogueItem.clutch => l10n.itemClutch,
    CatalogueItem.roadworthinessTest => l10n.itemRoadworthinessTest,
    CatalogueItem.other => l10n.itemOther,
  };
}

extension FuelLabel on Fuel {
  String label(AppLocalizations l10n) => switch (this) {
    Fuel.petrol => l10n.fuelPetrol,
    Fuel.diesel => l10n.fuelDiesel,
    Fuel.hybrid => l10n.fuelHybrid,
    Fuel.pluginHybrid => l10n.fuelPluginHybrid,
    Fuel.electric => l10n.fuelElectric,
    Fuel.lpg => l10n.fuelLpg,
    Fuel.other => l10n.fuelOther,
  };
}

extension RoadworthinessResultLabel on RoadworthinessResult {
  String label(AppLocalizations l10n) => switch (this) {
    RoadworthinessResult.passed => l10n.testResultPassed,
    RoadworthinessResult.failedMajor => l10n.testResultFailedMajor,
    RoadworthinessResult.failedCritical => l10n.testResultFailedCritical,
  };
}

/// A catalogue item's icon in a rounded square, tinted.
class CatalogueIcon extends StatelessWidget {
  const CatalogueIcon(this.item, {super.key, this.size = 40});

  final CatalogueItem item;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(
        item.icon,
        size: size * 0.55,
        color: colors.onPrimaryContainer,
      ),
    );
  }
}
