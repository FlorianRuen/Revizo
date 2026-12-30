import 'package:revizo_core/revizo_core.dart';
import 'package:test/test.dart';

CalendarDate d(String iso) => CalendarDate.parse(iso);

String file(String day, String time, [String code = '7f3a']) =>
    'revizo-auto-$day-$time-$code.json';

Set<String> toDelete(
  List<String> files, {
  required String written,
  BackupsKept kept = BackupsKept.lastDays,
  List<String> unread = const [],
}) => AutomaticBackups.toDelete(
  files: files,
  written: AutomaticBackupName.parse(written)!,
  kept: kept,
  confirmed: files.where((file) => !unread.contains(file)),
);

void main() {
  group('R8: the file name', () {
    test('has the date, the time and the code of the phone', () {
      final name = AutomaticBackupName(
        date: d('2026-12-30'),
        hour: 18,
        minute: 42,
        code: '7f3a',
      );
      expect(name.fileName, 'revizo-auto-2026-12-30-1842-7f3a.json');
      expect(AutomaticBackupName.parse(name.fileName), name);
      final early = AutomaticBackupName(
        date: d('2027-01-02'),
        hour: 7,
        minute: 5,
        code: '7f3a',
      );
      expect(early.fileName, 'revizo-auto-2027-01-02-0705-7f3a.json');
    });

    test('is recognised with what an app adds to it', () {
      final name = AutomaticBackupName.parse(file('2026-12-30', '1842'));
      for (final changed in [
        'revizo-auto-2026-12-30-1842-7f3a (1).json',
        'revizo-auto-2026-12-30-1842-7f3a(2).json',
        'revizo-auto-2026-12-30-1842-7f3a.json (1)',
      ]) {
        expect(AutomaticBackupName.parse(changed), name, reason: changed);
      }
    });

    test('any other file is not one', () {
      for (final other in [
        'revizo-backup-2026-12-30.json',
        'revizo-auto-test-7f3a.json',
        'revizo-auto-2026-13-30-1842-7f3a.json',
        'revizo-auto-2026-12-30-1842-7f3a.json.bak',
        'my-revizo-auto-2026-12-30-1842-7f3a.json',
        'holidays.jpg',
      ]) {
        expect(AutomaticBackupName.parse(other), isNull, reason: other);
      }
    });

    test('the code has 4 characters', () {
      expect(AutomaticBackups.codeFrom(0x7f3a), '7f3a');
      expect(AutomaticBackups.codeFrom(0xc), '000c');
      expect(AutomaticBackups.codeFrom(0x1c20e), 'c20e');
      expect(AutomaticBackups.isCode('c20e'), isTrue);
      for (final code in [null, '', 'c20', 'C20E', 'c20e1']) {
        expect(AutomaticBackups.isCode(code), isFalse, reason: '$code');
      }
    });
  });

  group('R10, AC4: the files to delete', () {
    test('the last 5 days: the latest file of a day replaces the others', () {
      expect(
        toDelete([
          file('2026-12-30', '1842'),
          file('2026-12-30', '2110'),
        ], written: file('2026-12-30', '2110')),
        {file('2026-12-30', '1842')},
      );
    });

    test('the last 5 days: the oldest of 6 days goes', () {
      final days = [
        for (final day in ['30', '31']) file('2026-12-$day', '1842'),
        for (final day in ['02', '04', '05']) file('2027-01-$day', '0900'),
      ];
      final written = file('2027-01-09', '1200');
      expect(toDelete([...days, written], written: written), {days.first});
    });

    test('the days that count are those with a file, however far apart', () {
      final files = [
        file('2024-01-01', '1000'),
        file('2025-01-01', '1000'),
        file('2026-01-01', '1000'),
        file('2026-06-01', '1000'),
      ];
      final written = file('2026-12-30', '1000');
      expect(toDelete([...files, written], written: written), isEmpty);
    });

    test('only the latest: every other file of this phone goes', () {
      final files = [
        file('2027-01-08', '1000'),
        file('2027-01-09', '1200'),
        file('2027-01-10', '0900'),
      ];
      final written = file('2027-01-10', '1000');
      expect(
        toDelete(
          [...files, written],
          written: written,
          kept: BackupsKept.onlyLatest,
        ),
        files.toSet(),
      );
    });

    test('another phone, a backup by hand and other files never go', () {
      final written = file('2027-01-10', '1000');
      for (final kept in BackupsKept.values) {
        expect(
          toDelete(
            [
              file('2020-01-01', '1000', 'c20e'),
              'revizo-backup-2020-01-01.json',
              'revizo-auto-notes.txt',
              'holidays.jpg',
              written,
            ],
            written: written,
            kept: kept,
          ),
          isEmpty,
        );
      }
    });

    test('the file just written stays when the date went back', () {
      final later = [
        for (final day in ['05', '06', '07', '08', '09'])
          file('2027-01-$day', '1000'),
      ];
      final written = file('2026-12-30', '1000');
      expect(toDelete([...later, written], written: written), isEmpty);
      expect(
        toDelete(
          [...later, written],
          written: written,
          kept: BackupsKept.onlyLatest,
        ),
        later.toSet(),
      );
      // Same day, an hour back: both stay.
      expect(
        toDelete([file('2026-12-30', '1100'), written], written: written),
        isEmpty,
      );
    });

    test('two files of the same minute both stay', () {
      final written = file('2026-12-30', '1842');
      expect(
        toDelete(
          [written, 'revizo-auto-2026-12-30-1842-7f3a (1).json'],
          written: written,
          kept: BackupsKept.onlyLatest,
        ),
        isEmpty,
      );
    });

    test('a list without the file just written changes nothing', () {
      // A list that is late: the folder's app may answer from memory.
      expect(
        toDelete([
          file('2026-12-30', '1842'),
        ], written: file('2026-12-30', '2110')),
        {file('2026-12-30', '1842')},
      );
    });

    test('a file not read back neither replaces a good one nor goes', () {
      final good = file('2026-12-30', '1842');
      final doubtful = file('2026-12-30', '2110');
      final written = file('2026-12-31', '0900');
      expect(
        toDelete(
          [good, doubtful, written],
          written: written,
          unread: [doubtful],
        ),
        isEmpty,
      );
    });

    test('the choice is kept by its key; the last days by default', () {
      expect(BackupsKept.fromKey('only_latest'), BackupsKept.onlyLatest);
      expect(BackupsKept.fromKey('last_days'), BackupsKept.lastDays);
      expect(BackupsKept.fromKey(null), BackupsKept.lastDays);
      expect(BackupsKept.fromKey('?'), BackupsKept.lastDays);
    });
  });

  group('R12: changes that wait', () {
    test('an error from the 7th day', () {
      final since = d('2027-01-02');
      expect(AutomaticBackups.isLate(since, d('2027-01-02')), isFalse);
      expect(AutomaticBackups.isLate(since, d('2027-01-08')), isFalse);
      expect(AutomaticBackups.isLate(since, d('2027-01-09')), isTrue);
      expect(AutomaticBackups.isLate(null, d('2027-01-09')), isFalse);
    });

    test('the first day counts, not each failure', () {
      final today = d('2027-01-05');
      expect(AutomaticBackups.waitingSince(null, today), today);
      expect(
        AutomaticBackups.waitingSince(d('2027-01-02'), today),
        d('2027-01-02'),
      );
      // The phone's date was wrong.
      expect(AutomaticBackups.waitingSince(d('2030-01-01'), today), today);
    });
  });
}
