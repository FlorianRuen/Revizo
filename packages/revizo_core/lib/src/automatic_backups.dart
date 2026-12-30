import 'calendar_date.dart';

/// How many automatic backups stay in the folder (spec 0030, R10).
enum BackupsKept {
  /// The latest file of each of the last 5 days that have one.
  lastDays('last_days'),

  /// The file just written.
  onlyLatest('only_latest');

  const BackupsKept(this.key);

  /// Stable name, stored in the phone's preferences.
  final String key;

  static BackupsKept fromKey(String? key) =>
      values.where((kept) => kept.key == key).firstOrNull ?? lastDays;
}

/// What the name of an automatic backup says (spec 0030, R8): the minute it
/// was made and the code of the phone that made it.
final class AutomaticBackupName implements Comparable<AutomaticBackupName> {
  const AutomaticBackupName({
    required this.date,
    required this.hour,
    required this.minute,
    required this.code,
  });

  final CalendarDate date;
  final int hour;
  final int minute;

  /// 4 characters drawn for the phone, such as `7f3a`.
  final String code;

  // The app of the folder may add " (1)", before or after the extension.
  static final _pattern = RegExp(
    r'^revizo-auto-(\d{4}-\d{2}-\d{2})-(\d{2})(\d{2})-([0-9a-f]{4})'
    r'(?: ?\(\d+\))?\.json(?: ?\(\d+\))?$',
  );

  /// Reads a file name. `null` for any other file: another app's, a backup
  /// saved by hand.
  static AutomaticBackupName? parse(String fileName) {
    final match = _pattern.firstMatch(fileName);
    if (match == null) return null;
    final CalendarDate date;
    try {
      date = CalendarDate.parse(match.group(1)!);
    } on ArgumentError {
      return null;
    }
    return AutomaticBackupName(
      date: date,
      hour: int.parse(match.group(2)!),
      minute: int.parse(match.group(3)!),
      code: match.group(4)!,
    );
  }

  /// `revizo-auto-2026-12-30-1842-7f3a.json`.
  String get fileName =>
      'revizo-auto-$date-${_two(hour)}${_two(minute)}-$code.json';

  static String _two(int value) => value.toString().padLeft(2, '0');

  @override
  int compareTo(AutomaticBackupName other) {
    final byDate = date.compareTo(other.date);
    if (byDate != 0) return byDate;
    return (hour * 60 + minute).compareTo(other.hour * 60 + other.minute);
  }

  @override
  bool operator ==(Object other) =>
      other is AutomaticBackupName &&
      other.date == date &&
      other.hour == hour &&
      other.minute == minute &&
      other.code == code;

  @override
  int get hashCode => Object.hash(date, hour, minute, code);

  @override
  String toString() => fileName;
}

/// The rules of the automatic backup (spec 0030).
abstract final class AutomaticBackups {
  /// The days that keep their latest file (R10).
  static const daysKept = 5;

  /// How long changes wait before the missing backup is an error (R12).
  static const lateAfterDays = 7;

  static final _code = RegExp(r'^[0-9a-f]{4}$');

  /// Whether [code] can be a phone's code: one read from a damaged file is
  /// not.
  static bool isCode(String? code) => code != null && _code.hasMatch(code);

  /// The code of a phone from a number drawn at random (R8).
  static String codeFrom(int random) =>
      (random & 0xffff).toRadixString(16).padLeft(4, '0');

  /// The names of [files] to delete once [written] is confirmed (R9, R10).
  ///
  /// Only files of the same phone as [written], and only those of
  /// [confirmed], which Revizo read back in full, count as the latest of a
  /// day or are ever deleted: any other may be empty, and must not take the
  /// place of a good one. [written] is never deleted, even when the phone's
  /// date went back.
  static Set<String> toDelete({
    required Iterable<String> files,
    required AutomaticBackupName written,
    required BackupsKept kept,
    required Iterable<String> confirmed,
  }) {
    final good = {
      for (final name in confirmed) ?AutomaticBackupName.parse(name),
    };
    final mine = <String, AutomaticBackupName>{};
    for (final file in files) {
      final name = AutomaticBackupName.parse(file);
      if (name == null || name.code != written.code) continue;
      if (good.contains(name)) mine[file] = name;
    }
    final keep = {written};
    if (kept == BackupsKept.lastDays) {
      final latest = <CalendarDate, AutomaticBackupName>{};
      for (final name in [written, ...mine.values]) {
        final other = latest[name.date];
        if (other == null || name.compareTo(other) > 0) {
          latest[name.date] = name;
        }
      }
      final days = latest.keys.toList()..sort((a, b) => b.compareTo(a));
      keep.addAll([for (final day in days.take(daysKept)) latest[day]!]);
    }
    return {
      for (final MapEntry(key: file, value: name) in mine.entries)
        if (!keep.contains(name)) file,
    };
  }

  /// The day since which changes wait for a backup, once one more attempt
  /// failed on [today]. A day after [today], left by a phone whose date was
  /// wrong, would hide the failure: it starts again.
  static CalendarDate waitingSince(CalendarDate? before, CalendarDate today) =>
      before == null || before.isAfter(today) ? today : before;

  /// Whether the missing backup is an error (R12): changes have waited for
  /// 7 days or more.
  static bool isLate(CalendarDate? waitingSince, CalendarDate today) =>
      waitingSince != null && waitingSince.daysUntil(today) >= lateAfterDays;
}
