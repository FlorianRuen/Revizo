import 'package:revizo_core/revizo_core.dart';
import 'package:test/test.dart';

void main() {
  group('VIN', () {
    test('is optional', () => expect(Vin.isValidOrEmpty('  '), isTrue));
    test('has 17 characters without I, O, Q', () {
      expect(Vin.isValidOrEmpty('vf1rjb00x12345678'), isTrue);
      expect(Vin.normalize('vf1 rjb00x12345678'), 'VF1RJB00X12345678');
      expect(Vin.isValidOrEmpty('VF1RJB00X1234567'), isFalse);
      expect(Vin.isValidOrEmpty('VF1RJB00I12345678'), isFalse);
      expect(Vin.isValidOrEmpty('VF1RJB00O12345678'), isFalse);
      expect(Vin.isValidOrEmpty('VF1RJB00Q12345678'), isFalse);
    });
  });

  group('Mileage (ADR 0002)', () {
    test('reads thousands separators', () {
      expect(Mileage.tryParse('84200'), 84200);
      expect(Mileage.tryParse('84 200'), 84200);
      expect(Mileage.tryParse('84\u202F200'), 84200);
      expect(Mileage.tryParse('84.200'), 84200);
      expect(Mileage.tryParse('1,084,200'), 1084200);
      expect(Mileage.tryParse('0'), 0);
    });

    test('refuses decimals, text, negatives and huge values', () {
      expect(Mileage.tryParse(''), isNull);
      expect(Mileage.tryParse('84.2'), isNull);
      expect(Mileage.tryParse('84,20'), isNull);
      expect(Mileage.tryParse('-5'), isNull);
      expect(Mileage.tryParse('abc'), isNull);
      expect(Mileage.tryParse('2000001'), isNull);
      expect(Mileage.tryParse('2000000'), 2000000);
    });

    test('a higher reading raises the car, a lower one does not', () {
      expect(Mileage.raised(80000, 84200), 84200);
      expect(Mileage.raised(84200, 80000), 84200);
    });
  });
}
