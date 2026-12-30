import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A folder the person chose for the automatic backups (spec 0030, R2, R4).
@immutable
class ChosenFolder {
  const ChosenFolder({
    required this.uri,
    this.name,
    this.app,
    this.onPhone = false,
  });

  /// Its address, which only Android understands.
  final String uri;

  /// Its name, or `null` when its app does not give one.
  final String? name;

  /// The name of the app it belongs to, such as "Drive"; `null` when
  /// Android does not give it.
  final String? app;

  /// In the phone's storage or on its SD card: lost with the phone.
  final bool onPhone;
}

/// A file of the chosen folder.
typedef FolderFile = ({String uri, String name});

/// The folder of the automatic backups, behind an interface so that tests
/// replace Android (ADR 0012). Every call but [phoneCode] and [setPhoneCode]
/// goes through the app the folder belongs to, and throws when that app
/// refuses.
abstract interface class BackupFolder {
  /// Android's folder picker. `null` when the person cancels.
  Future<ChosenFolder?> choose();

  /// Creates an empty file, never over another one: its app may change
  /// [name], adding " (1)". Returns the file's address.
  Future<String> create(String folder, String name);

  Future<void> write(String file, Uint8List bytes);

  Future<Uint8List> read(String file);

  /// Every file of the folder, Revizo's or not.
  Future<List<FolderFile>> list(String folder);

  Future<void> delete(String file);

  /// Gives the access to the folder back.
  Future<void> release(String folder);

  /// Gives back the access to every folder but [folder].
  Future<void> keepOnly(String? folder);

  /// This phone's code (R8), or `null` before the first folder. Android
  /// never copies it to another phone.
  Future<String?> phoneCode();

  /// Keeps [code], or forgets it with `null`.
  Future<void> setPhoneCode(String? code);
}

final backupFolderProvider = Provider<BackupFolder>(
  (ref) => const AndroidBackupFolder(),
);

/// Talks to `BackupFolderChannel.kt` over a method channel.
class AndroidBackupFolder implements BackupFolder {
  const AndroidBackupFolder();

  static const channel = MethodChannel(
    'io.github.florianruen.revizo/backup_folder',
  );

  @override
  Future<ChosenFolder?> choose() async {
    final folder = await channel.invokeMapMethod<String, Object?>('choose');
    if (folder == null) return null;
    return ChosenFolder(
      uri: folder['uri']! as String,
      name: folder['name'] as String?,
      app: folder['app'] as String?,
      onPhone: folder['onPhone'] as bool? ?? false,
    );
  }

  @override
  Future<String> create(String folder, String name) async {
    final file = await channel.invokeMethod<String>('create', {
      'folder': folder,
      'name': name,
    });
    return file ?? (throw PlatformException(code: 'folder'));
  }

  @override
  Future<void> write(String file, Uint8List bytes) =>
      channel.invokeMethod<void>('write', {'file': file, 'bytes': bytes});

  @override
  Future<Uint8List> read(String file) async {
    final bytes = await channel.invokeMethod<Uint8List>('read', {'file': file});
    return bytes ?? (throw PlatformException(code: 'folder'));
  }

  @override
  Future<List<FolderFile>> list(String folder) async {
    final files = await channel.invokeListMethod<Map<Object?, Object?>>(
      'list',
      {'folder': folder},
    );
    return [
      for (final file in files ?? const <Map<Object?, Object?>>[])
        (uri: file['uri']! as String, name: file['name']! as String),
    ];
  }

  @override
  Future<void> delete(String file) =>
      channel.invokeMethod<void>('delete', {'file': file});

  @override
  Future<void> release(String folder) =>
      channel.invokeMethod<void>('release', {'folder': folder});

  @override
  Future<void> keepOnly(String? folder) =>
      channel.invokeMethod<void>('keepOnly', {'folder': folder});

  @override
  Future<String?> phoneCode() => channel.invokeMethod<String>('phoneCode');

  @override
  Future<void> setPhoneCode(String? code) =>
      channel.invokeMethod<void>('setPhoneCode', {'code': code});
}
