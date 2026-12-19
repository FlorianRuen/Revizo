import 'calendar_date.dart';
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
    final tests = _lastTestAndReinspections(entries);
    if (tests != null) {
      final (counted, reinspections) = tests;
      // Spec 0016, R4, R7: a test with no result counts as passed.
      bool passed(MaintenanceEntry test) => !(test.testResult?.failed ?? false);
      if (passed(counted) || reinspections.any(passed)) {
        // R2: valid 2 years from the counted test, until the day before.
        return RoadworthinessDate(
          counted.date.addMonths(24).addDays(-1),
          today,
          first: false,
        );
      }
      // Spec 0016, R4, R5: the re-inspection, within 2 months of the test.
      final latest = reinspections.isEmpty ? counted : reinspections.last;
      return RoadworthinessDate(
        _reinspectionDeadline(counted.date),
        today,
        first: false,
        reinspection: true,
        // R6: until a re-inspection passes, as long as the latest says so.
        critical: latest.testResult == RoadworthinessResult.failedCritical,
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
  static CalendarDate? lastTest(Iterable<MaintenanceEntry> entries) =>
      _lastTestAndReinspections(entries)?.$1.date;

  /// The last counted test, and the tests of its 2 months, oldest first.
  static (MaintenanceEntry, List<MaintenanceEntry>)? _lastTestAndReinspections(
    Iterable<MaintenanceEntry> entries,
  ) {
    final tests = [
      for (final entry in entries)
        if (entry.isRoadworthinessTest) entry,
    ]..sort((a, b) => a.date.compareTo(b.date));
    MaintenanceEntry? counted;
    var reinspections = <MaintenanceEntry>[];
    for (final test in tests) {
      if (counted != null && test.date <= _reinspectionDeadline(counted.date)) {
        reinspections.add(test);
        continue;
      }
      counted = test;
      reinspections = [];
    }
    return counted == null ? null : (counted, reinspections);
  }

  /// The last day of the 2 months after a test (R3; spec 0016, R4).
  static CalendarDate _reinspectionDeadline(CalendarDate test) =>
      test.addMonths(2).addDays(-1);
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
  RoadworthinessDate(
    this.date,
    CalendarDate today, {
    required this.first,
    this.reinspection = false,
    this.critical = false,
  }) : state = today > date
           ? RoadworthinessState.late
           : today >= date.addMonths(-2)
           ? RoadworthinessState.soon
           : RoadworthinessState.ok;

  final CalendarDate date;

  /// The first test of the car, counted from its first registration.
  final bool first;

  /// The re-inspection of a failed test (spec 0016, R4).
  final bool reinspection;

  /// The failed test found critical defects: not to be driven (R6).
  final bool critical;

  final RoadworthinessState state;
}
