import 'calendar_date.dart';
import 'catalogue.dart';
import 'entities.dart';
import 'history.dart';
import 'roadworthiness.dart';

/// An interval a person set for a car in v0.4.0 (spec 0017, R6), kept to
/// read schema 3 databases and version 2 backups (spec 0018, R11).
final class VehicleInterval {
  const VehicleInterval({
    required this.vehicleId,
    required this.item,
    this.interval,
    this.enabled = true,
  });

  final String vehicleId;
  final CatalogueItem item;

  /// `null` when [enabled] is false.
  final ServiceInterval? interval;
  final bool enabled;

  /// The reminders these intervals become (spec 0018, R11), by entry id:
  /// on the car's latest maintenance with the operation, unless it already
  /// has one. Rows off or without a value give nothing.
  static Map<String, ServiceInterval> toReminders(
    Iterable<VehicleInterval> intervals,
    Iterable<MaintenanceEntry> entries,
  ) {
    final result = <String, ServiceInterval>{};
    for (final row in intervals) {
      final interval = row.interval;
      if (!row.enabled || interval == null) continue;
      final latest = History.lastDone([
        for (final entry in entries)
          if (entry.vehicleId == row.vehicleId) entry,
      ], row.item);
      if (latest == null || latest.reminder != null) continue;
      result.putIfAbsent(latest.id, () => interval);
    }
    return result;
  }
}

/// The common intervals, to prefill a reminder (spec 0018, R1; the table
/// of spec 0017, R1).
abstract final class ServiceIntervals {
  static ServiceInterval? defaultFor(CatalogueItem item) => switch (item) {
    CatalogueItem.oilChange ||
    CatalogueItem.oilFilter ||
    CatalogueItem.cabinFilter => const ServiceInterval(km: 15000, months: 12),
    CatalogueItem.airFilter => const ServiceInterval(km: 30000, months: 24),
    CatalogueItem.fuelFilter ||
    CatalogueItem.sparkPlugs => const ServiceInterval(km: 60000, months: 48),
    CatalogueItem.timingBelt => const ServiceInterval(km: 120000, months: 60),
    CatalogueItem.coolant => const ServiceInterval(months: 60),
    CatalogueItem.airConditioning => const ServiceInterval(months: 24),
    _ => null,
  };

  /// The active reminder a new maintenance of [operations] ends (R3), on a
  /// car with [entries], or `null`. [excludeId] is the entry being edited.
  static MaintenanceEntry? ended(
    Iterable<CatalogueItem> operations,
    Iterable<MaintenanceEntry> entries, {
    String? excludeId,
  }) {
    for (final entry in MaintenanceDue.active([
      for (final entry in entries)
        if (entry.id != excludeId) entry,
    ])) {
      if (entry.operations.any(operations.contains)) return entry;
    }
    return null;
  }

  /// The frequency the editor offers for [operations] (R1, R3): the one of
  /// the reminder it ends, else the common value of the first operation
  /// that has one.
  static ServiceInterval? prefill(
    Iterable<CatalogueItem> operations,
    Iterable<MaintenanceEntry> entries, {
    String? excludeId,
  }) {
    if (ended(operations, entries, excludeId: excludeId)?.reminder
        case final interval?) {
      return interval;
    }
    for (final item in operations) {
      if (defaultFor(item) case final interval?) return interval;
    }
    return null;
  }
}

/// How close a due maintenance is (spec 0017, R4).
enum DueState { ok, soon, late }

/// An active maintenance reminder and when it is due (spec 0018, R2, R3;
/// spec 0017, R2 to R4).
final class MaintenanceDue {
  const MaintenanceDue({
    required this.entry,
    required this.interval,
    required this.state,
    this.byDate,
    this.atMileage,
    this.date,
  });

  /// The maintenance with the reminder.
  final MaintenanceEntry entry;
  final ServiceInterval interval;

  /// The date of the time interval, if any.
  final CalendarDate? byDate;

  /// The mileage of the distance interval, if any.
  final int? atMileage;

  /// The due date: the earlier of [byDate] and the date [atMileage] is
  /// estimated to be reached; `null` for a distance alone with no distance
  /// per year (spec 0017, R3).
  final CalendarDate? date;

  final DueState state;

  /// The operations of the reminder.
  List<CatalogueItem> get operations => entry.operations;

  /// The distance before the due mileage from which it is soon.
  static const soonKm = 1000;

  /// The entries of one car whose reminder is active, newest first: a
  /// reminder ends when a later maintenance has one of its operations
  /// (R3).
  static List<MaintenanceEntry> active(Iterable<MaintenanceEntry> entries) {
    final result = <MaintenanceEntry>[];
    final doneAgain = <CatalogueItem>{};
    for (final entry in History.timeline(entries)) {
      final ended = entry.operations.any(doneAgain.contains);
      doneAgain.addAll(entry.operations);
      if (entry.reminder != null && !ended) result.add(entry);
    }
    return result;
  }

  /// The active reminders of [vehicle]'s [entries], soonest first, those
  /// with no date last (R2 to R4).
  static List<MaintenanceDue> of(
    Vehicle vehicle,
    Iterable<MaintenanceEntry> entries,
    CalendarDate today, {
    Iterable<RoadworthinessTest> tests = const [],
  }) {
    final timeline = History.timeline(entries);
    // The roadworthiness tests are readings too (spec 0019, R4).
    final perYear = History.kmPerYear(timeline, tests: tests);
    final latest = History.latestReading(timeline, tests: tests);
    final result = <MaintenanceDue>[];
    for (final entry in active(timeline)) {
      final interval = entry.reminder!;
      final byDate = interval.months == null
          ? null
          : entry.date.addMonths(interval.months!);
      final atMileage = interval.km == null
          ? null
          : entry.mileage + interval.km!;
      // The date the mileage is reached, at the distance per year.
      CalendarDate? reached;
      if (atMileage != null && perYear != null && perYear > 0) {
        final left = atMileage - latest!.mileage;
        reached = latest.date.addDays((left * 365.25 / perYear).round());
      }
      final date = switch ((byDate, reached)) {
        (final a?, final b?) => a < b ? a : b,
        (final a?, null) => a,
        (null, final b) => b,
      };
      final late =
          (date != null && today > date) ||
          (atMileage != null && vehicle.mileage >= atMileage);
      final soon =
          (date != null && today >= date.addMonths(-1)) ||
          (atMileage != null && vehicle.mileage >= atMileage - soonKm);
      result.add(
        MaintenanceDue(
          entry: entry,
          interval: interval,
          byDate: byDate,
          atMileage: atMileage,
          date: date,
          state: late
              ? DueState.late
              : soon
              ? DueState.soon
              : DueState.ok,
        ),
      );
    }
    result.sort((a, b) {
      if (a.date == null || b.date == null) {
        return (a.date == null ? 1 : 0) - (b.date == null ? 1 : 0);
      }
      return a.date!.compareTo(b.date!);
    });
    return result;
  }
}

/// How long before a due date a notification comes (spec 0017, R8).
enum ReminderDelay {
  sixMonths('6m', months: 6),
  threeMonths('3m', months: 3),
  twoMonths('2m', months: 2),
  oneMonth('1m', months: 1),
  twoWeeks('2w', days: 14),
  oneWeek('1w', days: 7),
  threeDays('3d', days: 3),
  oneDay('1d', days: 1),
  sameDay('0d', days: 0);

  const ReminderDelay(this.key, {this.months = 0, this.days = 0});

  /// Stable name, stored in the phone's settings.
  final String key;
  final int months;
  final int days;

  /// The roadworthiness test's, by default (spec 0018, R8).
  static const defaults = {threeMonths, oneMonth, oneWeek};

  /// A maintenance reminder's, always (spec 0018, R10).
  static const maintenance = {oneWeek, sameDay};

  /// The day of the notification for a due [date].
  CalendarDate before(CalendarDate date) =>
      date.addMonths(-months).addDays(-days);

  static ReminderDelay? fromKey(String key) {
    for (final delay in values) {
      if (delay.key == key) return delay;
    }
    return null;
  }
}

/// What a notification is about (spec 0017, R10).
sealed class ReminderSubject {
  const ReminderSubject();
}

/// A maintenance reminder.
final class MaintenanceReminder extends ReminderSubject {
  const MaintenanceReminder(this.due);

  final MaintenanceDue due;
}

/// The roadworthiness test, or its re-inspection.
final class RoadworthinessReminder extends ReminderSubject {
  const RoadworthinessReminder(this.due);

  final RoadworthinessDate due;
}

/// A notification to schedule: on [day], about [subject] of [vehicle].
typedef PlannedReminder = ({
  CalendarDate day,
  Vehicle vehicle,
  ReminderSubject subject,
  ReminderDelay delay,
});

/// The notifications to schedule (spec 0018, R10; spec 0017, R11).
abstract final class ReminderPlanner {
  /// How far ahead, in months, and how many at most.
  static const months = 12;
  static const maximum = 100;

  /// The notifications of [vehicles], from [today] (included, the caller
  /// drops a time already past) to 12 months ahead, soonest first, 100 at
  /// most: the active maintenance reminders 1 week before and on the day,
  /// and the roadworthiness test of the cars that asked for it, at
  /// [testDelays]. [entries] and [tests] are of every car.
  static List<PlannedReminder> plan({
    required Iterable<Vehicle> vehicles,
    required Iterable<MaintenanceEntry> entries,
    Iterable<RoadworthinessTest> tests = const [],
    required Set<ReminderDelay> testDelays,
    required CalendarDate today,
  }) {
    final end = today.addMonths(months);
    final planned = <PlannedReminder>[];
    void add(
      Vehicle vehicle,
      ReminderSubject subject,
      CalendarDate? date,
      Set<ReminderDelay> delays,
    ) {
      if (date == null || today > date) return;
      for (final delay in ReminderDelay.values) {
        if (!delays.contains(delay)) continue;
        final day = delay.before(date);
        if (day < today || day > end) continue;
        planned.add((
          day: day,
          vehicle: vehicle,
          subject: subject,
          delay: delay,
        ));
      }
    }

    for (final vehicle in vehicles) {
      final own = [
        for (final entry in entries)
          if (entry.vehicleId == vehicle.id) entry,
      ];
      final ownTests = [
        for (final test in tests)
          if (test.vehicleId == vehicle.id) test,
      ];
      for (final due in MaintenanceDue.of(
        vehicle,
        own,
        today,
        tests: ownTests,
      )) {
        if (due.state == DueState.late) continue;
        add(
          vehicle,
          MaintenanceReminder(due),
          due.date,
          ReminderDelay.maintenance,
        );
      }
      if (!vehicle.remindRoadworthiness) continue;
      if (RoadworthinessDue.of(vehicle, ownTests, today)
          case final RoadworthinessDate due) {
        add(vehicle, RoadworthinessReminder(due), due.date, testDelays);
      }
    }
    planned.sort((a, b) => a.day.compareTo(b.day));
    return planned.take(maximum).toList();
  }
}
