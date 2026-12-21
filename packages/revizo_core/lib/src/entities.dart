import 'calendar_date.dart';
import 'catalogue.dart';
import 'fuel.dart';
import 'money.dart';
import 'plate.dart';
import 'search.dart';

/// A car (spec 0005).
final class Vehicle {
  const Vehicle({
    required this.id,
    required this.plate,
    required this.mileage,
    this.nickname = '',
    this.make = '',
    this.model = '',
    this.version = '',
    this.fuel,
    this.firstRegistration,
    this.vin = '',
    this.remindRoadworthiness = false,
    this.roadworthinessRule,
  });

  final String id;
  final Plate plate;

  /// Current mileage, in km (ADR 0002).
  final int mileage;
  final String nickname;
  final String make;
  final String model;

  /// Engine or trim: "1.5 dCi 90".
  final String version;
  final Fuel? fuel;
  final CalendarDate? firstRegistration;

  /// Normalised VIN, or empty.
  final String vin;

  /// Whether the roadworthiness test gets notifications (spec 0018, R6).
  final bool remindRoadworthiness;

  /// The roadworthiness rule the person chose, or `null` when not chosen:
  /// then it comes from the plate and the first registration (spec 0020,
  /// R2). See [roadworthinessRuleInForce].
  final RoadworthinessRule? roadworthinessRule;

  /// The rule that applies: the one chosen, else the default (spec 0020,
  /// R2, R3).
  RoadworthinessRule get roadworthinessRuleInForce =>
      roadworthinessRule ??
      RoadworthinessRule.defaultFor(
        plate.format,
        firstRegistration,
        make: make,
        model: model,
      );

  /// The name shown first: the nickname, else make and model, else the
  /// plate.
  String get displayName {
    if (nickname.trim().isNotEmpty) return nickname.trim();
    final makeModel = '$make $model'.trim();
    return makeModel.isNotEmpty ? makeModel : plate.value;
  }

  /// Make, model and version, as far as known: "Renault Clio 1.5 dCi 90".
  String get description =>
      [make, model, version].where((part) => part.trim().isNotEmpty).join(' ');

  Vehicle copyWith({int? mileage, bool? remindRoadworthiness}) => Vehicle(
    id: id,
    plate: plate,
    mileage: mileage ?? this.mileage,
    nickname: nickname,
    make: make,
    model: model,
    version: version,
    fuel: fuel,
    firstRegistration: firstRegistration,
    vin: vin,
    remindRoadworthiness: remindRoadworthiness ?? this.remindRoadworthiness,
    roadworthinessRule: roadworthinessRule,
  );
}

/// Which roadworthiness rule applies to a car (spec 0020, R1).
enum RoadworthinessRule {
  /// 4 years, then every 2 years (spec 0014).
  french('french'),

  /// A collection car: every 5 years, none before 1960.
  collection('collection'),

  /// A licence-free car: 5 years, then every 3 years (spec 0028).
  licenceFree('licence_free'),

  /// Nothing shown.
  none('none');

  const RoadworthinessRule(this.key);

  /// Stable name, stored in the database and in backups.
  final String key;

  /// `null` for an empty or unknown key: not chosen.
  static RoadworthinessRule? fromKey(String? key) {
    for (final rule in values) {
      if (rule.key == key) return rule;
    }
    return null;
  }

  /// The rule of a car whose person has not chosen one (spec 0020, R2):
  /// a French plate gives the French rule, the licence-free rule for the
  /// makes of licence-free cars (spec 0028, R2), or the collection rule
  /// when put on the road before 1960; any other plate gives none.
  static RoadworthinessRule defaultFor(
    PlateFormat format,
    CalendarDate? firstRegistration, {
    String make = '',
    String model = '',
  }) {
    if (format != PlateFormat.french) return none;
    if (isLicenceFree(make, model)) return licenceFree;
    if (firstRegistration != null && firstRegistration.year < 1960) {
      return collection;
    }
    return french;
  }

  /// Makes that only build licence-free cars (spec 0028, R2).
  static const _licenceFreeMakes = {'aixam', 'chatenet', 'ligier', 'microcar'};

  /// Whether [make] and [model] are a licence-free car (spec 0028, R2):
  /// Aixam, Chatenet, Ligier, Microcar, or the Citroën Ami; case and
  /// accents ignored.
  static bool isLicenceFree(String make, String model) {
    final key = NameSearch.key(make);
    return _licenceFreeMakes.contains(key) ||
        (key == 'citroen' && NameSearch.key(model) == 'ami');
  }
}

/// Who did a maintenance.
enum Performer {
  garage('garage'),
  myself('myself');

  const Performer(this.key);

  /// Stable name, stored in the database and in backups.
  final String key;

  static Performer fromKey(String key) => values.firstWhere(
    (performer) => performer.key == key,
    orElse: () => Performer.garage,
  );
}

/// The result of a roadworthiness test (spec 0016): the three results of
/// the French law.
enum RoadworthinessResult {
  passed('passed'),
  failedMajor('failedMajor'),
  failedCritical('failedCritical');

  const RoadworthinessResult(this.key);

  /// Stable name, stored in the database and in backups.
  final String key;

  bool get failed => this != passed;

  /// `null` for an empty or unknown key.
  static RoadworthinessResult? fromKey(String? key) {
    for (final result in values) {
      if (result.key == key) return result;
    }
    return null;
  }
}

/// How often a maintenance is to be done again: by time, distance or both
/// (spec 0018, R1). At least one is set.
final class ServiceInterval {
  const ServiceInterval({this.km, this.months})
    : assert(km != null || months != null);

  final int? km;
  final int? months;

  @override
  bool operator ==(Object other) =>
      other is ServiceInterval && other.km == km && other.months == months;

  @override
  int get hashCode => Object.hash(km, months);

  @override
  String toString() => 'ServiceInterval(km: $km, months: $months)';
}

/// An operation of a maintenance, with what was done (spec 0023, R11).
typedef OperationDone = ({Operation operation, List<JobDone> jobs});

/// A maintenance done on a car (spec 0006, spec 0023).
final class MaintenanceEntry {
  const MaintenanceEntry({
    required this.id,
    required this.vehicleId,
    required this.date,
    required this.mileage,
    this.jobs = const [],
    this.legacyOperations = const [],
    this.description = '',
    this.cost,
    this.performer = Performer.garage,
    this.garageName = '',
    this.notes = '',
    this.testResult,
    this.reminder,
    this.partIds = const [],
  });

  final String id;
  final String vehicleId;
  final CalendarDate date;

  /// The car's mileage on that day, in km.
  final int mileage;

  /// The ids of the car's part references fitted during it, each once
  /// (spec 0024, R1).
  final List<String> partIds;

  /// What was done, grouped by operation in the order the operations were
  /// chosen, each with its reminder (spec 0023, R3, R6).
  final List<JobDone> jobs;

  /// The operations of a maintenance logged before v0.6.0, from the old
  /// catalogue, in the order chosen, without duplicates (R13). Empty for
  /// one logged since.
  final List<CatalogueItem> legacyOperations;

  /// The free text of a maintenance logged before v0.6.0 (R5, R13).
  final String description;
  final Money? cost;
  final Performer performer;

  /// The garage's name, when [performer] is a garage. May be empty.
  final String garageName;
  final String notes;

  /// The result of the roadworthiness test, when the entry is one and it
  /// was said (spec 0016). `null` counts as passed (R7).
  final RoadworthinessResult? testResult;

  /// The reminder of a maintenance logged before v0.6.0, for all its
  /// operations (spec 0018, R1). `null`: none. Since v0.6.0, reminders
  /// are per job (spec 0023, R6).
  final ServiceInterval? reminder;

  /// Whether the entry is a roadworthiness test (spec 0014).
  bool get isRoadworthinessTest =>
      legacyOperations.contains(CatalogueItem.roadworthinessTest);

  /// What was done, the old operations included as R13 shows them: the
  /// ones that are now jobs (oil filter, spark plugs…).
  List<JobDone> get allJobs => [
    ...jobs,
    for (final item in legacyOperations)
      if (item.job case final job?) JobDone(job),
  ];

  /// Its operations, computed (spec 0023, Data): from its jobs, then from
  /// its old operations (R13), each once.
  List<Operation> get operations => {
    for (final job in jobs) job.operation,
    for (final item in legacyOperations) item.operation,
  }.toList();

  /// Each operation with its jobs (R11).
  List<OperationDone> get done {
    final all = allJobs;
    return [
      for (final operation in operations)
        (
          operation: operation,
          jobs: [
            for (final job in all)
              if (job.operation == operation) job,
          ],
        ),
    ];
  }

  /// The same entry, with [reminder] (spec 0018).
  MaintenanceEntry withReminder(ServiceInterval? reminder) =>
      _copy(reminder: reminder, jobs: jobs);

  /// The same entry, with the reminder of its job at [index] (R9).
  MaintenanceEntry withJobReminder(int index, ServiceInterval? reminder) =>
      _copy(
        reminder: this.reminder,
        jobs: [
          for (final (i, job) in jobs.indexed)
            i == index ? job.withReminder(reminder) : job,
        ],
      );

  MaintenanceEntry _copy({
    required ServiceInterval? reminder,
    required List<JobDone> jobs,
  }) => MaintenanceEntry(
    id: id,
    vehicleId: vehicleId,
    date: date,
    mileage: mileage,
    jobs: jobs,
    legacyOperations: legacyOperations,
    description: description,
    cost: cost,
    performer: performer,
    garageName: garageName,
    notes: notes,
    testResult: testResult,
    reminder: reminder,
    partIds: partIds,
  );

  /// The same entry, with [partIds] as its parts fitted (spec 0024).
  MaintenanceEntry withParts(List<String> partIds) => MaintenanceEntry(
    id: id,
    vehicleId: vehicleId,
    date: date,
    mileage: mileage,
    jobs: jobs,
    legacyOperations: legacyOperations,
    description: description,
    cost: cost,
    performer: performer,
    garageName: garageName,
    notes: notes,
    testResult: testResult,
    reminder: reminder,
    partIds: [
      ...{...partIds},
    ],
  );

  /// Whether the entry says what was done: an operation or a text.
  bool get hasContent => operations.isNotEmpty || description.trim().isNotEmpty;
}

/// A roadworthiness test, or the re-inspection of a failed one (spec
/// 0019, R1): its own record, not a maintenance.
final class RoadworthinessTest {
  const RoadworthinessTest({
    required this.id,
    required this.vehicleId,
    required this.date,
    required this.mileage,
    this.result = RoadworthinessResult.passed,
    this.centre = '',
    this.location = '',
    this.cost,
    this.notes = '',
    this.reinspectionOf,
  });

  final String id;
  final String vehicleId;
  final CalendarDate date;

  /// The car's mileage that day, in km (R4).
  final int mileage;
  final RoadworthinessResult result;

  /// The test centre's name, or empty.
  final String centre;

  /// Its town or address, or empty.
  final String location;
  final Money? cost;
  final String notes;

  /// The failed test this re-inspection belongs to; `null` for a test.
  final String? reinspectionOf;

  bool get isReinspection => reinspectionOf != null;
}

/// A part reference that fits a car (spec 0007), with the fields of its
/// kind (spec 0025, R2). Which maintenances it was fitted during is on
/// the maintenances (spec 0024, [MaintenanceEntry.partIds]).
final class PartReference {
  const PartReference({
    required this.id,
    required this.vehicleId,
    required this.type,
    this.reference = '',
    this.brand = '',
    this.notes = '',
    this.tyreSize = '',
    this.loadSpeed = '',
    this.model = '',
    this.season,
    this.product = '',
    this.viscosity = '',
    this.oilStandard = '',
    this.bulbType = '',
    this.length,
    this.secondLength,
    this.capacity,
    this.coldCranking,
  });

  final String id;
  final String vehicleId;

  /// A job, or an old type (spec 0023, R10, R14).
  final PartType type;

  /// The reference as typed, trimmed: "OC 90", "0 986 494 096". Empty for
  /// a tyre (spec 0025, R2).
  final String reference;
  final String brand;

  /// "From 03/2019, VIN from …".
  final String notes;

  /// A tyre's size, normalized: "205/55 R16" (spec 0025, R3).
  final String tyreSize;

  /// A tyre's load and speed index, upper case: "91V".
  final String loadSpeed;

  /// A tyre's model: "CrossClimate 2".
  final String model;
  final TyreSeason? season;

  /// An engine oil's product: "Quartz Ineo ECS".
  final String product;

  /// An engine oil's viscosity: "5W-30".
  final String viscosity;

  /// An engine oil's standard: "ACEA C3, VW 504 00".
  final String oilStandard;

  /// A bulb's type: "H7".
  final String bulbType;

  /// A wiper blade's length, in mm; the driver's side for the front.
  final int? length;

  /// The front passenger side's wiper blade length, in mm.
  final int? secondLength;

  /// A battery's capacity, in Ah.
  final int? capacity;

  /// A battery's cold cranking current, in A.
  final int? coldCranking;
}

/// A tyre's season (spec 0025, R2).
enum TyreSeason {
  summer('summer'),
  winter('winter'),
  allSeason('all_season');

  const TyreSeason(this.key);

  /// Stable name, stored in the database and in backups.
  final String key;

  /// `null` for an empty or unknown key.
  static TyreSeason? fromKey(String? key) {
    for (final season in values) {
      if (season.key == key) return season;
    }
    return null;
  }
}
