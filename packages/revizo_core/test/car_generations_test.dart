import 'package:revizo_core/revizo_core.dart';
import 'package:test/test.dart';

// Spec 0015.
void main() {
  final opel = CarMakes.named('Opel')!;
  final renault = CarMakes.named('Renault')!;

  test('R1: a family with generations is replaced by them, oldest first', () {
    final choices = opel.choices;
    expect(choices, isNot(contains('Corsa')));
    final corsa = choices.indexOf('Corsa A');
    expect(choices.sublist(corsa, corsa + 6), [
      'Corsa A',
      'Corsa B',
      'Corsa C',
      'Corsa D',
      'Corsa E',
      'Corsa F',
    ]);
    // A family with no generations listed stays as it is.
    expect(choices, contains('Adam'));
  });

  test('R1: each generation has its years', () {
    expect(opel.generation('Corsa D')!.years, '2006–2014');
    expect(opel.generation('Corsa F')!.years, '2019–');
    expect(opel.generation('Corsa'), isNull);
  });

  test('R2: the family name finds its generations', () {
    expect(opel.choicesMatching('corsa'), [
      'Corsa A',
      'Corsa B',
      'Corsa C',
      'Corsa D',
      'Corsa E',
      'Corsa F',
    ]);
    expect(opel.choicesMatching('corsa d'), ['Corsa D']);
    expect(renault.choicesMatching('megane iii'), ['Mégane III']);
    expect(opel.choicesMatching('adam'), ['Adam']);
  });

  test('R5: a generation belongs to its family', () {
    expect(opel.familyOf('Corsa D'), 'Corsa');
    expect(opel.familyOf('Corsa'), 'Corsa');
    expect(opel.familyOf('Adam'), 'Adam');
    expect(opel.familyOf('Corsa G'), isNull);
  });

  test("R5: L'argus opens the family's page", () {
    expect(
      CarLookup.argusSheet(make: 'Opel', model: 'Corsa D').toString(),
      'https://www.largus.fr/fiche-technique/Opel/Corsa.html',
    );
    expect(
      CarLookup.argusPrice(make: 'Renault', model: 'Mégane III').toString(),
      'https://www.largus.fr/cote/voitures-particulieres/Renault/M%C3%A9gane.html',
    );
  });

  group('the list', () {
    test('every make and family exists in the model list', () {
      for (final MapEntry(key: make, value: families)
          in carGenerations.entries) {
        final listed = CarMakes.named(make);
        expect(listed, isNotNull, reason: make);
        for (final family in families.keys) {
          expect(listed!.models, contains(family), reason: '$make $family');
        }
      }
    });

    test('names are unique within a make, years are in order', () {
      for (final MapEntry(key: make, value: families)
          in carGenerations.entries) {
        final names = <String>{...CarMakes.named(make)!.models};
        for (final generations in families.values) {
          expect(generations.length, greaterThan(1));
          for (final g in generations) {
            expect(names.add(g.name), isTrue, reason: '$make ${g.name}');
            expect(g.from, inInclusiveRange(1980, 2026), reason: g.name);
            if (g.to != null) {
              expect(g.to, greaterThan(g.from), reason: g.name);
              expect(g.to, lessThanOrEqualTo(2026), reason: g.name);
            }
          }
          for (var i = 1; i < generations.length; i++) {
            expect(
              generations[i].from,
              greaterThanOrEqualTo(generations[i - 1].from),
              reason: generations[i].name,
            );
          }
        }
      }
    });
  });
}
