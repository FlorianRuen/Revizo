import 'package:material_ui/material_ui.dart';
import 'package:revizo_core/revizo_core.dart';

import '../../l10n/app_localizations.dart';

/// The icon and the name of each operation (spec 0023, R1). Material
/// Symbols for now; drawn icons later (#21).
extension OperationVisuals on Operation {
  IconData get icon => switch (this) {
    Operation.oilChange => Icons.oil_barrel_outlined,
    Operation.brakes => Icons.disc_full_outlined,
    Operation.tyres => Icons.tire_repair,
    Operation.timing => Icons.settings_backup_restore,
    Operation.cooling => Icons.thermostat,
    Operation.airConditioning => Icons.ac_unit,
    Operation.ignition => Icons.bolt,
    Operation.battery => Icons.battery_charging_full,
    Operation.lights => Icons.lightbulb_outline,
    Operation.wipers => Icons.water_drop_outlined,
    Operation.suspension => Icons.compress,
    Operation.clutch => Icons.settings_outlined,
    Operation.drivetrain => Icons.settings_input_component_outlined,
    Operation.exhaust => Icons.co2,
    Operation.other => Icons.build_outlined,
  };

  String label(AppLocalizations l10n) => switch (this) {
    Operation.oilChange => l10n.opOilChange,
    Operation.brakes => l10n.opBrakes,
    Operation.tyres => l10n.opTyres,
    Operation.timing => l10n.opTiming,
    Operation.cooling => l10n.opCooling,
    Operation.airConditioning => l10n.opAirConditioning,
    Operation.ignition => l10n.opIgnition,
    Operation.battery => l10n.opBattery,
    Operation.lights => l10n.opLights,
    Operation.wipers => l10n.opWipers,
    Operation.suspension => l10n.opSuspension,
    Operation.clutch => l10n.opClutch,
    Operation.drivetrain => l10n.opDrivetrain,
    Operation.exhaust => l10n.opExhaust,
    Operation.other => l10n.opOther,
  };
}

/// The name of each job (spec 0023, R1).
extension JobLabel on Job {
  String label(AppLocalizations l10n) => switch (this) {
    Job.engineOil => l10n.jobEngineOil,
    Job.oilFilter => l10n.jobOilFilter,
    Job.airFilter => l10n.jobAirFilter,
    Job.fuelFilter => l10n.jobFuelFilter,
    Job.cabinFilter => l10n.jobCabinFilter,
    Job.serviceReset => l10n.jobServiceReset,
    Job.frontPads => l10n.jobFrontPads,
    Job.rearPads => l10n.jobRearPads,
    Job.frontDiscs => l10n.jobFrontDiscs,
    Job.rearDiscs => l10n.jobRearDiscs,
    Job.rearDrums => l10n.jobRearDrums,
    Job.rearShoes => l10n.jobRearShoes,
    Job.brakeFluid => l10n.jobBrakeFluid,
    Job.calipers => l10n.jobCalipers,
    Job.brakeHoses => l10n.jobBrakeHoses,
    Job.handbrakeCable => l10n.jobHandbrakeCable,
    Job.frontTyres => l10n.jobFrontTyres,
    Job.rearTyres => l10n.jobRearTyres,
    Job.tyreRotation => l10n.jobTyreRotation,
    Job.balancing => l10n.jobBalancing,
    Job.wheelAlignment => l10n.jobWheelAlignment,
    Job.punctureRepair => l10n.jobPunctureRepair,
    Job.seasonalChange => l10n.jobSeasonalChange,
    Job.tyreValves => l10n.jobTyreValves,
    Job.timingBelt => l10n.jobTimingBelt,
    Job.timingPulleys => l10n.jobTimingPulleys,
    Job.waterPump => l10n.jobWaterPump,
    Job.timingChain => l10n.jobTimingChain,
    Job.auxiliaryBelt => l10n.jobAuxiliaryBelt,
    Job.coolant => l10n.jobCoolant,
    Job.thermostat => l10n.jobThermostat,
    Job.radiator => l10n.jobRadiator,
    Job.coolantHoses => l10n.jobCoolantHoses,
    Job.acRecharge => l10n.jobAcRecharge,
    Job.acDisinfection => l10n.jobAcDisinfection,
    Job.acCompressor => l10n.jobAcCompressor,
    Job.sparkPlugs => l10n.jobSparkPlugs,
    Job.glowPlugs => l10n.jobGlowPlugs,
    Job.ignitionCoils => l10n.jobIgnitionCoils,
    Job.batteryReplaced => l10n.jobBatteryReplaced,
    Job.batteryCharged => l10n.jobBatteryCharged,
    Job.batteryTerminals => l10n.jobBatteryTerminals,
    Job.leftDippedBeam => l10n.jobLeftDippedBeam,
    Job.rightDippedBeam => l10n.jobRightDippedBeam,
    Job.leftMainBeam => l10n.jobLeftMainBeam,
    Job.rightMainBeam => l10n.jobRightMainBeam,
    Job.leftFrontPosition => l10n.jobLeftFrontPosition,
    Job.rightFrontPosition => l10n.jobRightFrontPosition,
    Job.leftFrontIndicator => l10n.jobLeftFrontIndicator,
    Job.rightFrontIndicator => l10n.jobRightFrontIndicator,
    Job.leftRearIndicator => l10n.jobLeftRearIndicator,
    Job.rightRearIndicator => l10n.jobRightRearIndicator,
    Job.leftRearLight => l10n.jobLeftRearLight,
    Job.rightRearLight => l10n.jobRightRearLight,
    Job.leftBrakeLight => l10n.jobLeftBrakeLight,
    Job.rightBrakeLight => l10n.jobRightBrakeLight,
    Job.thirdBrakeLight => l10n.jobThirdBrakeLight,
    Job.leftFrontFog => l10n.jobLeftFrontFog,
    Job.rightFrontFog => l10n.jobRightFrontFog,
    Job.rearFog => l10n.jobRearFog,
    Job.reversingLight => l10n.jobReversingLight,
    Job.plateLight => l10n.jobPlateLight,
    Job.interiorLight => l10n.jobInteriorLight,
    Job.frontWiperBlades => l10n.jobFrontWiperBlades,
    Job.rearWiperBlade => l10n.jobRearWiperBlade,
    Job.washerFluid => l10n.jobWasherFluid,
    Job.frontShocks => l10n.jobFrontShocks,
    Job.rearShocks => l10n.jobRearShocks,
    Job.strutMounts => l10n.jobStrutMounts,
    Job.springs => l10n.jobSprings,
    Job.bushes => l10n.jobBushes,
    Job.ballJoints => l10n.jobBallJoints,
    Job.wishbones => l10n.jobWishbones,
    Job.clutchKit => l10n.jobClutchKit,
    Job.flywheel => l10n.jobFlywheel,
    Job.releaseBearing => l10n.jobReleaseBearing,
    Job.clutchFluid => l10n.jobClutchFluid,
    Job.clutchCable => l10n.jobClutchCable,
    Job.gearboxOil => l10n.jobGearboxOil,
    Job.differentialOil => l10n.jobDifferentialOil,
    Job.cvBoots => l10n.jobCvBoots,
    Job.driveshafts => l10n.jobDriveshafts,
    Job.silencer => l10n.jobSilencer,
    Job.catalyticConverter => l10n.jobCatalyticConverter,
    Job.particulateFilter => l10n.jobParticulateFilter,
    Job.adBlue => l10n.jobAdBlue,
    Job.lambdaSensor => l10n.jobLambdaSensor,
  };
}

/// The name of a job done: the job's, or the text typed under Other.
extension JobDoneLabel on JobDone {
  String label(AppLocalizations l10n) => switch (job) {
    final job? => job.label(l10n),
    null when other.trim().isNotEmpty => other.trim(),
    null => l10n.jobOther,
  };
}

/// The name of a part type: the job's, or for a reference logged before
/// v0.6.0 that is not a job, its operation's (spec 0023, R14).
extension PartTypeVisuals on PartType {
  String label(AppLocalizations l10n) =>
      job?.label(l10n) ?? operation.label(l10n);

  IconData get icon => operation.icon;
}

/// The name of a tyre season (spec 0025).
extension TyreSeasonLabel on TyreSeason {
  String label(AppLocalizations l10n) => switch (this) {
    TyreSeason.summer => l10n.seasonSummer,
    TyreSeason.winter => l10n.seasonWinter,
    TyreSeason.allSeason => l10n.seasonAll,
  };
}

/// How a part reads (spec 0025, R4): "Michelin CrossClimate 2 · 205/55
/// R16 91V · All season", "Purflux · LS 973".
extension PartReading on PartReference {
  String reads(AppLocalizations l10n) =>
      PartText.describe(this, season: (season) => season.label(l10n));

  /// "Oil filter · Purflux · LS 973": its type, then how it reads, on a
  /// maintenance (spec 0024, R3).
  String readsWithType(AppLocalizations l10n) => [
    type.label(l10n),
    reads(l10n),
  ].where((text) => text.isNotEmpty).join(' · ');
}

/// [name] inside a sentence: its first letter in lower case, unless the
/// first word has other capitals ("AdBlue") or is a text typed under
/// Other.
String inSentence(String name) {
  if (name.isEmpty) return name;
  final first = name.split(' ').first;
  if (first.length > 1 &&
      first.substring(1) != first.substring(1).toLowerCase()) {
    return name;
  }
  return name[0].toLowerCase() + name.substring(1);
}

/// An operation and what was done: "Brakes: front pads, brake fluid", or
/// the operation alone when nothing is said (spec 0023, R11, R13).
String operationDoneText(OperationDone done, AppLocalizations l10n) {
  final operation = done.operation.label(l10n);
  final jobs = [
    for (final job in done.jobs)
      if (job.isOther && job.other.trim().isNotEmpty)
        job.other.trim()
      else if (!job.isOther)
        inSentence(job.label(l10n)),
  ];
  // The operation Other has its text only.
  if (done.operation == Operation.other && jobs.isNotEmpty) {
    return jobs.join(', ');
  }
  return jobs.isEmpty
      ? operation
      : l10n.operationJobs(operation, jobs.join(', '));
}

/// The icon of the roadworthiness test (spec 0014).
const roadworthinessIcon = Icons.fact_check_outlined;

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

/// An operation's icon in a rounded square, tinted.
class CatalogueIcon extends StatelessWidget {
  const CatalogueIcon(this.operation, {super.key, this.size = 40});

  final Operation operation;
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
        operation.icon,
        size: size * 0.55,
        color: colors.onPrimaryContainer,
      ),
    );
  }
}
