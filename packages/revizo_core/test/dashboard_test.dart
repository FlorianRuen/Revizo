import 'package:revizo_core/revizo_core.dart';
import 'package:test/test.dart';

MaintenanceEntry at(String id, String date, int mileage) => MaintenanceEntry(
  id: id,
  vehicleId: 'clio',
  date: CalendarDate.parse(date),
  mileage: mileage,
  legacyOperations: const [CatalogueItem.oilChange],
);

void main() {
  group('spec 0012', () {
    final clio = [
      at('a', '2022-03-10', 52000),
      at('b', '2024-05-01', 70000),
      at('c', '2025-12-20', 81000),
      at('d', '2026-03-02', 84200),
    ];
    final today = CalendarDate(2026, 12, 18);

    test('R9, AC2: 32,200 km over 3.98 years is 8,090 km per year', () {
      expect(History.kmPerYear(clio), 8090);
    });

    test('R9: needs two entries at least 6 months apart', () {
      expect(History.kmPerYear(const []), isNull);
      expect(History.kmPerYear([clio.first]), isNull);
      expect(
        History.kmPerYear([
          at('a', '2026-01-01', 10000),
          at('b', '2026-06-30', 15000),
        ]),
        isNull,
      );
      expect(
        History.kmPerYear([
          at('a', '2026-01-01', 10000),
          at('b', '2026-07-01', 15000),
        ]),
        10090,
      );
    });

    test('R4, AC3: points oldest first, within the period', () {
      expect(History.mileagePoints(clio).map((p) => p.mileage), [
        52000,
        70000,
        81000,
        84200,
      ]);
      final oneYear = MileagePeriod.oneYear.since(today);
      expect(oneYear, CalendarDate(2025, 12, 18));
      expect(
        History.mileagePoints(clio, since: oneYear).map((p) => p.mileage),
        [81000, 84200],
      );
      expect(
        History.mileagePoints(
          clio,
          since: MileagePeriod.threeYears.since(today),
        ).length,
        3,
      );
      expect(MileagePeriod.all.since(today), isNull);
    });
  });
}
