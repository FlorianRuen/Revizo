import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:revizo/l10n/app_localizations.dart';
import 'package:revizo/src/settings/app_settings.dart';
import 'package:revizo/src/theme/app_theme.dart';
import 'package:revizo/src/updates/update_controller.dart';
import 'package:revizo/src/updates/update_platform.dart';
import 'package:revizo/src/updates/update_prompt.dart';
import 'package:revizo/src/updates/update_service.dart';
import 'package:revizo/src/updates/update_tile.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Content of the fake APKs served by [fakeGithub].
final apkBytes = utf8.encode('not really an APK');
final apkSha256 = sha256.convert(apkBytes).toString();

const _downloads = 'https://github.com/FlorianRuen/Revizo/releases/download';

/// A release, as in the `releases` answer of the GitHub API.
Map<String, Object?> releaseJson(
  String version, {
  List<String> abis = const ['armeabi-v7a', 'arm64-v8a', 'x86_64', 'universal'],
  bool checksums = true,
  bool prerelease = false,
  String? notes,
}) => {
  'tag_name': 'v$version',
  'name': 'Revizo $version',
  'draft': false,
  'prerelease': prerelease,
  'body':
      notes ??
      'Revizo $version: faster\n\n- Faster\n\n---\n\n'
          'Revizo $version : plus rapide\n\n- Plus rapide',
  'assets': [
    for (final abi in abis)
      {
        'name': 'revizo-$version-$abi.apk',
        'size': apkBytes.length,
        'browser_download_url':
            '$_downloads/v$version/revizo-$version-$abi.apk',
      },
    if (checksums)
      {
        'name': 'SHA256SUMS',
        'size': 100,
        'browser_download_url': '$_downloads/v$version/SHA256SUMS',
      },
  ],
};

/// A fake GitHub serving [release] (and the [older] releases after it) and
/// its files; no release at all when [release] is `null`. APKs are served
/// as [apkBytes]; SHA256SUMS lists [sha] (default: the real digest) for each
/// APK of [release].
MockClient fakeGithub(
  Map<String, Object?>? release, {
  List<Map<String, Object?>> older = const [],
  String? sha,
  List<Uri>? requests,
}) => MockClient((request) async {
  requests?.add(request.url);
  final path = request.url.path;
  if (path.endsWith('/releases')) {
    return http.Response.bytes(
      utf8.encode(jsonEncode([?release, ...older])),
      200,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
  }
  if (path.endsWith('/SHA256SUMS')) {
    final assets = (release!['assets']! as List<Object?>)
        .cast<Map<String, Object?>>()
        .map((asset) => asset['name']! as String)
        .where((name) => name.endsWith('.apk'));
    return http.Response(
      [for (final name in assets) '${sha ?? apkSha256}  $name'].join('\n'),
      200,
    );
  }
  if (path.endsWith('.apk')) return http.Response.bytes(apkBytes, 200);
  return http.Response('', 404);
});

class FakeUpdatePlatform implements UpdatePlatform {
  /// Without [directory], downloads fail (for widget tests, which must not
  /// touch the file system).
  FakeUpdatePlatform({
    this.directory,
    this.abi = 'arm64-v8a',
    this.canInstall = true,
  });

  final Directory? directory;
  final String? abi;
  bool canInstall;
  final installed = <String>[];
  var openedSettings = 0;

  @override
  Future<String?> primaryAbi() async => abi;

  @override
  Future<Directory> updatesDirectory() async =>
      directory ?? (throw const FileSystemException('No directory in tests'));

  @override
  Future<bool> canInstallPackages() async => canInstall;

  @override
  Future<void> openInstallSettings() async => openedSettings++;

  @override
  Future<void> installApk(File apk) async => installed.add(apk.path);
}

/// A minimal app around the updater, as the real one will be: [UpdatePrompt]
/// in `MaterialApp.builder`, [UpdateTile] on the only screen.
///
/// Pumping it again with the same [prefs] is a restart: a new
/// [ProviderScope], so a new [UpdateController] and a new startup check.
Future<void> pumpUpdaterApp(
  WidgetTester tester, {
  required SharedPreferences prefs,
  required http.Client client,
  bool enabled = true,
  String installed = '0.2.0',
  String locale = 'en',
  DateTime Function()? now,
  VoidCallback? onUpdate,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        updaterEnabledProvider.overrideWithValue(enabled),
        currentVersionProvider.overrideWithValue(installed),
        updatePlatformProvider.overrideWithValue(FakeUpdatePlatform()),
        updateServiceProvider.overrideWithValue(UpdateService(client)),
        if (now != null) updateClockProvider.overrideWithValue(now),
      ],
      child: MaterialApp(
        locale: Locale(locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.light(),
        builder: (context, child) =>
            UpdatePrompt(onUpdate: onUpdate ?? () {}, child: child!),
        home: Scaffold(
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: const [UpdateTile()],
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// The container of the app pumped by [pumpUpdaterApp].
ProviderContainer containerOf(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(UpdateTile)));

/// Lets the startup snack bar go away (it stays 10 seconds).
Future<void> waitForPromptToGo(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 11));
  await tester.pumpAndSettle();
}
