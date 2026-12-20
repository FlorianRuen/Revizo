import 'calendar_date.dart';
import 'catalogue.dart';
import 'fuel.dart';
import 'money.dart';
import 'plate.dart';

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
      RoadworthinessRule.defaultFor(plate.format, firstRegistration);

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
  /// a French plate gives the French rule, or the collection rule when put
  /// on the road before 1960; any other plate gives none.
  static RoadworthinessRule defaultFor(
    PlateFormat format,
    CalendarDate? firstRegistration,
  ) {
    if (format != PlateFormat.french) return none;
    if (firstRegistration != null && firstRegistration.year < 1960) {
      return collection;
    }
    return french;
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

/// A maintenance done on a car (spec 0006).
final class MaintenanceEntry {
  const MaintenanceEntry({
    required this.id,
    required this.vehicleId,
    required this.date,
    required this.mileage,
    this.operations = const [],
    this.description = '',
    this.cost,
    this.performer = Performer.garage,
    this.garageName = '',
    this.notes = '',
    this.testResult,
    this.reminder,
  });

  final String id;
  final String vehicleId;
  final CalendarDate date;

  /// The car's mileage on that day, in km.
  final int mileage;

  /// Operations from the catalogue, in the order chosen, without
  /// duplicates.
  final List<CatalogueItem> operations;

  /// Free text: what is not in the catalogue, or details.
  final String description;
  final Money? cost;
  final Performer performer;

  /// The garage's name, when [performer] is a garage. May be empty.
  final String garageName;
  final String notes;

  /// The result of the roadworthiness test, when the entry is one and it
  /// was said (spec 0016). `null` counts as passed (R7).
  final RoadworthinessResult? testResult;

  /// How often its operations are to be done again, when the person asked
  /// to be reminded (spec 0018, R1). `null`: no reminder.
  final ServiceInterval? reminder;

  /// Whether the entry is a roadworthiness test (spec 0014).
  bool get isRoadworthinessTest =>
      operations.contains(CatalogueItem.roadworthinessTest);

  /// The same entry, with [reminder] (spec 0018).
  MaintenanceEntry withReminder(ServiceInterval? reminder) => MaintenanceEntry(
    id: id,
    vehicleId: vehicleId,
    date: date,
    mileage: mileage,
    operations: operations,
    description: description,
    cost: cost,
    performer: performer,
    garageName: garageName,
    notes: notes,
    testResult: testResult,
    reminder: reminder,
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

/// A part reference that fits a car (spec 0007).
final class PartReference {
  const PartReference({
    required this.id,
    required this.vehicleId,
    required this.type,
    required this.reference,
    this.brand = '',
    this.notes = '',
    this.maintenanceId,
  });

  final String id;
  final String vehicleId;
  final CatalogueItem type;

  /// The reference as typed, trimmed: "OC 90", "0 986 494 096".
  final String reference;
  final String brand;

  /// "From 03/2019, VIN from …".
  final String notes;

  /// The maintenance during which it was fitted, if known.
  final String? maintenanceId;
}
