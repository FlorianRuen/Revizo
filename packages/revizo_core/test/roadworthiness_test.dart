import 'package:revizo_core/revizo_core.dart';
import 'package:test/test.dart';

// Spec 0014. The dates come from the examples of service-public.gouv.fr
// (F33354, checked on 1 January 2026).
void main() {
  final french = Plate.parse('AB-123-CD', PlateFormat.french).plate!;
  final foreign = Plate.parse('B-AB 1234', PlateFormat.other).plate!;
  final today = CalendarDate(2026, 12, 18);

  Vehicle car({Plate? plate, CalendarDate? registered}) => Vehicle(
    id: 'v1',
    plate: plate ?? french,
    mileage: 84200,
    firstRegistration: registered,
  );

  var count = 0;
  MaintenanceEntry inspection(CalendarDate date) => MaintenanceEntry(
    id: 'e${count++}',
    vehicleId: 'v1',
    date: date,
    mileage: 80000,
    legacyOperations: const [CatalogueItem.roadworthinessTest],
  );

  MaintenanceEntry oilChange(CalendarDate date) => MaintenanceEntry(
    id: 'e${count++}',
    vehicleId: 'v1',
    date: date,
    mileage: 80000,
    legacyOperations: const [CatalogueItem.oilChange],
  );

  RoadworthinessDate dateOf(RoadworthinessDue due) => due as RoadworthinessDate;

  test('R1: first test before the 4th anniversary of the registration', () {
    // Put on the road on 1 Oct 2022: tested by 30 Sep 2026.
    final due = dateOf(
      _dueOf(
        car(registered: CalendarDate(2022, 10, 1)),
        const [],
        CalendarDate(2026, 1, 15),
      ),
    );
    expect(due.date, CalendarDate(2026, 9, 30));
    expect(due.first, isTrue);
    expect(due.state, RoadworthinessState.ok);
  });

  test('R2: then 2 years after the last test, until the day before', () {
    // Tested on 14 May 2025: the next one by 13 May 2027.
    final due = dateOf(
      _dueOf(car(registered: CalendarDate(2019, 3, 2)), [
        inspection(CalendarDate(2023, 4, 20)),
        inspection(CalendarDate(2025, 5, 14)),
        oilChange(CalendarDate(2026, 2, 1)),
      ], today),
    );
    expect(due.date, CalendarDate(2027, 5, 13));
    expect(due.first, isFalse);
  });

  test('R2: a test counts even without a registration date', () {
    final due = dateOf(
      _dueOf(car(), [inspection(CalendarDate(2025, 5, 14))], today),
    );
    expect(due.date, CalendarDate(2027, 5, 13));
  });

  test('R3: a re-inspection within 2 months does not move the date', () {
    // Failed on 5 June 2026, passed its re-inspection on 4 July 2026:
    // valid until 4 June 2028.
    final due = dateOf(
      _dueOf(car(), [
        inspection(CalendarDate(2026, 7, 4)),
        inspection(CalendarDate(2026, 6, 5)),
      ], today),
    );
    expect(due.date, CalendarDate(2028, 6, 4));
  });

  test('R3: the 2 months end the day before', () {
    // After 14 May 2026, a re-inspection is due by 13 July 2026.
    expect(
      _lastTest([
        inspection(CalendarDate(2026, 5, 14)),
        inspection(CalendarDate(2026, 7, 13)),
      ]),
      CalendarDate(2026, 5, 14),
    );
    expect(
      _lastTest([
        inspection(CalendarDate(2026, 5, 14)),
        inspection(CalendarDate(2026, 7, 14)),
      ]),
      CalendarDate(2026, 7, 14),
    );
  });

  test('R4: soon within the 2 months before, late the day after', () {
    final entries = [inspection(CalendarDate(2025, 5, 14))];
    RoadworthinessState on(CalendarDate day) =>
        dateOf(_dueOf(car(), entries, day)).state;
    expect(on(CalendarDate(2027, 3, 12)), RoadworthinessState.ok);
    expect(on(CalendarDate(2027, 3, 13)), RoadworthinessState.soon);
    expect(on(CalendarDate(2027, 5, 13)), RoadworthinessState.soon);
    expect(on(CalendarDate(2027, 5, 14)), RoadworthinessState.late);
  });

  test('R5: no registration date and no test: unknown', () {
    expect(
      _dueOf(car(), [oilChange(today)], today),
      isA<RoadworthinessUnknown>(),
    );
  });

  test('R5: over 4 years old and no test logged: asks for the last one', () {
    // Put on the road on 2 Mar 2020: its first test was due by 1 Mar 2024.
    expect(
      _dueOf(car(registered: CalendarDate(2020, 3, 2)), const [], today),
      isA<RoadworthinessNeedsLastTest>(),
    );
  });

  test(
    'R6 (spec 0020, R2): not shown by default for a plate that is not French',
    () {
      expect(
        _dueOf(car(plate: foreign, registered: CalendarDate(2022, 10, 1)), [
          inspection(CalendarDate(2025, 5, 14)),
        ], today),
        isA<RoadworthinessNotShown>(),
      );
    },
  );

  test('R7 (spec 0020, R2, R5): not shown by default before 1960', () {
    expect(
      _dueOf(car(registered: CalendarDate(1959, 6, 1)), const [], today),
      isA<RoadworthinessNotShown>(),
    );
    expect(
      _dueOf(car(registered: CalendarDate(1960, 1, 1)), [
        inspection(CalendarDate(2025, 5, 14)),
      ], today),
      isA<RoadworthinessDate>(),
    );
  });

  test('29 February: the anniversary falls on 28 February', () {
    final due = dateOf(
      _dueOf(car(registered: CalendarDate(2024, 2, 29)), const [], today),
    );
    expect(due.date, CalendarDate(2028, 2, 28));
  });
}

/// The tests logged as maintenance before v0.5.0, converted as spec 0019,
/// R7, then computed.
RoadworthinessDue _dueOf(
  Vehicle vehicle,
  List<MaintenanceEntry> entries,
  CalendarDate today,
) => RoadworthinessDue.of(
  vehicle,
  RoadworthinessTests.fromEntries(entries).tests,
  today,
);

CalendarDate? _lastTest(List<MaintenanceEntry> entries) =>
    RoadworthinessDue.lastTest(RoadworthinessTests.fromEntries(entries).tests)
        ?.date;
