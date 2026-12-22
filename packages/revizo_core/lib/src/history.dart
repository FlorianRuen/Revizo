import 'calendar_date.dart';
import 'catalogue.dart';
import 'entities.dart';
import 'money.dart';

/// What is computed from a car's maintenance entries, never stored
/// (ADR 0003).
abstract final class History {
  /// Newest first: by date, then by mileage, then by id for a stable order.
  static List<MaintenanceEntry> timeline(Iterable<MaintenanceEntry> entries) =>
      entries.toList()..sort((a, b) {
        final byDate = b.date.compareTo(a.date);
        if (byDate != 0) return byDate;
        final byMileage = b.mileage.compareTo(a.mileage);
        if (byMileage != 0) return byMileage;
        return b.id.compareTo(a.id);
      });

  /// The last entry with [job] (spec 0023: the same job, or Other within
  /// the same operation), the old operations included (R13), or `null`.
  static MaintenanceEntry? lastDone(
    Iterable<MaintenanceEntry> entries,
    JobDone job,
  ) {
    for (final entry in timeline(entries)) {
      if (entry.allJobs.any(job.sameJobAs)) return entry;
    }
    return null;
  }

  /// The last entry logged before v0.6.0 with the old [item], or `null`:
  /// for the intervals of v0.4.0 (spec 0018, R11).
  static MaintenanceEntry? lastDoneLegacy(
    Iterable<MaintenanceEntry> entries,
    CatalogueItem item,
  ) {
    for (final entry in timeline(entries)) {
      if (entry.legacyOperations.contains(item)) return entry;
    }
    return null;
  }

  /// The sum of the known costs, in euros, or `null` when none is known.
  static Money? totalCost(Iterable<MaintenanceEntry> entries) {
    final costs = [for (final entry in entries) ?entry.cost];
    if (costs.isEmpty) return null;
    return Money.sum(costs, costs.first.currency);
  }

  /// Entries grouped by year, newest year first, each newest first.
  static List<({int year, List<MaintenanceEntry> entries})> byYear(
    Iterable<MaintenanceEntry> entries,
  ) {
    final groups = <int, List<MaintenanceEntry>>{};
    for (final entry in timeline(entries)) {
      groups.putIfAbsent(entry.date.year, () => []).add(entry);
    }
    return [
      for (final MapEntry(:key, :value) in groups.entries)
        (year: key, entries: value),
    ];
  }

  /// The car's mileage at each entry, oldest first, from [since] on when
  /// given (spec 0012, R4).
  /// The roadworthiness [tests] are readings too (spec 0019, R4).
  static List<MileagePoint> mileagePoints(
    Iterable<MaintenanceEntry> entries, {
    Iterable<RoadworthinessTest> tests = const [],
    CalendarDate? since,
  }) {
    final points =
        [
          for (final entry in entries)
            (date: entry.date, mileage: entry.mileage),
          for (final test in tests) (date: test.date, mileage: test.mileage),
        ]..sort((a, b) {
          final byDate = a.date.compareTo(b.date);
          return byDate != 0 ? byDate : a.mileage.compareTo(b.mileage);
        });
    return [
      for (final point in points)
        if (since == null || point.date >= since) point,
    ];
  }

  /// The points of the mileage chart (spec 0012, R4, amended by #122): one
  /// per day, the highest mileage of that day. With a single day there is
  /// no line to draw.
  static List<MileagePoint> chartPoints(
    Iterable<MaintenanceEntry> entries, {
    Iterable<RoadworthinessTest> tests = const [],
    CalendarDate? since,
  }) {
    final points = mileagePoints(entries, tests: tests, since: since);
    return [
      // Sorted by date then mileage: the last of a day is its highest.
      for (final (index, point) in points.indexed)
        if (index == points.length - 1 || points[index + 1].date != point.date)
          point,
    ];
  }

  /// The latest reading of [entries] and [tests]: date and mileage, or
  /// `null` with none.
  static MileagePoint? latestReading(
    Iterable<MaintenanceEntry> entries, {
    Iterable<RoadworthinessTest> tests = const [],
  }) {
    final points = mileagePoints(entries, tests: tests);
    return points.isEmpty ? null : points.last;
  }

  /// The average distance per year between the oldest and the newest
  /// entry, rounded to the nearest 10 km, or `null` without two entries
  /// at least 6 months apart, or when the mileage went down (spec 0012,
  /// R9).
  static int? kmPerYear(
    Iterable<MaintenanceEntry> entries, {
    Iterable<RoadworthinessTest> tests = const [],
  }) {
    final points = mileagePoints(entries, tests: tests);
    if (points.length < 2) return null;
    final first = points.first;
    final last = points.last;
    final days = first.date.daysUntil(last.date);
    if (first.date.addMonths(6) > last.date) return null;
    final distance = last.mileage - first.mileage;
    if (distance < 0) return null;
    final perYear = distance * 365.25 / days;
    return (perYear / 10).round() * 10;
  }
}

/// A car's mileage on a day, a point of the mileage chart (spec 0012).
typedef MileagePoint = ({CalendarDate date, int mileage});

/// The periods of the mileage chart (spec 0012, R4).
enum MileagePeriod {
  oneYear,
  threeYears,
  all;

  /// The first day shown, counted back from [today]; `null` for [all].
  CalendarDate? since(CalendarDate today) => switch (this) {
    oneYear => today.addMonths(-12),
    threeYears => today.addMonths(-36),
    all => null,
  };
}
