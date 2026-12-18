// Builds packages/revizo_core/lib/src/car_engines.dart, the engines of
// each generation, from ADEME's open data (spec 0015). Run by a
// maintainer, from the root of the repository, with files downloaded by
// hand (the app makes no network call for this):
//
//   dart run tool/bin/car_engines.dart \
//     --file 2012=<BASE CL MAJ JUIN 2012.csv> \
//     --file 2013=<cl_JUIN_2013-complet3.csv> \
//     --file 2014=<mars-2014-complete.csv> \
//     --file 2015=<fic_etiq_edition_40-mars-2015.csv> \
//     --file 2026=<ademe-car-labelling.csv>
//
// The yearly files (2012 to 2015) are in Latin-1, Car Labelling in UTF-8.
// Then run `dart format packages/revizo_core` and commit the file.
// Where to download them: spec 0015, "The engines".
import 'dart:convert';
import 'dart:io';

import 'package:revizo_core/revizo_core.dart';
import 'package:revizo_tool/car_engines.dart';

void main(List<String> arguments) {
  final files = <int, String>{};
  var out = 'packages/revizo_core/lib/src/car_engines.dart';
  for (var i = 0; i + 1 < arguments.length; i += 2) {
    switch (arguments[i]) {
      case '--file':
        final value = arguments[i + 1];
        final equals = value.indexOf('=');
        files[int.parse(value.substring(0, equals))] = value.substring(
          equals + 1,
        );
      case '--out':
        out = arguments[i + 1];
    }
  }
  if (files.isEmpty || arguments.length.isOdd) {
    stderr.writeln(
      'Usage: car_engines.dart --file YEAR=<csv> [--file …] [--out <dart>]',
    );
    exit(64);
  }

  final linesByYear = <int, List<AdemeLine>>{};
  for (final MapEntry(key: year, value: path) in files.entries) {
    final bytes = File(path).readAsBytesSync();
    final text = _decode(bytes);
    linesByYear[year] = readLines(text);
    stderr.writeln('$year: ${linesByYear[year]!.length} lines, $path');
  }

  final generations = [
    for (final MapEntry(key: make, value: families) in carGenerations.entries)
      for (final MapEntry(key: family, value: list) in families.entries)
        for (final g in list)
          (make: make, family: family, name: g.name, from: g.from, to: g.to),
  ];
  final engines = buildEngines(linesByYear, generations);
  final sources = [
    for (final MapEntry(key: year, value: path) in files.entries)
      '$year: ${path.split('/').last}',
  ];
  File(out).writeAsStringSync(dartSource(engines, sources: sources));
  final count = engines.values.expand((g) => g.values).expand((e) => e).length;
  final covered = engines.values.expand((g) => g.keys).length;
  stderr.writeln('$count engines for $covered generations, written to $out');
}

/// UTF-8 when it decodes as such, else Latin-1 (the yearly files).
String _decode(List<int> bytes) {
  try {
    return utf8.decode(bytes);
  } on FormatException {
    return latin1.decode(bytes);
  }
}
