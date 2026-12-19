import 'calendar_date.dart';
import 'catalogue.dart';
import 'entities.dart';
import 'plate.dart';

/// When a car's next roadworthiness test (contrôle technique) is due
/// (spec 0014). French rule for passenger cars, Code de la route,
/// article R323-22.
sealed class RoadworthinessDue {
  const RoadworthinessDue();

  /// Computes it for [vehicle] from its roadworthiness [tests], on
  /// [today] (spec 0014; spec 0019, R5).
  static RoadworthinessDue of(
    Vehicle vehicle,
    Iterable<RoadworthinessTest> tests,
    CalendarDate today,
  ) {
    // Spec 0014, R6: only French plates; R7: cars put on the road before
    // 1960.
    if (vehicle.plate.format != PlateFormat.french) {
      return const RoadworthinessNotShown();
    }
    final registered = vehicle.firstRegistration;
    if (registered != null && registered.year < 1960) {
      return const RoadworthinessNotShown();
    }
    final counted = lastTest(tests);
    if (counted != null) {
      final reinspections = reinspectionsOf(counted, tests);
      if (!counted.result.failed ||
          reinspections.any((r) => !r.result.failed)) {
        // Valid 2 years from the counted test, until the day before.
        return RoadworthinessDate(
          counted.date.addMonths(24).addDays(-1),
          today,
          first: false,
        );
      }
      // The re-inspection, within 2 months of the test.
      final latest = reinspections.isEmpty ? counted : reinspections.last;
      return RoadworthinessDate(
        reinspectionDeadline(counted.date),
        today,
        first: false,
        reinspection: true,
        // Until a re-inspection passes, as long as the latest says so.
        critical: latest.result == RoadworthinessResult.failedCritical,
      );
    }
    if (registered == null) return const RoadworthinessUnknown();
    // Spec 0014, R1: before the 4th anniversary of the first registration.
    final first = registered.addMonths(48).addDays(-1);
    if (first < today) return const RoadworthinessNeedsLastTest();
    return RoadworthinessDate(first, today, first: true);
  }

  /// The last test that counts: the latest that is not a re-inspection
  /// (R5), or `null`.
  static RoadworthinessTest? lastTest(Iterable<RoadworthinessTest> tests) {
    RoadworthinessTest? last;
    for (final test in tests) {
      if (test.isReinspection) continue;
      if (last == null ||
          test.date > last.date ||
          (test.date == last.date && test.id.compareTo(last.id) > 0)) {
        last = test;
      }
    }
    return last;
  }

  /// The re-inspections of [test], oldest first.
  static List<RoadworthinessTest> reinspectionsOf(
    RoadworthinessTest test,
    Iterable<RoadworthinessTest> tests,
  ) => [
    for (final other in tests)
      if (other.reinspectionOf == test.id) other,
  ]..sort((a, b) => a.date.compareTo(b.date));

  /// The last day of the 2 months after a test (spec 0016, R4).
  static CalendarDate reinspectionDeadline(CalendarDate test) =>
      test.addMonths(2).addDays(-1);
}

/// The roadworthiness tests logged as maintenance before v0.5.0, and their
/// conversion (spec 0019, R7).
abstract final class RoadworthinessTests {
  /// Splits [entries]: each one with the "Roadworthiness test" operation
  /// becomes a test (a re-inspection when within the 2 months after a
  /// converted test of the same car); an entry with other operations stays
  /// a maintenance without the test and its cost. Returns the tests and
  /// the entries that remain.
  static ({List<RoadworthinessTest> tests, List<MaintenanceEntry> entries})
  fromEntries(Iterable<MaintenanceEntry> entries) {
    final tests = <RoadworthinessTest>[];
    final remaining = <MaintenanceEntry>[];
    final asTests =
        [
          for (final entry in entries)
            if (entry.isRoadworthinessTest) entry,
        ]..sort((a, b) {
          final byDate = a.date.compareTo(b.date);
          return byDate != 0 ? byDate : a.id.compareTo(b.id);
        });
    final counted = <String, RoadworthinessTest>{};
    for (final entry in asTests) {
      final previous = counted[entry.vehicleId];
      final isReinspection =
          previous != null &&
          entry.date <= RoadworthinessDue.reinspectionDeadline(previous.date);
      final notes = [
        entry.notes.trim(),
        entry.description.trim(),
      ].where((text) => text.isNotEmpty).join('\n');
      final test = RoadworthinessTest(
        id: entry.id,
        vehicleId: entry.vehicleId,
        date: entry.date,
        mileage: entry.mileage,
        result: entry.testResult ?? RoadworthinessResult.passed,
        centre: entry.performer == Performer.garage ? entry.garageName : '',
        cost: entry.cost,
        notes: notes,
        reinspectionOf: isReinspection ? previous.id : null,
      );
      tests.add(test);
      if (!isReinspection) counted[entry.vehicleId] = test;
    }
    for (final entry in entries) {
      if (!entry.isRoadworthinessTest) {
        remaining.add(entry);
        continue;
      }
      final others = [
        for (final item in entry.operations)
          if (item != CatalogueItem.roadworthinessTest) item,
      ];
      if (others.isEmpty) continue;
      remaining.add(
        MaintenanceEntry(
          id: entry.id,
          vehicleId: entry.vehicleId,
          date: entry.date,
          mileage: entry.mileage,
          operations: others,
          description: entry.description,
          performer: entry.performer,
          notes: entry.notes,
          garageName: entry.garageName,
          reminder: entry.reminder,
        ),
      );
    }
    return (tests: tests, entries: remaining);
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
