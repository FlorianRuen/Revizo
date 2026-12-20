import 'package:revizo_core/revizo_core.dart';
import 'package:test/test.dart';

Money eur(int cents) => Money(cents, Currency.eur);

MaintenanceEntry entry(String id, String date, {int? cents}) =>
    MaintenanceEntry(
      id: id,
      vehicleId: 'clio',
      date: CalendarDate.parse(date),
      mileage: 80000,
      cost: cents == null ? null : eur(cents),
    );

RoadworthinessTest roadTest(
  String id,
  String date, {
  int? cents,
  String? reinspectionOf,
}) => RoadworthinessTest(
  id: id,
  vehicleId: 'clio',
  date: CalendarDate.parse(date),
  mileage: 80000,
  cost: cents == null ? null : eur(cents),
  reinspectionOf: reinspectionOf,
);

void main() {
  test("the spec's example (AC1)", () {
    final summary = CostSummary.of(
      [
        entry('oil', '2026-03-12', cents: 8900),
        entry('pads', '2026-09-04', cents: 6490),
        entry('tyres', '2025-11-20', cents: 41200),
        entry('filter', '2025-06-03'),
      ],
      [
        roadTest('ct', '2026-05-14', cents: 7800),
        roadTest('cv', '2026-05-27', cents: 2500, reinspectionOf: 'ct'),
      ],
    )!;
    expect(summary.total, eur(66890));
    expect(summary.firstYear, 2025);
    expect(summary.years.map((y) => y.year), [2026, 2025]);
    final [y2026, y2025] = summary.years;
    expect(y2026.total, eur(25690));
    expect(y2026.maintenance, eur(15390));
    expect(y2026.tests, eur(10300));
    expect(y2025.total, eur(41200));
    expect(y2025.maintenance, eur(41200));
    expect(y2025.tests, isNull);
    expect(summary.withoutCost, 1);
  });

  test('no cost at all: no summary (R1)', () {
    expect(CostSummary.of([], []), isNull);
    expect(
      CostSummary.of([entry('a', '2026-01-02')], [roadTest('t', '2026-02-03')]),
      isNull,
    );
  });

  test('0 € counts as entered (R1)', () {
    final summary = CostSummary.of([entry('a', '2026-01-02', cents: 0)], [])!;
    expect(summary.total, eur(0));
    expect(summary.years.single.maintenance, eur(0));
    expect(summary.withoutCost, 0);
  });

  test('only tests have a cost', () {
    final summary = CostSummary.of(
      [entry('a', '2026-01-02')],
      [roadTest('t', '2024-02-03', cents: 7800)],
    )!;
    expect(summary.total, eur(7800));
    expect(summary.firstYear, 2024);
    expect(summary.years.single.maintenance, isNull);
    expect(summary.years.single.tests, eur(7800));
    expect(summary.withoutCost, 1);
  });

  test('a future date counts in its year', () {
    final summary = CostSummary.of([
      entry('a', '2027-01-02', cents: 1000),
      entry('b', '2026-12-02', cents: 500),
    ], [])!;
    expect(summary.years.map((y) => y.year), [2027, 2026]);
    expect(summary.firstYear, 2026);
  });
}
