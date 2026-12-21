import 'package:revizo_core/revizo_core.dart';
import 'package:test/test.dart';

// Spec 0020: which roadworthiness rule applies to a car.
void main() {
  final current = Plate.parse('AB-123-CD', PlateFormat.french).plate!;
  final old = Plate.parse('123 ABC 75', PlateFormat.other).plate!;
  final today = CalendarDate(2026, 12, 18);

  Vehicle car(
    Plate plate,
    CalendarDate? registered, [
    RoadworthinessRule? rule,
  ]) => Vehicle(
    id: 'v1',
    plate: plate,
    mileage: 84200,
    firstRegistration: registered,
    roadworthinessRule: rule,
  );

  RoadworthinessTest visit(
    String id,
    CalendarDate date, {
    RoadworthinessResult result = RoadworthinessResult.passed,
    String? of,
  }) => RoadworthinessTest(
    id: id,
    vehicleId: 'v1',
    date: date,
    mileage: 80000,
    result: result,
    reinspectionOf: of,
  );

  final tested = [visit('a', CalendarDate(2025, 5, 14))];

  CalendarDate dateOf(RoadworthinessDue due) =>
      (due as RoadworthinessDate).date;

  group('R2: the default comes from the plate and the first registration', () {
    test('a French plate: the French rule', () {
      expect(
        car(current, CalendarDate(2019, 3, 2)).roadworthinessRuleInForce,
        RoadworthinessRule.french,
      );
      expect(
        car(current, CalendarDate(1960, 1, 1)).roadworthinessRuleInForce,
        RoadworthinessRule.french,
      );
      expect(
        car(current, null).roadworthinessRuleInForce,
        RoadworthinessRule.french,
      );
    });

    test('a French plate put on the road before 1960: collection', () {
      expect(
        car(current, CalendarDate(1959, 12, 31)).roadworthinessRuleInForce,
        RoadworthinessRule.collection,
      );
    });

    test('any other plate: none', () {
      expect(
        car(old, CalendarDate(2005, 6, 12)).roadworthinessRuleInForce,
        RoadworthinessRule.none,
      );
      expect(car(old, null).roadworthinessRuleInForce, RoadworthinessRule.none);
    });
  });

  test('R3: a chosen rule stays, whatever the plate', () {
    for (final rule in RoadworthinessRule.values) {
      expect(
        car(old, CalendarDate(1958, 9, 8), rule).roadworthinessRuleInForce,
        rule,
      );
    }
  });

  test('the stored key reads back, unknown keys are not chosen', () {
    for (final rule in RoadworthinessRule.values) {
      expect(RoadworthinessRule.fromKey(rule.key), rule);
    }
    expect(RoadworthinessRule.fromKey(null), isNull);
    expect(RoadworthinessRule.fromKey('weekly'), isNull);
  });

  group('the examples', () {
    test('AB-123-CD, 2019, not chosen: by 13 May 2027', () {
      final due = RoadworthinessDue.of(
        car(current, CalendarDate(2019, 3, 2)),
        tested,
        today,
      );
      expect(dateOf(due), CalendarDate(2027, 5, 13));
    });

    test('123 ABC 75, 2005, not chosen: nothing', () {
      expect(
        RoadworthinessDue.of(
          car(old, CalendarDate(2005, 6, 12)),
          tested,
          today,
        ),
        isA<RoadworthinessNotShown>(),
      );
    });

    test('R4: 123 ABC 75, 2005, French rule: by 13 May 2027', () {
      final due = RoadworthinessDue.of(
        car(old, CalendarDate(2005, 6, 12), RoadworthinessRule.french),
        tested,
        today,
      );
      expect(dateOf(due), CalendarDate(2027, 5, 13));
    });

    test('R5: AB-123-CD, 1972, collection: by 13 May 2030', () {
      final due = RoadworthinessDue.of(
        car(current, CalendarDate(1972, 4, 3), RoadworthinessRule.collection),
        tested,
        today,
      );
      expect(dateOf(due), CalendarDate(2030, 5, 13));
      expect((due as RoadworthinessDate).first, isFalse);
      expect(due.state, RoadworthinessState.ok);
    });

    test('R5: collection, failed with no re-inspection: by 4 Aug 2026', () {
      final due = RoadworthinessDue.of(
        car(current, CalendarDate(1972, 4, 3), RoadworthinessRule.collection),
        [
          visit(
            'a',
            CalendarDate(2026, 6, 5),
            result: RoadworthinessResult.failedMajor,
          ),
        ],
        CalendarDate(2026, 7, 18),
      );
      expect(dateOf(due), CalendarDate(2026, 8, 4));
      expect((due as RoadworthinessDate).reinspection, isTrue);
      expect(due.state, RoadworthinessState.soon);
    });

    test('R5: collection, re-inspection passed: 5 years from the test', () {
      final due = RoadworthinessDue.of(
        car(current, CalendarDate(1972, 4, 3), RoadworthinessRule.collection),
        [
          visit(
            'a',
            CalendarDate(2026, 6, 5),
            result: RoadworthinessResult.failedMajor,
          ),
          visit('b', CalendarDate(2026, 7, 4), of: 'a'),
        ],
        today,
      );
      expect(dateOf(due), CalendarDate(2031, 6, 4));
      expect((due as RoadworthinessDate).reinspection, isFalse);
    });

    test('R5: collection, no test: asks for the last one', () {
      expect(
        RoadworthinessDue.of(
          car(current, CalendarDate(1972, 4, 3), RoadworthinessRule.collection),
          const [],
          today,
        ),
        isA<RoadworthinessNeedsLastTest>(),
      );
    });

    test('R5: AB-123-CD, 1958, not chosen: exempt', () {
      expect(
        RoadworthinessDue.of(
          car(current, CalendarDate(1958, 9, 8)),
          tested,
          today,
        ),
        isA<RoadworthinessNotShown>(),
      );
      expect(
        RoadworthinessDue.of(
          car(current, CalendarDate(1958, 9, 8)),
          const [],
          today,
        ),
        isA<RoadworthinessNotShown>(),
      );
    });

    test('R4: AB-123-CD, 1958, French rule: by 13 May 2027', () {
      final due = RoadworthinessDue.of(
        car(current, CalendarDate(1958, 9, 8), RoadworthinessRule.french),
        tested,
        today,
      );
      expect(dateOf(due), CalendarDate(2027, 5, 13));
    });
  });

  test('collection with no first registration: no exemption', () {
    final due = RoadworthinessDue.of(
      car(current, null, RoadworthinessRule.collection),
      tested,
      today,
    );
    expect(dateOf(due), CalendarDate(2030, 5, 13));
  });

  test('R6: Don\'t show hides it, whatever the plate and the tests', () {
    expect(
      RoadworthinessDue.of(
        car(current, CalendarDate(2019, 3, 2), RoadworthinessRule.none),
        tested,
        today,
      ),
      isA<RoadworthinessNotShown>(),
    );
  });

  test('R7: soon 2 months before, late the day after', () {
    RoadworthinessState on(CalendarDate day) => (RoadworthinessDue.of(
      car(current, CalendarDate(1972, 4, 3), RoadworthinessRule.collection),
      tested,
      day,
    ) as RoadworthinessDate).state;
    expect(on(CalendarDate(2030, 3, 12)), RoadworthinessState.ok);
    expect(on(CalendarDate(2030, 3, 13)), RoadworthinessState.soon);
    expect(on(CalendarDate(2030, 5, 13)), RoadworthinessState.soon);
    expect(on(CalendarDate(2030, 5, 14)), RoadworthinessState.late);
  });

  test('copyWith keeps the chosen rule', () {
    final chosen = car(current, null, RoadworthinessRule.collection);
    expect(
      chosen.copyWith(mileage: 90000).roadworthinessRule,
      RoadworthinessRule.collection,
    );
  });

  // Spec 0028: licence-free cars.
  group('spec 0028, licence-free cars', () {
    final day = CalendarDate(2026, 12, 21);

    Vehicle quad(
      String make,
      String model,
      CalendarDate? registered, {
      Plate? plate,
      RoadworthinessRule? rule,
    }) => Vehicle(
      id: 'v1',
      plate: plate ?? current,
      mileage: 12000,
      make: make,
      model: model,
      firstRegistration: registered,
      roadworthinessRule: rule,
    );

    test('R2: the makes of licence-free cars and the Citroën Ami', () {
      for (final (make, model) in [
        ('Aixam', 'City'),
        ('AIXAM', 'e-Aixam'),
        ('Chatenet', 'CH40'),
        ('Ligier', 'JS50'),
        ('microcar', 'M.Go'),
        ('Citroën', 'Ami'),
        ('Citroen', 'AMI'),
      ]) {
        expect(
          quad(make, model, CalendarDate(2023, 3, 2)).roadworthinessRuleInForce,
          RoadworthinessRule.licenceFree,
          reason: '$make $model',
        );
      }
      for (final (make, model) in [
        ('Citroën', 'C3'),
        ('Renault', 'Clio'),
        ('', ''),
      ]) {
        expect(
          quad(make, model, CalendarDate(2019, 3, 2)).roadworthinessRuleInForce,
          RoadworthinessRule.french,
          reason: '$make $model',
        );
      }
    });

    test('R2: a plate that is not French still shows nothing', () {
      expect(
        quad(
          'Aixam',
          'City',
          CalendarDate(2023, 3, 2),
          plate: old,
        ).roadworthinessRuleInForce,
        RoadworthinessRule.none,
      );
    });

    test('R2: a chosen rule wins over the make', () {
      expect(
        quad(
          'Aixam',
          'City',
          CalendarDate(2023, 3, 2),
          rule: RoadworthinessRule.french,
        ).roadworthinessRuleInForce,
        RoadworthinessRule.french,
      );
    });

    test('R3: no test, by the day before the 5th anniversary', () {
      final due = RoadworthinessDue.of(
        quad('Aixam', 'City', CalendarDate(2023, 3, 2)),
        const [],
        day,
      );
      expect(dateOf(due), CalendarDate(2028, 3, 1));
      expect((due as RoadworthinessDate).first, isTrue);
    });

    test('R3: no test and the 5th anniversary passed: log the last test', () {
      expect(
        RoadworthinessDue.of(
          quad('Citroën', 'Ami', CalendarDate(2021, 9, 15)),
          const [],
          day,
        ),
        isA<RoadworthinessNeedsLastTest>(),
      );
    });

    test('R3: tested, by the day before the 3rd anniversary', () {
      expect(
        dateOf(
          RoadworthinessDue.of(
            quad('Ligier', 'JS50', CalendarDate(2019, 1, 10)),
            tested,
            day,
          ),
        ),
        CalendarDate(2028, 5, 13),
      );
    });

    test('R3: a failed test is re-inspected within 2 months', () {
      final failed = [
        visit(
          'f',
          CalendarDate(2026, 6, 5),
          result: RoadworthinessResult.failedMajor,
        ),
      ];
      final car = quad('Microcar', 'M.Go', CalendarDate(2020, 4, 4));
      final due = RoadworthinessDue.of(car, failed, CalendarDate(2026, 7, 18));
      expect(dateOf(due), CalendarDate(2026, 8, 4));
      expect((due as RoadworthinessDate).reinspection, isTrue);
      final passed = [
        ...failed,
        visit('r', CalendarDate(2026, 7, 20), of: 'f'),
      ];
      expect(
        dateOf(RoadworthinessDue.of(car, passed, day)),
        CalendarDate(2029, 6, 4),
      );
    });

    test('R3: no first registration and no test, as the French rule', () {
      expect(
        RoadworthinessDue.of(quad('Aixam', 'City', null), const [], day),
        isA<RoadworthinessUnknown>(),
      );
    });

    test('examples: a Clio keeps 2 years; an Aixam set to French, 4', () {
      expect(
        dateOf(
          RoadworthinessDue.of(
            quad('Renault', 'Clio', CalendarDate(2019, 3, 2)),
            tested,
            day,
          ),
        ),
        CalendarDate(2027, 5, 13),
      );
      expect(
        dateOf(
          RoadworthinessDue.of(
            quad(
              'Aixam',
              'City',
              CalendarDate(2023, 3, 2),
              rule: RoadworthinessRule.french,
            ),
            const [],
            day,
          ),
        ),
        CalendarDate(2027, 3, 1),
      );
    });

    test('the key is stored as licence_free', () {
      expect(RoadworthinessRule.licenceFree.key, 'licence_free');
      expect(
        RoadworthinessRule.fromKey('licence_free'),
        RoadworthinessRule.licenceFree,
      );
    });
  });
}
