import 'package:revizo_core/revizo_core.dart';
import 'package:test/test.dart';

MaintenanceEntry atGarage(String id, String date, String garage) =>
    MaintenanceEntry(
      id: id,
      vehicleId: id.startsWith('c') ? 'clio' : '308',
      date: CalendarDate.parse(date),
      mileage: 80000,
      legacyOperations: const [CatalogueItem.oilChange],
      garageName: garage,
    );

void main() {
  group('NameSearch', () {
    test('case, accents, spaces and dashes do not count', () {
      expect(NameSearch.matches('Citroën', 'citroen'), isTrue);
      expect(NameSearch.matches('Mercedes-Benz', 'mercedes benz'), isTrue);
      expect(NameSearch.matches('Mann-Filter', 'MANNFILTER'), isTrue);
      expect(NameSearch.matches('e-208', 'e208'), isTrue);
      expect(NameSearch.matches('Mégane', 'megane'), isTrue);
      expect(NameSearch.matches('Feu Vert', 'feu'), isTrue);
      expect(NameSearch.matches('Feu Vert', 'midas'), isFalse);
      expect(NameSearch.matches('Anything', ''), isTrue);
    });

    test('fold keeps spaces, key removes them', () {
      expect(NameSearch.fold('Garage Émile'), 'garage emile');
      expect(NameSearch.key('Garage Émile'), 'garageemile');
    });
  });

  group('GarageSuggestions (spec 0011)', () {
    final entries = [
      atGarage('c1', '2026-01-10', 'Norauto Cesson'),
      atGarage('c2', '2026-03-02', 'Garage Martin'),
      atGarage('p1', '2025-06-01', 'norauto cesson'),
      atGarage('p2', '2024-05-01', ''),
    ];

    test('AC1, R2: used before first, most recent first, then the chains', () {
      final names = GarageSuggestions.forQuery(entries, '');
      expect(names.take(2).map((s) => s.name), [
        'Garage Martin',
        'Norauto Cesson',
      ]);
      expect(names.take(2).every((s) => s.usedBefore), isTrue);
      expect(names.skip(2).map((s) => s.name), GarageSuggestions.chains);
      expect(names.skip(2).any((s) => s.usedBefore), isFalse);
    });

    test('AC2: typing filters both groups', () {
      expect(GarageSuggestions.forQuery(entries, 'feu').map((s) => s.name), [
        'Feu Vert',
      ]);
      expect(GarageSuggestions.forQuery(entries, 'martin').map((s) => s.name), [
        'Garage Martin',
      ]);
      expect(GarageSuggestions.forQuery(entries, 'nor').map((s) => s.name), [
        'Norauto Cesson',
        'Norauto',
      ]);
    });

    test('AC3, R4: names differing by case show once, latest spelling', () {
      expect(GarageSuggestions.usedBefore(entries), [
        'Garage Martin',
        'Norauto Cesson',
      ]);
    });

    test('R2: at most 5 used before', () {
      final many = [
        for (var i = 1; i <= 7; i++)
          atGarage('c$i', '2026-0$i-01', 'Garage $i'),
      ];
      final used = GarageSuggestions.forQuery(
        many,
        '',
      ).where((s) => s.usedBefore);
      expect(used.map((s) => s.name), [
        'Garage 7',
        'Garage 6',
        'Garage 5',
        'Garage 4',
        'Garage 3',
      ]);
    });

    test('a chain already used is not repeated', () {
      final names = GarageSuggestions.forQuery([
        atGarage('c1', '2026-01-10', 'midas'),
      ], 'mid');
      expect(names.map((s) => s.name), ['midas']);
    });

    test('AC5: the chain list is sorted and has no duplicate', () {
      final chains = GarageSuggestions.chains;
      expect(chains.toSet().length, chains.length);
      expect(
        chains.map(NameSearch.key).toSet().length,
        chains.length,
        reason: 'two chains read the same once folded',
      );
      final sorted = [...chains]
        ..sort((a, b) => NameSearch.fold(a).compareTo(NameSearch.fold(b)));
      expect(chains, sorted);
    });
  });
  group('GarageSuggestions.normalize (#47)', () {
    final entries = [atGarage('c1', '2026-03-02', 'Garage Martin')];

    test('a name that reads as a garage used before keeps its spelling', () {
      expect(
        GarageSuggestions.normalize(entries, '  garage martin '),
        'Garage Martin',
      );
    });

    test('a name that reads as a chain takes the chain name', () {
      expect(GarageSuggestions.normalize(entries, 'NORAUTO'), 'Norauto');
      expect(GarageSuggestions.normalize(entries, 'feu-vert'), 'Feu Vert');
    });

    test('any other name is kept, trimmed', () {
      expect(
        GarageSuggestions.normalize(entries, ' Garage Émile '),
        'Garage Émile',
      );
    });
  });
}
