import 'entities.dart';

/// The operations: the part of the car a maintenance is about (spec
/// 0023, R1), in the order of the editor.
///
/// [key] is stored: never rename or reuse one (ADR 0003). The keys of the
/// catalogue of spec 0006 that are operations keep their meaning: `bulbs`
/// is Lights, `coolant` is Cooling. Adding a value needs its icon and its
/// names in both languages in the app.
enum Operation {
  oilChange('oil_change'),
  brakes('brakes'),
  tyres('tyres'),
  timing('timing'),
  cooling('coolant'),
  airConditioning('air_conditioning'),
  ignition('ignition'),
  battery('battery'),
  lights('bulbs'),
  wipers('wipers'),
  suspension('suspension'),
  clutch('clutch'),
  drivetrain('drivetrain'),
  exhaust('exhaust'),
  other('other');

  const Operation(this.key);

  /// Stable name, stored in the database and in backups.
  final String key;

  /// Its jobs, in the order of R1, without Other: every operation also
  /// offers Other ([JobDone.other]). The operation Other has none.
  List<Job> get jobs => [
    for (final job in Job.values)
      if (job.operation == this) job,
  ];

  /// The operation stored as [key], or `null` for an unknown key.
  static Operation? fromKey(String key) {
    for (final operation in values) {
      if (operation.key == key) return operation;
    }
    return null;
  }
}

/// What was done, within an operation (spec 0023, R1): each job belongs
/// to one operation only. Other is not a job: see [JobDone.other].
///
/// [key] is stored: never rename or reuse one (ADR 0003). The keys of the
/// catalogue of spec 0006 that are jobs keep their meaning (`oil_filter`,
/// `spark_plugs`, `timing_belt`…). No job uses the key of an operation, or
/// `other`.
enum Job {
  engineOil('engine_oil', Operation.oilChange),
  oilFilter('oil_filter', Operation.oilChange),
  airFilter('air_filter', Operation.oilChange),
  fuelFilter('fuel_filter', Operation.oilChange),
  cabinFilter('cabin_filter', Operation.oilChange),
  serviceReset('service_reset', Operation.oilChange, isPart: false),

  frontPads('front_brake_pads', Operation.brakes),
  rearPads('rear_brake_pads', Operation.brakes),
  frontDiscs('front_brake_discs', Operation.brakes),
  rearDiscs('rear_brake_discs', Operation.brakes),
  rearDrums('rear_brake_drums', Operation.brakes),
  rearShoes('rear_brake_shoes', Operation.brakes),
  brakeFluid('brake_fluid', Operation.brakes),
  calipers('brake_calipers', Operation.brakes),
  brakeHoses('brake_hoses', Operation.brakes),
  handbrakeCable('handbrake_cable', Operation.brakes),

  frontTyres('front_tyres', Operation.tyres),
  rearTyres('rear_tyres', Operation.tyres),
  tyreRotation('tyre_rotation', Operation.tyres, isPart: false),
  balancing('wheel_balancing', Operation.tyres, isPart: false),
  wheelAlignment('wheel_alignment', Operation.tyres, isPart: false),
  punctureRepair('puncture_repair', Operation.tyres, isPart: false),
  seasonalChange('seasonal_tyre_change', Operation.tyres, isPart: false),
  tyreValves('tyre_valves', Operation.tyres),

  timingBelt('timing_belt', Operation.timing),
  timingPulleys('timing_pulleys', Operation.timing),
  waterPump('water_pump', Operation.timing),
  timingChain('timing_chain', Operation.timing),
  auxiliaryBelt('auxiliary_belt', Operation.timing),

  coolant('coolant_fluid', Operation.cooling),
  thermostat('thermostat', Operation.cooling),
  radiator('radiator', Operation.cooling),
  coolantHoses('coolant_hoses', Operation.cooling),

  acRecharge('ac_recharge', Operation.airConditioning, isPart: false),
  acDisinfection('ac_disinfection', Operation.airConditioning, isPart: false),
  acCompressor('ac_compressor', Operation.airConditioning),

  sparkPlugs('spark_plugs', Operation.ignition),
  glowPlugs('glow_plugs', Operation.ignition),
  ignitionCoils('ignition_coils', Operation.ignition),

  batteryReplaced('battery_replaced', Operation.battery),
  batteryCharged('battery_charged', Operation.battery, isPart: false),
  batteryTerminals('battery_terminals', Operation.battery),

  leftDippedBeam('left_dipped_beam', Operation.lights),
  rightDippedBeam('right_dipped_beam', Operation.lights),
  leftMainBeam('left_main_beam', Operation.lights),
  rightMainBeam('right_main_beam', Operation.lights),
  leftFrontPosition('left_front_position_light', Operation.lights),
  rightFrontPosition('right_front_position_light', Operation.lights),
  leftFrontIndicator('left_front_indicator', Operation.lights),
  rightFrontIndicator('right_front_indicator', Operation.lights),
  leftRearIndicator('left_rear_indicator', Operation.lights),
  rightRearIndicator('right_rear_indicator', Operation.lights),
  leftRearLight('left_rear_light', Operation.lights),
  rightRearLight('right_rear_light', Operation.lights),
  leftBrakeLight('left_brake_light', Operation.lights),
  rightBrakeLight('right_brake_light', Operation.lights),
  thirdBrakeLight('third_brake_light', Operation.lights),
  leftFrontFog('left_front_fog_light', Operation.lights),
  rightFrontFog('right_front_fog_light', Operation.lights),
  rearFog('rear_fog_light', Operation.lights),
  reversingLight('reversing_light', Operation.lights),
  plateLight('number_plate_light', Operation.lights),
  interiorLight('interior_light', Operation.lights),

  frontWiperBlades('front_wiper_blades', Operation.wipers),
  rearWiperBlade('rear_wiper_blade', Operation.wipers),
  washerFluid('washer_fluid', Operation.wipers),

  frontShocks('front_shock_absorbers', Operation.suspension),
  rearShocks('rear_shock_absorbers', Operation.suspension),
  strutMounts('strut_mounts', Operation.suspension),
  springs('springs', Operation.suspension),
  bushes('suspension_bushes', Operation.suspension),
  ballJoints('ball_joints', Operation.suspension),
  wishbones('wishbones', Operation.suspension),

  clutchKit('clutch_kit', Operation.clutch),
  flywheel('flywheel', Operation.clutch),
  releaseBearing('release_bearing', Operation.clutch),
  clutchFluid('clutch_fluid', Operation.clutch),
  clutchCable('clutch_cable', Operation.clutch),

  gearboxOil('gearbox_oil', Operation.drivetrain),
  differentialOil('differential_oil', Operation.drivetrain),
  cvBoots('cv_joint_boots', Operation.drivetrain),
  driveshafts('driveshafts', Operation.drivetrain),

  silencer('silencer', Operation.exhaust),
  catalyticConverter('catalytic_converter', Operation.exhaust),
  particulateFilter('particulate_filter', Operation.exhaust),
  adBlue('adblue', Operation.exhaust),
  lambdaSensor('lambda_sensor', Operation.exhaust);

  const Job(this.key, this.operation, {this.isPart = true});

  /// Stable name, stored in the database and in backups.
  final String key;
  final Operation operation;

  /// Whether a part reference can be of this job (spec 0023, R10).
  final bool isPart;

  /// The jobs a part reference can be of, in catalogue order (R10).
  static List<Job> get parts => [
    for (final job in values)
      if (job.isPart) job,
  ];

  /// The job stored as [key], or `null` for an unknown key or `other`.
  static Job? fromKey(String key) {
    for (final job in values) {
      if (job.key == key) return job;
    }
    return null;
  }
}

/// A job done during a maintenance (spec 0023, R3, R6): a [Job], or Other
/// with a text, within its [operation], and its reminder.
final class JobDone {
  JobDone(Job this.job, {this.reminder})
    : operation = job.operation,
      other = '';

  /// Other within [operation], with [other] as the text.
  const JobDone.other(this.operation, this.other, {this.reminder}) : job = null;

  /// The key stored for Other, in place of a job's.
  static const otherKey = 'other';

  final Operation operation;

  /// `null` for Other.
  final Job? job;

  /// The text of Other; empty for a job.
  final String other;

  /// How often it is to be done again, when asked (R6). `null`: none.
  final ServiceInterval? reminder;

  bool get isOther => job == null;

  /// The key stored for it: the job's, or `other`.
  String get key => job?.key ?? otherKey;

  /// Whether [that] is the same job: the same [Job], or Other within the
  /// same operation (R8).
  bool sameJobAs(JobDone that) =>
      operation == that.operation && job == that.job;

  JobDone withReminder(ServiceInterval? reminder) => switch (job) {
    final job? => JobDone(job, reminder: reminder),
    null => JobDone.other(operation, other, reminder: reminder),
  };

  @override
  bool operator ==(Object other) =>
      other is JobDone &&
      other.operation == operation &&
      other.job == job &&
      other.other == this.other &&
      other.reminder == reminder;

  @override
  int get hashCode => Object.hash(operation, job, other, reminder);

  @override
  String toString() => 'JobDone(${operation.key}, $key, "$other", $reminder)';
}

/// What a part reference is for (spec 0023, R10, R14): a job, or the
/// type of a reference logged before v0.6.0 that is not a job (brake
/// pads, tyres…), shown as its operation.
final class PartType implements Comparable<PartType> {
  const PartType.job(Job this.job) : legacy = null;

  const PartType._legacy(CatalogueItem this.legacy) : job = null;

  /// The type stored as [key]: a job, else the old item, whose job it is
  /// when it has one.
  factory PartType.fromKey(String key) {
    if (Job.fromKey(key) case final job?) return PartType.job(job);
    final item = CatalogueItem.fromKey(key);
    if (item.job case final job?) return PartType.job(job);
    return PartType._legacy(item);
  }

  /// `null` for a type logged before v0.6.0 that is not a job.
  final Job? job;
  final CatalogueItem? legacy;

  /// Stable name, stored in the database and in backups: the job's, or
  /// the old item's, unchanged (R14).
  String get key => job?.key ?? legacy!.key;

  Operation get operation => job?.operation ?? legacy!.operation;

  /// By operation, the old types first, then by job, in catalogue order.
  @override
  int compareTo(PartType other) {
    final byOperation = operation.index.compareTo(other.operation.index);
    if (byOperation != 0) return byOperation;
    return (job?.index ?? -1).compareTo(other.job?.index ?? -1);
  }

  @override
  bool operator ==(Object other) => other is PartType && other.key == key;

  @override
  int get hashCode => key.hashCode;

  @override
  String toString() => 'PartType($key)';
}

/// The catalogue of spec 0006, before v0.6.0: one flat list of operations
/// and part types. Kept to read the maintenances and the part references
/// logged before (spec 0023, R13, R14), and the intervals of v0.4.0.
///
/// [key] is stored: never rename or reuse one.
enum CatalogueItem {
  oilChange('oil_change', Operation.oilChange),
  oilFilter('oil_filter', Operation.oilChange, Job.oilFilter),
  airFilter('air_filter', Operation.oilChange, Job.airFilter),
  cabinFilter('cabin_filter', Operation.oilChange, Job.cabinFilter),
  fuelFilter('fuel_filter', Operation.oilChange, Job.fuelFilter),
  brakePads('brake_pads', Operation.brakes),
  brakeDiscs('brake_discs', Operation.brakes),
  tyres('tyres', Operation.tyres),
  shockAbsorbers('shock_absorbers', Operation.suspension),
  timingBelt('timing_belt', Operation.timing, Job.timingBelt),
  battery('battery', Operation.battery),
  sparkPlugs('spark_plugs', Operation.ignition, Job.sparkPlugs),
  airConditioning('air_conditioning', Operation.airConditioning),
  coolant('coolant', Operation.cooling),
  wipers('wipers', Operation.wipers),
  bulbs('bulbs', Operation.lights),
  clutch('clutch', Operation.clutch),
  roadworthinessTest('roadworthiness_test', Operation.other),
  other('other', Operation.other);

  const CatalogueItem(this.key, this.operation, [this.job]);

  /// Stable name, stored in the database and in backups.
  final String key;

  /// The operation it shows as (R13).
  final Operation operation;

  /// The job it shows as, when it is one now (R13).
  final Job? job;

  /// The item stored as [key]; an unknown key, from a newer version,
  /// reads as [other].
  static CatalogueItem fromKey(String key) => values.firstWhere(
    (item) => item.key == key,
    orElse: () => CatalogueItem.other,
  );
}

/// The rule of the maintenance editor (spec 0023, R4).
abstract final class JobsRule {
  /// The [chosen] operations with no job and no text under Other in
  /// [jobs]: the maintenance cannot be saved while there is one.
  static List<Operation> missing(
    Iterable<Operation> chosen,
    Iterable<JobDone> jobs,
  ) => [
    for (final operation in chosen)
      if (!jobs.any(
        (job) =>
            job.operation == operation &&
            (!job.isOther || job.other.trim().isNotEmpty),
      ))
        operation,
  ];
}
