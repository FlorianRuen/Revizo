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
  controller.opened();
});

class AutomaticBackupController extends Notifier<AutomaticBackup> {
  /// The folder in use and what is known of its backups, as one JSON value:
  /// Android may stop Revizo at any time, and half of it would turn the
  /// automatic backup off.
  static const folderKey = 'autoBackup.folder';
  static const keptKey = 'autoBackup.kept';

  /// The names of the files Revizo read back in full. Only they count as the
  /// latest of a day, and only they are deleted for being old (R9, R10).
  static const confirmedKey = 'autoBackup.confirmed';

  /// The app of the folder may never answer.
  static const patience = Duration(minutes: 1);

  /// Some apps refuse the first file and take the second (spec 0030,
  /// Implementation notes).
  static const _firstTries = 2;

  /// More than the folder ever holds. A name forgotten is only read again.
  static const _confirmedNames = 50;

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);
  BackupFolder get _store => ref.read(backupFolderProvider);
  CalendarDate get _today => CalendarDate.fromDateTime(ref.read(nowProvider)());

  /// What the last confirmed backup held, without its date.
  String? _fingerprint;

  /// Changes with the folder: what started before stops there.
  var _turn = 0;

  bool Function() _stoppedAfterNow() {
    final turn = _turn;
    return () => !ref.mounted || turn != _turn;
  }

  /// One thing at a time in the folder: a backup, or a new folder.
  Future<void>? _running;
  var _again = false;

  @override
  AutomaticBackup build() {
    final kept = BackupsKept.fromKey(_prefs.getString(keptKey));
    try {
      final saved = switch (_prefs.getString(folderKey)) {
        null => null,
        final text => jsonDecode(text) as Map<String, Object?>,
      };
      if (saved == null) return AutomaticBackup(kept: kept);
      final last = saved['last'] as String?;
      final waiting = saved['waitingSince'] as String?;
      _fingerprint = saved['fingerprint'] as String?;
      return AutomaticBackup(
        folder: ChosenFolder(
          uri: saved['uri']! as String,
          name: saved['name'] as String?,
          app: saved['app'] as String?,
          onPhone: saved['onPhone'] as bool? ?? false,
        ),
        kept: kept,
        last: last == null ? null : DateTime.parse(last),
        waitingSince: waiting == null ? null : CalendarDate.parse(waiting),
      );
    } on Object {
      return AutomaticBackup(kept: kept);
    }
  }

  /// Keeps the folder and its last backup. [waitingSince], when given, is
  /// kept without being shown: a backup is on its way.
  Future<void> _save({CalendarDate? waitingSince}) async {
    final folder = state.folder;
    if (folder == null) {
      await _prefs.remove(folderKey);
      return;
    }
    await _prefs.setString(
      folderKey,
      jsonEncode({
        'uri': folder.uri,
        'name': folder.name,
        'app': folder.app,
        'onPhone': folder.onPhone,
        'last': state.last?.toIso8601String(),
        'fingerprint': _fingerprint,
        'waitingSince': (waitingSince ?? state.waitingSince)?.toString(),
      }),
    );
  }

  /// Revizo opens: gives back the access to a folder it was choosing when it
  /// was stopped, then tries the backup that could not be made (R5).
  Future<void> opened() async {
    try {
      await _store.keepOnly(state.folder?.uri);
    } on Object {
      // Next time.
    }
    if (ref.mounted) backUp();
  }

  /// **Choose a folder** and **Change the folder** (R2, R3): on only once a
  /// first backup is confirmed there. Otherwise nothing changes.
  Future<FolderChoice> choose() async {
    if (state.busy) return FolderChoice.cancelled;
    final ChosenFolder? chosen;
    try {
      chosen = await _store.choose();
    } on Object {
      return FolderChoice.refused;
    }
    if (chosen == null) return FolderChoice.cancelled;
    final stopped = _stoppedAfterNow();
    state = state.copyWith(busy: true);
    try {
      // The picker sent Revizo to the background: that backup ends first.
      await idle();
      return await _start(chosen, stopped);
    } finally {
      if (ref.mounted) {
        state = state.copyWith(busy: false);
        _runAgain();
      }
    }
  }

  Future<FolderChoice> _start(
    ChosenFolder chosen,
    bool Function() stopped,
  ) async {
    _Written? written;
    var works = false;
    String? code;
    try {
      final garage = await ref.read(repositoryProvider).loadGarage();
      if (!stopped()) code = await _phoneCode();
      for (var i = 0; i < _firstTries && !works && !stopped(); i++) {
        if (garage.vehicles.isEmpty) {
          works = await _tryEmptyFile(chosen.uri, code!);
        } else {
          written = await _write(chosen.uri, garage, code!);
          works = written != null;
        }
      }
    } on Object {
      works = false;
    }
    if (stopped()) {
      // Reset everything meanwhile: off it stays.
      await _release(chosen.uri);
      return FolderChoice.cancelled;
    }
    final previous = state.folder;
    if (!works) {
      if (code != null) await _settle(chosen.uri, code, stopped);
      // The folder in use may have been chosen again: still needed.
      if (chosen.uri != state.folder?.uri) await _release(chosen.uri);
      return FolderChoice.refused;
    }
    _turn++;
    final stoppedNow = _stoppedAfterNow();
    _fingerprint = written?.fingerprint;
    state = AutomaticBackup(
      folder: chosen,
      kept: state.kept,
      last: written?.at,
      busy: true,
    );
    await _save();
    if (previous != null && previous.uri != chosen.uri) {
      await _release(previous.uri);
    }
    if (written != null) await _tidy(written, stoppedNow);
    return stoppedNow() ? FolderChoice.cancelled : FolderChoice.on;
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
    _fingerprint = null;
    state = AutomaticBackup(kept: state.kept, busy: state.busy);
    await _save();
    if (folder != null) await _release(folder.uri);
  }

  /// Reset everything (R14): off, and this phone's code forgotten.
  Future<void> reset() async {
    await turnOff();
    await _prefs.remove(keptKey);
    await _prefs.remove(confirmedKey);
    state = AutomaticBackup(busy: state.busy);
    try {
      await _store.setPhoneCode(null);
    } on Object {
      // Nothing to forget.
    }
  }

  /// Makes a backup if something changed since the last one (R5). Never
  /// waited for, one at a time, and silent (R6).
  void backUp() {
    if (state.busy || _running != null) {
      _again = true;
      return;
    }
    if (!state.on) return;
    _running = _backUp().whenComplete(() {
      _running = null;
      if (ref.mounted) _runAgain();
    });
  }

  void _runAgain() {
    if (!_again || state.busy) return;
    _again = false;
    backUp();
  }

  /// Waits for the backup in progress.
  Future<void> idle() async {
    while (_running != null) {
      await _running;
    }
  }

  Future<void> _backUp() async {
    final folder = state.folder!;
    final stopped = _stoppedAfterNow();
    _Written? written;
    try {
      final garage = await ref.read(repositoryProvider).loadGarage();
      if (stopped()) return;
      // R7: an empty garage never takes the place of a full one.
      if (garage.vehicles.isEmpty) return await _nothingWaits();
      final code = await _phoneCode();
      if (stopped()) return;
      if (_fingerprintOf(garage) == _fingerprint) return await _nothingWaits();
      // Kept before writing: Android may stop Revizo at any time.
      await _save(waitingSince: _waitingSince());
      written = await _write(folder.uri, garage, code);
    } on Object {
      written = null;
    }
    if (stopped()) return;
    if (written == null) {
      final since = _waitingSince();
      state = state.copyWith(waitingSince: () => since);
      await _save();
      return;
    }
    _fingerprint = written.fingerprint;
    state = AutomaticBackup(
      folder: folder,
      kept: state.kept,
      last: written.at,
      busy: state.busy,
    );
    await _save();
    await _tidy(written, stopped);
  }

  CalendarDate _waitingSince() =>
      AutomaticBackups.waitingSince(state.waitingSince, _today);

  Future<void> _nothingWaits() async {
    if (state.waitingSince == null) return;
    state = state.copyWith(waitingSince: () => null);
    await _save();
  }

  /// Writes a new file and reads it back (R8, R9). `null` when it could not
  /// be confirmed. Touches nothing else in the folder.
  Future<_Written?> _write(String folder, Garage garage, String code) async {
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
    try {
      final file = await _patiently(_store.create(folder, name.fileName));
      await _patiently(_store.write(file, bytes));
      final back = await _patiently(_store.read(file));
      if (!listEquals(back, bytes)) return null;
    } on Object {
      return null;
    }
    await _setConfirmed({..._confirmed, name.fileName});
    return (
      folder: folder,
      name: name,
      at: at,
      fingerprint: _fingerprintOf(garage),
    );
  }

  static String _testFile(String code) => 'revizo-auto-test-$code.json';

  /// R3, with no car yet: the folder takes a file and lets it be deleted.
  Future<bool> _tryEmptyFile(String folder, String code) async {
    try {
      final file = await _patiently(_store.create(folder, _testFile(code)));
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

  /// Once a new backup counts, and only then: looks again at the files that
  /// did not work, then deletes the older ones (R9, R10).
  Future<void> _tidy(_Written written, bool Function() stopped) async {
    await _settle(written.folder, written.name.code, stopped);
    if (stopped()) return;
    try {
      final files = await _patiently(_store.list(written.folder));
      if (stopped()) return;
      final names = AutomaticBackups.toDelete(
        files: [for (final file in files) file.name],
        written: written.name,
        kept: state.kept,
        confirmed: _confirmed,
      );
      for (final file in files) {
        if (!names.contains(file.name)) continue;
        try {
          await _patiently(_store.delete(file.uri));
        } on TimeoutException {
          return;
        } on Object {
          // The backup is made: an old file too many is for next time.
        }
        if (stopped()) return;
      }
    } on Object {
      // As above.
    }
  }

  /// Reads this phone's files that were never confirmed. A complete one is a
  /// backup like the others, an incomplete one is deleted, and one that
  /// cannot be read stays, without counting. Never touches a file of anyone
  /// else, and stops when the folder is slow: the next backup goes on.
  Future<void> _settle(
    String folder,
    String code,
    bool Function() stopped,
  ) async {
    final clock = Stopwatch()..start();
    try {
      final files = await _patiently(_store.list(folder));
      final byName = <AutomaticBackupName, int>{};
      for (final file in files) {
        final name = AutomaticBackupName.parse(file.name);
        if (name != null) byName[name] = (byName[name] ?? 0) + 1;
      }
      final confirmed = {
        for (final name in _confirmed) ?AutomaticBackupName.parse(name),
      };
      for (final file in files) {
        if (stopped() || clock.elapsed > patience) return;
        try {
          if (file.name == _testFile(code)) {
            await _patiently(_store.delete(file.uri));
            continue;
          }
          final name = AutomaticBackupName.parse(file.name);
          if (name == null || name.code != code) continue;
          // Two files of the same minute: one of them may be empty.
          if (confirmed.contains(name) && byName[name] == 1) continue;
          if (_isComplete(await _patiently(_store.read(file.uri)))) {
            await _setConfirmed({..._confirmed, name.fileName});
          } else if (!stopped()) {
            await _patiently(_store.delete(file.uri));
          }
        } on TimeoutException {
          return;
        } on Object {
          continue;
        }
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

  Set<String> get _confirmed => {...?_prefs.getStringList(confirmedKey)};

  Future<void> _setConfirmed(Set<String> names) {
    // The names sort by date.
    final sorted = names.toList()..sort();
    return _prefs.setStringList(
      confirmedKey,
      sorted.sublist(max(0, sorted.length - _confirmedNames)),
    );
  }

  /// This phone's code, drawn the first time. Without one while a folder is
  /// known, the settings come from another phone: what they say of its
  /// backups does not hold for this one.
  Future<String> _phoneCode() async {
    final known = await _store.phoneCode();
    if (known != null && AutomaticBackups.isCode(known)) return known;
    final code = AutomaticBackups.codeFrom(Random.secure().nextInt(0x10000));
    await _store.setPhoneCode(code);
    _fingerprint = null;
    await _prefs.remove(confirmedKey);
    return code;
  }

  Future<void> _release(String folder) async {
    try {
      await _patiently(_store.release(folder));
    } on Object {
      // Android already took it back.
    }
  }

  Future<T> _patiently<T>(Future<T> call) => call.timeout(patience);

  /// What a backup holds, without its date: two equal ones hold the same.
  static String _fingerprintOf(Garage garage) => sha256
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
