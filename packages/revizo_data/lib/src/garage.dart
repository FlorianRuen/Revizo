import 'package:revizo_core/revizo_core.dart';

/// Everything stored: the cars, their maintenance and their part
/// references. Small enough to be loaded whole after every change.
final class Garage {
  const Garage({
    this.vehicles = const [],
    this.entries = const [],
    this.parts = const [],
    this.tests = const [],
  });

  static const empty = Garage();

  /// In the order they were added.
  final List<Vehicle> vehicles;
  final List<MaintenanceEntry> entries;
  final List<PartReference> parts;

  /// Roadworthiness tests and re-inspections (spec 0019).
  final List<RoadworthinessTest> tests;

  RoadworthinessTest? test(String id) {
    for (final test in tests) {
      if (test.id == id) return test;
    }
    return null;
  }

  /// A car's tests and re-inspections.
  List<RoadworthinessTest> testsOf(String vehicleId) =>
      tests.where((test) => test.vehicleId == vehicleId).toList();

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
        final byType = a.type.compareTo(b.type);
        if (byType != 0) return byType;
        final byBrand = a.brand.toLowerCase().compareTo(b.brand.toLowerCase());
        if (byBrand != 0) return byBrand;
        return a.reference.compareTo(b.reference);
      });

  /// The references fitted during [entryId] (spec 0024), in the order
  /// they were chosen.
  List<PartReference> partsFittedDuring(String entryId) => [
    for (final id in entry(entryId)?.partIds ?? const <String>[]) ?part(id),
  ];

  /// The maintenances [partId] was fitted during, newest first (spec
  /// 0024, R5).
  List<MaintenanceEntry> fittedDuring(String partId) => switch (part(partId)) {
    null => const [],
    final part => PartsFitted.entriesOf(
      part,
      entries.where((entry) => entry.vehicleId == part.vehicleId),
    ),
  };
}
