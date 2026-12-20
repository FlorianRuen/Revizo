// The made-up garage of the screenshots (spec 0001, R2): no real person,
// plates and VIN invented.
import 'package:revizo_core/revizo_core.dart';
import 'package:revizo_data/revizo_data.dart';

/// "Today" in every screenshot (R3).
final demoToday = CalendarDate(2026, 12, 12);

// IDs sort in the order the cars were added, as real UUIDs v7 do.
const clioId = 'demo-1-clio';
const oilChangeId = 'demo-oil-2026';
const oilFilterPartId = 'demo-part-oil';

Plate _plate(String text, PlateFormat format) =>
    Plate.parse(text, format).plate!;

Money _eur(int euros) => Money(euros * 100, Currency.eur);

Future<void> createDemoGarage(GarageRepository repository) async {
  await repository.saveVehicle(
    Vehicle(
      id: clioId,
      plate: _plate('AB-123-CD', PlateFormat.french),
      mileage: 84200,
      nickname: 'Clio',
      make: 'Renault',
      model: 'Clio IV',
      version: '1.0 TCe 90',
      fuel: Fuel.petrol,
      firstRegistration: CalendarDate(2019, 5, 14),
      vin: 'VF1RJA00X12345678',
      remindRoadworthiness: true,
    ),
  );
  await repository.saveVehicle(
    Vehicle(
      id: 'demo-2-308',
      plate: _plate('GH-456-JK', PlateFormat.french),
      mileage: 121500,
      make: 'Peugeot',
      model: '308 SW',
      version: '1.5 BlueHDi 130',
      fuel: Fuel.diesel,
    ),
  );
  await repository.saveVehicle(
    Vehicle(
      id: 'demo-3-nl',
      plate: _plate('52-XKL-7', PlateFormat.other),
      mileage: 37800,
      make: 'Volkswagen',
      model: 'Polo',
      fuel: Fuel.petrol,
    ),
  );
  final entries = [
    MaintenanceEntry(
      id: oilChangeId,
      vehicleId: clioId,
      date: CalendarDate(2026, 3, 2),
      mileage: 84200,
      jobs: [
        JobDone(
          Job.engineOil,
          reminder: const ServiceInterval(km: 15000, months: 12),
        ),
        JobDone(
          Job.oilFilter,
          reminder: const ServiceInterval(km: 15000, months: 12),
        ),
      ],
      cost: _eur(89),
      garageName: 'Garage Martin',
    ),
    MaintenanceEntry(
      id: 'demo-wipers-2026',
      vehicleId: clioId,
      date: CalendarDate(2026, 1, 18),
      mileage: 81900,
      jobs: [JobDone(Job.frontWiperBlades)],
      cost: _eur(24),
      performer: Performer.myself,
    ),
    MaintenanceEntry(
      id: 'demo-brakes-2025',
      vehicleId: clioId,
      date: CalendarDate(2025, 2, 11),
      mileage: 69800,
      jobs: [
        JobDone(Job.frontPads, reminder: const ServiceInterval(km: 40000)),
        JobDone(Job.frontDiscs),
      ],
      cost: _eur(312),
      garageName: 'Garage Martin',
    ),
    MaintenanceEntry(
      id: 'demo-belt-2024',
      vehicleId: clioId,
      date: CalendarDate(2024, 5, 14),
      mileage: 61000,
      jobs: [
        JobDone(
          Job.timingBelt,
          reminder: const ServiceInterval(km: 120000, months: 60),
        ),
        JobDone(Job.timingPulleys),
        JobDone(Job.waterPump),
      ],
      cost: _eur(650),
      garageName: 'Garage Martin',
    ),
    MaintenanceEntry(
      id: 'demo-308-oil',
      vehicleId: 'demo-2-308',
      date: CalendarDate(2026, 10, 3),
      mileage: 120400,
      jobs: [
        JobDone(
          Job.engineOil,
          reminder: const ServiceInterval(km: 20000, months: 12),
        ),
      ],
      cost: _eur(115),
    ),
  ];
  // Spec 0019: a failed test, then its re-inspection.
  await repository.saveTest(
    RoadworthinessTest(
      id: 'demo-ct-2025',
      vehicleId: clioId,
      date: CalendarDate(2025, 5, 6),
      mileage: 72300,
      result: RoadworthinessResult.failedMajor,
      centre: 'Contrôle Auto Sud',
      location: 'Lyon',
      cost: _eur(78),
    ),
  );
  await repository.saveTest(
    RoadworthinessTest(
      id: 'demo-ct-2025-cv',
      vehicleId: clioId,
      date: CalendarDate(2025, 5, 27),
      mileage: 72500,
      centre: 'Contrôle Auto Sud',
      location: 'Lyon',
      reinspectionOf: 'demo-ct-2025',
    ),
  );
  final parts = [
    const PartReference(
      id: oilFilterPartId,
      vehicleId: clioId,
      type: PartType.job(Job.oilFilter),
      brand: 'Purflux',
      reference: 'LS 973',
      notes: 'With the seal',
    ),
    const PartReference(
      id: 'demo-part-pads',
      vehicleId: clioId,
      type: PartType.job(Job.frontPads),
      brand: 'Bosch',
      reference: '0 986 494 096',
    ),
    // Spec 0025: parts with the fields of their kind.
    const PartReference(
      id: 'demo-part-wipers',
      vehicleId: clioId,
      type: PartType.job(Job.frontWiperBlades),
      brand: 'Valeo',
      reference: '577 856',
      length: 600,
      secondLength: 400,
    ),
    const PartReference(
      id: 'demo-part-tyres',
      vehicleId: clioId,
      type: PartType.job(Job.frontTyres),
      brand: 'Michelin',
      model: 'CrossClimate 2',
      tyreSize: '195/55 R16',
      loadSpeed: '87H',
      season: TyreSeason.allSeason,
    ),
    const PartReference(
      id: 'demo-part-oil-5w30',
      vehicleId: clioId,
      type: PartType.job(Job.engineOil),
      brand: 'TotalEnergies',
      product: 'Quartz Ineo ECS',
      viscosity: '5W-30',
      oilStandard: 'ACEA C3',
    ),
    const PartReference(
      id: 'demo-part-air',
      vehicleId: clioId,
      type: PartType.job(Job.airFilter),
      brand: 'Mann-Filter',
      reference: 'C 25 011',
    ),
  ];
  for (final part in parts) {
    await repository.savePart(part);
  }
  // Spec 0024: the parts fitted, linked once the references exist.
  const fitted = {
    oilChangeId: [oilFilterPartId, 'demo-part-oil-5w30'],
    'demo-wipers-2026': ['demo-part-wipers'],
    'demo-brakes-2025': ['demo-part-pads'],
  };
  for (final entry in entries) {
    await repository.saveEntry(entry.withParts(fitted[entry.id] ?? const []));
  }
}
