import 'package:revizo_tool/car_engines.dart';
import 'package:test/test.dart';

// Spec 0015: the engine list built from ADEME's open data.
void main() {
  AdemeLine line(
    String description, {
    String make = 'RENAULT',
    String model = 'CLIO',
    String fuel = 'GO',
    String kilowatts = '',
    String cc = '',
  }) => (
    make: make,
    model: model,
    description: description,
    fuel: fuel,
    kilowatts: kilowatts,
    cubicCentimetres: cc,
  );

  test('a description becomes displacement, engine codes and power', () {
    expect(engineOf(line('GOLF 1.6 TDI (105ch) BVM5'))!.name, '1.6 TDI 105 ch');
    expect(
      engineOf(line('CLIO Energy dCi (90ch) eco² 90g'))!.name,
      'dCi 90 ch',
    );
    expect(
      engineOf(line('208 5P. 1.6 e_Hdi FAP BVM5 BLUE LION', kilowatts: '68'))!
          .name,
      '1.6 e-HDi 92 ch',
    );
    expect(
      engineOf(line('Nouvelle CLIO Graphite EnergyTCe (90ch)', fuel: 'ES')),
      (name: 'TCe 90 ch', fuel: 'petrol'),
    );
    expect(engineOf(line('FIESTA 1600 TDCi (95ch)'))!.name, '1.6 TDCi 95 ch');
  });

  test('Car Labelling: the displacement comes from its own column', () {
    expect(engineOf(line('CLIO (101ch)', fuel: 'GAZOLE', cc: '1461')), (
      name: '1.5 101 ch',
      fuel: 'diesel',
    ));
    expect(
      engineOf(line('CLIO (94ch+24Kw)', fuel: 'ESS+ELEC HNR', cc: '1598')),
      (name: '1.6 Hybrid 94 ch', fuel: 'hybrid'),
    );
    expect(engineOf(line('MEGANE (55Kw)', fuel: 'ELECTRIC', cc: '0')), (
      name: '75 ch',
      fuel: 'electric',
    ));
  });

  test('a gas version says so in its name', () {
    expect(
      engineOf(line('CLIO 1.2 16V (75ch)', fuel: 'ES/GP'))!.name,
      '1.2 16V GPL 75 ch',
    );
    expect(
      engineOf(line('PANDA 1.4 (77ch)', fuel: 'ES/GN'))!.name,
      '1.4 GNV 77 ch',
    );
  });

  test('fuel codes map to Revizo\'s fuels; unknown ones are left out', () {
    expect(fuelKey('ES'), 'petrol');
    expect(fuelKey('GO'), 'diesel');
    expect(fuelKey('EH'), 'hybrid');
    expect(fuelKey('EE'), 'plugin_hybrid');
    expect(fuelKey('EL'), 'electric');
    expect(fuelKey('GP/ES'), 'lpg');
    expect(fuelKey('XX'), isNull);
    expect(engineOf(line('CLIO dCi (90ch)', fuel: 'XX')), isNull);
  });

  test('lines with quotes are split on ; outside quotes only', () {
    expect(splitLine('RENAULT;"KANGOO (130ch)";"A;B"'), [
      'RENAULT',
      'KANGOO (130ch)',
      'A;B',
    ]);
  });

  final clioIII = (
    make: 'Renault',
    family: 'Clio',
    name: 'Clio III',
    from: 2005,
    to: 2014,
  );
  final clioIV = (
    make: 'Renault',
    family: 'Clio',
    name: 'Clio IV',
    from: 2012,
    to: 2020,
  );

  test('R8: a line goes to the generations sold that year', () {
    final engines = buildEngines(
      {
        2012: [line('CLIO dCi (75ch)')],
        2015: [line('CLIO dCi (90ch)')],
      },
      [clioIII, clioIV],
    );
    expect(engines['Renault']!['Clio III'], [
      (name: 'dCi 75 ch', fuel: 'diesel'),
    ]);
    expect(engines['Renault']!['Clio IV'], [
      (name: 'dCi 75 ch', fuel: 'diesel'),
      (name: 'dCi 90 ch', fuel: 'diesel'),
    ]);
  });

  test('R8: "Nouvelle" or a numeral picks one of two generations', () {
    expect(pickGeneration([clioIII, clioIV], 'Nouvelle CLIO TCe (90ch)'), [
      clioIV,
    ]);
    expect(pickGeneration([clioIII, clioIV], 'CLIO III 1.2 16V (75ch)'), [
      clioIII,
    ]);
    expect(pickGeneration([clioIII, clioIV], 'CLIO dCi (90ch)'), [
      clioIII,
      clioIV,
    ]);
  });

  test('a name with two fuels keeps the one most lines give', () {
    final engines = buildEngines(
      {
        2015: [
          line(
            'C4 PICASSO BlueHDi (120ch)',
            make: 'CITROEN',
            model: 'C4 PICASSO',
          ),
          line(
            'C4 PICASSO BlueHDi (120ch) EAT6',
            make: 'CITROEN',
            model: 'C4 PICASSO',
          ),
          line(
            'C4 PICASSO BlueHDi (120ch)',
            make: 'CITROEN',
            model: 'C4 PICASSO',
            fuel: 'ES',
          ),
        ],
      },
      [
        (
          make: 'Citroën',
          family: 'C4 Picasso',
          name: 'C4 Picasso II',
          from: 2013,
          to: 2018,
        ),
      ],
    );
    expect(engines['Citroën']!['C4 Picasso II'], [
      (name: 'BlueHDi 120 ch', fuel: 'diesel'),
    ]);
  });

  test('the list is sorted by fuel, then name with numbers in order', () {
    final sorted = [
      (name: 'dCi 90 ch', fuel: 'diesel'),
      (name: '1.2 120 ch', fuel: 'petrol'),
      (name: '1.2 75 ch', fuel: 'petrol'),
    ]..sort(compareEngines);
    expect(
      [for (final e in sorted) e.name],
      ['1.2 75 ch', '1.2 120 ch', 'dCi 90 ch'],
    );
  });
}
