/// Builds the list of engines per generation from ADEME's open data
/// (spec 0015). Pure functions: the files are read by
/// `bin/car_engines.dart`.
library;

/// One line of an ADEME file, reduced to what the list needs.
typedef AdemeLine = ({
  String make,
  String model,
  String description,
  String fuel,
  String kilowatts,
  String cubicCentimetres,
});

/// An engine as it goes in the list: "1.5 dCi 90 ch", and Revizo's fuel
/// key.
typedef Engine = ({String name, String fuel});

/// Splits one line of a `;` file, with `"` quotes.
List<String> splitLine(String line) {
  final fields = <String>[];
  final field = StringBuffer();
  var quoted = false;
  for (var i = 0; i < line.length; i++) {
    final char = line[i];
    if (char == '"') {
      if (quoted && i + 1 < line.length && line[i + 1] == '"') {
        field.write('"');
        i++;
      } else {
        quoted = !quoted;
      }
    } else if (char == ';' && !quoted) {
      fields.add(field.toString());
      field.clear();
    } else {
      field.write(char);
    }
  }
  fields.add(field.toString());
  return fields;
}

/// Reads the lines of an ADEME file, whichever of its headers it uses
/// (2012 to 2015 files, and Car Labelling).
List<AdemeLine> readLines(String text) {
  final rows = text
      .replaceFirst('\uFEFF', '')
      .split(RegExp(r'\r?\n'))
      .where((line) => line.trim().isNotEmpty)
      .map(splitLine)
      .toList();
  if (rows.isEmpty) return const [];
  final header = [for (final name in rows.first) name.trim().toLowerCase()];
  int column(List<String> names) {
    for (final name in names) {
      final index = header.indexOf(name);
      if (index >= 0) return index;
    }
    throw FormatException('No column ${names.join(' or ')} in $header');
  }

  final make = column(['lib_mrq', 'lib_mrq_doss', 'marque']);
  final model = column(['lib_mod_doss', 'modèle dossier', 'modèle']);
  final description = column([
    'dscom',
    'désignation commerciale',
    'description commerciale',
  ]);
  final fuel = column(['typ_cbr', 'cod_cbr', 'energ', 'carburant', 'energie']);
  final kilowatts = column([
    'puiss_max',
    'puissance maximale (kw)',
    'puissance maximale',
  ]);
  final cc = header.indexOf('cylindrée');
  String at(List<String> row, int index) =>
      index >= 0 && index < row.length ? row[index].trim() : '';
  return [
    for (final row in rows.skip(1))
      (
        make: at(row, make),
        model: at(row, model),
        description: at(row, description),
        fuel: at(row, fuel),
        kilowatts: at(row, kilowatts),
        cubicCentimetres: at(row, cc),
      ),
  ];
}

/// Revizo's fuel key for an ADEME code, or `null` to leave the line out.
String? fuelKey(String code) => switch (code.trim().toUpperCase()) {
  'ES' || 'ESSENCE' => 'petrol',
  'GO' || 'GAZOLE' => 'diesel',
  'EH' || 'GH' || 'ESS+ELEC HNR' || 'GAZ+ELEC HNR' => 'hybrid',
  'EE' || 'ELEC+ESSENC HR' || 'ELEC+GAZOLE HR' => 'plugin_hybrid',
  'EL' || 'ELECTRIC' => 'electric',
  'ES/GP' || 'GP/ES' || 'ESS+G.P.L.' => 'lpg',
  'FE' || 'GN' || 'ES/GN' || 'GN/ES' || 'SUPERETHANOL' => 'other',
  _ => null,
};

/// Engine codes kept in a name, as makers write them. Anything else in
/// a description (body, trim, gearbox, "Nouvelle") is left out.
const engineCodes = <String, String>{
  '16v': '16V',
  'blue hdi': 'BlueHDi',
  'bluehdi': 'BlueHDi',
  'cdti': 'CDTI',
  'd-4d': 'D-4D',
  'dci': 'dCi',
  'e-hdi': 'e-HDi',
  'e_hdi': 'e-HDi',
  'e-vti': 'e-VTi',
  'ecoboost': 'EcoBoost',
  'energydci': 'dCi',
  'energytce': 'TCe',
  'gpl': 'GPL',
  'gnv': 'GNV',
  'e85': 'E85',
  'hdi': 'HDi',
  'hybrid': 'Hybrid',
  'multijet': 'MultiJet',
  'puretech': 'PureTech',
  'sce': 'SCe',
  'tce': 'TCe',
  'tdci': 'TDCi',
  'tdi': 'TDI',
  'thp': 'THP',
  'tsi': 'TSI',
  'turbo': 'Turbo',
  'twinair': 'TwinAir',
  'twinport': 'Twinport',
  'vti': 'VTi',
  'vvt-i': 'VVT-i',
};

/// The engine of [line]: displacement, engine codes, power. "CLIO
/// Energy dCi (90ch) eco² 90g" with nothing else gives "dCi 90 ch";
/// "GOLF 1.6 TDI (105ch) BVM5" gives "1.6 TDI 105 ch". `null` when the
/// line gives neither a known fuel nor a power.
Engine? engineOf(AdemeLine line) {
  final fuel = fuelKey(line.fuel);
  if (fuel == null) return null;
  final description = line.description;
  final beforePower = description.split('(').first;

  // Displacement: "1.5" or "1,5" in the text, or Ford's "1600", or the
  // cubic centimetres of Car Labelling.
  String? displacement;
  final litres = RegExp(r'(?<![\d.,])(\d)[.,](\d{1,2})(?![\d.,])')
      .firstMatch(beforePower);
  if (litres != null) {
    displacement = '${litres.group(1)}.${litres.group(2)}';
  } else {
    final cc =
        RegExp(r'\b(\d{4})\b').firstMatch(beforePower)?.group(1) ??
        line.cubicCentimetres;
    final value = int.tryParse(cc);
    if (value != null && value >= 600 && value <= 6500) {
      displacement = _litres(value);
    }
  }

  final codes = <String>[];
  final words = beforePower
      .toLowerCase()
      .replaceAll('blue hdi', 'bluehdi')
      .split(RegExp(r'[\s/]+'));
  for (final word in words) {
    final code = engineCodes[word.replaceAll(RegExp(r'^[.(]+|[.,)]+$'), '')];
    if (code != null && !codes.contains(code)) codes.add(code);
  }

  final power = _horsepower(description, line.kilowatts);
  if (power == null) return null;
  // The same engine may run on petrol and on gas: the name says which, so
  // that each name is unique within a generation.
  final tag = switch (line.fuel.trim().toUpperCase()) {
    'ES/GP' || 'GP/ES' || 'ESS+G.P.L.' => 'GPL',
    'GN' || 'ES/GN' || 'GN/ES' => 'GNV',
    'FE' || 'SUPERETHANOL' => 'E85',
    _ when fuel == 'hybrid' => 'Hybrid',
    _ when fuel == 'plugin_hybrid' => 'Plug-in Hybrid',
    _ => null,
  };
  if (tag != null && !codes.contains(tag)) codes.add(tag);
  final name = [?displacement, ...codes, '$power ch'].join(' ');
  return (name: name, fuel: fuel);
}

/// "1.0" for 999 cc, "1.25" for 1242, "1.6" for 1598.
String _litres(int cc) {
  final tenths = (cc / 100).round() / 10;
  // Ford's 1.25 and the like.
  if ((cc / 1000 - 1.25).abs() < 0.01) return '1.25';
  return tenths.toStringAsFixed(1);
}

/// The power in ch: "(90ch)", "(90 ch)", "(94ch+24Kw)", or the kW column.
int? _horsepower(String description, String kilowatts) {
  final ch = RegExp(
    r'\((\d+)\s*ch',
    caseSensitive: false,
  ).firstMatch(description)?.group(1);
  if (ch != null) return int.parse(ch);
  final kw = double.tryParse(kilowatts.replaceAll(',', '.'));
  if (kw != null && kw > 0) return (kw * 1.35962).round();
  final kwInText = RegExp(
    r'\((\d+)\s*kw',
    caseSensitive: false,
  ).firstMatch(description)?.group(1);
  if (kwInText != null) return (int.parse(kwInText) * 1.35962).round();
  return null;
}

/// Makes and models compared without case, accents or dashes:
/// "CITROEN" is Citroën, "C4 PICASSO" is "C4 Picasso".
String normalize(String name) {
  const from = 'ÀÂÄÉÈÊËÎÏÔÖÙÛÜÇŠàâäéèêëîïôöùûüçš';
  const to = 'AAAEEEEIIOOUUUCSaaaeeeeiioouuucs';
  final buffer = StringBuffer();
  for (final char in name.split('')) {
    final index = from.indexOf(char);
    buffer.write(index >= 0 ? to[index] : char);
  }
  return buffer
      .toString()
      .toUpperCase()
      .replaceAll(RegExp(r'[-\s]+'), ' ')
      .trim();
}

/// A generation as the script sees it.
typedef Generation = ({
  String make,
  String family,
  String name,
  int from,
  int? to,
});

/// The engines of each generation (make, then generation name), from
/// the files of each year: a line of the file of year Y goes to every
/// generation of its family sold in Y (spec 0015, R8). A family also
/// matches "GRAND" followed by it (Grand Scénic, Grand C4 Picasso).
Map<String, Map<String, List<Engine>>> buildEngines(
  Map<int, List<AdemeLine>> linesByYear,
  List<Generation> generations,
) {
  // How many lines give each engine: a name with two fuels keeps the
  // fuel most lines give (a few lines carry a wrong fuel code).
  final result = <String, Map<String, Map<Engine, int>>>{};
  for (final MapEntry(key: year, value: lines) in linesByYear.entries) {
    for (final line in lines) {
      final make = normalize(line.make);
      final model = normalize(line.model).replaceFirst(RegExp('^GRAND '), '');
      final candidates = [
        for (final g in generations)
          if (normalize(g.make) == make &&
              normalize(g.family) == model &&
              year >= g.from &&
              year <= (g.to ?? 9999))
            g,
      ];
      if (candidates.isEmpty) continue;
      final engine = engineOf(line);
      if (engine == null) continue;
      for (final g in pickGeneration(candidates, line.description)) {
        final counts = (result.putIfAbsent(g.make, () => {})[g.name] ??= {});
        counts[engine] = (counts[engine] ?? 0) + 1;
      }
    }
  }
  return {
    for (final MapEntry(key: make, value: byGeneration) in result.entries)
      make: {
        for (final MapEntry(key: name, value: counts) in byGeneration.entries)
          name: _oneFuelPerName(counts)..sort(compareEngines),
      },
  };
}

List<Engine> _oneFuelPerName(Map<Engine, int> counts) {
  final best = <String, MapEntry<Engine, int>>{};
  for (final entry in counts.entries) {
    final kept = best[entry.key.name];
    if (kept == null || entry.value > kept.value) {
      best[entry.key.name] = entry;
    }
  }
  return [for (final entry in best.values) entry.key];
}

/// When two generations were sold the same year (Clio III and IV in
/// 2012), the description may say which: "Nouvelle CLIO" or "NEW" is the
/// newer one, "CLIO III" the one with that numeral. Otherwise the line
/// goes to both (spec 0015, R8).
List<Generation> pickGeneration(
  List<Generation> candidates,
  String description,
) {
  if (candidates.length < 2) return candidates;
  final words = normalize(description).split(RegExp(r'[\s.]+'));
  for (final g in candidates) {
    final numeral = g.name.split(' ').last;
    if (numeral.length >= 2 &&
        RegExp(r'^[IVX]+$').hasMatch(numeral) &&
        words.contains(numeral)) {
      return [g];
    }
  }
  if (words.any(['NOUVEAU', 'NOUVELLE', 'NEW'].contains)) {
    return [candidates.reduce((a, b) => a.from >= b.from ? a : b)];
  }
  return candidates;
}

/// By fuel (petrol, diesel, then the others), then by name, with numbers
/// in order: "1.2 75 ch" before "1.2 120 ch".
int compareEngines(Engine a, Engine b) {
  const order = [
    'petrol',
    'diesel',
    'hybrid',
    'plugin_hybrid',
    'electric',
    'lpg',
    'other',
  ];
  final byFuel = order.indexOf(a.fuel).compareTo(order.indexOf(b.fuel));
  if (byFuel != 0) return byFuel;
  return _naturalKey(a.name).compareTo(_naturalKey(b.name));
}

String _naturalKey(String name) => name.replaceAllMapped(
  RegExp(r'\d+'),
  (match) => match.group(0)!.padLeft(5, '0'),
);

/// The Dart source of `car_engines.dart`.
String dartSource(
  Map<String, Map<String, List<Engine>>> engines, {
  required List<String> sources,
}) {
  const fuels = {
    'petrol': 'Fuel.petrol',
    'diesel': 'Fuel.diesel',
    'hybrid': 'Fuel.hybrid',
    'plugin_hybrid': 'Fuel.pluginHybrid',
    'electric': 'Fuel.electric',
    'lpg': 'Fuel.lpg',
    'other': 'Fuel.other',
  };
  String quote(String text) =>
      "'${text.replaceAll(r'\', r'\\').replaceAll("'", r"\'")}'";
  final out = StringBuffer()
    ..writeln('// GENERATED by tool/bin/car_engines.dart from ADEME open data')
    ..writeln('// (Licence Ouverte, Etalab). Do not edit: run the script again')
    ..writeln('// (spec 0015). Sources:');
  for (final source in sources) {
    out.writeln('// - $source');
  }
  out
    ..writeln()
    ..writeln("import 'car_makes.dart';")
    ..writeln("import 'fuel.dart';")
    ..writeln()
    ..writeln('/// The engines of each generation, by make (spec 0015).')
    ..writeln('const carEngines = <String, Map<String, List<CarEngine>>>{');
  for (final make in engines.keys.toList()..sort()) {
    out.writeln('  ${quote(make)}: {');
    final byGeneration = engines[make]!;
    for (final name in byGeneration.keys.toList()..sort()) {
      out.writeln('    ${quote(name)}: [');
      for (final engine in byGeneration[name]!) {
        out.writeln(
          '      CarEngine(${quote(engine.name)}, ${fuels[engine.fuel]}),',
        );
      }
      out.writeln('    ],');
    }
    out.writeln('  },');
  }
  out.writeln('};');
  return out.toString();
}
