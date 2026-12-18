import 'package:revizo_core/revizo_core.dart';
import 'package:test/test.dart';

void main() {
  group('CarLookup (spec 0013)', () {
    test('HistoVec is its bare home page (R2, R6)', () {
      expect(
        CarLookup.histovec.toString(),
        'https://histovec.interieur.gouv.fr/',
      );
    });

    test('a Renault Clio opens its two L\'argus pages (AC3)', () {
      expect(
        CarLookup.argusSheet(make: 'Renault', model: 'Clio').toString(),
        'https://www.largus.fr/fiche-technique/Renault/Clio.html',
      );
      expect(
        CarLookup.argusPrice(make: 'Renault', model: 'Clio').toString(),
        'https://www.largus.fr/cote/voitures-particulieres/Renault/Clio.html',
      );
    });

    test('names are URL-encoded: Citroën, Range Rover Evoque (R3)', () {
      expect(
        CarLookup.argusSheet(make: 'Citroën', model: 'C3').toString(),
        'https://www.largus.fr/fiche-technique/Citro%C3%ABn/C3.html',
      );
      expect(
        CarLookup.argusSheet(
          make: 'Land Rover',
          model: 'Range Rover Evoque',
        ).toString(),
        'https://www.largus.fr/fiche-technique/Land%20Rover/Range%20Rover%20Evoque.html',
      );
    });

    test('a model not in the list opens the make, or the guide (AC4)', () {
      expect(
        CarLookup.argusSheet(make: 'Peugeot', model: '308 SW').toString(),
        'https://www.largus.fr/fiche-technique/Peugeot.html',
      );
      expect(
        CarLookup.argusPrice(make: 'Peugeot', model: '308 SW'),
        CarLookup.argusPrices,
      );
    });

    test('no make, or one not in the list, opens the general pages (R4)', () {
      for (final make in ['', 'Lada Niva Club']) {
        expect(
          CarLookup.argusSheet(make: make, model: 'Clio'),
          CarLookup.argusSheets,
        );
        expect(
          CarLookup.argusPrice(make: make, model: 'Clio'),
          CarLookup.argusPrices,
        );
      }
    });

    test('no address carries more than the make and model (AC5)', () {
      const plate = 'AB-123-CD';
      const vin = 'VF1RJA00X12345678';
      for (final uri in [
        CarLookup.histovec,
        CarLookup.argusSheet(make: 'Renault', model: 'Clio'),
        CarLookup.argusPrice(make: 'Renault', model: 'Clio'),
        CarLookup.argusSheet(make: 'Peugeot', model: '308 SW'),
      ]) {
        expect(uri.hasQuery, isFalse);
        expect(uri.hasFragment, isFalse);
        expect(uri.toString(), isNot(contains(plate)));
        expect(uri.toString(), isNot(contains(vin)));
        expect(uri.scheme, 'https');
      }
    });
  });
}
