import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revizo/src/app.dart';
import 'package:revizo/src/data/providers.dart';
import 'package:revizo/src/settings/app_settings.dart';
import 'package:revizo_data/revizo_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('the app starts', (tester) async {
    SharedPreferences.setMockInitialValues({});
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final db = RevizoDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(
            await SharedPreferences.getInstance(),
          ),
          databaseProvider.overrideWithValue(db),
        ],
        child: const RevizoApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('maintenance log'), findsOneWidget);
  });
}
