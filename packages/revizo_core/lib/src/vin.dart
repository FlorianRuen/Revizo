/// Vehicle identification numbers (ADR 0008).
abstract final class Vin {
  static final _shape = RegExp(r'^[A-HJ-NPR-Z0-9]{17}$');

  /// [input] upper-cased, without spaces. Empty when nothing was typed.
  static String normalize(String input) =>
      input.toUpperCase().replaceAll(RegExp(r'\s'), '');

  /// Whether [input] is empty (the VIN is optional) or a VIN: 17 letters
  /// and digits, without I, O and Q.
  static bool isValidOrEmpty(String input) {
    final vin = normalize(input);
    return vin.isEmpty || _shape.hasMatch(vin);
  }
}
