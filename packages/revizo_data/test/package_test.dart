import 'package:revizo_data/revizo_data.dart';
import 'package:test/test.dart';

void main() {
  test('the package loads', () {
    expect(CalendarDate(2026, 12, 17).toString(), '2026-12-17');
  });
}
