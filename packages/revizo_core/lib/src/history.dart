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

  /// The last entry that includes [operation], or `null`.
  static MaintenanceEntry? lastDone(
    Iterable<MaintenanceEntry> entries,
    CatalogueItem operation,
  ) {
    for (final entry in timeline(entries)) {
      if (entry.operations.contains(operation)) return entry;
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
}
