import 'package:revizo_core/revizo_core.dart';
import 'package:test/test.dart';

void main() {
  group('Catalogue (ADR 0003)', () {
    test('has the operations of the brief, with unique stable keys', () {
      expect(CatalogueItem.values, hasLength(19));
      final keys = CatalogueItem.values.map((item) => item.key).toSet();
      expect(keys, hasLength(CatalogueItem.values.length));
      for (final item in CatalogueItem.values) {
        expect(CatalogueItem.fromKey(item.key), item);
      }
    });

    test('an unknown key reads as other', () {
      expect(CatalogueItem.fromKey('flux_capacitor'), CatalogueItem.other);
    });

    test('the roadworthiness test is not a part', () {
      expect(
        CatalogueItem.parts,
        isNot(contains(CatalogueItem.roadworthinessTest)),
      );
      expect(CatalogueItem.parts, contains(CatalogueItem.brakePads));
    });

    test('fuels round-trip', () {
      for (final fuel in Fuel.values) {
        expect(Fuel.fromKey(fuel.key), fuel);
      }
      expect(Fuel.fromKey(null), isNull);
    });
  });

  group('Shops (ADR 0006)', () {
    test('search the reference and nothing else', () {
      expect(
        PartShop.oscaro.searchUri('OC 90').toString(),
        'https://www.oscaro.com/search?q=OC+90',
      );
      expect(
        PartShop.autodoc.searchUri(' 0 986  494 096 ').toString(),
        'https://www.auto-doc.fr/search?keyword=0+986+494+096',
      );
      expect(
        PartShop.misterAuto.searchUri('W 712/75').toString(),
        'https://www.mister-auto.com/rechercher/?q=W+712%2F75',
      );
      expect(
        PartShop.piecesAuto24.searchUri('LS933').toString(),
        'https://www.piecesauto24.com/rechercher?keyword=LS933',
      );
      expect(
        PartShop.carterCash.searchUri('A1231').toString(),
        'https://www.carter-cash.com/recherche?query=A1231',
      );
    });

    test('a shop removed by ADR 0009 reads as the default', () {
      expect(PartShop.fromKey('amazon'), PartShop.oscaro);
      expect(PartShop.fromKey('ebay'), PartShop.oscaro);
      expect(PartShop.values.map((shop) => shop.displayName), [
        'Oscaro',
        'Autodoc',
        'Mister Auto',
        'Piecesauto24',
        'Carter-Cash',
      ]);
    });

    test('every link is https, without tracking parameters', () {
      for (final shop in PartShop.values) {
        final uri = shop.searchUri('X');
        expect(uri.scheme, 'https');
        expect(uri.queryParameters.keys, hasLength(1));
      }
    });

    test('Oscaro is preferred by default', () {
      expect(PartShop.fromKey(null), PartShop.oscaro);
      expect(PartShop.fromKey('autodoc'), PartShop.autodoc);
    });
  });
}
