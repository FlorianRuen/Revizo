import 'package:flutter_test/flutter_test.dart';
import 'package:revizo/src/app.dart';

void main() {
  testWidgets('the app starts', (tester) async {
    await tester.pumpWidget(const RevizoApp());
    await tester.pumpAndSettle();
    expect(find.textContaining('maintenance log'), findsOneWidget);
  });
}
