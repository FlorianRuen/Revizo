import 'package:revizo_core/revizo_core.dart';
import 'package:test/test.dart';

// Spec 0015: the engines generated from ADEME's open data.
void main() {
  final renault = CarMakes.named('Renault')!;

  test('R8: a generation has its engines, with their fuel', () {
    final clio = renault.enginesOf('Clio IV');
    expect(
      clio.any((e) => e.name == 'dCi 90 ch' && e.fuel == Fuel.diesel),
      isTrue,
    );
    expect(
      clio.any((e) => e.name == 'TCe 90 ch' && e.fuel == Fuel.petrol),
      isTrue,
    );
    final golf = CarMakes.named('Volkswagen')!.enginesOf('Golf VII');
    expect(
      golf.any((e) => e.name == '1.6 TDI 110 ch' && e.fuel == Fuel.diesel),
      isTrue,
    );
  });

  test('R8: no engines for a generation the data does not cover', () {
    expect(renault.enginesOf('Clio I'), isEmpty);
    expect(renault.enginesOf('Clio'), isEmpty);
  });

  test('every generation of the data is in the list, names are unique', () {
    for (final MapEntry(key: make, value: byGeneration) in carEngines.entries) {
      final listed = CarMakes.named(make);
      expect(listed, isNotNull, reason: make);
      for (final MapEntry(key: name, value: engines) in byGeneration.entries) {
        expect(listed!.generation(name), isNotNull, reason: '$make $name');
        final names = [for (final e in engines) e.name];
        expect(names.toSet().length, names.length, reason: name);
        expect(engines, isNotEmpty, reason: name);
        for (final engine in engines) {
          expect(engine.name, matches(RegExp(r'\d+ ch$')), reason: name);
        }
      }
    }
  });
}
