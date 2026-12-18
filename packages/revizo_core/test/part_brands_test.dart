import 'package:revizo_core/revizo_core.dart';
import 'package:test/test.dart';

PartReference part(String brand, {String id = 'p'}) => PartReference(
  id: id,
  vehicleId: 'clio',
  type: CatalogueItem.brakePads,
  brand: brand,
  reference: 'X',
);

void main() {
  group('PartBrands (spec 0010)', () {
    test('AC1, R2: the brands of the part type come first', () {
      final groups = PartBrands.groups(
        type: CatalogueItem.oilFilter,
        parts: const [],
      );
      expect(
        groups.forPart,
        containsAll(['Bosch', 'Mann-Filter', 'Purflux', 'Mahle']),
      );
      expect(groups.forPart, isNot(contains('Michelin')));
      expect(groups.others, contains('Michelin'));
      expect(groups.others, isNot(contains('Purflux')));
      expect(groups.usedBefore, isEmpty);
    });

    test('R2: typing filters every group', () {
      final groups = PartBrands.groups(
        type: CatalogueItem.oilFilter,
        parts: [part('Bendix')],
        query: 'mann',
      );
      expect(groups.forPart, ['Mann-Filter']);
      expect(groups.usedBefore, isEmpty);
      expect(groups.others, ['Mannol', 'Zimmermann']);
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

    test('a part of type Other has nothing "for this part"', () {
      final groups = PartBrands.groups(
        type: CatalogueItem.other,
        parts: const [],
      );
      expect(groups.forPart, isEmpty);
      expect(groups.others.length, PartBrands.all.length);
    });

    test('AC5: each brand once; every part type but Other has brands', () {
      final keys = PartBrands.all.map((b) => NameSearch.key(b.name));
      expect(keys.toSet().length, PartBrands.all.length);
      for (final type in CatalogueItem.parts) {
        if (type == CatalogueItem.other) continue;
        expect(
          PartBrands.all.where((b) => b.types.contains(type)),
          isNotEmpty,
          reason: type.key,
        );
      }
    });
  });
}
