// #142: the cars stay out of the phone's Google backup, and a direct transfer
// to a new phone keeps them. What Android reads, in its own files.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const mainDir = 'android/app/src/main';

/// The rules of [file], without its comments.
String rules(String file) =>
    File('$mainDir/res/$file')
        .readAsStringSync()
        .replaceAll(RegExp('<!--.*?-->', dotAll: true), '');

List<String> domains(String text, String tag) => [
  for (final match in RegExp(
    '<$tag domain="(\\w+)" path="\\."',
  ).allMatches(text))
    match.group(1)!,
];

void main() {
  test('the manifest names the rules', () {
    final manifest = File('$mainDir/AndroidManifest.xml').readAsStringSync();
    for (final attribute in [
      'android:allowBackup="true"',
      'android:dataExtractionRules="@xml/data_extraction_rules"',
      'android:fullBackupContent="@xml/backup_rules"',
    ]) {
      expect(manifest, contains(attribute));
    }
  });

  test('Android 12 and later: nothing in the cloud, all of a transfer', () {
    final text = rules('xml/data_extraction_rules.xml');
    expect(domains(text, 'exclude'), [
      'root',
      'file',
      'database',
      'sharedpref',
      'external',
      'device_root',
      'device_file',
      'device_database',
      'device_sharedpref',
    ]);
    expect(text, contains('<cloud-backup>'));
    expect(text, isNot(contains('<include')));
    // Without a section, Android transfers everything.
    expect(text, isNot(contains('device-transfer')));
  });

  test('Android 9 to 11: every rule asks for a direct transfer', () {
    final text = rules('xml-v28/backup_rules.xml');
    expect(domains(text, 'include'), [
      'root',
      'file',
      'database',
      'sharedpref',
    ]);
    expect(
      'requireFlags="deviceToDeviceTransfer"'.allMatches(text),
      hasLength(4),
    );
  });

  test('Android 8: nothing', () {
    final text = rules('xml/backup_rules.xml');
    expect(domains(text, 'exclude'), [
      'root',
      'file',
      'database',
      'sharedpref',
      'external',
    ]);
    expect(text, isNot(contains('<include')));
  });
}
