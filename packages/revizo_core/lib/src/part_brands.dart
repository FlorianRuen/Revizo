import 'catalogue.dart';
import 'entities.dart';
import 'search.dart';

/// A maker of parts, with the part types it makes (spec 0010).
final class PartBrand {
  const PartBrand(this.name, [this.types = const {}]);

  final String name;

  /// The types it is listed first for, from the catalogue of spec 0010;
  /// empty for a general maker. [PartBrands.groups] reads a job as the old
  /// type that covered it.
  final Set<CatalogueItem> types;
}

/// The groups of the brand list for one part (spec 0010, R2).
typedef PartBrandGroups = ({
  List<String> forPart,
  List<String> usedBefore,
  List<String> others,
});

/// The best-known part brands (spec 0010).
abstract final class PartBrands {
  static const _filters = {
    CatalogueItem.oilFilter,
    CatalogueItem.airFilter,
    CatalogueItem.cabinFilter,
    CatalogueItem.fuelFilter,
  };
  static const _brakes = {CatalogueItem.brakePads, CatalogueItem.brakeDiscs};
  static const _fluids = {CatalogueItem.oilChange, CatalogueItem.coolant};

  /// Each brand once, with every type it makes. Written from the spec's
  /// table, then checked against the makers' sites and Oscaro's listings
  /// (2026-12-18, see the pull request of spec 0010).
  static const List<PartBrand> all = [
    PartBrand('Aisin', {CatalogueItem.clutch}),
    PartBrand('ATE', _brakes),
    PartBrand('Banner', {CatalogueItem.battery}),
    PartBrand('Beru', {CatalogueItem.sparkPlugs}),
    PartBrand('BFGoodrich', {CatalogueItem.tyres}),
    PartBrand('Bilstein', {CatalogueItem.shockAbsorbers}),
    PartBrand('Bosch', {
      ..._filters,
      ..._brakes,
      CatalogueItem.battery,
      CatalogueItem.sparkPlugs,
      CatalogueItem.wipers,
      CatalogueItem.bulbs,
    }),
    PartBrand('Blue Print'),
    PartBrand('Brembo', _brakes),
    PartBrand('Bridgestone', {CatalogueItem.tyres}),
    PartBrand('Castrol', _fluids),
    PartBrand('Champion', {
      ..._filters,
      ..._brakes,
      CatalogueItem.sparkPlugs,
      CatalogueItem.wipers,
    }),
    PartBrand('Continental', {CatalogueItem.tyres, CatalogueItem.timingBelt}),
    PartBrand('Dayco', {CatalogueItem.timingBelt}),
    PartBrand('Delphi', _brakes),
    PartBrand('Denso', {
      CatalogueItem.sparkPlugs,
      CatalogueItem.airConditioning,
    }),
    PartBrand('Dunlop', {CatalogueItem.tyres}),
    PartBrand('Elf', _fluids),
    PartBrand('Exedy', {CatalogueItem.clutch}),
    PartBrand('Exide', {CatalogueItem.battery}),
    PartBrand('Falken', {CatalogueItem.tyres}),
    PartBrand('Febi Bilstein'),
    PartBrand('Ferodo', _brakes),
    PartBrand('Firestone', {CatalogueItem.tyres}),
    PartBrand('Filtron', _filters),
    PartBrand('Fram', _filters),
    PartBrand('Fulmen', {CatalogueItem.battery}),
    PartBrand('Gates', {CatalogueItem.timingBelt}),
    PartBrand('Goodyear', {CatalogueItem.tyres}),
    PartBrand('Hankook', {CatalogueItem.tyres}),
    PartBrand('Hella', {CatalogueItem.bulbs}),
    PartBrand('Hengst', _filters),
    PartBrand('Hutchinson', {CatalogueItem.timingBelt}),
    PartBrand('INA', {CatalogueItem.timingBelt}),
    PartBrand('Jurid', _brakes),
    PartBrand('Kleber', {CatalogueItem.tyres}),
    PartBrand('Knecht', _filters),
    PartBrand('Koni', {CatalogueItem.shockAbsorbers}),
    PartBrand('Kumho', {CatalogueItem.tyres}),
    PartBrand('KYB', {CatalogueItem.shockAbsorbers}),
    PartBrand('Liqui Moly', _fluids),
    PartBrand('LuK', {CatalogueItem.clutch}),
    PartBrand('Magneti Marelli'),
    PartBrand('Mahle', {..._filters, CatalogueItem.airConditioning}),
    PartBrand('Mann-Filter', _filters),
    PartBrand('Mannol', _fluids),
    PartBrand('Mecafilter', _filters),
    PartBrand('Meyle'),
    PartBrand('Michelin', {CatalogueItem.tyres}),
    PartBrand('Mintex', _brakes),
    PartBrand('Mobil', _fluids),
    PartBrand('Monroe', {CatalogueItem.shockAbsorbers}),
    PartBrand('Motul', _fluids),
    PartBrand('Narva', {CatalogueItem.bulbs}),
    PartBrand('Nexen', {CatalogueItem.tyres}),
    PartBrand('NGK', {CatalogueItem.sparkPlugs}),
    PartBrand('Nissens', {CatalogueItem.airConditioning}),
    PartBrand('Nokian', {CatalogueItem.tyres}),
    PartBrand('Osram', {CatalogueItem.bulbs}),
    PartBrand('Philips', {CatalogueItem.bulbs}),
    PartBrand('Pirelli', {CatalogueItem.tyres}),
    PartBrand('Purflux', _filters),
    PartBrand('Record', {CatalogueItem.shockAbsorbers}),
    PartBrand('Sachs', {CatalogueItem.shockAbsorbers, CatalogueItem.clutch}),
    PartBrand('Shell', _fluids),
    PartBrand('SKF', {CatalogueItem.timingBelt}),
    PartBrand('Textar', _brakes),
    PartBrand('TotalEnergies', _fluids),
    PartBrand('Toyo', {CatalogueItem.tyres}),
    PartBrand('TRW', _brakes),
    PartBrand('UFI', _filters),
    PartBrand('Uniroyal', {CatalogueItem.tyres}),
    PartBrand('Valeo', {
      ..._filters,
      ..._brakes,
      CatalogueItem.airConditioning,
      CatalogueItem.wipers,
      CatalogueItem.clutch,
    }),
    PartBrand('Valvoline', _fluids),
    PartBrand('Varta', {CatalogueItem.battery}),
    PartBrand('Vredestein', {CatalogueItem.tyres}),
    PartBrand('Yokohama', {CatalogueItem.tyres}),
    PartBrand('Yuasa', {CatalogueItem.battery}),
    PartBrand('Zimmermann', _brakes),
  ];

  /// The listed name that [typed] reads as, case, accents, spaces and
  /// dashes ignored ("mann filter" reads "Mann-Filter"), or `null` (R4).
  static String? listed(String typed) {
    final key = NameSearch.key(typed);
    if (key.isEmpty) return null;
    for (final brand in all) {
      if (NameSearch.key(brand.name) == key) return brand.name;
    }
    return null;
  }

  /// What is stored for a brand typed with Other: the listed name when
  /// there is one, else the text trimmed (R3, R4).
  static String normalize(String typed) => listed(typed) ?? typed.trim();

  /// The brands of [parts] that are not in the list, each once, in
  /// reading order (R2, R7).
  static List<String> usedBefore(Iterable<PartReference> parts) {
    final seen = <String>{};
    return [
      for (final part in parts)
        if (part.brand.trim().isNotEmpty &&
            listed(part.brand) == null &&
            seen.add(NameSearch.fold(part.brand.trim())))
          part.brand.trim(),
    ]..sort(NameSearch.compare);
  }

  /// The type of spec 0010 that covered [job] (spec 0023, R10): the
  /// brands listed first for it are those of that type.
  static CatalogueItem? typeOf(Job job) => switch (job) {
    Job.oilFilter => CatalogueItem.oilFilter,
    Job.airFilter => CatalogueItem.airFilter,
    Job.cabinFilter => CatalogueItem.cabinFilter,
    Job.fuelFilter => CatalogueItem.fuelFilter,
    Job.engineOil => CatalogueItem.oilChange,
    Job.frontPads || Job.rearPads => CatalogueItem.brakePads,
    Job.frontDiscs || Job.rearDiscs => CatalogueItem.brakeDiscs,
    Job.frontTyres || Job.rearTyres => CatalogueItem.tyres,
    Job.frontShocks || Job.rearShocks => CatalogueItem.shockAbsorbers,
    Job.timingBelt => CatalogueItem.timingBelt,
    Job.batteryReplaced => CatalogueItem.battery,
    Job.sparkPlugs => CatalogueItem.sparkPlugs,
    Job.acCompressor => CatalogueItem.airConditioning,
    Job.coolant => CatalogueItem.coolant,
    Job.frontWiperBlades || Job.rearWiperBlade => CatalogueItem.wipers,
    Job.clutchKit => CatalogueItem.clutch,
    _ when job.operation == Operation.lights => CatalogueItem.bulbs,
    _ => null,
  };

  /// The groups of the list for a part of [job], filtered by [query]
  /// (spec 0010, R2). The brands for [job] are not repeated under the
  /// others.
  ///
  /// For a job with makers listed, the list holds only them, then the
  /// brands already used for this kind of part, and no other (spec 0025,
  /// R1): [PartBrandGroups.others] is empty.
  static PartBrandGroups groups({
    required Job? job,
    required Iterable<PartReference> parts,
    String query = '',
  }) {
    final type = job == null ? null : typeOf(job);
    bool matches(String name) => NameSearch.matches(name, query);
    final sorted = [...all]..sort((a, b) => NameSearch.compare(a.name, b.name));
    final makers = [
      for (final brand in sorted)
        if (type != null && brand.types.contains(type)) brand.name,
    ];
    if (makers.isNotEmpty) {
      final makerKeys = {for (final name in makers) NameSearch.key(name)};
      final seen = <String>{};
      final used = [
        for (final part in parts)
          if (_typeOfPart(part) == type &&
              part.brand.trim().isNotEmpty &&
              !makerKeys.contains(NameSearch.key(part.brand)) &&
              seen.add(NameSearch.key(part.brand)))
            part.brand.trim(),
      ]..sort(NameSearch.compare);
      return (
        forPart: makers.where(matches).toList(),
        usedBefore: used.where(matches).toList(),
        others: const [],
      );
    }
    return (
      forPart: const [],
      usedBefore: usedBefore(parts).where(matches).toList(),
      others: [
        for (final brand in sorted)
          if (matches(brand.name)) brand.name,
      ],
    );
  }

  /// The type of spec 0010 of [part]: its job's, or its old type.
  static CatalogueItem? _typeOfPart(PartReference part) => switch (part.type) {
    PartType(job: final job?) => typeOf(job),
    PartType(legacy: final legacy) => legacy,
  };
}
