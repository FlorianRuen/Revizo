import 'dart:typed_data';

import 'package:revizo/src/backup/backup_folder.dart';

/// Android's folders, in memory: what each holds, and what goes wrong.
class FakeBackupFolder implements BackupFolder {
  /// The files of each folder, by address: `uri/name#n`.
  final folders = <String, Map<String, Uint8List>>{};

  /// The folders Revizo may use.
  final access = <String>{};

  /// What the picker answers next; `null` is Cancel.
  ChosenFolder? toChoose;

  /// No app can show the picker.
  bool noPicker = false;

  /// How many of the next files are left empty by the app of the folder.
  int leavesEmpty = 0;

  /// How many of the next files hold only their first half.
  int cutsInHalf = 0;

  /// How many of the next files are refused.
  int refuses = 0;

  /// Nothing can be deleted, or read back.
  bool deleteFails = false;
  bool readFails = false;

  /// The files, by name, that cannot be read back.
  final unreadable = <String>{};

  /// Runs before each write: Revizo stopped, Turn off…
  Future<void> Function()? beforeWrite;

  String? code;
  int chosen = 0;
  int created = 0;
  final released = <String>[];

  static const drive = ChosenFolder(
    uri: 'content://drive/revizo',
    name: 'Revizo',
    app: 'Google Drive',
  );
  static const phone = ChosenFolder(
    uri: 'content://phone/revizo',
    name: 'Backups',
    app: 'External Storage',
    onPhone: true,
  );

  /// The names in [folder], sorted.
  List<String> names([ChosenFolder folder = drive]) => [
    for (final file in folders[folder.uri]?.keys ?? const <String>[])
      _name(file),
  ]..sort();

  /// What the file called [name] holds.
  Uint8List content(String name, [ChosenFolder folder = drive]) =>
      folders[folder.uri]!.entries
          .singleWhere((file) => _name(file.key) == name)
          .value;

  /// Puts a file in [folder], as another app would.
  void put(
    String name, [
    List<int> bytes = const [],
    ChosenFolder folder = drive,
  ]) => folders.putIfAbsent(folder.uri, () => {})[_address(folder.uri, name)] =
      Uint8List.fromList(bytes);

  String _address(String folder, String name) => '$folder/$name#${created++}';
  String _name(String file) =>
      file.substring(file.lastIndexOf('/') + 1, file.lastIndexOf('#'));

  Map<String, Uint8List> _open(String uri) {
    for (final MapEntry(:key, :value) in folders.entries) {
      if (uri.startsWith(key) && access.contains(key)) return value;
    }
    throw StateError('SecurityException: $uri');
  }

  @override
  Future<ChosenFolder?> choose() async {
    if (noPicker) throw StateError('ActivityNotFoundException');
    final folder = toChoose;
    if (folder == null) return null;
    chosen++;
    access.add(folder.uri);
    folders.putIfAbsent(folder.uri, () => {});
    return folder;
  }

  @override
  Future<String> create(String folder, String name) async {
    final files = _open(folder);
    if (refuses > 0) {
      refuses--;
      throw StateError('IOException');
    }
    final file = _address(folder, name);
    files[file] = Uint8List(0);
    return file;
  }

  @override
  Future<void> write(String file, Uint8List bytes) async {
    await beforeWrite?.call();
    final files = _open(file);
    if (leavesEmpty > 0) {
      leavesEmpty--;
      return;
    }
    if (cutsInHalf > 0) {
      cutsInHalf--;
      bytes = bytes.sublist(0, bytes.length ~/ 2);
    }
    files[file] = bytes;
  }

  @override
  Future<Uint8List> read(String file) async {
    if (readFails || unreadable.contains(_name(file))) {
      throw StateError('IOException');
    }
    return _open(file)[file]!;
  }

  @override
  Future<List<FolderFile>> list(String folder) async => [
    for (final file in _open(folder).keys) (uri: file, name: _name(file)),
  ];

  @override
  Future<void> delete(String file) async {
    if (deleteFails) throw StateError('UnsupportedOperationException');
    _open(file).remove(file);
  }

  @override
  Future<void> release(String folder) async {
    released.add(folder);
    access.remove(folder);
  }

  @override
  Future<void> keepOnly(String? folder) async =>
      access.removeWhere((uri) => uri != folder);

  @override
  Future<String?> phoneCode() async => code;

  @override
  Future<void> setPhoneCode(String? code) async => this.code = code;
}
