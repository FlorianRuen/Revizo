import 'calendar_date.dart';
import 'catalogue.dart';
import 'entities.dart';
import 'plate.dart';

/// When a car's next roadworthiness test (contrôle technique) is due
/// (spec 0014). French rule for passenger cars, Code de la route,
/// article R323-22.
sealed class RoadworthinessDue {
  const RoadworthinessDue();

  /// Computes it for [vehicle] from its [entries], on [today] (R1 to R7).
  static RoadworthinessDue of(
    Vehicle vehicle,
    Iterable<MaintenanceEntry> entries,
    CalendarDate today,
  ) {
    // R6: only French plates; R7: cars put on the road before 1960.
    if (vehicle.plate.format != PlateFormat.french) {
      return const RoadworthinessNotShown();
    }
    final registered = vehicle.firstRegistration;
    if (registered != null && registered.year < 1960) {
      return const RoadworthinessNotShown();
    }
    final last = lastTest(entries);
    if (last != null) {
      // R2: valid 2 years, until the day before.
      return RoadworthinessDate(
        last.addMonths(24).addDays(-1),
        today,
        first: false,
      );
    }
    if (registered == null) return const RoadworthinessUnknown();
    // R1: before the 4th anniversary of the first registration.
    final first = registered.addMonths(48).addDays(-1);
    if (first < today) return const RoadworthinessNeedsLastTest();
    return RoadworthinessDate(first, today, first: true);
  }

  /// The date of the last test that counts (R2, R3): a test within the
  /// 2 months after a counted one is its re-inspection (contre-visite)
  /// and does not move the date. `null` when none is logged.
  static CalendarDate? lastTest(Iterable<MaintenanceEntry> entries) {
    final dates = [
      for (final entry in entries)
        if (entry.operations.contains(CatalogueItem.roadworthinessTest))
          entry.date,
    ]..sort();
    CalendarDate? counted;
    for (final date in dates) {
      if (counted != null && date <= counted.addMonths(2).addDays(-1)) {
        continue;
      }
      counted = date;
    }
    return counted;
  }
}

/// Not shown: a plate that is not French, or a car from before 1960.
final class RoadworthinessNotShown extends RoadworthinessDue {
  const RoadworthinessNotShown();
}

/// Neither a first registration date nor a test: nothing to compute from.
final class RoadworthinessUnknown extends RoadworthinessDue {
  const RoadworthinessUnknown();
}

/// Over 4 years old with no test logged: the last test is needed.
final class RoadworthinessNeedsLastTest extends RoadworthinessDue {
  const RoadworthinessNeedsLastTest();
}

/// How close the due date is (R4).
enum RoadworthinessState {
  /// More than 2 months away.
  ok,

  /// Within the 2 months before it, the day itself included.
  soon,

  /// Past it.
  late,
}

/// The last day to have the test done.
final class RoadworthinessDate extends RoadworthinessDue {
  RoadworthinessDate(this.date, CalendarDate today, {required this.first})
    : state = today > date
          ? RoadworthinessState.late
          : today >= date.addMonths(-2)
          ? RoadworthinessState.soon
          : RoadworthinessState.ok;

  final CalendarDate date;

  /// The first test of the car, counted from its first registration.
  final bool first;

  final RoadworthinessState state;
}
