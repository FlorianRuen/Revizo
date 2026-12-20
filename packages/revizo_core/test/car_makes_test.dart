import 'package:revizo_core/revizo_core.dart';
import 'package:test/test.dart';

void main() {
  group('CarMakes (spec 0009)', () {
    test('R2, AC2: searching ignores case, accents, spaces and dashes', () {
      List<String> names(String query) =>
          CarMakes.matching(query).map((make) => make.name).toList();
      expect(names('citroen'), ['Citroën']);
      expect(names('mercedes'), ['Mercedes-Benz']);
      expect(names('land rover'), ['Land Rover']);
      expect(names('landrover'), ['Land Rover']);
      expect(CarMakes.named('Renault')!.modelsMatching('megane'), ['Mégane']);
      expect(CarMakes.named('Peugeot')!.modelsMatching('3008'), ['3008']);
    });

    test('the example of the spec: Opel', () {
      expect(CarMakes.named('Opel')!.models, containsAll(['Corsa', 'Astra']));
    });

    test('AC4: every make of the spec, each with models, no duplicates', () {
      const fromSpec = [
        'Abarth', 'Alfa Romeo', 'Alpine', 'Aston Martin', 'Audi', 'Bentley', //
        'BMW', 'BYD', 'Cadillac', 'Chevrolet', 'Chrysler', 'Citroën', 'Cupra',
        'Dacia', 'Daewoo', 'Daihatsu', 'Dodge', 'DS', 'Ferrari', 'Fiat',
        'Ford', 'Honda', 'Hyundai', 'Infiniti', 'Isuzu', 'Jaguar', 'Jeep',
        'Kia', 'Lada', 'Lamborghini', 'Lancia', 'Land Rover', 'Lexus',
        'Lotus', 'Lynk & Co', 'Maserati', 'Mazda', 'Mercedes-Benz', 'MG',
        'Mini', 'Mitsubishi', 'Nissan', 'Opel', 'Peugeot', 'Polestar',
        'Porsche', 'Renault', 'Rover', 'Saab', 'Seat', 'Smart',
        'SsangYong (KGM)',
        'Subaru',
        'Suzuki',
        'Tesla',
        'Toyota',
        'Škoda',
        'Volkswagen', 'Volvo',
      ];
      final names = CarMakes.all.map((make) => make.name).toList();
      expect(names, containsAll(fromSpec));
      expect(
        names.map(NameSearch.key).toSet().length,
        names.length,
        reason: 'two makes read the same',
      );
      for (final make in CarMakes.all) {
        expect(make.models, isNotEmpty, reason: make.name);
        expect(
          make.models.map(NameSearch.key).toSet().length,
          make.models.length,
          reason: '${make.name} has a model twice',
        );
        for (final model in make.models) {
          expect(model.trim(), model, reason: '${make.name} "$model"');
          expect(model, isNotEmpty, reason: make.name);
        }
      }
    });

    test('#37: licence-free cars, with their models', () {
      expect(CarMakes.named('Aixam')?.models, contains('Crossline'));
      expect(CarMakes.named('Ligier')?.models, contains('Myli'));
      expect(CarMakes.named('Microcar')?.models, contains('M.Go'));
      expect(CarMakes.named('Chatenet')?.models, contains('CH46'));
      expect(CarMakes.matching('aix').map((make) => make.name), ['Aixam']);
    });

    test('makes alphabetical, models in reading order', () {
      final names = CarMakes.all.map((make) => make.name).toList();
      expect(names.first, 'Abarth');
      expect(names.last, 'Xpeng');
      final peugeot = CarMakes.named('Peugeot')!.models;
      expect(peugeot.indexOf('106'), lessThan(peugeot.indexOf('1007')));
      expect(peugeot.indexOf('208'), lessThan(peugeot.indexOf('2008')));
      expect(peugeot.indexOf('5008'), lessThan(peugeot.indexOf('Bipper')));
    });

    test('R7: a make typed by hand is not in the list', () {
      expect(CarMakes.named('renault'), isNull);
      expect(CarMakes.named('Renault'), isNotNull);
    });
  });

  test('NameSearch.compare reads numbers by value', () {
    final names = ['1007', '106', 'Clio', '25', '5', 'clio 2']
      ..sort(NameSearch.compare);
    expect(names, ['5', '25', '106', '1007', 'Clio', 'clio 2']);
  });
}
