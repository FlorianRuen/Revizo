import 'calendar_date.dart';
import 'catalogue.dart';
import 'costs.dart';
import 'entities.dart';
import 'history.dart';
import 'money.dart';

/// What a car's history PDF holds, as plain data (spec 0022, R3 and R4):
/// computed from the car, its maintenance, tests and part references, never
/// stored. The app lays it out; this decides what goes in and in which
/// order.
///
/// Without costs, no amount is in it (AC2). The notes of maintenances and
/// tests are left out (R5).
final class HistoryReport {
  const HistoryReport._({
    required this.vehicle,
    required this.includesCosts,
    required this.maintenance,
    required this.tests,
    required this.parts,
    required this.costs,
  });

  /// The report of [vehicle], from its [entries], [tests] and [parts]
  /// (other cars' are ignored). Amounts only when [includeCosts].
  factory HistoryReport.of({
    required Vehicle vehicle,
    required Iterable<MaintenanceEntry> entries,
    Iterable<RoadworthinessTest> tests = const [],
    Iterable<PartReference> parts = const [],
    required bool includeCosts,
  }) {
    final ownEntries = History.timeline(
      entries.where((entry) => entry.vehicleId == vehicle.id),
    );
    final ownTests = [
      for (final test in tests)
        if (test.vehicleId == vehicle.id) test,
    ];
    final ownParts = _sortedParts(
      parts.where((part) => part.vehicleId == vehicle.id),
    );
    final partsById = {for (final part in ownParts) part.id: part};
    final fitted = {for (final entry in ownEntries) ...entry.partIds};
    final testIds = {for (final test in ownTests) test.id};

    ReportTest reportTest(
      RoadworthinessTest test, [
      List<ReportTest> reinspections = const [],
    ]) => ReportTest(
      date: test.date,
      mileage: test.mileage,
      result: test.result,
      centre: test.centre.trim(),
      location: test.location.trim(),
      cost: includeCosts ? test.cost : null,
      reinspections: reinspections,
    );

    // A re-inspection whose test is gone is shown as a test of its own.
    final topLevel = [
      for (final test in ownTests)
        if (!test.isReinspection || !testIds.contains(test.reinspectionOf))
          test,
    ]..sort(_newestFirst);

    return HistoryReport._(
      vehicle: vehicle,
      includesCosts: includeCosts,
      costs: includeCosts ? CostSummary.of(ownEntries, ownTests) : null,
      maintenance: [
        for (final entry in ownEntries)
          ReportMaintenance(
            date: entry.date,
            mileage: entry.mileage,
            operations: List.unmodifiable(entry.done),
            description: entry.description.trim(),
            performer: entry.performer,
            garageName: entry.performer == Performer.garage
                ? entry.garageName.trim()
                : '',
            cost: includeCosts ? entry.cost : null,
            // Spec 0024, R8: the parts fitted, as on the car's parts page.
            partsFitted: [
              for (final part in ownParts)
                if (entry.partIds.contains(part.id) &&
                    partsById.containsKey(part.id))
                  ReportPart.of(part, withNotes: false),
            ],
          ),
      ],
      tests: [
        for (final test in topLevel)
          reportTest(test, [
            for (final reinspection
                in ownTests
                    .where((other) => other.reinspectionOf == test.id)
                    .toList()
                  ..sort((a, b) => -_newestFirst(a, b)))
              reportTest(reinspection),
          ]),
      ],
      // R3.4; spec 0024, R8: the references never fitted during one of
      // the car's maintenances.
      parts: [
        for (final part in ownParts)
          if (!fitted.contains(part.id)) ReportPart.of(part),
      ],
    );
  }

  final Vehicle vehicle;

  /// Whether the person chose **Include costs** (R4).
  final bool includesCosts;

  /// Newest first (R3.2).
  final List<ReportMaintenance> maintenance;

  /// Newest first, each with its re-inspections, oldest first (R3.3).
  final List<ReportTest> tests;

  /// The references never fitted during a maintenance (R3.4; spec 0024,
  /// R8).
  final List<ReportPart> parts;

  /// The costs per year of spec 0021, at the end of the PDF (R4): `null`
  /// without costs, or when no cost was entered.
  final CostSummary? costs;

  /// The PDF's file name (R2): `revizo-ab123cd-2026-12-20.pdf`, or the
  /// display name with spaces as dashes when the car has no plate.
  static String fileName(Vehicle vehicle, CalendarDate today) {
    final plate = _safe(vehicle.plate.value.replaceAll(RegExp(r'[\s-]'), ''));
    final name = plate.isNotEmpty
        ? plate
        : _safe(vehicle.displayName.trim().replaceAll(RegExp(r'\s+'), '-'));
    return name.isEmpty ? 'revizo-$today.pdf' : 'revizo-$name-$today.pdf';
  }

  /// Lower case, without the characters a file name cannot have.
  static String _safe(String text) => text
      .replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1F\x7F]'), '')
      .replaceAll(RegExp('-{2,}'), '-')
      .replaceAll(RegExp(r'^[.-]+|-+$'), '')
      .toLowerCase();

  static int _newestFirst(RoadworthinessTest a, RoadworthinessTest b) {
    final byDate = b.date.compareTo(a.date);
    if (byDate != 0) return byDate;
    final byMileage = b.mileage.compareTo(a.mileage);
    if (byMileage != 0) return byMileage;
    return b.id.compareTo(a.id);
  }

  /// In catalogue order, then by brand and reference, as on the car's
  /// parts page.
  static List<PartReference> _sortedParts(Iterable<PartReference> parts) =>
      parts.toList()..sort((a, b) {
        final byType = a.type.compareTo(b.type);
        if (byType != 0) return byType;
        final byBrand = a.brand.toLowerCase().compareTo(b.brand.toLowerCase());
        if (byBrand != 0) return byBrand;
        return a.reference.compareTo(b.reference);
      });
}

/// A maintenance in the report (R3.2).
final class ReportMaintenance {
  const ReportMaintenance({
    required this.date,
    required this.mileage,
    this.operations = const [],
    this.description = '',
    this.performer = Performer.garage,
    this.garageName = '',
    this.cost,
    this.partsFitted = const [],
  });

  final CalendarDate date;
  final int mileage;

  /// One per operation, with its jobs (spec 0023, R11).
  final List<OperationDone> operations;

  /// The free text of a maintenance logged before v0.6.0.
  final String description;
  final Performer performer;

  /// The garage's name, empty when unknown or done oneself.
  final String garageName;

  /// `null` without costs (R4) or when none was entered.
  final Money? cost;
  final List<ReportPart> partsFitted;
}

/// A roadworthiness test or re-inspection in the report (R3.3).
final class ReportTest {
  const ReportTest({
    required this.date,
    required this.mileage,
    required this.result,
    this.centre = '',
    this.location = '',
    this.cost,
    this.reinspections = const [],
  });

  final CalendarDate date;
  final int mileage;
  final RoadworthinessResult result;
  final String centre;
  final String location;

  /// `null` without costs (R4) or when none was entered.
  final Money? cost;

  /// Empty for a re-inspection.
  final List<ReportTest> reinspections;
}

/// A part reference in the report: fitted during a maintenance, or one of
/// the car's other references (R3.2 and R3.4).
final class ReportPart {
  const ReportPart({
    required this.type,
    required this.reference,
    this.brand = '',
    this.notes = '',
    this.part,
  });

  /// [part] in the report, its notes left out unless [withNotes].
  factory ReportPart.of(PartReference part, {bool withNotes = true}) =>
      ReportPart(
        type: part.type,
        brand: part.brand.trim(),
        reference: part.reference.trim(),
        notes: withNotes ? part.notes.trim() : '',
        part: part,
      );

  final PartType type;

  /// The reference whole, for how it reads (spec 0025, R4).
  final PartReference? part;
  final String brand;
  final String reference;

  /// Empty for a part fitted during a maintenance.
  final String notes;
}
