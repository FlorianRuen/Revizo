import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:revizo_core/revizo_core.dart';
import 'package:revizo_data/revizo_data.dart';

RevizoDatabase memoryDatabase() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return RevizoDatabase(NativeDatabase.memory());
}

Plate french(String plate) => Plate.parse(plate, PlateFormat.french).plate!;

Vehicle clio({
  String id = 'v1',
  int mileage = 80000,
  RoadworthinessRule? roadworthinessRule,
}) => Vehicle(
  id: id,
  plate: french('AB-123-CD'),
  mileage: mileage,
  nickname: 'Clio',
  make: 'Renault',
  model: 'Clio IV',
  version: '1.5 dCi 90',
  fuel: Fuel.diesel,
  firstRegistration: CalendarDate(2016, 5, 12),
  vin: 'VF15RJB0X12345678',
  roadworthinessRule: roadworthinessRule,
);

MaintenanceEntry oilChange({
  String id = 'e1',
  String vehicleId = 'v1',
  int mileage = 84200,
}) => MaintenanceEntry(
  id: id,
  vehicleId: vehicleId,
  date: CalendarDate(2026, 3, 2),
  mileage: mileage,
  operations: const [CatalogueItem.oilChange, CatalogueItem.oilFilter],
  cost: Money(8900, Currency.eur),
  garageName: 'Garage du Centre',
  notes: '5W30',
);

PartReference oilFilter({String? maintenanceId = 'e1'}) => PartReference(
  id: 'p1',
  vehicleId: 'v1',
  type: CatalogueItem.oilFilter,
  brand: 'Mahle',
  reference: 'OC 90',
  notes: 'From 03/2019',
  maintenanceId: maintenanceId,
);
