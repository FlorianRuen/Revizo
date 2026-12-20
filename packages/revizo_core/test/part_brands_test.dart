import 'package:revizo_core/revizo_core.dart';
import 'package:test/test.dart';

PartReference part(String brand, {String id = 'p'}) => PartReference(
  id: id,
  vehicleId: 'clio',
  type: PartType.job(Job.frontPads),
  brand: brand,
  reference: 'X',
);

void main() {
  group('PartBrands (spec 0010)', () {
    test('AC1, R2: the brands of the part type come first', () {
      final groups = PartBrands.groups(job: Job.oilFilter, parts: const []);
      expect(
        groups.forPart,
        containsAll(['Bosch', 'Mann-Filter', 'Purflux', 'Mahle']),
      );
      expect(groups.forPart, isNot(contains('Michelin')));
      // Spec 0025, R1: no All brands for a job with makers listed.
      expect(groups.others, isEmpty);
      expect(groups.usedBefore, isEmpty);
    });

    test('R2: typing filters every group', () {
      final groups = PartBrands.groups(
        job: Job.oilFilter,
        parts: [part('Bendix')],
        query: 'mann',
      );
      expect(groups.forPart, ['Mann-Filter']);
      expect(groups.usedBefore, isEmpty);
      expect(groups.others, isEmpty);
      final none = PartBrands.groups(
        job: Job.handbrakeCable,
        parts: const [],
        query: 'mann',
      );
      expect(none.others, ['Mann-Filter', 'Mannol', 'Zimmermann']);
    });

    test('AC3, R4: a typed brand reads as the listed one', () {
      expect(PartBrands.normalize('mann filter'), 'Mann-Filter');
      expect(PartBrands.normalize('  MAHLE '), 'Mahle');
      expect(PartBrands.normalize('Kléber'), 'Kleber');
      expect(PartBrands.normalize(' Bendix '), 'Bendix');
    });

    test('AC4, R7: brands typed before, not listed, once each', () {
      final used = PartBrands.usedBefore([
        part('Bendix', id: 'a'),
        part('bendix', id: 'b'),
        part('Purflux', id: 'c'),
        part('Renault', id: 'd'),
        part('', id: 'e'),
      ]);
      expect(used, ['Bendix', 'Renault']);
    });

    test('no job: nothing "for this part"', () {
      final groups = PartBrands.groups(job: null, parts: const []);
      expect(groups.forPart, isEmpty);
      expect(groups.others.length, PartBrands.all.length);
    });

    test('AC5: each brand once; every part type but Other has brands', () {
      final keys = PartBrands.all.map((b) => NameSearch.key(b.name));
      expect(keys.toSet().length, PartBrands.all.length);
      for (final type in CatalogueItem.values) {
        if (type == CatalogueItem.other ||
            type == CatalogueItem.roadworthinessTest) {
          continue;
        }
        expect(
          PartBrands.all.where((b) => b.types.contains(type)),
          isNotEmpty,
          reason: type.key,
        );
      }
    });
  });

  group('PartBrands, per job (spec 0023, R10)', () {
    test('a job lists the brands of the type that covered it', () {
      expect(
        PartBrands.groups(job: Job.frontPads, parts: const []).forPart,
        containsAll(['Brembo', 'TRW']),
      );
      expect(
        PartBrands.groups(job: Job.leftDippedBeam, parts: const []).forPart,
        containsAll(['Osram', 'Philips']),
      );
      expect(
        PartBrands.groups(job: Job.engineOil, parts: const []).forPart,
        contains('Castrol'),
      );
      expect(
        PartBrands.groups(job: Job.handbrakeCable, parts: const []).forPart,
        isEmpty,
      );
    });
  });
}
