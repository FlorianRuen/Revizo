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

    group('#122: the chart has one point per day', () {
      final sameDay = [
        at('a', '2026-12-22', 202500),
        at('b', '2026-12-22', 245000),
        at('c', '2026-12-22', 202325),
      ];

      test('several readings on a day: the highest', () {
        expect(History.chartPoints(sameDay), [
          (date: CalendarDate(2026, 12, 22), mileage: 245000),
        ]);
        expect(
          History.chartPoints([...sameDay, at('d', '2025-03-10', 198000)]),
          [
            (date: CalendarDate(2025, 3, 10), mileage: 198000),
            (date: CalendarDate(2026, 12, 22), mileage: 245000),
          ],
        );
      });

      test('a roadworthiness test counts as a reading of its day', () {
        final test = RoadworthinessTest(
          id: 't',
          vehicleId: 'clio',
          date: CalendarDate(2026, 12, 22),
          mileage: 246000,
          result: RoadworthinessResult.passed,
        );
        expect(History.chartPoints(sameDay, tests: [test]), [
          (date: CalendarDate(2026, 12, 22), mileage: 246000),
        ]);
      });

      test('different days are kept, a lower mileage too', () {
        expect(History.chartPoints(clio), History.mileagePoints(clio));
        expect(
          History.chartPoints([
            at('a', '2026-01-01', 90000),
            at('b', '2026-02-01', 80000),
          ]).map((p) => p.mileage),
          [90000, 80000],
        );
        expect(History.chartPoints(const []), isEmpty);
      });

      test('the period applies first', () {
        expect(
          History.chartPoints([
            ...sameDay,
            at('d', '2025-03-10', 198000),
          ], since: CalendarDate(2025, 12, 22)).length,
          1,
        );
      });

      test('per year and the latest reading keep every reading', () {
        final entries = [
          at('a', '2025-01-01', 100000),
          at('b', '2025-01-01', 101000),
          at('c', '2026-01-01', 111000),
        ];
        expect(History.kmPerYear(entries), 11010);
        expect(History.latestReading(sameDay)?.mileage, 245000);
      });
    });
  });
}
