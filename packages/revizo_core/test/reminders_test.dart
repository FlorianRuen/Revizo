import 'package:revizo_core/revizo_core.dart';
import 'package:test/test.dart';

// Spec 0018 (and the rules of 0017 it keeps): the examples, today
// 19 Dec 2026.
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
    List<CatalogueItem> items, {
    ServiceInterval? reminder,
    String? id,
  }) => MaintenanceEntry(
    id: id ?? 'e${count++}',
    vehicleId: 'v1',
    date: date,
    mileage: mileage,
    operations: items,
    reminder: reminder,
  );

  const yearly = ServiceInterval(km: 15000, months: 12);
  // 12,900 km a year up to 2 Mar 2026 at 84,200 km.
  final earlier = done(CalendarDate(2024, 3, 2), 58418, [CatalogueItem.other]);
  final oilChange = done(
    CalendarDate(2026, 3, 2),
    84200,
    [CatalogueItem.oilChange, CatalogueItem.oilFilter],
    reminder: yearly,
    id: 'oil',
  );
  final pads = done(
    CalendarDate(2025, 2, 11),
    69800,
    [CatalogueItem.brakePads],
    reminder: const ServiceInterval(km: 40000),
    id: 'pads',
  );
  final tyres = done(CalendarDate(2026, 3, 2), 84200, [CatalogueItem.tyres]);
  final test2025 = done(CalendarDate(2025, 5, 14), 76000, [
    CatalogueItem.roadworthinessTest,
  ], id: 'ct');

  test('the distance per year of the examples is 12,900 km', () {
    expect(History.kmPerYear([earlier, oilChange]), 12900);
  });

  test('R2: oil change and filter, by 2 Mar 2027 or 99,200 km', () {
    final due = MaintenanceDue.of(clio, [
      earlier,
      oilChange,
      tyres,
    ], today).single;
    expect(due.operations, [CatalogueItem.oilChange, CatalogueItem.oilFilter]);
    expect(due.byDate, CalendarDate(2027, 3, 2));
    expect(due.atMileage, 99200);
    expect(due.date, CalendarDate(2027, 3, 2));
    expect(due.state, DueState.ok);
  });

  test('R2: brake pads at 109,800 km, around 25 Feb 2028', () {
    final dues = MaintenanceDue.of(clio, [earlier, oilChange, pads], today);
    expect(dues.map((d) => d.entry.id), ['oil', 'pads']);
    expect(dues.last.atMileage, 109800);
    expect(dues.last.date, CalendarDate(2028, 2, 25));
  });

  test('a distance alone, with no distance per year: no date, last', () {
    final due = MaintenanceDue.of(clio, [pads], today).single;
    expect(due.date, isNull);
    expect(due.atMileage, 109800);
  });

  test('soon 1 month or 1,000 km before, late after', () {
    final coolant = done(CalendarDate(2022, 1, 10), 40000, [
      CatalogueItem.coolant,
    ], reminder: const ServiceInterval(months: 60));
    expect(
      MaintenanceDue.of(clio, [coolant], today).single.state,
      DueState.soon,
    );
    final air = done(CalendarDate(2024, 1, 1), 61000, [
      CatalogueItem.airFilter,
    ], reminder: const ServiceInterval(months: 24));
    expect(MaintenanceDue.of(clio, [air], today).single.state, DueState.late);
    final close = done(CalendarDate(2026, 10, 1), 69500, [
      CatalogueItem.oilChange,
    ], reminder: const ServiceInterval(km: 15000));
    expect(
      MaintenanceDue.of(clio.copyWith(mileage: 83600), [
        close,
      ], today).single.state,
      DueState.soon,
    );
  });

  test('R3: a later maintenance with one of its operations ends it', () {
    final next = done(
      CalendarDate(2027, 3, 2),
      97000,
      [CatalogueItem.oilChange],
      reminder: yearly,
      id: 'next',
    );
    final dues = MaintenanceDue.of(clio, [earlier, oilChange, next], today);
    expect(dues.single.entry.id, 'next');
    expect(dues.single.byDate, CalendarDate(2028, 3, 2));
    expect(dues.single.atMileage, 112000);
    // Without a reminder of its own, it ends the first one all the same.
    final plain = done(CalendarDate(2027, 3, 2), 97000, [
      CatalogueItem.oilFilter,
    ]);
    expect(MaintenanceDue.of(clio, [oilChange, plain], today), isEmpty);
    // An old invoice logged now does not end a newer reminder.
    final old = done(CalendarDate(2025, 3, 2), 71000, [
      CatalogueItem.oilChange,
    ]);
    expect(MaintenanceDue.of(clio, [oilChange, old], today), hasLength(1));
  });

  test('R1, R3: the prefill, from the reminder it ends or the common '
      'value', () {
    final entries = [earlier, oilChange, pads, tyres];
    const custom = ServiceInterval(km: 20000, months: 18);
    expect(
      ServiceIntervals.prefill([CatalogueItem.oilChange], entries),
      yearly,
    );
    expect(
      ServiceIntervals.ended([CatalogueItem.oilFilter], entries)?.id,
      'oil',
    );
    final mine = done(
      CalendarDate(2026, 3, 2),
      84200,
      [CatalogueItem.oilChange],
      reminder: custom,
      id: 'mine',
    );
    expect(
      ServiceIntervals.prefill([CatalogueItem.oilChange], [earlier, mine]),
      custom,
    );
    // Editing the entry itself: not its own reminder.
    expect(
      ServiceIntervals.ended(
        [CatalogueItem.oilChange],
        [mine],
        excludeId: 'mine',
      ),
      isNull,
    );
    expect(ServiceIntervals.prefill([CatalogueItem.tyres], entries), isNull);
    expect(
      ServiceIntervals.prefill([
        CatalogueItem.tyres,
        CatalogueItem.timingBelt,
      ], entries),
      const ServiceInterval(km: 120000, months: 60),
    );
  });

  test('R11: the intervals of v0.4.0 become reminders', () {
    final entries = [
      earlier,
      tyres,
      pads,
      done(CalendarDate(2026, 3, 2), 84200, [
        CatalogueItem.oilChange,
      ], id: 'plain'),
    ];
    final reminders = VehicleInterval.toReminders(const [
      VehicleInterval(
        vehicleId: 'v1',
        item: CatalogueItem.oilChange,
        interval: ServiceInterval(km: 20000),
      ),
      VehicleInterval(
        vehicleId: 'v1',
        item: CatalogueItem.tyres,
        enabled: false,
      ),
      // The pads already have one.
      VehicleInterval(
        vehicleId: 'v1',
        item: CatalogueItem.brakePads,
        interval: ServiceInterval(km: 30000),
      ),
      // Never done.
      VehicleInterval(
        vehicleId: 'v1',
        item: CatalogueItem.clutch,
        interval: ServiceInterval(km: 30000),
      ),
    ], entries);
    expect(reminders, {'plain': const ServiceInterval(km: 20000)});
  });

  test('delays count calendar months back', () {
    final date = CalendarDate(2027, 5, 13);
    expect(ReminderDelay.oneMonth.before(date), CalendarDate(2027, 4, 13));
    expect(ReminderDelay.oneWeek.before(date), CalendarDate(2027, 5, 6));
    expect(ReminderDelay.sameDay.before(date), date);
    expect(ReminderDelay.fromKey('3m'), ReminderDelay.threeMonths);
  });

  String label(ReminderSubject s) => switch (s) {
    MaintenanceReminder(:final due) => due.entry.id,
    RoadworthinessReminder() => 'ct',
  };

  test('R10: the notifications of the examples', () {
    final entries = [earlier, oilChange, pads, tyres, test2025];
    final withTest = ReminderPlanner.plan(
      vehicles: [clio.copyWith(remindRoadworthiness: true)],
      entries: entries,
      tests: RoadworthinessTests.fromEntries(entries).tests,
      testDelays: ReminderDelay.defaults,
      today: today,
    );
    expect(
      [for (final p in withTest) '${p.day} ${label(p.subject)}'],
      [
        '2027-02-13 ct',
        '2027-02-23 oil',
        '2027-03-02 oil',
        '2027-04-13 ct',
        '2027-05-06 ct',
      ],
    );
    // R6: the test reminder is off by default.
    final without = ReminderPlanner.plan(
      vehicles: [clio],
      entries: entries,
      testDelays: ReminderDelay.defaults,
      today: today,
    );
    expect([for (final p in without) label(p.subject)], ['oil', 'oil']);
  });

  test('spec 0020, R6: a car on Don\'t show schedules no test reminder', () {
    final entries = [earlier, oilChange, test2025];
    final tests = RoadworthinessTests.fromEntries(entries).tests;
    final reminded = clio.copyWith(remindRoadworthiness: true);
    List<String> plannedFor(Vehicle vehicle) => [
      for (final p in ReminderPlanner.plan(
        vehicles: [vehicle],
        entries: entries,
        tests: tests,
        testDelays: ReminderDelay.defaults,
        today: today,
      ))
        label(p.subject),
    ];
    final hidden = Vehicle(
      id: 'v1',
      plate: reminded.plate,
      mileage: reminded.mileage,
      firstRegistration: reminded.firstRegistration,
      remindRoadworthiness: true,
      roadworthinessRule: RoadworthinessRule.none,
    );
    expect(plannedFor(hidden), ['oil', 'oil']);
    // Chosen again, on a pre-2009 plate: the switch's value comes back.
    final french = Vehicle(
      id: 'v1',
      plate: Plate.parse('123 ABC 75', PlateFormat.other).plate!,
      mileage: reminded.mileage,
      firstRegistration: reminded.firstRegistration,
      remindRoadworthiness: true,
      roadworthinessRule: RoadworthinessRule.french,
    );
    expect(plannedFor(french), ['ct', 'oil', 'oil', 'ct', 'ct']);
  });

  test('R10: a late reminder and other cars give nothing', () {
    final planned = ReminderPlanner.plan(
      vehicles: [clio],
      entries: [
        done(CalendarDate(2024, 1, 1), 61000, [
          CatalogueItem.airFilter,
        ], reminder: const ServiceInterval(months: 24)),
        MaintenanceEntry(
          id: 'x',
          vehicleId: 'v2',
          date: CalendarDate(2026, 3, 2),
          mileage: 9000,
          operations: const [CatalogueItem.oilChange],
          reminder: yearly,
        ),
      ],
      testDelays: ReminderDelay.defaults,
      today: today,
    );
    expect(planned, isEmpty);
  });
}
