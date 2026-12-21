import 'package:revizo_core/revizo_core.dart';
import 'package:test/test.dart';

String seasonName(TyreSeason season) => switch (season) {
  TyreSeason.summer => 'Summer',
  TyreSeason.winter => 'Winter',
  TyreSeason.allSeason => 'All season',
};

PartReference part(
  Job job, {
  String id = 'p',
  String vehicleId = 'clio',
  String brand = '',
  String reference = '',
  String tyreSize = '',
  String loadSpeed = '',
  String model = '',
  TyreSeason? season,
  String product = '',
  String viscosity = '',
  String bulbType = '',
  int? length,
  int? secondLength,
  int? capacity,
  int? coldCranking,
}) => PartReference(
  id: id,
  vehicleId: vehicleId,
  type: PartType.job(job),
  brand: brand,
  reference: reference,
  tyreSize: tyreSize,
  loadSpeed: loadSpeed,
  model: model,
  season: season,
  product: product,
  viscosity: viscosity,
  bulbType: bulbType,
  length: length,
  secondLength: secondLength,
  capacity: capacity,
  coldCranking: coldCranking,
);

MaintenanceEntry entry(
  String id,
  CalendarDate date,
  List<String> partIds, {
  String vehicleId = 'clio',
}) => MaintenanceEntry(
  id: id,
  vehicleId: vehicleId,
  date: date,
  mileage: 1000,
  jobs: [JobDone(Job.oilFilter)],
  partIds: partIds,
);

void main() {
  group('Spec 0025, R2: the kinds of part', () {
    test('each job has its kind', () {
      expect(PartKind.of(Job.frontTyres), PartKind.tyre);
      expect(PartKind.of(Job.rearTyres), PartKind.tyre);
      expect(PartKind.of(Job.engineOil), PartKind.engineOil);
      expect(PartKind.of(Job.leftDippedBeam), PartKind.bulb);
      expect(PartKind.of(Job.interiorLight), PartKind.bulb);
      expect(PartKind.of(Job.frontWiperBlades), PartKind.wiperBlade);
      expect(PartKind.of(Job.rearWiperBlade), PartKind.wiperBlade);
      expect(PartKind.of(Job.batteryReplaced), PartKind.battery);
      expect(PartKind.of(Job.oilFilter), PartKind.other);
      expect(PartKind.of(null), PartKind.other);
    });

    test('AC1: a tyre has no reference; the other kinds may', () {
      expect(PartKind.tyre.hasReference, isFalse);
      expect(PartKind.engineOil.hasReference, isTrue);
      expect(PartKind.engineOil.requiresReference, isFalse);
      expect(PartKind.other.requiresReference, isTrue);
    });
  });

  test('spec 0027, R9: a viscosity or bulb type typed reads as listed', () {
    expect(PartValues.listedOr('5w-30', PartValues.viscosities), '5W-30');
    expect(PartValues.listedOr(' h7 ', PartValues.bulbTypes), 'H7');
    expect(PartValues.listedOr('5W-50', PartValues.viscosities), '5W-50');
  });

  group('Spec 0025, R3: formats', () {
    test('AC1: a size is stored in one form', () {
      for (final typed in [
        '205/55R16',
        '205 55 16',
        '205/55 r16',
        ' 205/55 R16 ',
        '205/55 R 16',
      ]) {
        expect(TyreSize.normalize(typed), '205/55 R16', reason: typed);
      }
      expect(TyreSize.normalize('225/45r17'), '225/45 R17');
    });

    test('a size out of range is refused', () {
      for (final typed in [
        '',
        '205',
        '120/55 R16',
        '360/55 R16',
        '205/57 R16',
        '205/20 R16',
        '205/90 R16',
        '205/55 R11',
        '205/55 R25',
        'abc',
      ]) {
        expect(TyreSize.normalize(typed), isNull, reason: typed);
      }
    });

    test('the load and speed index, upper case', () {
      expect(LoadSpeedIndex.normalize('94w'), '94W');
      expect(LoadSpeedIndex.normalize('91V'), '91V');
      expect(LoadSpeedIndex.normalize('102 y'), '102Y');
      expect(LoadSpeedIndex.normalize('97zr'), '97ZR');
      expect(LoadSpeedIndex.normalize('97Z'), '97Z');
      expect(LoadSpeedIndex.normalize('9V'), isNull);
      expect(LoadSpeedIndex.normalize('1000V'), isNull);
      expect(LoadSpeedIndex.normalize('91X'), isNull);
      expect(LoadSpeedIndex.normalize('91'), isNull);
    });

    test('the lists of viscosities and bulbs', () {
      expect(PartValues.viscosities, hasLength(9));
      expect(PartValues.viscosities, contains('5W-30'));
      expect(PartValues.bulbTypes, hasLength(22));
      expect(PartValues.bulbTypes.first, 'H1');
      expect(PartValues.bulbTypes.last, 'LED');
    });

    test('lengths, capacity and cold cranking within their range', () {
      int? length(String typed) =>
          PartValues.whole(typed, PartValues.lengthMin, PartValues.lengthMax);
      expect(length('600'), 600);
      expect(length('1 000'), 1000);
      expect(length('249'), isNull);
      expect(length('1001'), isNull);
      expect(length('6x'), isNull);
      expect(
        PartValues.whole('70', PartValues.capacityMin, PartValues.capacityMax),
        70,
      );
      expect(
        PartValues.whole('19', PartValues.capacityMin, PartValues.capacityMax),
        isNull,
      );
      expect(
        PartValues.whole(
          '1500',
          PartValues.coldCrankingMin,
          PartValues.coldCrankingMax,
        ),
        1500,
      );
    });
  });

  group('Spec 0025, AC3: R4 how a part reads, R5 its search', () {
    final tyre = part(
      Job.frontTyres,
      brand: 'Michelin',
      model: 'CrossClimate 2',
      tyreSize: '205/55 R16',
      loadSpeed: '91V',
      season: TyreSeason.allSeason,
    );
    final oil = part(
      Job.engineOil,
      brand: 'Total',
      product: 'Quartz Ineo ECS',
      viscosity: '5W-30',
      reference: '213 822',
    );
    final bulb = part(Job.leftDippedBeam, brand: 'Philips', bulbType: 'H7');
    final wipers = part(
      Job.frontWiperBlades,
      brand: 'Bosch',
      length: 600,
      secondLength: 400,
      reference: 'A 297 S',
    );
    final battery = part(
      Job.batteryReplaced,
      brand: 'Varta',
      capacity: 70,
      coldCranking: 640,
      reference: 'E44',
    );

    String read(PartReference part) =>
        PartText.describe(part, season: seasonName);

    test('R4', () {
      expect(
        read(tyre),
        'Michelin CrossClimate 2 · 205/55 R16 91V · All season',
      );
      expect(read(oil), 'Total Quartz Ineo ECS · 5W-30');
      expect(read(bulb), 'Philips H7');
      expect(read(wipers), 'Bosch · 600 + 400 mm');
      expect(read(battery), 'Varta · 70 Ah, 640 A');
    });

    test('R4: the empty parts left out', () {
      expect(read(part(Job.frontTyres, tyreSize: '205/55 R16')), '205/55 R16');
      expect(read(part(Job.rearWiperBlade, length: 350)), '350 mm');
      expect(read(part(Job.batteryReplaced, capacity: 70)), '70 Ah');
      expect(read(part(Job.engineOil, viscosity: '5W-30')), '5W-30');
    });

    test('R5', () {
      expect(PartText.search(tyre), 'Michelin CrossClimate 2 205/55 R16 91V');
      expect(PartText.search(oil), 'Total Quartz Ineo ECS 5W-30');
      expect(PartText.search(bulb), 'Philips H7');
      expect(PartText.search(wipers), 'Bosch A 297 S');
      expect(PartText.search(battery), 'Varta E44');
    });

    test('AC5, R7: a reference added before reads and searches as before', () {
      final old = part(Job.engineOil, brand: 'Total', reference: 'Q 5W30');
      expect(read(old), 'Total · Q 5W30');
      expect(PartText.search(old), 'Q 5W30');
      final filter = part(Job.oilFilter, brand: 'Purflux', reference: 'LS 973');
      expect(read(filter), 'Purflux · LS 973');
      // Decision of 2026-12-21 on R5: a kind without its own fields
      // searches brand + reference.
      expect(PartText.search(filter), 'Purflux LS 973');
      final legacy = PartReference(
        id: 'old',
        vehicleId: 'clio',
        type: PartType.fromKey('tyres'),
        brand: 'Michelin',
        reference: 'Primacy 4',
      );
      expect(read(legacy), 'Michelin · Primacy 4');
    });
  });

  group('Spec 0025, AC4, R6: the car\'s tyres', () {
    final front = part(
      Job.frontTyres,
      id: '01',
      tyreSize: '225/40 R18',
      loadSpeed: '92Y',
    );
    final rear = part(
      Job.rearTyres,
      id: '02',
      tyreSize: '255/35 R18',
      loadSpeed: '94Y',
    );
    final same = part(
      Job.rearTyres,
      id: '03',
      tyreSize: '225/40 R18',
      loadSpeed: '92Y',
    );

    test('front and rear when they differ', () {
      final tyres = CarTyres.of(
        [front, rear],
        [
          entry('a', CalendarDate(2026, 1, 1), ['01']),
          entry('b', CalendarDate(2026, 2, 1), ['02']),
        ],
      );
      expect(tyres.front, '225/40 R18 92Y');
      expect(tyres.rear, '255/35 R18 94Y');
    });

    test('the same on both', () {
      final tyres = CarTyres.of(
        [front, same],
        [
          entry('a', CalendarDate(2026, 1, 1), ['01', '03']),
        ],
      );
      expect(tyres.front, tyres.rear);
    });

    test('the last fitted wins', () {
      final newer = part(Job.frontTyres, id: '04', tyreSize: '205/55 R16');
      final tyres = CarTyres.of(
        [front, newer],
        [
          entry('a', CalendarDate(2026, 1, 1), ['04']),
          entry('b', CalendarDate(2026, 6, 1), ['01']),
        ],
      );
      expect(tyres.front, '225/40 R18 92Y');
    });

    test('front fitted, rear never: the front only', () {
      final tyres = CarTyres.of(
        [front, rear],
        [
          entry('a', CalendarDate(2026, 1, 1), ['01']),
        ],
      );
      expect(tyres, (front: '225/40 R18 92Y', rear: null));
    });

    test('spec 0027, R11: the size a new tyre starts with, per axle', () {
      final entries = [
        entry('a', CalendarDate(2026, 1, 1), ['01']),
        entry('b', CalendarDate(2026, 2, 1), ['02']),
      ];
      expect(
        CarTyres.sizeFor(Job.frontTyres, [front, rear], entries),
        '225/40 R18',
      );
      expect(
        CarTyres.sizeFor(Job.rearTyres, [front, rear], entries),
        '255/35 R18',
      );
      // Front fitted, rear never: nothing for the rear.
      expect(
        CarTyres.sizeFor(Job.rearTyres, [front, rear], [entries.first]),
        isNull,
      );
      // None fitted: the last added, as the front.
      expect(
        CarTyres.sizeFor(Job.frontTyres, [front, rear], const []),
        '255/35 R18',
      );
      expect(CarTyres.sizeFor(Job.frontTyres, const [], const []), isNull);
      expect(CarTyres.sizeFor(Job.oilFilter, [front], const []), isNull);
    });

    test('none fitted: the last added; none at all: nothing', () {
      expect(CarTyres.of([rear, front], const []), (
        front: '255/35 R18 94Y',
        rear: null,
      ));
      expect(CarTyres.of(const [], const []), (front: null, rear: null));
      expect(CarTyres.of([part(Job.oilFilter, reference: 'X')], const []), (
        front: null,
        rear: null,
      ));
    });
  });

  group('Spec 0024: parts fitted', () {
    final mann = part(
      Job.oilFilter,
      id: 'a',
      brand: 'Mann-Filter',
      reference: 'W 712/75',
    );
    final bosch = part(
      Job.oilFilter,
      id: 'b',
      brand: 'Bosch',
      reference: 'F 026',
    );
    final purflux = part(
      Job.oilFilter,
      id: 'c',
      brand: 'Purflux',
      reference: 'LS 973',
    );
    final pads = part(
      Job.frontPads,
      id: 'd',
      brand: 'Bosch',
      reference: '0 986',
    );
    final air = part(Job.airFilter, id: 'e', brand: 'Mahle', reference: 'LX 1');

    test('AC2, R2: the job\'s references, the last fitted on top', () {
      final entries = [
        entry('old', CalendarDate(2025, 2, 3), ['c']),
        entry('new', CalendarDate(2026, 2, 3), ['a', 'd']),
      ];
      expect(
        PartsFitted.forJob(Job.oilFilter, [
          bosch,
          purflux,
          mann,
          pads,
        ], entries).map((p) => p.id),
        ['a', 'b', 'c'],
      );
      expect(
        PartsFitted.forJob(Job.oilFilter, [
          bosch,
          purflux,
          mann,
        ], const []).map((p) => p.id),
        ['b', 'a', 'c'],
      );
    });

    test('spec 0027, R6: the last fitted of the job, or none', () {
      final entries = [
        entry('old', CalendarDate(2025, 2, 3), ['c']),
        entry('new', CalendarDate(2026, 2, 3), ['a', 'd']),
      ];
      expect(
        PartsFitted.lastFitted(Job.oilFilter, [
          bosch,
          purflux,
          mann,
        ], entries)?.id,
        'a',
      );
      expect(PartsFitted.lastFitted(Job.airFilter, [air], entries), isNull);
      expect(PartsFitted.lastFitted(Job.oilFilter, [bosch], entries), isNull);
    });

    test('spec 0027, R5: one reference at most per job', () {
      // Purflux checked, Bosch tapped: Bosch alone.
      expect(PartsFitted.tap(['c'], 'b'), ['b']);
      // The only one checked, tapped again: none.
      expect(PartsFitted.tap(['c'], 'c'), isEmpty);
      // Nothing checked: the one tapped.
      expect(PartsFitted.tap(const [], 'a'), ['a']);
      // Two checked, saved with v0.7.0: the one tapped stays alone.
      expect(PartsFitted.tap(['a', 'c'], 'c'), ['c']);
      expect(PartsFitted.tap(['a', 'c'], 'b'), ['b']);
    });

    test('AC1, R1, R5: one reference, two maintenances, newest first', () {
      final entries = [
        entry('old', CalendarDate(2025, 2, 3), ['a']),
        entry('new', CalendarDate(2026, 2, 3), ['a', 'd']),
        entry('none', CalendarDate(2026, 3, 3), const []),
      ];
      expect(PartsFitted.entriesOf(mann, entries).map((e) => e.id), [
        'new',
        'old',
      ]);
    });

    test('the same reference twice in one maintenance: one link', () {
      final one = entry(
        'x',
        CalendarDate(2026, 1, 1),
        const [],
      ).withParts(['a', 'a', 'b']);
      expect(one.partIds, ['a', 'b']);
    });
  });

  group('Spec 0025, R1: the brands of a part with makers', () {
    test('AC2: a tyre lists no Total and no Bosch', () {
      final groups = PartBrands.groups(job: Job.frontTyres, parts: const []);
      expect(groups.forPart, containsAll(['Michelin', 'Bridgestone']));
      expect(groups.forPart, isNot(contains('Bosch')));
      expect(groups.forPart, isNot(contains('TotalEnergies')));
      expect(groups.others, isEmpty);
    });

    test('Already used: only brands used for this kind of part', () {
      final groups = PartBrands.groups(
        job: Job.rearTyres,
        parts: [
          part(Job.frontTyres, id: '1', brand: 'Linglong'),
          part(Job.frontTyres, id: '2', brand: 'Michelin'),
          part(Job.oilFilter, id: '3', brand: 'Bendix'),
          PartReference(
            id: '4',
            vehicleId: 'clio',
            type: PartType.fromKey('tyres'),
            brand: 'Semperit',
          ),
        ],
      );
      expect(groups.usedBefore, ['Linglong', 'Semperit']);
    });

    test('a job with no makers keeps the list of spec 0010', () {
      final groups = PartBrands.groups(
        job: Job.handbrakeCable,
        parts: [part(Job.oilFilter, brand: 'Bendix')],
      );
      expect(groups.forPart, isEmpty);
      expect(groups.usedBefore, ['Bendix']);
      expect(groups.others, hasLength(PartBrands.all.length));
    });
  });
}
