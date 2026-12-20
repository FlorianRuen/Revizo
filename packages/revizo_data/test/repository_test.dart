import 'package:revizo_core/revizo_core.dart';
import 'package:revizo_data/revizo_data.dart';
import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  late RevizoDatabase db;
  late GarageRepository repository;

  setUp(() {
    db = memoryDatabase();
    repository = GarageRepository(db);
  });
  tearDown(() => db.close());

  test('spec 0019: tests are stored, raise the mileage, and go with '
      'their re-inspections', () async {
    await repository.saveVehicle(clio());
    await repository.saveTest(
      RoadworthinessTest(
        id: 't1',
        vehicleId: 'v1',
        date: CalendarDate(2026, 12, 1),
        mileage: 90000,
        result: RoadworthinessResult.failedCritical,
        centre: 'Autosur',
        location: 'Lyon 3e',
        cost: Money(7800, Currency.eur),
      ),
    );
    await repository.saveTest(
      RoadworthinessTest(
        id: 't2',
        vehicleId: 'v1',
        date: CalendarDate(2026, 12, 10),
        mileage: 90100,
        reinspectionOf: 't1',
      ),
    );
    var garage = await repository.loadGarage();
    final test = garage.test('t1')!;
    expect(
      (test.result, test.centre, test.location, test.cost),
      (
        RoadworthinessResult.failedCritical,
        'Autosur',
        'Lyon 3e',
        Money(7800, Currency.eur),
      ),
    );
    expect(garage.testsOf('v1'), hasLength(2));
    // R4: the test's mileage raises the car's.
    expect(garage.vehicle('v1')!.mileage, 90100);
    await repository.deleteTest('t1');
    garage = await repository.loadGarage();
    expect(garage.tests, isEmpty);
    // Erasing and restoring keeps them.
    await repository.replaceAll(
      Garage(
        vehicles: [clio()],
        tests: [
          RoadworthinessTest(
            id: 'r',
            vehicleId: 'v1',
            date: CalendarDate(2026, 12, 10),
            mileage: 90100,
            reinspectionOf: 't',
          ),
          RoadworthinessTest(
            id: 't',
            vehicleId: 'v1',
            date: CalendarDate(2026, 12, 1),
            mileage: 90000,
            result: RoadworthinessResult.failedMajor,
          ),
        ],
      ),
    );
    expect((await repository.loadGarage()).tests, hasLength(2));
  });

  test('spec 0018: reminders on entries and on the car', () async {
    await repository.saveVehicle(clio().copyWith(remindRoadworthiness: true));
    await repository.saveEntry(
      MaintenanceEntry(
        id: 'oil',
        vehicleId: 'v1',
        date: CalendarDate(2026, 3, 2),
        mileage: 84200,
        legacyOperations: const [CatalogueItem.oilChange],
        reminder: const ServiceInterval(km: 15000, months: 12),
      ),
    );
    await repository.saveEntry(
      MaintenanceEntry(
        id: 'pads',
        vehicleId: 'v1',
        date: CalendarDate(2025, 2, 11),
        mileage: 69800,
        legacyOperations: const [CatalogueItem.brakePads],
        reminder: const ServiceInterval(km: 40000),
      ),
    );
    final garage = await repository.loadGarage();
    expect(garage.vehicle('v1')!.remindRoadworthiness, isTrue);
    expect(
      garage.entry('oil')!.reminder,
      const ServiceInterval(km: 15000, months: 12),
    );
    expect(garage.entry('pads')!.reminder, const ServiceInterval(km: 40000));
    expect(
      (await repository.loadGarage()).vehicles.single.remindRoadworthiness,
      isTrue,
    );
  });

  test('stores a car with every field', () async {
    await repository.saveVehicle(clio());
    final vehicle = (await repository.loadGarage()).vehicle('v1')!;
    expect(vehicle.plate.value, 'AB-123-CD');
    expect(vehicle.plate.format, PlateFormat.french);
    expect(vehicle.fuel, Fuel.diesel);
    expect(vehicle.firstRegistration, CalendarDate(2016, 5, 12));
    expect(vehicle.vin, 'VF15RJB0X12345678');
    expect(vehicle.description, 'Renault Clio IV 1.5 dCi 90');
  });

  test(
    'refuses a second car with the same plate, not the car itself',
    () async {
      await repository.saveVehicle(clio());
      await repository.saveVehicle(clio().copyWith(mileage: 81000));
      final other = Vehicle(
        id: 'v2',
        plate: Plate.parse('ab 123 cd', PlateFormat.other).plate!,
        mileage: 0,
      );
      expect(
        repository.saveVehicle(other),
        throwsA(isA<DuplicatePlateException>()),
      );
    },
  );

  test(
    'an entry with a higher mileage raises the car, a lower one does not',
    () async {
      await repository.saveVehicle(clio());
      await repository.saveEntry(oilChange());
      expect((await repository.loadGarage()).vehicle('v1')!.mileage, 84200);
      await repository.saveEntry(oilChange(id: 'e2', mileage: 70000));
      expect((await repository.loadGarage()).vehicle('v1')!.mileage, 84200);
    },
  );

  test('keeps the operations in order, without duplicates', () async {
    await repository.saveVehicle(clio());
    await repository.saveEntry(
      MaintenanceEntry(
        id: 'e1',
        vehicleId: 'v1',
        date: CalendarDate(2026, 3, 2),
        mileage: 1,
        legacyOperations: const [
          CatalogueItem.tyres,
          CatalogueItem.brakePads,
          CatalogueItem.tyres,
        ],
      ),
    );
    final entry = (await repository.loadGarage()).entry('e1')!;
    expect(entry.legacyOperations, [
      CatalogueItem.tyres,
      CatalogueItem.brakePads,
    ]);
    expect(entry.cost, isNull);
  });

  test('editing an entry replaces its operations', () async {
    await repository.saveVehicle(clio());
    await repository.saveEntry(oilChange());
    await repository.saveEntry(
      MaintenanceEntry(
        id: 'e1',
        vehicleId: 'v1',
        date: CalendarDate(2026, 3, 3),
        mileage: 84200,
        legacyOperations: const [CatalogueItem.battery],
        performer: Performer.myself,
        garageName: 'ignored',
      ),
    );
    final entry = (await repository.loadGarage()).entry('e1')!;
    expect(entry.legacyOperations, [CatalogueItem.battery]);
    expect(entry.performer, Performer.myself);
    expect(entry.garageName, '');
  });

  test('deleting an entry keeps its parts, unlinked', () async {
    await repository.saveVehicle(clio());
    await repository.savePart(oilFilter());
    await repository.saveEntry(oilChange(partIds: const ['p1']));
    await repository.deleteEntry('e1');
    final garage = await repository.loadGarage();
    expect(garage.entries, isEmpty);
    // Spec 0024, AC4, R7: the reference stays.
    expect(garage.part('p1'), isNotNull);
    expect(garage.fittedDuring('p1'), isEmpty);
    expect(await db.select(db.partsFitted).get(), isEmpty);
    expect(garage.vehicle('v1')!.mileage, 84200);
  });

  test('deleting a car deletes its entries and parts', () async {
    await repository.saveVehicle(clio());
    await repository.saveEntry(oilChange());
    await repository.savePart(oilFilter());
    await repository.deleteVehicle('v1');
    final garage = await repository.loadGarage();
    expect(garage.vehicles, isEmpty);
    expect(garage.entries, isEmpty);
    expect(garage.parts, isEmpty);
  });

  test('watchGarage emits after each change', () async {
    final counts = repository.watchGarage().map(
      (garage) => garage.vehicles.length,
    );
    expectLater(counts, emitsInOrder([0, 1]));
    await Future<void>.delayed(Duration.zero);
    await repository.saveVehicle(clio());
  });

  test('erase everything', () async {
    await repository.saveVehicle(clio());
    await repository.saveEntry(oilChange());
    await repository.eraseEverything();
    expect((await repository.loadGarage()).vehicles, isEmpty);
  });

  test('garage helpers: timeline, parts by type, parts fitted', () async {
    await repository.saveVehicle(clio());
    await repository.savePart(oilFilter());
    await repository.saveEntry(oilChange(partIds: const ['p1']));
    await repository.saveEntry(oilChange(id: 'e2', mileage: 90000));
    final garage = await repository.loadGarage();
    expect(garage.timelineOf('v1').map((e) => e.id), ['e2', 'e1']);
    expect(garage.partsOf('v1').single.reference, 'OC 90');
    expect(garage.partsFittedDuring('e1').single.id, 'p1');
  });

  test('spec 0020: the roadworthiness rule, chosen or not', () async {
    await repository.saveVehicle(clio());
    expect(
      (await repository.loadGarage()).vehicle('v1')!.roadworthinessRule,
      isNull,
    );
    for (final rule in RoadworthinessRule.values) {
      await repository.saveVehicle(clio(roadworthinessRule: rule));
      expect(
        (await repository.loadGarage()).vehicle('v1')!.roadworthinessRule,
        rule,
      );
    }
    await repository.saveVehicle(clio());
    expect(
      (await repository.loadGarage()).vehicle('v1')!.roadworthinessRule,
      isNull,
    );
  });

  group('spec 0023', () {
    test('jobs are stored in order, with Other and their reminders', () async {
      await repository.saveVehicle(clio());
      await repository.saveEntry(oilChange());
      final entry = (await repository.loadGarage()).entry('e1')!;
      expect(entry.jobs, oilChange().jobs);
      expect(entry.legacyOperations, isEmpty);
      expect(entry.operations, [Operation.oilChange, Operation.brakes]);
      expect(entry.reminder, isNull);
    });

    test('editing replaces the jobs; an old maintenance edited keeps no '
        'old operation', () async {
      await repository.saveVehicle(clio());
      await repository.saveEntry(legacyOilChange());
      final old = (await repository.loadGarage()).entry('old')!;
      expect(old.legacyOperations, hasLength(3));
      expect(old.description, 'Front pads');
      await repository.saveEntry(
        MaintenanceEntry(
          id: 'old',
          vehicleId: 'v1',
          date: old.date,
          mileage: old.mileage,
          jobs: [JobDone(Job.frontPads)],
          description: old.description,
        ),
      );
      final edited = (await repository.loadGarage()).entry('old')!;
      expect(edited.legacyOperations, isEmpty);
      expect(edited.jobs, [JobDone(Job.frontPads)]);
      expect(edited.description, 'Front pads');
      expect(edited.reminder, isNull);
    });

    test(
      'deleting a maintenance deletes its jobs and their reminders',
      () async {
        await repository.saveVehicle(clio());
        await repository.saveEntry(oilChange());
        await repository.deleteEntry('e1');
        final rows = await db.select(db.maintenanceJobs).get();
        expect(rows, isEmpty);
      },
    );

    test('part types: a job, or an old type kept as it was (R14)', () async {
      await repository.saveVehicle(clio());
      await repository.savePart(oilFilter());
      await repository.savePart(
        PartReference(
          id: 'p2',
          vehicleId: 'v1',
          type: PartType.fromKey('tyres'),
          reference: 'Primacy 4',
        ),
      );
      final garage = await repository.loadGarage();
      expect(garage.part('p1')!.type.job, Job.oilFilter);
      expect(garage.part('p2')!.type.key, 'tyres');
      expect(garage.part('p2')!.type.job, isNull);
      // By operation: Oil change before Tyres.
      expect(garage.partsOf('v1').map((p) => p.id), ['p1', 'p2']);
    });
  });

  group('specs 0024 and 0025', () {
    test('AC1: one reference fitted during two maintenances', () async {
      await repository.saveVehicle(clio());
      await repository.savePart(oilFilter());
      await repository.saveEntry(oilChange(partIds: const ['p1', 'p1']));
      await repository.saveEntry(
        oilChange(id: 'e2', mileage: 98400, partIds: const ['p1']),
      );
      final garage = await repository.loadGarage();
      expect(garage.fittedDuring('p1').map((e) => e.id), ['e2', 'e1']);
      expect(garage.entry('e1')!.partIds, ['p1']);
      // Editing replaces the links.
      await repository.saveEntry(oilChange());
      expect((await repository.loadGarage()).fittedDuring('p1'), hasLength(1));
    });

    test("another car's reference is not linked", () async {
      await repository.saveVehicle(clio());
      await repository.saveVehicle(
        Vehicle(id: 'v2', plate: french('ZZ-999-ZZ'), mileage: 1),
      );
      await repository.savePart(
        const PartReference(
          id: 'other',
          vehicleId: 'v2',
          type: PartType.job(Job.oilFilter),
          reference: 'X',
        ),
      );
      await repository.saveEntry(oilChange(partIds: const ['other']));
      expect((await repository.loadGarage()).entry('e1')!.partIds, isEmpty);
    });

    test('R7: deleting a reference removes its links', () async {
      await repository.saveVehicle(clio());
      await repository.savePart(oilFilter());
      await repository.saveEntry(oilChange(partIds: const ['p1']));
      await repository.deletePart('p1');
      final garage = await repository.loadGarage();
      expect(garage.entry('e1')!.partIds, isEmpty);
    });

    test('0025: the fields of each kind; a tyre without reference', () async {
      await repository.saveVehicle(clio());
      const tyre = PartReference(
        id: 't1',
        vehicleId: 'v1',
        type: PartType.job(Job.frontTyres),
        brand: 'Michelin',
        model: 'Pilot Sport 5',
        tyreSize: '225/45 R17',
        loadSpeed: '94W',
        season: TyreSeason.summer,
      );
      const battery = PartReference(
        id: 'b1',
        vehicleId: 'v1',
        type: PartType.job(Job.batteryReplaced),
        brand: 'Varta',
        reference: 'E44',
        capacity: 70,
        coldCranking: 640,
      );
      await repository.savePart(tyre);
      await repository.savePart(battery);
      final garage = await repository.loadGarage();
      final t = garage.part('t1')!;
      expect(
        (t.reference, t.tyreSize, t.loadSpeed, t.model, t.season),
        ('', '225/45 R17', '94W', 'Pilot Sport 5', TyreSeason.summer),
      );
      final row = await (db.select(
        db.partReferences,
      )..where((table) => table.id.equals('t1'))).getSingle();
      expect(row.reference, isNull);
      final b = garage.part('b1')!;
      expect((b.capacity, b.coldCranking), (70, 640));
    });
  });
}
