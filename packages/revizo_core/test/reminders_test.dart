import 'package:revizo_core/revizo_core.dart';
import 'package:test/test.dart';

// Spec 0017: the examples, today 19 Dec 2026.
void main() {
  final today = CalendarDate(2026, 12, 19);
  final clio = Vehicle(
    id: 'v1',
    plate: Plate.parse('AB-123-CD', PlateFormat.french).plate!,
    mileage: 84200,
    nickname: 'Clio',
    firstRegistration: CalendarDate(2019, 3, 2),
  );

  var count = 0;
  MaintenanceEntry done(
    CalendarDate date,
    int mileage,
    List<CatalogueItem> items,
  ) => MaintenanceEntry(
    id: 'e${count++}',
    vehicleId: 'v1',
    date: date,
    mileage: mileage,
    operations: items,
  );

  // 12,900 km a year up to 2 Mar 2026 at 84,200 km.
  final earlier = done(CalendarDate(2024, 3, 2), 58418, [CatalogueItem.other]);
  final oilChange = done(CalendarDate(2026, 3, 2), 84200, [
    CatalogueItem.oilChange,
    CatalogueItem.timingBelt,
  ]);

  test('the distance per year of the examples is 12,900 km', () {
    expect(History.kmPerYear([earlier, oilChange]), 12900);
  });

  MaintenanceDue dueOf(
    CatalogueItem item,
    List<MaintenanceEntry> entries, {
    List<VehicleInterval> changed = const [],
  }) => MaintenanceDue.of(
    clio,
    entries,
    changed,
    today,
  ).singleWhere((due) => due.item == item);

  test('R1: default intervals; wear parts have none', () {
    expect(
      ServiceIntervals.defaultFor(CatalogueItem.oilChange),
      const ServiceInterval(km: 15000, months: 12),
    );
    expect(
      ServiceIntervals.defaultFor(CatalogueItem.coolant),
      const ServiceInterval(months: 60),
    );
    expect(ServiceIntervals.defaultFor(CatalogueItem.brakePads), isNull);
    expect(
      ServiceIntervals.defaultFor(CatalogueItem.roadworthinessTest),
      isNull,
    );
  });

  test('R2, R4: oil change, by 2 Mar 2027 or 99,200 km', () {
    final due = dueOf(CatalogueItem.oilChange, [earlier, oilChange]);
    expect(due.byDate, CalendarDate(2027, 3, 2));
    expect(due.atMileage, 99200);
    expect(due.date, CalendarDate(2027, 3, 2));
    expect(due.state, DueState.ok);
  });

  test('R3: 15,000 km at 12,900 km a year: around 1 May 2027', () {
    final due = dueOf(
      CatalogueItem.oilChange,
      [earlier, oilChange],
      changed: [
        const VehicleInterval(
          vehicleId: 'v1',
          item: CatalogueItem.oilChange,
          interval: ServiceInterval(km: 15000),
        ),
      ],
    );
    expect(due.byDate, isNull);
    expect(due.date, CalendarDate(2027, 5, 1));
  });

  test('R3: a distance alone, with no distance per year: no date', () {
    final due = dueOf(
      CatalogueItem.oilChange,
      [oilChange],
      changed: [
        const VehicleInterval(
          vehicleId: 'v1',
          item: CatalogueItem.oilChange,
          interval: ServiceInterval(km: 15000),
        ),
      ],
    );
    expect(due.date, isNull);
    expect(due.atMileage, 99200);
    expect(due.state, DueState.ok);
  });

  test('R2: the timing belt by date, 2 Mar 2031', () {
    final due = dueOf(CatalogueItem.timingBelt, [earlier, oilChange]);
    expect(due.date, CalendarDate(2031, 3, 2));
  });

  test('R4: coolant soon, air filter late', () {
    final coolant = dueOf(CatalogueItem.coolant, [
      done(CalendarDate(2022, 1, 10), 40000, [CatalogueItem.coolant]),
    ]);
    expect(coolant.date, CalendarDate(2027, 1, 10));
    expect(coolant.state, DueState.soon);
    final air = dueOf(CatalogueItem.airFilter, [
      done(CalendarDate(2024, 1, 1), 61000, [CatalogueItem.airFilter]),
    ]);
    expect(air.date, CalendarDate(2026, 1, 1));
    expect(air.state, DueState.late);
  });

  test('R4: late once the car reaches the mileage, soon 1,000 km before', () {
    final entry = done(CalendarDate(2026, 10, 1), 69000, [
      CatalogueItem.oilChange,
    ]);
    expect(dueOf(CatalogueItem.oilChange, [entry]).state, DueState.late);
    final close = done(CalendarDate(2026, 10, 1), 69500, [
      CatalogueItem.oilChange,
    ]);
    expect(
      MaintenanceDue.of(
        clio.copyWith(mileage: 83600),
        [close],
        const [],
        today,
      ).single.state,
      DueState.soon,
    );
  });

  test('R6: off removes it; a wear part gets an interval', () {
    final entries = [
      earlier,
      oilChange,
      done(CalendarDate(2025, 6, 1), 75000, [CatalogueItem.brakePads]),
    ];
    final dues = MaintenanceDue.of(clio, entries, const [
      VehicleInterval(
        vehicleId: 'v1',
        item: CatalogueItem.oilChange,
        enabled: false,
      ),
      VehicleInterval(
        vehicleId: 'v1',
        item: CatalogueItem.brakePads,
        interval: ServiceInterval(km: 40000),
      ),
    ], today);
    expect(dues.map((d) => d.item), isNot(contains(CatalogueItem.oilChange)));
    expect(
      dues.singleWhere((d) => d.item == CatalogueItem.brakePads).atMileage,
      115000,
    );
  });

  test('R5: soonest first, no date last', () {
    final dues = MaintenanceDue.of(
      clio,
      [
        oilChange,
        done(CalendarDate(2022, 1, 10), 40000, [CatalogueItem.coolant]),
      ],
      const [],
      today,
    );
    expect(dues.map((d) => d.item), [
      CatalogueItem.coolant,
      CatalogueItem.oilChange,
      CatalogueItem.timingBelt,
    ]);
  });

  test('R8: delays count calendar months back', () {
    final date = CalendarDate(2027, 5, 13);
    expect(ReminderDelay.oneMonth.before(date), CalendarDate(2027, 4, 13));
    expect(ReminderDelay.oneWeek.before(date), CalendarDate(2027, 5, 6));
    expect(ReminderDelay.sameDay.before(date), date);
    expect(ReminderDelay.fromKey('3m'), ReminderDelay.threeMonths);
    expect(ReminderDelay.defaults, {
      ReminderDelay.threeMonths,
      ReminderDelay.oneMonth,
      ReminderDelay.oneWeek,
    });
  });

  test('R10, R11: the notifications of the examples', () {
    final planned = ReminderPlanner.plan(
      vehicles: [clio],
      entries: [
        earlier,
        oilChange,
        done(CalendarDate(2022, 1, 10), 40000, [CatalogueItem.coolant]),
        done(CalendarDate(2024, 1, 1), 61000, [CatalogueItem.airFilter]),
        MaintenanceEntry(
          id: 'ct',
          vehicleId: 'v1',
          date: CalendarDate(2025, 5, 14),
          mileage: 76000,
          operations: const [CatalogueItem.roadworthinessTest],
        ),
      ],
      intervals: const [],
      delays: ReminderDelay.defaults,
      today: today,
    );
    String label(ReminderSubject s) => switch (s) {
      MaintenanceReminder(:final due) => due.item.key,
      RoadworthinessReminder() => 'ct',
    };
    expect(
      [for (final p in planned) '${p.day} ${label(p.subject)}'],
      [
        '2027-01-03 coolant',
        '2027-02-02 oil_change',
        '2027-02-13 ct',
        '2027-02-23 oil_change',
        '2027-04-13 ct',
        '2027-05-06 ct',
      ],
    );
  });

  test('R11: other cars and the 12 months are kept apart', () {
    final other = clio.copyWith(mileage: 10000);
    final planned = ReminderPlanner.plan(
      vehicles: [clio],
      entries: [
        MaintenanceEntry(
          id: 'x',
          vehicleId: 'v2',
          date: CalendarDate(2026, 3, 2),
          mileage: 9000,
          operations: const [CatalogueItem.oilChange],
        ),
      ],
      intervals: const [],
      delays: ReminderDelay.defaults,
      today: today,
    );
    expect(other.mileage, 10000);
    // Only the first roadworthiness test of the Clio, by 1 Mar 2023: late.
    expect(planned, isEmpty);
  });
}
