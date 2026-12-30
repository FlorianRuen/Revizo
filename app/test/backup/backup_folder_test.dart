import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revizo/src/backup/backup_folder.dart';

/// What `BackupFolderChannel.kt` receives and answers.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const folder = AndroidBackupFolder();
  final calls = <MethodCall>[];
  Object? answer;

  setUp(() {
    calls.clear();
    answer = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(AndroidBackupFolder.channel, (call) async {
          calls.add(call);
          return answer;
        });
  });

  test('choose reads the folder, its app and where it is', () async {
    answer = {
      'uri': 'content://drive/tree/1',
      'name': 'Revizo',
      'app': 'Drive',
      'onPhone': false,
    };
    final chosen = (await folder.choose())!;
    expect(chosen.uri, 'content://drive/tree/1');
    expect(chosen.name, 'Revizo');
    expect(chosen.app, 'Drive');
    expect(chosen.onPhone, isFalse);
  });

  test('choose cancelled is null', () async {
    expect(await folder.choose(), isNull);
  });

  test('create, write, read, list, delete and release', () async {
    answer = 'content://file';
    expect(await folder.create('content://f', 'a.json'), 'content://file');
    expect(calls.last.arguments, {'folder': 'content://f', 'name': 'a.json'});

    answer = null;
    await folder.write('content://file', Uint8List.fromList([1, 2]));
    expect(calls.last.method, 'write');
    expect(calls.last.arguments, {
      'file': 'content://file',
      'bytes': [1, 2],
    });

    answer = Uint8List.fromList([1, 2]);
    expect(await folder.read('content://file'), [1, 2]);

    answer = [
      {'uri': 'content://file', 'name': 'a.json'},
    ];
    expect(await folder.list('content://f'), [
      (uri: 'content://file', name: 'a.json'),
    ]);

    answer = null;
    await folder.delete('content://file');
    await folder.release('content://f');
    await folder.setPhoneCode('7f3a');
    expect(calls.map((call) => call.method), [
      'create',
      'write',
      'read',
      'list',
      'delete',
      'release',
      'setPhoneCode',
    ]);
  });

  test('no file created or read is a failure', () async {
    await expectLater(
      folder.create('content://f', 'a.json'),
      throwsA(isA<PlatformException>()),
    );
    await expectLater(
      folder.read('content://file'),
      throwsA(isA<PlatformException>()),
    );
  });
}
