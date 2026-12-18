/// How a number plate is checked and written (ADR 0008).
enum PlateFormat {
  /// French SIV plates since 2009: `AA-123-AA`.
  french('fr'),

  /// Any other plate: foreign, or French before 2009.
  other('other');

  const PlateFormat(this.key);

  /// Stable name, stored in the database and in backups.
  final String key;

  static PlateFormat fromKey(String key) => values.firstWhere(
    (format) => format.key == key,
    orElse: () => PlateFormat.other,
  );
}

/// Why a typed plate was refused.
enum PlateError {
  /// Nothing typed.
  empty,

  /// Not two letters, three digits, two letters.
  frenchShape,

  /// I, O or U, `SS` or `WW` pairs, or `000`: never issued.
  frenchNotIssued,

  /// More than 15 characters, or characters other than letters, digits,
  /// spaces and dashes.
  otherShape,
}

/// A number plate, normalised (ADR 0008).
final class Plate {
  const Plate._(this.value, this.format);

  /// The plate as stored and shown: `AB-123-CD` for a French plate.
  final String value;
  final PlateFormat format;

  static final _frenchShape = RegExp(r'^([A-Z]{2})(\d{3})([A-Z]{2})$');
  static final _otherShape = RegExp(r'^[A-Z0-9][A-Z0-9 -]{0,14}$');
  static final _spaces = RegExp(r'\s+');

  /// Reads [input] in [format]. Returns the plate, or the reason it was
  /// refused.
  static ({Plate? plate, PlateError? error}) parse(
    String input,
    PlateFormat format,
  ) {
    final upper = input.trim().toUpperCase();
    if (upper.isEmpty) return (plate: null, error: PlateError.empty);
    switch (format) {
      case PlateFormat.french:
        final compact = upper.replaceAll(RegExp(r'[\s\-.]'), '');
        final match = _frenchShape.firstMatch(compact);
        if (match == null) {
          return (plate: null, error: PlateError.frenchShape);
        }
        final first = match[1]!;
        final digits = match[2]!;
        final last = match[3]!;
        final letters = '$first$last';
        if (RegExp('[IOU]').hasMatch(letters) ||
            first == 'SS' ||
            last == 'SS' ||
            first == 'WW' ||
            digits == '000') {
          return (plate: null, error: PlateError.frenchNotIssued);
        }
        return (plate: Plate._('$first-$digits-$last', format), error: null);
      case PlateFormat.other:
        final collapsed = upper.replaceAll(_spaces, ' ');
        if (!_otherShape.hasMatch(collapsed)) {
          return (plate: null, error: PlateError.otherShape);
        }
        return (plate: Plate._(collapsed, format), error: null);
    }
  }

  /// The plate of a stored value, trusted as already normalised.
  factory Plate.stored(String value, PlateFormat format) =>
      Plate._(value, format);

  /// The format a typed plate most likely has: French when it has the
  /// French shape, even with letters never issued (a typo the French check
  /// then explains), other otherwise.
  static PlateFormat guessFormat(String input) =>
      switch (parse(input, PlateFormat.french).error) {
        null || PlateError.frenchNotIssued => PlateFormat.french,
        _ => PlateFormat.other,
      };

  /// The key two plates are compared by: no spaces or dashes.
  String get comparable => value.replaceAll(RegExp(r'[\s-]'), '');

  @override
  bool operator ==(Object other) =>
      other is Plate && other.comparable == comparable;

  @override
  int get hashCode => comparable.hashCode;

  @override
  String toString() => value;
}
