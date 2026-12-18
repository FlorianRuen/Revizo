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

  /// Orders names as people read them: case and accents ignored, and
  /// numbers by their value, so "106" comes before "1007".
  static int compare(String a, String b) {
    final left = _chunks(fold(a));
    final right = _chunks(fold(b));
    for (var i = 0; i < left.length && i < right.length; i++) {
      final x = left[i];
      final y = right[i];
      final xNumber = int.tryParse(x);
      final yNumber = int.tryParse(y);
      final order = xNumber != null && yNumber != null
          ? xNumber.compareTo(yNumber)
          : x.compareTo(y);
      if (order != 0) return order;
    }
    final byLength = left.length.compareTo(right.length);
    return byLength != 0 ? byLength : a.compareTo(b);
  }

  static List<String> _chunks(String text) => [
    for (final match in RegExp(r'\d+|\D+').allMatches(text)) match[0]!,
  ];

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
