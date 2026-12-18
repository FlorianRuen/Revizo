import 'package:revizo_core/revizo_core.dart';
import 'package:test/test.dart';

void main() {
  group('French plates (ADR 0008)', () {
    String? french(String input) =>
        Plate.parse(input, PlateFormat.french).plate?.value;
    PlateError? error(String input) =>
        Plate.parse(input, PlateFormat.french).error;

    test('are normalised to AA-123-AA however they are typed', () {
      expect(french('ab-123-cd'), 'AB-123-CD');
      expect(french('AB123CD'), 'AB-123-CD');
      expect(french(' ab 123 cd '), 'AB-123-CD');
      expect(french('AB.123.CD'), 'AB-123-CD');
    });

    test('refuse other shapes', () {
      expect(error(''), PlateError.empty);
      expect(error('AB-12-CD'), PlateError.frenchShape);
      expect(error('123 ABC 45'), PlateError.frenchShape);
      expect(error('A1-123-CD'), PlateError.frenchShape);
    });

    test('refuse combinations never issued', () {
      expect(error('AI-123-CD'), PlateError.frenchNotIssued);
      expect(error('AB-123-CO'), PlateError.frenchNotIssued);
      expect(error('UB-123-CD'), PlateError.frenchNotIssued);
      expect(error('SS-123-CD'), PlateError.frenchNotIssued);
      expect(error('AB-123-SS'), PlateError.frenchNotIssued);
      expect(error('WW-123-CD'), PlateError.frenchNotIssued);
      expect(error('AB-000-CD'), PlateError.frenchNotIssued);
      expect(french('AB-123-WW'), 'AB-123-WW');
    });
  });

  group('Other plates', () {
    test('are upper-cased with spaces collapsed', () {
      final plate = Plate.parse(' b  mw 1234 ', PlateFormat.other).plate!;
      expect(plate.value, 'B MW 1234');
      expect(
        Plate.parse('123 abc 45', PlateFormat.other).plate!.value,
        '123 ABC 45',
      );
    });

    test('refuse odd characters and long input', () {
      expect(
        Plate.parse('AB_12', PlateFormat.other).error,
        PlateError.otherShape,
      );
      expect(
        Plate.parse('A' * 16, PlateFormat.other).error,
        PlateError.otherShape,
      );
      expect(Plate.parse('   ', PlateFormat.other).error, PlateError.empty);
    });
  });

  test('two plates are the same without spaces or dashes', () {
    final a = Plate.parse('AB-123-CD', PlateFormat.french).plate!;
    final b = Plate.parse('AB 123 CD', PlateFormat.other).plate!;
    expect(a, b);
  });

  test('guessFormat reads French plates as French', () {
    expect(Plate.guessFormat('ab123cd'), PlateFormat.french);
    expect(Plate.guessFormat('123 ABC 45'), PlateFormat.other);
    // The French shape with a typo stays French, to be explained.
    expect(Plate.guessFormat('AB-000-CD'), PlateFormat.french);
    expect(Plate.guessFormat('AB-123-OU'), PlateFormat.french);
  });

  test('formats round-trip by key', () {
    for (final format in PlateFormat.values) {
      expect(PlateFormat.fromKey(format.key), format);
    }
    expect(PlateFormat.fromKey('mars'), PlateFormat.other);
  });
}
