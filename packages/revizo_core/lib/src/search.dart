/// Matching what a person types against names from a list: case,
/// accents, spaces and dashes do not count (specs 0009 to 0011).
abstract final class NameSearch {
  /// [name] lower-cased, without accents: "Citroën" reads "citroen".
  static String fold(String name) {
    final buffer = StringBuffer();
    for (final rune in name.toLowerCase().runes) {
      final char = String.fromCharCode(rune);
      buffer.write(_plain[char] ?? char);
    }
    return buffer.toString();
  }

  /// [fold], then without spaces, dashes and dots: "Mann-Filter",
  /// "mann filter" and "MANNFILTER" all read "mannfilter".
  static String key(String name) =>
      fold(name).replaceAll(RegExp(r'[\s\-‐‑–—._/]'), '');

  /// Whether [name] contains [query], as [key] reads them. An empty
  /// query matches everything.
  static bool matches(String name, String query) =>
      key(name).contains(key(query));

  static const _plain = {
    'à': 'a', 'á': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a', 'å': 'a', //
    'ç': 'c', 'è': 'e', 'é': 'e', 'ê': 'e', 'ë': 'e', //
    'ì': 'i', 'í': 'i', 'î': 'i', 'ï': 'i', 'ñ': 'n', //
    'ò': 'o', 'ó': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o', 'ø': 'o', //
    'ù': 'u', 'ú': 'u', 'û': 'u', 'ü': 'u', 'ý': 'y', 'ÿ': 'y', //
    'œ': 'oe', 'æ': 'ae', 'š': 's', 'ž': 'z', 'č': 'c', 'ř': 'r', //
    '’': "'",
  };
}
