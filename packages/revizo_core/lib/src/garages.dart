import 'entities.dart';
import 'history.dart';
import 'search.dart';

/// A garage name offered under the garage field (spec 0011).
typedef GarageSuggestion = ({String name, bool usedBefore});

/// The garage names suggested when a garage did a maintenance (spec 0011).
abstract final class GarageSuggestions {
  /// National chains of car maintenance in France, alphabetical. Checked
  /// against the networks listed by idgarages.com (2026-12-18).
  static const chains = [
    'AD',
    'Bosch Car Service',
    'Carglass',
    'Carter-Cash',
    'Euromaster',
    'Eurorepar',
    'Feu Vert',
    'First Stop',
    'Midas',
    'Motrio',
    'Norauto',
    'Point S',
    'Profil Plus',
    'Roady',
    'Speedy',
    'Top Garage',
    'Vulco',
  ];

  /// At most this many garages used before (R2).
  static const maxUsed = 5;

  /// The garages of [entries], most recently used first, each once
  /// whatever its case or accents, with its most recent spelling (R2, R4).
  static List<String> usedBefore(Iterable<MaintenanceEntry> entries) {
    final seen = <String>{};
    return [
      for (final entry in History.timeline(entries))
        if (entry.garageName.trim().isNotEmpty &&
            seen.add(NameSearch.fold(entry.garageName.trim())))
          entry.garageName.trim(),
    ];
  }

  /// The suggestions for [query]: the garages used before that match, at
  /// most [maxUsed], then the chains that match and are not among them
  /// (R2).
  static List<GarageSuggestion> forQuery(
    Iterable<MaintenanceEntry> entries,
    String query,
  ) {
    final used = usedBefore(entries)
        .where((name) => NameSearch.matches(name, query))
        .take(maxUsed)
        .toList();
    final usedKeys = {for (final name in used) NameSearch.fold(name)};
    return [
      for (final name in used) (name: name, usedBefore: true),
      for (final chain in chains)
        if (NameSearch.matches(chain, query) &&
            !usedKeys.contains(NameSearch.fold(chain)))
          (name: chain, usedBefore: false),
    ];
  }

  /// A name typed with Other (#47), written as a garage used before or a
  /// chain when it reads as one ("norauto" is stored "Norauto"), else
  /// trimmed.
  static String normalize(Iterable<MaintenanceEntry> entries, String typed) {
    final name = typed.trim();
    final key = NameSearch.key(name);
    for (final known in [...usedBefore(entries), ...chains]) {
      if (NameSearch.key(known) == key) return known;
    }
    return name;
  }
}
