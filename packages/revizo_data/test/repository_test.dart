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

  test('spec 0016: stores the result of a test, only on a test', () async {
    await repository.saveVehicle(clio());
    await repository.saveEntry(
      MaintenanceEntry(
        id: 'e2',
        vehicleId: 'v1',
        date: CalendarDate(2026, 5, 14),
        mileage: 84200,
        operations: const [CatalogueItem.roadworthinessTest],
        testResult: RoadworthinessResult.failedCritical,
      ),
    );
    // A result on an entry that is not a test is not kept.
    await repository.saveEntry(
      MaintenanceEntry(
        id: 'e3',
        vehicleId: 'v1',
        date: CalendarDate(2026, 6, 1),
        mileage: 84500,
        operations: const [CatalogueItem.oilChange],
        testResult: RoadworthinessResult.passed,
      ),
    );
    final garage = await repository.loadGarage();
    expect(garage.entry('e2')!.testResult, RoadworthinessResult.failedCritical);
    expect(garage.entry('e3')!.testResult, isNull);
  });

  test('spec 0018: reminders on entries and on the car', () async {
    await repository.saveVehicle(clio().copyWith(remindRoadworthiness: true));
    await repository.saveEntry(
      MaintenanceEntry(
        id: 'oil',
        vehicleId: 'v1',
        date: CalendarDate(2026, 3, 2),
        mileage: 84200,
        operations: const [CatalogueItem.oilChange],
        reminder: const ServiceInterval(km: 15000, months: 12),
      ),
    );
    await repository.saveEntry(
      MaintenanceEntry(
        id: 'pads',
        vehicleId: 'v1',
        date: CalendarDate(2025, 2, 11),
        mileage: 69800,
        operations: const [CatalogueItem.brakePads],
        reminder: const ServiceInterval(km: 40000),
      ),
    );
    // R6: a test's reminder is the car's, not the entry's.
    await repository.saveEntry(
      MaintenanceEntry(
        id: 'ct',
        vehicleId: 'v1',
        date: CalendarDate(2025, 5, 14),
        mileage: 76000,
        operations: const [CatalogueItem.roadworthinessTest],
        reminder: const ServiceInterval(months: 24),
      ),
    );
    final garage = await repository.loadGarage();
    expect(garage.vehicle('v1')!.remindRoadworthiness, isTrue);
    expect(
      garage.entry('oil')!.reminder,
      const ServiceInterval(km: 15000, months: 12),
    );
    expect(garage.entry('pads')!.reminder, const ServiceInterval(km: 40000));
    expect(garage.entry('ct')!.reminder, isNull);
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
        operations: const [
          CatalogueItem.tyres,
          CatalogueItem.brakePads,
          CatalogueItem.tyres,
        ],
      ),
    );
    final entry = (await repository.loadGarage()).entry('e1')!;
    expect(entry.operations, [CatalogueItem.tyres, CatalogueItem.brakePads]);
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
        operations: const [CatalogueItem.battery],
        performer: Performer.myself,
        garageName: 'ignored',
      ),
    );
    final entry = (await repository.loadGarage()).entry('e1')!;
    expect(entry.operations, [CatalogueItem.battery]);
    expect(entry.performer, Performer.myself);
    expect(entry.garageName, '');
  });

  test('deleting an entry keeps its parts, unlinked', () async {
    await repository.saveVehicle(clio());
    await repository.saveEntry(oilChange());
    await repository.savePart(oilFilter());
    await repository.deleteEntry('e1');
    final garage = await repository.loadGarage();
    expect(garage.entries, isEmpty);
    expect(garage.part('p1')!.maintenanceId, isNull);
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
    await repository.saveEntry(oilChange());
    await repository.saveEntry(oilChange(id: 'e2', mileage: 90000));
    await repository.savePart(oilFilter());
    final garage = await repository.loadGarage();
    expect(garage.timelineOf('v1').map((e) => e.id), ['e2', 'e1']);
    expect(garage.partsOf('v1').single.reference, 'OC 90');
    expect(garage.partsFittedDuring('e1').single.id, 'p1');
  });
}
