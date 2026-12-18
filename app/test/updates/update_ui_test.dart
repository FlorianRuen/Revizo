import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo/src/updates/automatic_checks.dart';
import 'package:revizo/src/updates/update_tile.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes.dart';

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    // Automatic checks on: the startup check runs.
    SharedPreferences.setMockInitialValues({
      AutomaticUpdateChecksController.key: true,
    });
    prefs = await SharedPreferences.getInstance();
  });

  Future<void> pump(
    WidgetTester tester, {
    required http.Client client,
    bool enabled = true,
    String locale = 'en',
    VoidCallback? onUpdate,
  }) => pumpUpdaterApp(
    tester,
    prefs: prefs,
    client: client,
    enabled: enabled,
    locale: locale,
    onUpdate: onUpdate,
  );

  testWidgets('offers a new version at startup, and in Settings', (
    tester,
  ) async {
    var opened = 0;
    await pump(
      tester,
      client: fakeGithub(releaseJson('0.3.0')),
      onUpdate: () => opened++,
    );
    expect(find.text('Revizo 0.3.0 is available.'), findsOneWidget);
    expect(find.widgetWithText(SnackBarAction, 'Update'), findsOneWidget);

    expect(find.text('Version 0.3.0 is available'), findsOneWidget);
    expect(find.text('What’s new'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Update'), findsOneWidget);

    // Update in the prompt starts the download and opens Settings.
    await tester.tap(find.widgetWithText(SnackBarAction, 'Update'));
    await tester.pumpAndSettle();
    expect(opened, 1);

    // The prompt goes away on its own.
    await waitForPromptToGo(tester);
    expect(find.text('Revizo 0.3.0 is available.'), findsNothing);
  });

  group('What’s new', () {
    const notes =
        'Revizo 0.4.0: part references\n\n'
        '- Save a part’s reference: each car keeps **what you fitted**.\n'
        '- Fix: the mileage is rounded again.\n\n'
        'Your log does not change.\n\n'
        '---\n\n'
        'Revizo 0.4.0 : références de pièces\n\n'
        '- Enregistrez la référence d’une pièce : chaque voiture garde '
        '**ce que vous avez monté**.\n'
        '- Correction : le kilométrage est de nouveau arrondi.\n\n'
        'Votre carnet ne change pas.\n\n'
        '---\n\n'
        '## Screens\n\n'
        '<img src="https://example.com/home.png" width="270" alt="home">';

    Finder rich(String text) => find.text(text, findRichText: true);

    Future<void> openWhatsNew(WidgetTester tester, String label) async {
      // The startup prompt would cover the button: let it go away first.
      await waitForPromptToGo(tester);
      await tester.tap(find.widgetWithText(TextButton, label));
      await tester.pumpAndSettle();
    }

    void expectNoMarkdown(WidgetTester tester) {
      final texts = tester
          .widgetList<RichText>(
            find.descendant(
              of: find.byType(AlertDialog),
              matching: find.byType(RichText),
            ),
          )
          .map((t) => t.text.toPlainText())
          .join('\n');
      for (final symbol in ['#', '**', '- ', '---', '<img']) {
        expect(texts, isNot(contains(symbol)), reason: symbol);
      }
    }

    testWidgets('shows the English part, formatted', (tester) async {
      await pump(
        tester,
        client: fakeGithub(releaseJson('0.4.0', notes: notes)),
      );
      // The tile previews the headline.
      expect(find.text('Revizo 0.4.0: part references'), findsOne);

      await openWhatsNew(tester, 'What’s new');
      final dialog = find.byType(AlertDialog);
      expect(
        find.descendant(
          of: dialog,
          matching: rich('Revizo 0.4.0: part references'),
        ),
        findsOne,
      );
      expect(
        find.descendant(
          of: dialog,
          matching: rich(
            'Save a part’s reference: each car keeps what you fitted.',
          ),
        ),
        findsOne,
      );
      expect(
        find.descendant(
          of: dialog,
          matching: rich('Your log does not change.'),
        ),
        findsOne,
      );
      expect(find.textContaining('pièces', findRichText: true), findsNothing);
      // One version after the installed one: no version heading.
      expect(find.text('Version 0.4.0'), findsNothing);
      expectNoMarkdown(tester);
    });

    testWidgets('shows only the French part in French', (tester) async {
      await pump(
        tester,
        client: fakeGithub(releaseJson('0.4.0', notes: notes)),
        locale: 'fr',
      );
      expect(find.text('Revizo 0.4.0 : références de pièces'), findsOne);
      await openWhatsNew(tester, 'Nouveautés');
      expect(
        rich('Correction : le kilométrage est de nouveau arrondi.'),
        findsOne,
      );
      expect(
        find.textContaining('part references', findRichText: true),
        findsNothing,
      );
      expectNoMarkdown(tester);
    });

    testWidgets('lists every skipped version, newest first', (tester) async {
      await pump(
        tester,
        client: fakeGithub(
          releaseJson('0.4.0', notes: notes),
          older: [
            releaseJson('0.3.0'),
            releaseJson('0.2.0', notes: 'Installed: never shown'),
            releaseJson('0.1.0'),
          ],
        ),
      );
      await openWhatsNew(tester, 'What’s new');
      final newest = tester.getTopLeft(find.text('Version 0.4.0'));
      final older = tester.getTopLeft(find.text('Version 0.3.0'));
      expect(newest.dy, lessThan(older.dy));
      expect(rich('Revizo 0.3.0: faster'), findsOne);
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Version 0.2.0'),
        ),
        findsNothing,
      );
      expect(
        find.textContaining('never shown', findRichText: true),
        findsNothing,
      );
    });

    testWidgets('says when a version has no notes', (tester) async {
      await pump(tester, client: fakeGithub(releaseJson('0.4.0', notes: '')));
      await openWhatsNew(tester, 'What’s new');
      expect(find.text('No release notes for this version.'), findsOne);
    });
  });

  testWidgets('says when up to date, without a prompt', (tester) async {
    await pump(tester, client: fakeGithub(releaseJson('0.2.0')));
    expect(find.byType(SnackBar), findsNothing);
    expect(find.text('Revizo is up to date'), findsOneWidget);
  });

  testWidgets('shows a readable error and retries', (tester) async {
    var online = false;
    await pump(
      tester,
      client: MockClient(
        (request) => online
            ? Future.value(
                http.Response.bytes(
                  utf8.encode(jsonEncode([releaseJson('0.2.0')])),
                  200,
                ),
              )
            : Future.error(http.ClientException('Failed host lookup')),
      ),
    );
    expect(find.byType(SnackBar), findsNothing);
    expect(find.text('Could not check for updates'), findsOneWidget);
    expect(find.textContaining('Check your internet connection'), findsOne);

    online = true;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Revizo is up to date'), findsOneWidget);
  });

  testWidgets('is hidden in builds without the updater', (tester) async {
    final requests = <Uri>[];
    await pump(
      tester,
      client: fakeGithub(releaseJson('0.3.0'), requests: requests),
      enabled: false,
    );
    expect(find.byType(UpdateTile, skipOffstage: false), findsOneWidget);
    expect(find.text('Updates'), findsNothing);
    expect(find.text('Check automatically'), findsNothing);
    expect(requests, isEmpty);
  });
}
