import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:revizo_core/revizo_core.dart';
import 'package:revizo_data/revizo_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/providers.dart';
import '../settings/app_settings.dart';
import 'backup_folder.dart';

/// The automatic backup of this phone (spec 0030): kept in the device
/// preferences, not in backups.
@immutable
class AutomaticBackup {
  const AutomaticBackup({
    this.folder,
    this.kept = BackupsKept.lastDays,
    this.last,
    this.waitingSince,
    this.busy = false,
  });

  /// The folder chosen; `null` when the automatic backup is off.
  final ChosenFolder? folder;

  final BackupsKept kept;

  /// When the last confirmed backup was made in [folder].
  final DateTime? last;

  /// The day since which changes wait for a backup that did not work (R11,
  /// R12); `null` when nothing waits.
  final CalendarDate? waitingSince;

  /// A folder was just chosen: its first backup is being written.
  final bool busy;

  bool get on => folder != null;

  /// The backup is missing for too long: an error (R12).
  bool isLate(CalendarDate today) =>
      on && AutomaticBackups.isLate(waitingSince, today);

  /// The day of "No backup since…": the last backup's, or the first change
  /// that waits when there never was one.
  CalendarDate? get missingSince => switch (last) {
    final last? => CalendarDate.fromDateTime(last),
    null => waitingSince,
  };

  AutomaticBackup copyWith({
    BackupsKept? kept,
    CalendarDate? Function()? waitingSince,
    bool? busy,
  }) => AutomaticBackup(
    folder: folder,
    kept: kept ?? this.kept,
    last: last,
    waitingSince: waitingSince != null ? waitingSince() : this.waitingSince,
    busy: busy ?? this.busy,
  );
}

/// How choosing a folder ended (R2, R3).
enum FolderChoice { cancelled, refused, on }

final automaticBackupProvider =
    NotifierProvider<AutomaticBackupController, AutomaticBackup>(
      AutomaticBackupController.new,
    );

/// Makes a backup when Revizo goes to the background, and tries again when
/// it opens (R5). Read once, when the app starts.
final automaticBackupSchedulerProvider = Provider<void>((ref) {
  final controller = ref.read(automaticBackupProvider.notifier);
  final lifecycle = AppLifecycleListener(
    onHide: controller.backUp,
    onShow: controller.backUp,
  );
  ref.onDispose(lifecycle.dispose);
  controller.backUp();
});

class AutomaticBackupController extends Notifier<AutomaticBackup> {
  static const folderKey = 'autoBackup.folder';
  static const folderNameKey = 'autoBackup.folderName';
  static const folderAppKey = 'autoBackup.folderApp';
  static const folderOnPhoneKey = 'autoBackup.folderOnPhone';
  static const keptKey = 'autoBackup.kept';
  static const lastKey = 'autoBackup.last';
  static const fingerprintKey = 'autoBackup.fingerprint';
  static const waitingKey = 'autoBackup.waitingSince';

  /// The files not read back yet: being written, or that failed.
  static const unconfirmedKey = 'autoBackup.unconfirmed';

  /// What belongs to the folder in use, erased by Turn off.
  static const _folderKeys = [
    folderKey,
    folderNameKey,
    folderAppKey,
    folderOnPhoneKey,
    lastKey,
    fingerprintKey,
    waitingKey,
  ];

  /// The app of the folder may never answer.
  static const _patience = Duration(minutes: 2);

  /// Some apps refuse the first file and take the second (spec 0030,
  /// Implementation notes).
  static const _firstTries = 2;

  static const _unconfirmedKept = 20;

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);
  BackupFolder get _store => ref.read(backupFolderProvider);
  CalendarDate get _today => CalendarDate.fromDateTime(ref.read(nowProvider)());

  /// Changes with the folder: a backup that started before stops there.
  var _turn = 0;
  Future<void>? _running;
  var _again = false;

  @override
  AutomaticBackup build() {
    final uri = _prefs.getString(folderKey);
    final waiting = _prefs.getString(waitingKey);
    return AutomaticBackup(
      folder: uri == null
          ? null
          : ChosenFolder(
              uri: uri,
              name: _prefs.getString(folderNameKey),
              app: _prefs.getString(folderAppKey),
              onPhone: _prefs.getBool(folderOnPhoneKey) ?? false,
            ),
      kept: BackupsKept.fromKey(_prefs.getString(keptKey)),
      last: DateTime.tryParse(_prefs.getString(lastKey) ?? ''),
      waitingSince: waiting == null ? null : CalendarDate.parse(waiting),
    );
  }

  /// **Choose a folder** and **Change the folder** (R2, R3): on only once a
  /// first backup is confirmed there. Otherwise nothing changes.
  Future<FolderChoice> choose() async {
    final ChosenFolder? chosen;
    try {
      chosen = await _store.choose();
    } on Object {
      return FolderChoice.refused;
    }
    if (chosen == null) return FolderChoice.cancelled;
    state = state.copyWith(busy: true);
    try {
      return await _start(chosen) ? FolderChoice.on : FolderChoice.refused;
    } finally {
      if (ref.mounted && state.busy) state = state.copyWith(busy: false);
    }
  }

  Future<bool> _start(ChosenFolder chosen) async {
    _Written? written;
    var works = false;
    try {
      final garage = await ref.read(repositoryProvider).loadGarage();
      final code = await _phoneCode();
      for (var i = 0; i < _firstTries && !works; i++) {
        if (garage.vehicles.isEmpty) {
          works = await _tryEmptyFile(chosen.uri, code);
        } else {
          written = await _write(chosen.uri, garage, code);
          works = written != null;
        }
      }
    } on Object {
      works = false;
    }
    final previous = state.folder;
    if (!works) {
      await _settleUnconfirmed(chosen.uri);
      // The folder in use may have been chosen again: still needed.
      if (chosen.uri != previous?.uri) await _release(chosen.uri);
      return false;
    }
    _turn++;
    for (final key in _folderKeys) {
      await _prefs.remove(key);
    }
    if (chosen.name case final name?) {
      await _prefs.setString(folderNameKey, name);
    }
    if (chosen.app case final app?) await _prefs.setString(folderAppKey, app);
    await _prefs.setBool(folderOnPhoneKey, chosen.onPhone);
    await _prefs.setString(folderKey, chosen.uri);
    state = AutomaticBackup(folder: chosen, kept: state.kept);
    if (written != null) await _confirm(written);
    if (previous != null && previous.uri != chosen.uri) {
      await _release(previous.uri);
    }
    return true;
  }

  /// R10: from the next backup.
  Future<void> setKept(BackupsKept kept) async {
    state = state.copyWith(kept: kept);
    await _prefs.setString(keptKey, kept.key);
  }

  /// **Turn off** (R4): gives the access back; the files stay.
  Future<void> turnOff() async {
    _turn++;
    final folder = state.folder;
    state = AutomaticBackup(kept: state.kept);
    for (final key in _folderKeys) {
      await _prefs.remove(key);
    }
    if (folder != null) await _release(folder.uri);
  }

  /// Reset everything (R14): off, and this phone's code forgotten.
  Future<void> reset() async {
    await turnOff();
    await _prefs.remove(keptKey);
    await _prefs.remove(unconfirmedKey);
    state = const AutomaticBackup();
    try {
      await _store.setPhoneCode(null);
    } on Object {
      // Nothing to forget.
    }
  }

  /// Makes a backup if something changed since the last one (R5). Never
  /// waited for, one at a time, and silent (R6).
  void backUp() {
    if (!state.on) return;
    if (_running != null) {
      _again = true;
      return;
    }
    _running = _backUp().whenComplete(() {
      _running = null;
      if (_again && ref.mounted) {
        _again = false;
        backUp();
      }
    });
  }

  /// Waits for the backup in progress, for tests.
  Future<void> idle() async {
    while (_running != null) {
      await _running;
    }
  }

  Future<void> _backUp() async {
    final folder = state.folder;
    if (folder == null) return;
    final turn = _turn;
    bool stopped() => !ref.mounted || turn != _turn;
    _Written? written;
    try {
      final garage = await ref.read(repositoryProvider).loadGarage();
      if (stopped()) return;
      // R7: an empty garage never takes the place of a full one.
      if (garage.vehicles.isEmpty) return await _nothingWaits();
      final code = await _phoneCode();
      if (stopped()) return;
      if (_fingerprint(garage) == _prefs.getString(fingerprintKey)) {
        return await _nothingWaits();
      }
      // Kept before writing: Android may stop Revizo at any time.
      await _prefs.setString(waitingKey, _waitingSince().toString());
      written = await _write(folder.uri, garage, code);
    } on Object {
      written = null;
    }
    if (stopped()) return;
    if (written == null) {
      final since = _waitingSince();
      state = state.copyWith(waitingSince: () => since);
      await _prefs.setString(waitingKey, since.toString());
    } else {
      await _confirm(written);
    }
  }

  CalendarDate _waitingSince() {
    final before = _prefs.getString(waitingKey);
    return AutomaticBackups.waitingSince(
      before == null ? null : CalendarDate.parse(before),
      _today,
    );
  }

  Future<void> _nothingWaits() async {
    if (state.waitingSince != null) {
      state = state.copyWith(waitingSince: () => null);
    }
    await _prefs.remove(waitingKey);
  }

  /// Writes a new file and reads it back (R8, R9). `null` when it could not
  /// be confirmed: nothing else changed in the folder, but for files left
  /// incomplete before.
  Future<_Written?> _write(String folder, Garage garage, String code) async {
    await _settleUnconfirmed(folder);
    final at = ref.read(nowProvider)();
    final name = AutomaticBackupName(
      date: CalendarDate.fromDateTime(at),
      hour: at.hour,
      minute: at.minute,
      code: code,
    );
    final bytes = utf8.encode(
      BackupCodec.encode(garage, exportedAt: name.date),
    );
    await _setUnconfirmed([..._unconfirmed, name.fileName]);
    try {
      final file = await _patiently(_store.create(folder, name.fileName));
      await _patiently(_store.write(file, bytes));
      final back = await _patiently(_store.read(file));
      if (!listEquals(back, bytes)) return null;
    } on Object {
      return null;
    }
    await _setUnconfirmed(_unconfirmed..remove(name.fileName));
    return (
      folder: folder,
      name: name,
      at: at,
      fingerprint: _fingerprint(garage),
    );
  }

  /// R3, with no car yet: the folder takes a file and lets it be deleted.
  Future<bool> _tryEmptyFile(String folder, String code) async {
    try {
      final file = await _patiently(
        _store.create(folder, 'revizo-auto-test-$code.json'),
      );
      try {
        await _patiently(_store.write(file, Uint8List(0)));
      } finally {
        await _patiently(_store.delete(file));
      }
      return true;
    } on Object {
      return false;
    }
  }

  /// The backup counts, and only now older files go (R9, R10).
  Future<void> _confirm(_Written written) async {
    final turn = _turn;
    state = AutomaticBackup(
      folder: state.folder,
      kept: state.kept,
      last: written.at,
      busy: state.busy,
    );
    // Together: Turn off may come at any time after.
    await Future.wait([
      _prefs.setString(fingerprintKey, written.fingerprint),
      _prefs.setString(lastKey, written.at.toIso8601String()),
      _prefs.remove(waitingKey),
    ]);
    try {
      final files = await _patiently(_store.list(written.folder));
      final names = AutomaticBackups.toDelete(
        files: [for (final file in files) file.name],
        written: written.name,
        kept: state.kept,
        unconfirmed: _unconfirmed,
      );
      for (final file in files) {
        if (!ref.mounted || turn != _turn) return;
        if (!names.contains(file.name)) continue;
        try {
          await _patiently(_store.delete(file.uri));
        } on Object {
          // The backup is made: an old file too many is for next time.
        }
      }
    } on Object {
      // As above.
    }
  }

  /// Reads the files that were not confirmed again. A complete one is a
  /// backup like the others, an incomplete one is deleted, and one that
  /// cannot be read, or is not in the folder yet, stays unconfirmed.
  Future<void> _settleUnconfirmed(String folder) async {
    final names = _unconfirmed;
    if (names.isEmpty) return;
    try {
      final files = await _patiently(_store.list(folder));
      for (final unconfirmed in names) {
        final name = AutomaticBackupName.parse(unconfirmed);
        final found = [
          for (final file in files)
            if (AutomaticBackupName.parse(file.name) == name) file,
        ];
        if (name != null && found.isEmpty) continue;
        try {
          for (final file in found) {
            if (_isComplete(await _patiently(_store.read(file.uri)))) continue;
            await _patiently(_store.delete(file.uri));
          }
        } on Object {
          continue;
        }
        await _setUnconfirmed(_unconfirmed..remove(unconfirmed));
      }
    } on Object {
      // The folder does not answer: next time.
    }
  }

  static bool _isComplete(Uint8List bytes) {
    try {
      BackupCodec.decode(utf8.decode(bytes));
      return true;
    } on BackupException catch (error) {
      return error.error == BackupError.newerVersion;
    } on FormatException {
      return false;
    }
  }

  List<String> get _unconfirmed => [...?_prefs.getStringList(unconfirmedKey)];

  Future<void> _setUnconfirmed(List<String> names) => _prefs.setStringList(
    unconfirmedKey,
    names
        .toSet()
        .toList()
        .reversed
        .take(_unconfirmedKept)
        .toList()
        .reversed
        .toList(),
  );

  /// This phone's code, drawn the first time. Without one while a folder is
  /// known, the settings come from another phone: what they say of its
  /// backups does not hold for this one.
  Future<String> _phoneCode() async {
    final known = await _store.phoneCode();
    if (known != null) return known;
    final code = AutomaticBackups.codeFrom(Random.secure().nextInt(0x10000));
    await _prefs.remove(fingerprintKey);
    await _prefs.remove(unconfirmedKey);
    await _store.setPhoneCode(code);
    return code;
  }

  Future<void> _release(String folder) async {
    try {
      await _patiently(_store.release(folder));
    } on Object {
      // Android already took it back.
    }
  }

  Future<T> _patiently<T>(Future<T> call) => call.timeout(_patience);

  /// What a backup holds, without its date: two equal ones hold the same.
  static String _fingerprint(Garage garage) => sha256
      .convert(
        utf8.encode(
          BackupCodec.encode(garage, exportedAt: CalendarDate(2000, 1, 1)),
        ),
      )
      .toString();
}

/// A backup read back from the folder.
typedef _Written = ({
  String folder,
  AutomaticBackupName name,
  DateTime at,
  String fingerprint,
});
