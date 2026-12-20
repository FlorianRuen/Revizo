import 'entities.dart';
import 'money.dart';

/// What a car cost in one calendar year (spec 0021, R3).
final class CostYear {
  const CostYear({required this.year, this.maintenance, this.tests});

  final int year;

  /// The costs of the year's maintenances, or `null` when none has one.
  final Money? maintenance;

  /// The costs of the year's roadworthiness tests and re-inspections, or
  /// `null` when none has one.
  final Money? tests;

  /// The year's total.
  Money get total => switch ((maintenance, tests)) {
    (final Money m, final Money t) => m + t,
    (final Money m, null) => m,
    (null, final Money t) => t,
    (null, null) => throw StateError('a year without a cost'),
  };
}

/// The costs entered for a car, per calendar year (spec 0021). Computed,
/// never stored (ADR 0003).
final class CostSummary {
  const CostSummary._({
    required this.total,
    required this.years,
    required this.withoutCost,
  });

  /// The summary of [entries] and [tests], one car's, or `null` when none
  /// has a cost (R1). A cost of 0 € counts as entered.
  static CostSummary? of(
    Iterable<MaintenanceEntry> entries,
    Iterable<RoadworthinessTest> tests,
  ) {
    final maintenance = <int, Money>{};
    final testCosts = <int, Money>{};
    var withoutCost = 0;
    Money? total;
    for (final entry in entries) {
      final cost = entry.cost;
      if (cost == null) {
        withoutCost++;
        continue;
      }
      maintenance.update(
        entry.date.year,
        (sum) => sum + cost,
        ifAbsent: () => cost,
      );
      total = total == null ? cost : total + cost;
    }
    for (final test in tests) {
      final cost = test.cost;
      if (cost == null) continue;
      testCosts.update(
        test.date.year,
        (sum) => sum + cost,
        ifAbsent: () => cost,
      );
      total = total == null ? cost : total + cost;
    }
    if (total == null) return null;
    final yearList = {...maintenance.keys, ...testCosts.keys}.toList()
      ..sort((a, b) => b.compareTo(a));
    return CostSummary._(
      total: total,
      years: [
        for (final year in yearList)
          CostYear(
            year: year,
            maintenance: maintenance[year],
            tests: testCosts[year],
          ),
      ],
      withoutCost: withoutCost,
    );
  }

  /// Every cost entered (R2).
  final Money total;

  /// The years with a cost, newest first (R3).
  final List<CostYear> years;

  /// The number of maintenances without a cost (R4).
  final int withoutCost;

  /// The year of the oldest cost (R2).
  int get firstYear => years.last.year;
}
