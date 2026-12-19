import 'package:revizo_core/revizo_core.dart';

/// Everything stored: the cars, their maintenance and their part
/// references. Small enough to be loaded whole after every change.
final class Garage {
  const Garage({
    this.vehicles = const [],
    this.entries = const [],
    this.parts = const [],
    this.intervals = const [],
  });

  static const empty = Garage();

  /// In the order they were added.
  final List<Vehicle> vehicles;
  final List<MaintenanceEntry> entries;
  final List<PartReference> parts;

  /// The service intervals the person changed (spec 0017, R6).
  final List<VehicleInterval> intervals;

  /// A car's changed intervals.
  List<VehicleInterval> intervalsOf(String vehicleId) => [
    for (final row in intervals)
      if (row.vehicleId == vehicleId) row,
  ];

  Vehicle? vehicle(String id) {
    for (final vehicle in vehicles) {
      if (vehicle.id == id) return vehicle;
    }
    return null;
  }

  MaintenanceEntry? entry(String id) {
    for (final entry in entries) {
      if (entry.id == id) return entry;
    }
    return null;
  }

  PartReference? part(String id) {
    for (final part in parts) {
      if (part.id == id) return part;
    }
    return null;
  }

  /// A car's maintenance, newest first.
  List<MaintenanceEntry> timelineOf(String vehicleId) =>
      History.timeline(entries.where((entry) => entry.vehicleId == vehicleId));

  /// A car's part references, in catalogue order, then by brand and
  /// reference.
  List<PartReference> partsOf(String vehicleId) =>
      parts.where((part) => part.vehicleId == vehicleId).toList()..sort((a, b) {
        final byType = a.type.index.compareTo(b.type.index);
        if (byType != 0) return byType;
        final byBrand = a.brand.toLowerCase().compareTo(b.brand.toLowerCase());
        if (byBrand != 0) return byBrand;
        return a.reference.compareTo(b.reference);
      });

  /// The references fitted during [entryId].
  List<PartReference> partsFittedDuring(String entryId) =>
      parts.where((part) => part.maintenanceId == entryId).toList();
}
