import 'package:revizo_core/revizo_core.dart';
import 'package:test/test.dart';

// Spec 0023: operations in two levels.
void main() {
  group('R1, AC1: the catalogue', () {
    test('15 operations, in the order of R1', () {
      expect(Operation.values.map((o) => o.key), [
        'oil_change',
        'brakes',
        'tyres',
        'timing',
        'coolant',
        'air_conditioning',
        'ignition',
        'battery',
        'bulbs',
        'wipers',
        'suspension',
        'clutch',
        'drivetrain',
        'exhaust',
        'other',
      ]);
    });

    test('each operation offers exactly its jobs', () {
      final counts = {
        for (final operation in Operation.values)
          operation: operation.jobs.length,
      };
      expect(counts, {
        Operation.oilChange: 6,
        Operation.brakes: 10,
        Operation.tyres: 8,
        Operation.timing: 5,
        Operation.cooling: 4,
        Operation.airConditioning: 3,
        Operation.ignition: 3,
        Operation.battery: 3,
        Operation.lights: 21,
        Operation.wipers: 3,
        Operation.suspension: 7,
        Operation.clutch: 5,
        Operation.drivetrain: 4,
        Operation.exhaust: 5,
        Operation.other: 0,
      });
      expect(Operation.brakes.jobs, [
        Job.frontPads,
        Job.rearPads,
        Job.frontDiscs,
        Job.rearDiscs,
        Job.rearDrums,
        Job.rearShoes,
        Job.brakeFluid,
        Job.calipers,
        Job.brakeHoses,
        Job.handbrakeCable,
      ]);
      expect(Operation.oilChange.jobs, [
        Job.engineOil,
        Job.oilFilter,
        Job.airFilter,
        Job.fuelFilter,
        Job.cabinFilter,
        Job.serviceReset,
      ]);
    });

    test('Q7: no duplicates; cabin filter in Oil change, water pump in '
        'Timing', () {
      expect(Job.cabinFilter.operation, Operation.oilChange);
      expect(Job.waterPump.operation, Operation.timing);
    });

    test('stable keys: unique, none is an operation\'s or "other"', () {
      final jobKeys = Job.values.map((j) => j.key).toSet();
      expect(jobKeys, hasLength(Job.values.length));
      final operationKeys = Operation.values.map((o) => o.key).toSet();
      expect(operationKeys, hasLength(Operation.values.length));
      expect(jobKeys.intersection(operationKeys), isEmpty);
      expect(jobKeys, isNot(contains(JobDone.otherKey)));
      for (final job in Job.values) {
        expect(Job.fromKey(job.key), job);
      }
      for (final operation in Operation.values) {
        expect(Operation.fromKey(operation.key), operation);
      }
      expect(Job.fromKey('other'), isNull);
      expect(Operation.fromKey('flux_capacitor'), isNull);
    });

    test('the keys of spec 0006 keep their meaning (Data)', () {
      for (final (key, job) in [
        ('oil_filter', Job.oilFilter),
        ('air_filter', Job.airFilter),
        ('cabin_filter', Job.cabinFilter),
        ('fuel_filter', Job.fuelFilter),
        ('spark_plugs', Job.sparkPlugs),
        ('timing_belt', Job.timingBelt),
      ]) {
        expect(Job.fromKey(key), job);
        expect(CatalogueItem.fromKey(key).job, job);
      }
      for (final (key, operation) in [
        ('oil_change', Operation.oilChange),
        ('tyres', Operation.tyres),
        ('coolant', Operation.cooling),
        ('air_conditioning', Operation.airConditioning),
        ('battery', Operation.battery),
        ('bulbs', Operation.lights),
        ('wipers', Operation.wipers),
        ('clutch', Operation.clutch),
        ('other', Operation.other),
      ]) {
        expect(Operation.fromKey(key), operation);
        expect(CatalogueItem.fromKey(key).operation, operation);
        expect(CatalogueItem.fromKey(key).job, isNull);
      }
    });
  });

  group('R4, AC2: what was done is required', () {
    test('an operation with no job is missing', () {
      expect(JobsRule.missing([Operation.brakes], const []), [
        Operation.brakes,
      ]);
      expect(
        JobsRule.missing(
          [Operation.oilChange, Operation.brakes],
          [JobDone(Job.engineOil)],
        ),
        [Operation.brakes],
      );
    });

    test('Other counts only with a text; Other alone needs one', () {
      expect(
        JobsRule.missing(
          [Operation.brakes],
          [const JobDone.other(Operation.brakes, '  ')],
        ),
        [Operation.brakes],
      );
      expect(
        JobsRule.missing(
          [Operation.other],
          [const JobDone.other(Operation.other, 'Car wash')],
        ),
        isEmpty,
      );
    });
  });

  group('R11: a maintenance\'s operations, computed from its jobs', () {
    final entry = MaintenanceEntry(
      id: 'e',
      vehicleId: 'v',
      date: CalendarDate(2027, 1, 12),
      mileage: 98400,
      jobs: [
        JobDone(Job.frontPads),
        JobDone(Job.brakeFluid),
        JobDone(Job.engineOil),
        const JobDone.other(Operation.brakes, 'Caliper bolts'),
      ],
    );

    test('each operation once, with its jobs and Other', () {
      expect(entry.operations, [Operation.brakes, Operation.oilChange]);
      final done = entry.done;
      expect(done.first.operation, Operation.brakes);
      expect(done.first.jobs.map((j) => j.job), [
        Job.frontPads,
        Job.brakeFluid,
        null,
      ]);
      expect(done.first.jobs.last.other, 'Caliper bolts');
      expect(done.last.jobs.single.job, Job.engineOil);
    });
  });

  group('R13: a maintenance logged before', () {
    final old = MaintenanceEntry(
      id: 'old',
      vehicleId: 'v',
      date: CalendarDate(2026, 3, 2),
      mileage: 84200,
      legacyOperations: const [
        CatalogueItem.oilChange,
        CatalogueItem.oilFilter,
        CatalogueItem.brakePads,
        CatalogueItem.sparkPlugs,
        CatalogueItem.shockAbsorbers,
      ],
      description: 'Front pads',
    );

    test('old operations show as their operation, with their job', () {
      expect(old.operations, [
        Operation.oilChange,
        Operation.brakes,
        Operation.ignition,
        Operation.suspension,
      ]);
      final done = old.done;
      expect(done[0].jobs.map((j) => j.job), [Job.oilFilter]);
      expect(done[1].jobs, isEmpty);
      expect(done[2].jobs.map((j) => j.job), [Job.sparkPlugs]);
      expect(done[3].jobs, isEmpty);
      expect(old.hasContent, isTrue);
    });
  });

  group('R10, R14: part types', () {
    test('R10: the jobs that are not parts are left out', () {
      final notParts = {
        for (final job in Job.values)
          if (!job.isPart) job,
      };
      expect(notParts, {
        Job.serviceReset,
        Job.tyreRotation,
        Job.balancing,
        Job.wheelAlignment,
        Job.punctureRepair,
        Job.seasonalChange,
        Job.batteryCharged,
        Job.acDisinfection,
        Job.acRecharge,
      });
      expect(Job.parts, isNot(contains(Job.tyreRotation)));
      expect(Job.parts, contains(Job.brakeFluid));
    });

    test('R14: an old type that is now a job shows as that job', () {
      final type = PartType.fromKey('oil_filter');
      expect(type.job, Job.oilFilter);
      expect(type.key, 'oil_filter');
    });

    test('R14: the others show as their operation, and keep their key', () {
      for (final (key, operation) in [
        ('brake_pads', Operation.brakes),
        ('brake_discs', Operation.brakes),
        ('shock_absorbers', Operation.suspension),
        ('tyres', Operation.tyres),
        ('wipers', Operation.wipers),
        ('bulbs', Operation.lights),
        ('battery', Operation.battery),
        ('clutch', Operation.clutch),
      ]) {
        final type = PartType.fromKey(key);
        expect(type.job, isNull, reason: key);
        expect(type.operation, operation, reason: key);
        expect(type.key, key);
      }
    });

    test('order: by operation, the old type first, then the jobs', () {
      final types = [
        const PartType.job(Job.rearPads),
        const PartType.job(Job.engineOil),
        PartType.fromKey('brake_pads'),
        const PartType.job(Job.frontPads),
      ]..sort();
      expect(types.map((t) => t.key), [
        'engine_oil',
        'brake_pads',
        'front_brake_pads',
        'rear_brake_pads',
      ]);
    });
  });
}
