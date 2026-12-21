import 'catalogue.dart';
import 'entities.dart';
import 'history.dart';
import 'search.dart';

/// The kinds of part that have their own fields (spec 0025, R2). Every
/// other part is a brand and a reference (spec 0007).
enum PartKind {
  tyre,
  engineOil,
  bulb,
  wiperBlade,
  battery,
  other;

  /// The kind of a part of [job]; [other] for no job.
  static PartKind of(Job? job) => switch (job) {
    Job.frontTyres || Job.rearTyres => tyre,
    Job.engineOil => engineOil,
    Job.frontWiperBlades || Job.rearWiperBlade => wiperBlade,
    Job.batteryReplaced => battery,
    final job? when job.operation == Operation.lights => bulb,
    _ => other,
  };

  /// Whether the editor shows **Reference** for this kind (R2): every kind
  /// but tyres.
  bool get hasReference => this != tyre;

  /// Whether the editor requires **Reference** (R2): the kinds without
  /// their own fields only.
  bool get requiresReference => this == other;
}

/// A tyre size (spec 0025, R3): width / ratio R diameter.
abstract final class TyreSize {
  static final _pattern = RegExp(
    r'^(\d{3})\s*[/\s]?\s*(\d{2})\s*[Rr]?\s*(\d{2})$',
  );

  /// [typed] in its one stored form, "205/55 R16", or `null` when it is
  /// not a size: width 125 to 355, ratio 25 to 85 in steps of 5, diameter
  /// 12 to 24. `205/55R16`, `205 55 16` and `205/55 r16` all read
  /// "205/55 R16".
  static String? normalize(String typed) {
    final match = _pattern.firstMatch(typed.trim());
    if (match == null) return null;
    final width = int.parse(match[1]!);
    final ratio = int.parse(match[2]!);
    final diameter = int.parse(match[3]!);
    if (width < 125 || width > 355) return null;
    if (ratio < 25 || ratio > 85 || ratio % 5 != 0) return null;
    if (diameter < 12 || diameter > 24) return null;
    return '$width/$ratio R$diameter';
  }
}

/// A tyre's load and speed index (spec 0025, R3): 2 or 3 digits, then a
/// speed letter.
abstract final class LoadSpeedIndex {
  static final _pattern = RegExp(
    r'^(\d{2,3})\s*(ZR|[JKLMNPQRSTHVWYZ])$',
    caseSensitive: false,
  );

  /// [typed] upper case, without spaces ("91v" reads "91V"), or `null`
  /// when it is not an index.
  static String? normalize(String typed) {
    final match = _pattern.firstMatch(typed.trim());
    if (match == null) return null;
    return '${match[1]}${match[2]!.toUpperCase()}';
  }
}

/// The values offered in lists, with **Other** to type one (spec 0025,
/// R3).
abstract final class PartValues {
  static const viscosities = [
    '0W-16',
    '0W-20',
    '0W-30',
    '0W-40',
    '5W-20',
    '5W-30',
    '5W-40',
    '10W-40',
    '15W-40',
  ];

  static const bulbTypes = [
    'H1',
    'H3',
    'H4',
    'H7',
    'H8',
    'H11',
    'H15',
    'HB3',
    'HB4',
    'D1S',
    'D2S',
    'D3S',
    'D4S',
    'W5W',
    'W16W',
    'W21W',
    'P21W',
    'P21/5W',
    'PY21W',
    'R5W',
    'C5W',
    'LED',
  ];

  /// Wiper blade lengths, in whole millimetres.
  static const lengthMin = 250;
  static const lengthMax = 1000;

  /// Battery capacity, in Ah.
  static const capacityMin = 20;
  static const capacityMax = 250;

  /// Cold cranking current, in A.
  static const coldCrankingMin = 100;
  static const coldCrankingMax = 1500;

  /// [typed] as the value of [values] it reads as, case and spaces
  /// ignored ("5w-30" reads "5W-30", "h7" reads "H7"), else as typed,
  /// trimmed: a value typed with **Other**
  /// (spec 0025, R3; spec 0027, R9).
  static String listedOr(String typed, List<String> values) {
    String key(String text) => text.replaceAll(' ', '').toUpperCase();
    final wanted = key(typed);
    return values.where((value) => key(value) == wanted).firstOrNull ??
        typed.trim();
  }

  /// [typed] as a whole number between [min] and [max], or `null`.
  static int? whole(String typed, int min, int max) {
    final value = int.tryParse(typed.trim().replaceAll(RegExp(r'[\s.,]'), ''));
    if (value == null || value < min || value > max) return null;
    return value;
  }
}

/// How a part reads, and what Buy searches for (spec 0025, R4, R5).
abstract final class PartText {
  /// Whether [part] has any field of its kind filled: when not, it reads
  /// as before (R7).
  static bool hasDetails(PartReference part) =>
      switch (PartKind.of(part.type.job)) {
        PartKind.tyre =>
          part.tyreSize.isNotEmpty ||
              part.loadSpeed.isNotEmpty ||
              part.model.trim().isNotEmpty ||
              part.season != null,
        PartKind.engineOil =>
          part.product.trim().isNotEmpty || part.viscosity.trim().isNotEmpty,
        PartKind.bulb => part.bulbType.trim().isNotEmpty,
        PartKind.wiperBlade => part.length != null || part.secondLength != null,
        PartKind.battery => part.capacity != null || part.coldCranking != null,
        PartKind.other => false,
      };

  /// How [part] reads (R4), with [season] naming a season:
  /// - tyre: "Michelin CrossClimate 2 · 205/55 R16 91V · All season";
  /// - oil: "Total Quartz Ineo ECS · 5W-30";
  /// - bulb: "Philips H7";
  /// - wiper blades: "Bosch · 600 + 400 mm";
  /// - battery: "Varta · 70 Ah, 640 A";
  /// the empty parts left out. Any other part, or one without the fields
  /// of its kind, reads as before: "Purflux · LS 973" (R7).
  static String describe(
    PartReference part, {
    required String Function(TyreSeason season) season,
  }) {
    String words(List<String> parts) =>
        parts.map((p) => p.trim()).where((p) => p.isNotEmpty).join(' ');
    String dots(List<String> parts) =>
        parts.map((p) => p.trim()).where((p) => p.isNotEmpty).join(' · ');
    final brand = part.brand.trim();
    if (!hasDetails(part)) return dots([brand, part.reference]);
    return switch (PartKind.of(part.type.job)) {
      PartKind.tyre => dots([
        words([brand, part.model]),
        words([part.tyreSize, part.loadSpeed]),
        if (part.season case final value?) season(value),
      ]),
      PartKind.engineOil => dots([
        words([brand, part.product]),
        part.viscosity,
      ]),
      PartKind.bulb => words([brand, part.bulbType]),
      PartKind.wiperBlade => dots([
        brand,
        if (part.length != null || part.secondLength != null)
          '${[?part.length, ?part.secondLength].join(' + ')} mm',
      ]),
      PartKind.battery => dots([
        brand,
        [
          if (part.capacity case final ah?) '$ah Ah',
          if (part.coldCranking case final a?) '$a A',
        ].join(', '),
      ]),
      PartKind.other => dots([brand, part.reference]),
    };
  }

  /// What **Buy on…** searches for, and **Copy the reference** copies
  /// (R5): the brand, then the model or product, then the size, the
  /// viscosity, the bulb type or the reference:
  /// "Michelin CrossClimate 2 205/55 R16 91V", "Total Quartz Ineo ECS
  /// 5W-30", "Philips H7". Any other part searches for its reference, as
  /// before (spec 0007, R5).
  static String search(PartReference part) {
    String words(List<String> parts) => parts
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .join(' ')
        .replaceAll(RegExp(r'\s+'), ' ');
    final kind = PartKind.of(part.type.job);
    // Spec 0025, R5, decision of 2026-12-21: a kind without its own
    // fields (filters, pads…) searches brand + reference: "Purflux LS 973".
    if (kind == PartKind.other) return words([part.brand, part.reference]);
    // R7: a reference added before searches as before.
    if (!hasDetails(part)) return words([part.reference]);
    return switch (kind) {
      PartKind.tyre => words([
        part.brand,
        part.model,
        part.tyreSize,
        part.loadSpeed,
      ]),
      PartKind.engineOil => words([
        part.brand,
        part.product,
        if (part.viscosity.trim().isNotEmpty)
          part.viscosity
        else
          part.reference,
      ]),
      PartKind.bulb => words([
        part.brand,
        if (part.bulbType.trim().isNotEmpty) part.bulbType else part.reference,
      ]),
      PartKind.wiperBlade ||
      PartKind.battery ||
      PartKind.other => words([part.brand, part.reference]),
    };
  }

  /// A part's place in an alphabetical list: as it reads, season by key.
  static int compare(PartReference a, PartReference b) {
    String text(PartReference part) =>
        describe(part, season: (season) => season.key);
    final order = NameSearch.compare(text(a), text(b));
    return order != 0 ? order : a.id.compareTo(b.id);
  }
}

/// Which maintenances a part was fitted during, and the order of the
/// picker (spec 0024). Computed, never stored.
abstract final class PartsFitted {
  /// The maintenances [part] was fitted during, newest first (R5).
  static List<MaintenanceEntry> entriesOf(
    PartReference part,
    Iterable<MaintenanceEntry> entries,
  ) => History.timeline(
    entries.where((entry) => entry.partIds.contains(part.id)),
  );

  /// The references of the car offered first under [job] (R2): those of
  /// its type, the last fitted first, then the others alphabetically.
  /// [parts] and [entries] are the car's.
  static List<PartReference> forJob(
    Job job,
    Iterable<PartReference> parts,
    Iterable<MaintenanceEntry> entries,
  ) {
    final own = [
      for (final part in parts)
        if (part.type.job == job) part,
    ]..sort(PartText.compare);
    final ids = {for (final part in own) part.id};
    for (final entry in History.timeline(entries)) {
      for (final id in entry.partIds) {
        if (!ids.contains(id)) continue;
        final last = own.firstWhere((part) => part.id == id);
        return [last, ...own.where((part) => part.id != id)];
      }
    }
    return own;
  }

  /// The reference of [job]'s type fitted during the newest of
  /// [entries], or `null` when none was (spec 0027, R6). [parts] and
  /// [entries] are the car's.
  static PartReference? lastFitted(
    Job job,
    Iterable<PartReference> parts,
    Iterable<MaintenanceEntry> entries,
  ) {
    final own = {
      for (final part in parts)
        if (part.type.job == job) part.id: part,
    };
    for (final entry in History.timeline(entries)) {
      for (final id in entry.partIds) {
        if (own[id] case final part?) return part;
      }
    }
    return null;
  }

  /// The references checked under one job after a tap on [id] (spec 0027,
  /// R5): one at most. Tapping one not checked keeps it alone; tapping
  /// the only one checked leaves none; tapping one of several checked
  /// (a maintenance saved before) keeps it alone.
  static List<String> tap(List<String> checked, String id) {
    if (checked.length == 1 && checked.single == id) return const [];
    return [id];
  }
}

/// The car's tyres, shown in its details (spec 0025, R6).
typedef CarTyresText = ({String? front, String? rear});

abstract final class CarTyres {
  /// The size and index of the tyre references last fitted on the front
  /// and the rear; without a tyre fitted, the last tyre reference added
  /// (as [front], [rear] `null`); without any, both `null`. Ids are
  /// ordered by creation (ADR 0003). [parts] and [entries] are the car's.
  static CarTyresText of(
    Iterable<PartReference> parts,
    Iterable<MaintenanceEntry> entries,
  ) {
    String text(PartReference part) =>
        [part.tyreSize, part.loadSpeed].where((t) => t.isNotEmpty).join(' ');
    final axles = _axles(parts, entries);
    return (
      front: axles.front == null ? null : text(axles.front!),
      rear: axles.rear == null ? null : text(axles.rear!),
    );
  }

  /// The size of the car's tyres on the axle of [job] (Front tyres or
  /// Rear tyres), as [of] reads it, or `null`: what a new tyre reference
  /// starts with (spec 0027, R11).
  static String? sizeFor(
    Job job,
    Iterable<PartReference> parts,
    Iterable<MaintenanceEntry> entries,
  ) {
    final axles = _axles(parts, entries);
    return switch (job) {
      Job.frontTyres => axles.front?.tyreSize,
      Job.rearTyres => axles.rear?.tyreSize,
      _ => null,
    };
  }

  static ({PartReference? front, PartReference? rear}) _axles(
    Iterable<PartReference> parts,
    Iterable<MaintenanceEntry> entries,
  ) {
    final tyres = {
      for (final part in parts)
        if (PartKind.of(part.type.job) == PartKind.tyre &&
            part.tyreSize.isNotEmpty)
          part.id: part,
    };
    if (tyres.isEmpty) return (front: null, rear: null);
    PartReference? lastFitted(Job job) {
      for (final entry in History.timeline(entries)) {
        for (final id in entry.partIds) {
          if (tyres[id] case final part? when part.type.job == job) {
            return part;
          }
        }
      }
      return null;
    }

    final front = lastFitted(Job.frontTyres);
    final rear = lastFitted(Job.rearTyres);
    if (front == null && rear == null) {
      final last = tyres.values.reduce(
        (a, b) => a.id.compareTo(b.id) >= 0 ? a : b,
      );
      return (front: last, rear: null);
    }
    return (front: front, rear: rear);
  }
}
