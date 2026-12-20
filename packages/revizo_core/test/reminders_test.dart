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
    legacyOperations: items,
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
    expect(due.entry.legacyOperations, [
      CatalogueItem.oilChange,
      CatalogueItem.oilFilter,
    ]);
    expect(due.job, isNull);
    expect(due.operation, Operation.oilChange);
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

  test('spec 0023, R8: a reminder logged before v0.6.0 ends with a job of '
      'its operations, read as R13', () {
    final entries = [earlier, oilChange, pads, tyres];
    // The old Oil filter is the job Oil filter.
    expect(
      ServiceIntervals.ended(JobDone(Job.oilFilter), entries)?.entry.id,
      'oil',
    );
    // The old Oil change is the operation: any of its jobs ends it.
    expect(
      ServiceIntervals.ended(JobDone(Job.engineOil), entries)?.entry.id,
      'oil',
    );
    expect(ServiceIntervals.prefill(JobDone(Job.engineOil), entries), yearly);
    // The old Brake pads are Brakes: rear pads end it too.
    expect(
      ServiceIntervals.ended(JobDone(Job.rearPads), entries)?.entry.id,
      'pads',
    );
    expect(ServiceIntervals.ended(JobDone(Job.frontTyres), entries), isNull);
    // Editing the entry itself: not its own reminder.
    expect(
      ServiceIntervals.ended(JobDone(Job.engineOil), entries, excludeId: 'oil'),
      isNull,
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
          legacyOperations: const [CatalogueItem.oilChange],
          reminder: yearly,
        ),
      ],
      testDelays: ReminderDelay.defaults,
      today: today,
    );
    expect(planned, isEmpty);
  });

  group('Spec 0023: reminders per job', () {
    MaintenanceEntry visit(
      CalendarDate date,
      int mileage,
      List<JobDone> jobs, {
      required String id,
    }) => MaintenanceEntry(
      id: id,
      vehicleId: 'v1',
      date: date,
      mileage: mileage,
      jobs: jobs,
    );

    test('R7: the common values are the jobs\', none for brake fluid', () {
      expect(
        ServiceIntervals.defaultFor(Job.engineOil),
        const ServiceInterval(km: 15000, months: 12),
      );
      expect(
        ServiceIntervals.defaultFor(Job.oilFilter),
        ServiceIntervals.defaultFor(Job.cabinFilter),
      );
      expect(
        ServiceIntervals.defaultFor(Job.airFilter),
        const ServiceInterval(km: 30000, months: 24),
      );
      expect(
        ServiceIntervals.defaultFor(Job.fuelFilter),
        const ServiceInterval(km: 60000, months: 48),
      );
      expect(
        ServiceIntervals.defaultFor(Job.sparkPlugs),
        const ServiceInterval(km: 60000, months: 48),
      );
      expect(
        ServiceIntervals.defaultFor(Job.timingBelt),
        const ServiceInterval(km: 120000, months: 60),
      );
      expect(
        ServiceIntervals.defaultFor(Job.coolant),
        const ServiceInterval(months: 60),
      );
      expect(
        ServiceIntervals.defaultFor(Job.acRecharge),
        const ServiceInterval(months: 24),
      );
      final withValue = {
        Job.engineOil,
        Job.oilFilter,
        Job.cabinFilter,
        Job.airFilter,
        Job.fuelFilter,
        Job.sparkPlugs,
        Job.timingBelt,
        Job.coolant,
        Job.acRecharge,
      };
      for (final job in Job.values) {
        if (withValue.contains(job)) continue;
        expect(ServiceIntervals.defaultFor(job), isNull, reason: job.key);
      }
      expect(ServiceIntervals.prefill(JobDone(Job.brakeFluid), []), isNull);
      expect(
        ServiceIntervals.prefill(JobDone.other(Operation.brakes, 'x'), []),
        isNull,
      );
    });

    // The first example of the spec: 12 Jan 2027, 98,400 km.
    final garage = visit(CalendarDate(2027, 1, 12), 98400, [
      JobDone(Job.engineOil, reminder: yearly),
      JobDone(Job.oilFilter, reminder: yearly),
      JobDone(
        Job.airFilter,
        reminder: const ServiceInterval(km: 30000, months: 24),
      ),
      JobDone(Job.frontPads),
      JobDone(Job.frontDiscs),
    ], id: 'visit');

    test('AC3, R6, R9: one reminder per job that has one', () {
      final dues = MaintenanceDue.of(clio.copyWith(mileage: 98400), [
        garage,
      ], CalendarDate(2027, 1, 12));
      expect(dues.map((d) => d.job!.job), [
        Job.engineOil,
        Job.oilFilter,
        Job.airFilter,
      ]);
      expect(dues.map((d) => d.id), ['visit-0', 'visit-1', 'visit-2']);
      expect(dues.first.operation, Operation.oilChange);
      expect(dues.first.byDate, CalendarDate(2028, 1, 12));
      expect(dues.first.atMileage, 113400);
      expect(dues.last.byDate, CalendarDate(2029, 1, 12));
      expect(dues.last.atMileage, 128400);
    });

    test('AC3, R8: a job\'s reminder ends when a later maintenance has '
        'that job, the others stay', () {
      final later = visit(CalendarDate(2027, 6, 1), 104000, [
        JobDone(Job.oilFilter),
        JobDone(Job.engineOil, reminder: const ServiceInterval(months: 6)),
      ], id: 'later');
      final active = MaintenanceDue.active([garage, later]);
      expect(active.map((d) => d.id), ['later-1', 'visit-2']);
      // Logging it, the row is prefilled with the ended reminder's.
      expect(
        ServiceIntervals.prefill(JobDone(Job.airFilter), [garage, later]),
        const ServiceInterval(km: 30000, months: 24),
      );
      expect(
        ServiceIntervals.prefill(JobDone(Job.engineOil), [garage, later]),
        const ServiceInterval(months: 6),
      );
      // An earlier maintenance ends nothing.
      final before = visit(CalendarDate(2026, 6, 1), 90000, [
        JobDone(Job.airFilter),
      ], id: 'before');
      expect(MaintenanceDue.active([garage, before]), hasLength(3));
    });

    test('R8: Other is the same job within the same operation', () {
      final first = visit(CalendarDate(2026, 1, 1), 80000, [
        JobDone.other(
          Operation.exhaust,
          'Heat shield',
          reminder: const ServiceInterval(months: 12),
        ),
      ], id: 'first');
      final elsewhere = visit(CalendarDate(2026, 6, 1), 82000, [
        JobDone.other(Operation.brakes, 'Heat shield'),
      ], id: 'brakes');
      expect(MaintenanceDue.active([first, elsewhere]), hasLength(1));
      final again = visit(CalendarDate(2026, 6, 1), 82000, [
        JobDone.other(Operation.exhaust, 'Bracket'),
      ], id: 'again');
      expect(MaintenanceDue.active([first, again]), isEmpty);
    });

    test('a later job ends a reminder logged before v0.6.0 (R13)', () {
      final next = visit(CalendarDate(2026, 6, 1), 90000, [
        JobDone(Job.engineOil),
      ], id: 'next');
      expect(MaintenanceDue.active([oilChange, next]), isEmpty);
      // But the old reminders end by the old operation between old ones.
      final discs = done(CalendarDate(2026, 6, 1), 90000, [
        CatalogueItem.brakeDiscs,
      ]);
      expect(MaintenanceDue.active([pads, discs]), hasLength(1));
    });

    test('R9: withJobReminder changes that job only', () {
      final changed = garage.withJobReminder(1, null);
      expect(changed.jobs[1].reminder, isNull);
      expect(changed.jobs[0].reminder, yearly);
      expect(changed.jobs[1].job, Job.oilFilter);
    });

    test('the notifications come per job', () {
      final planned = ReminderPlanner.plan(
        vehicles: [clio.copyWith(mileage: 98400)],
        entries: [garage],
        testDelays: ReminderDelay.defaults,
        today: CalendarDate(2027, 1, 12),
      );
      expect(
        [
          for (final p in planned)
            if (p.subject case MaintenanceReminder(:final due))
              '${p.day} ${due.id}',
        ],
        [
          '2028-01-05 visit-0',
          '2028-01-05 visit-1',
          '2028-01-12 visit-0',
          '2028-01-12 visit-1',
        ],
      );
    });
  });
}
