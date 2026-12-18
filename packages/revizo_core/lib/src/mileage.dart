/// Mileage, in whole kilometres (ADR 0002).
abstract final class Mileage {
  /// The highest mileage Revizo accepts.
  static const max = 2000000;

  /// Reads a typed mileage: `84200`, `84 200`, `84.200`, `84,200`.
  /// Returns `null` for anything else, decimals included (`84.2`), and
  /// for values above [max].
  static int? tryParse(String input) {
    final text = input.trim().replaceAll(RegExp(r"[\s\u00A0\u202F']"), '');
    if (text.isEmpty) return null;
    if (!RegExp(r'^\d{1,3}([.,]\d{3})*$|^\d+$').hasMatch(text)) return null;
    final value = int.tryParse(text.replaceAll(RegExp('[.,]'), ''));
    if (value == null || value > max) return null;
    return value;
  }

  /// The car's mileage after a maintenance at [reading] km: raised when
  /// the reading is higher, never lowered (ADR 0003).
  static int raised(int current, int reading) =>
      reading > current ? reading : current;
}
