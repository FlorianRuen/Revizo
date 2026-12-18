// The update check is opt-in, off by default (ADR 0004, as Envelo's spec
// 0020). A fake GitHub records every request, so that "no network call" is
// checked as such.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo/src/updates/updates.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes.dart';

const _switch = 'Vérifier automatiquement';

void main() {
  late SharedPreferences prefs;
  late List<Uri> requests;
  late DateTime now;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    requests = [];
    now = DateTime(2026, 12, 18, 9);
  });

  /// Calls for the list of releases: one per check.
  int checks() => requests.where((u) => u.path.endsWith('/releases')).length;

  /// Starts (or restarts) the app, in French, installed version 0.1.0, the
  /// latest on GitHub.
  Future<void> start(WidgetTester tester, {bool enabled = true}) =>
      pumpUpdaterApp(
        tester,
        prefs: prefs,
        client: fakeGithub(releaseJson('0.1.0'), requests: requests),
        enabled: enabled,
        installed: '0.1.0',
        locale: 'fr',
        now: () => now,
      );

  bool switchValue(WidgetTester tester) => tester
      .widget<SwitchListTile>(find.widgetWithText(SwitchListTile, _switch))
      .value;

  AutomaticUpdateChecks automatic(WidgetTester tester) =>
      containerOf(tester).read(automaticUpdateChecksProvider);

  testWidgets('a new install never calls GitHub; Check works once and '
      'leaves the switch off', (tester) async {
    await start(tester);
    expect(requests, isEmpty);
    expect(automatic(tester).on, isFalse);
    expect(automatic(tester).answered, isFalse);

    expect(switchValue(tester), isFalse);
    expect(find.text('Une fois par jour, sur GitHub'), findsOneWidget);
    expect(
      find.text('Rechercher une nouvelle version sur GitHub'),
      findsOneWidget,
    );

    await tester.tap(find.widgetWithText(TextButton, 'Rechercher'));
    await tester.pumpAndSettle();
    expect(checks(), 1);
    expect(find.text('Revizo est à jour'), findsOneWidget);
    expect(switchValue(tester), isFalse);
    expect(prefs.containsKey(AutomaticUpdateChecksController.key), isFalse);

    // Still no automatic check the next day.
    now = now.add(const Duration(days: 1));
    await start(tester);
    expect(checks(), 1);
  });

  testWidgets('Turn on in the intro: no check now, one at the next launch, '
      'then at most one a day', (tester) async {
    await start(tester);
    await containerOf(tester)
        .read(automaticUpdateChecksProvider.notifier)
        .turnOn();
    await tester.pumpAndSettle();
    expect(prefs.getBool(AutomaticUpdateChecksController.key), isTrue);
    expect(switchValue(tester), isTrue);
    expect(requests, isEmpty);

    // The next launch, the same day: the first check.
    now = now.add(const Duration(hours: 2));
    await start(tester);
    expect(checks(), 1);

    // Later that day: no new check.
    now = now.add(const Duration(hours: 3));
    await start(tester);
    expect(checks(), 1);

    // The day after.
    now = now.add(const Duration(days: 1));
    await start(tester);
    expect(checks(), 2);
  });

  testWidgets('Not now in the intro: never a check', (tester) async {
    await start(tester);
    await containerOf(tester)
        .read(automaticUpdateChecksProvider.notifier)
        .notNow();
    expect(prefs.getBool(AutomaticUpdateChecksController.key), isFalse);

    now = now.add(const Duration(days: 1));
    await start(tester);
    expect(automatic(tester).answered, isTrue);
    expect(switchValue(tester), isFalse);
    expect(requests, isEmpty);
  });

  testWidgets('turning the switch on checks at once; off, no more checks', (
    tester,
  ) async {
    await prefs.setBool(AutomaticUpdateChecksController.key, false);
    await start(tester);
    expect(switchValue(tester), isFalse);
    expect(requests, isEmpty);

    await tester.tap(find.widgetWithText(SwitchListTile, _switch));
    await tester.pumpAndSettle();
    expect(switchValue(tester), isTrue);
    expect(checks(), 1);
    expect(find.text('Revizo est à jour'), findsOneWidget);
    expect(prefs.getBool(AutomaticUpdateChecksController.key), isTrue);

    await tester.tap(find.widgetWithText(SwitchListTile, _switch));
    await tester.pumpAndSettle();
    expect(switchValue(tester), isFalse);
    expect(prefs.getBool(AutomaticUpdateChecksController.key), isFalse);
    now = now.add(const Duration(days: 2));
    await start(tester);
    expect(checks(), 1);
  });

  testWidgets('Reset everything brings the question back', (tester) async {
    await prefs.setBool(AutomaticUpdateChecksController.key, true);
    await start(tester);
    expect(checks(), 1);

    await containerOf(tester)
        .read(automaticUpdateChecksProvider.notifier)
        .reset();
    await tester.pumpAndSettle();
    expect(automatic(tester).answered, isFalse);
    expect(switchValue(tester), isFalse);
    expect(prefs.getKeys(), isEmpty);

    now = now.add(const Duration(days: 1));
    await start(tester);
    expect(checks(), 1);
  });

  testWidgets('without the updater, nothing is shown nor called', (
    tester,
  ) async {
    await prefs.setBool(AutomaticUpdateChecksController.key, true);
    await start(tester, enabled: false);
    expect(find.text(_switch), findsNothing);
    expect(requests, isEmpty);
  });
}
