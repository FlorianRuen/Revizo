import 'calendar_date.dart';
import 'catalogue.dart';
import 'entities.dart';
import 'history.dart';
import 'roadworthiness.dart';

/// How often an operation is due: by distance, time or both (spec 0017,
/// R1). At least one is set.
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

/// An interval a person set for a car (spec 0017, R6): stored, unlike the
/// defaults. [interval] `null` with [enabled] true does not happen: such a
/// row is the default, and is not stored.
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

  /// Off: no due date, no reminder (R6).
  final bool enabled;
}

/// The default intervals (spec 0017, R1).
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

  /// The interval that applies to [item] on a car with [changed] intervals:
  /// the person's, or the default; `null` when off or none.
  static ServiceInterval? of(
    CatalogueItem item,
    Iterable<VehicleInterval> changed,
  ) {
    for (final row in changed) {
      if (row.item == item) return row.enabled ? row.interval : null;
    }
    return defaultFor(item);
  }
}

/// How close a due operation is (spec 0017, R4).
enum DueState { ok, soon, late }

/// When an operation is next due on a car (spec 0017, R2 to R4).
final class MaintenanceDue {
  const MaintenanceDue({
    required this.item,
    required this.interval,
    required this.last,
    required this.state,
    this.byDate,
    this.atMileage,
    this.date,
  });

  final CatalogueItem item;
  final ServiceInterval interval;

  /// The last maintenance with [item].
  final MaintenanceEntry last;

  /// The date of the time interval, if any.
  final CalendarDate? byDate;

  /// The mileage of the distance interval, if any.
  final int? atMileage;

  /// The due date (R4): the earlier of [byDate] and the date [atMileage] is
  /// estimated to be reached; `null` for a distance alone with no distance
  /// per year (R3).
  final CalendarDate? date;

  final DueState state;

  /// The distance before the due mileage from which it is soon (R4).
  static const soonKm = 1000;

  /// The due operations of [vehicle], soonest first, those with no date
  /// last (R2 to R5). [entries] are the car's; [changed] its intervals.
  static List<MaintenanceDue> of(
    Vehicle vehicle,
    Iterable<MaintenanceEntry> entries,
    Iterable<VehicleInterval> changed,
    CalendarDate today,
  ) {
    final timeline = History.timeline(entries);
    final perYear = History.kmPerYear(timeline);
    final latest = timeline.isEmpty ? null : timeline.first;
    final result = <MaintenanceDue>[];
    for (final item in CatalogueItem.values) {
      if (item == CatalogueItem.roadworthinessTest) continue;
      final interval = ServiceIntervals.of(item, changed);
      if (interval == null) continue;
      final last = timeline.where((e) => e.operations.contains(item));
      if (last.isEmpty) continue;
      final done = last.first;
      final byDate = interval.months == null
          ? null
          : done.date.addMonths(interval.months!);
      final atMileage = interval.km == null
          ? null
          : done.mileage + interval.km!;
      // R3: the date the mileage is reached, at the distance per year.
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
          item: item,
          interval: interval,
          last: done,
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

  static const defaults = {threeMonths, oneMonth, oneWeek};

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

/// A maintenance operation.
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

/// The notifications to schedule (spec 0017, R10, R11).
abstract final class ReminderPlanner {
  /// How far ahead, in months, and how many at most (R11).
  static const months = 12;
  static const maximum = 100;

  /// The notifications of [vehicles] at [delays], from [today] (included,
  /// the caller drops a time already past) to 12 months ahead, soonest
  /// first, 100 at most. [entries] and [intervals] are of every car.
  static List<PlannedReminder> plan({
    required Iterable<Vehicle> vehicles,
    required Iterable<MaintenanceEntry> entries,
    required Iterable<VehicleInterval> intervals,
    required Set<ReminderDelay> delays,
    required CalendarDate today,
  }) {
    final end = today.addMonths(months);
    final planned = <PlannedReminder>[];
    void add(Vehicle vehicle, ReminderSubject subject, CalendarDate? date) {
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
      final changed = [
        for (final row in intervals)
          if (row.vehicleId == vehicle.id) row,
      ];
      for (final due in MaintenanceDue.of(vehicle, own, changed, today)) {
        if (due.state == DueState.late) continue;
        add(vehicle, MaintenanceReminder(due), due.date);
      }
      if (RoadworthinessDue.of(vehicle, own, today)
          case final RoadworthinessDate due) {
        add(vehicle, RoadworthinessReminder(due), due.date);
      }
    }
    planned.sort((a, b) => a.day.compareTo(b.day));
    return planned.take(maximum).toList();
  }
}
