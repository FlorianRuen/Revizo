// Spec 0030: when a backup is made, what it holds and which files go.
import 'dart:convert';

import 'package:drift/drift.dart' show DatabaseConnection, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revizo/src/backup/automatic_backup.dart';
import 'package:revizo/src/backup/backup_folder.dart';
import 'package:revizo/src/data/providers.dart';
import 'package:revizo/src/settings/app_settings.dart';
import 'package:revizo_core/revizo_core.dart';
import 'package:revizo_data/revizo_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers.dart';
import 'fake_folder.dart';

typedef Keys = AutomaticBackupController;

/// A phone: its garage, its preferences, and a folder that may be shared.
class Phone {
  Phone._(this.folder, this.repository, this.prefs, this._db);

  static Future<Phone> start({
    FakeBackupFolder? folder,
    Map<String, Object> prefs = const {},
    bool withCar = true,
  }) async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    SharedPreferences.setMockInitialValues(prefs);
    final db = RevizoDatabase(DatabaseConnection(NativeDatabase.memory()));
    addTearDown(db.close);
    final phone = Phone._(
      folder ?? FakeBackupFolder(),
      GarageRepository(db),
      await SharedPreferences.getInstance(),
      db,
    )..open();
    if (withCar) {
      await phone.repository.saveVehicle(clio());
      await phone.repository.savePart(oilFilter());
      await phone.repository.saveEntry(oilChange());
    }
    return phone;
  }

  final FakeBackupFolder folder;
  final GarageRepository repository;
  final SharedPreferences prefs;
  final RevizoDatabase _db;
  late ProviderContainer _container;
  DateTime now = DateTime(2026, 12, 30, 18, 42);

  /// Starts Revizo, or starts it again with what it kept.
  void open() {
    _container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        databaseProvider.overrideWithValue(_db),
        nowProvider.overrideWithValue(() => now),
        backupFolderProvider.overrideWithValue(folder),
      ],
    );
    addTearDown(_container.dispose);
  }

  AutomaticBackupController get controller =>
      _container.read(automaticBackupProvider.notifier);
  AutomaticBackup get state => _container.read(automaticBackupProvider);

  Future<FolderChoice> choose([ChosenFolder chosen = FakeBackupFolder.drive]) {
    folder.toChoose = chosen;
    return controller.choose();
  }

  /// Leaves the app at [at].
  Future<void> leave([DateTime? at]) {
    if (at != null) now = at;
    controller.backUp();
    return controller.idle();
  }

  Future<void> drive(int mileage) =>
      repository.saveVehicle(clio(mileage: mileage));
}

void main() {
  late Phone phone;

  group('AC1: a folder chosen (R1, R3, R8)', () {
    test('off by default, and nothing is written', () async {
      phone = await Phone.start();
      expect(phone.state.on, isFalse);
      expect(phone.state.kept, BackupsKept.lastDays);
      await phone.leave();
      expect(phone.folder.folders, isEmpty);
    });

    test(
      'writes a backup at once, named after the time and the phone',
      () async {
        phone = await Phone.start();
        expect(await phone.choose(), FolderChoice.on);
        final code = phone.folder.code!;
        expect(code, matches(RegExp(r'^[0-9a-f]{4}$')));
        expect(phone.folder.names(), [
          'revizo-auto-2026-12-30-1842-$code.json',
        ]);
        expect(phone.state.folder, FakeBackupFolder.drive);
        expect(phone.state.last, DateTime(2026, 12, 30, 18, 42));
        expect(phone.state.waitingSince, isNull);
        expect(phone.state.busy, isFalse);
      },
    );

    test('the file restores everything identically on another phone', () async {
      phone = await Phone.start();
      await phone.repository.saveTest(
        RoadworthinessTest(
          id: 't1',
          vehicleId: 'v1',
          date: CalendarDate(2026, 4, 1),
          mileage: 84900,
          result: RoadworthinessResult.values.first,
          centre: 'Contrôle « Été » 🚗',
        ),
      );
      await phone.choose();
      final garage = await phone.repository.loadGarage();
      final bytes = phone.folder.content(phone.folder.names().single);

      final other = await Phone.start(withCar: false);
      await other.repository.replaceAll(BackupCodec.decode(utf8.decode(bytes)));
      final restored = await other.repository.loadGarage();
      final date = CalendarDate(2026, 12, 30);
      expect(
        BackupCodec.encode(restored, exportedAt: date),
        BackupCodec.encode(garage, exportedAt: date),
      );
      expect(utf8.decode(bytes), BackupCodec.encode(garage, exportedAt: date));
      expect(restored.vehicles.single.nickname, 'Clio');
      expect(restored.entries.single.cost, Money(8900, Currency.eur));
      expect(restored.entries.single.partIds, ['p1']);
      expect(restored.tests.single.centre, 'Contrôle « Été » 🚗');
    });

    test('cancelled: nothing changes', () async {
      phone = await Phone.start();
      expect(await phone.controller.choose(), FolderChoice.cancelled);
      expect(phone.state.on, isFalse);
    });

    test('with no car, an empty file is written and deleted', () async {
      phone = await Phone.start(withCar: false);
      expect(await phone.choose(), FolderChoice.on);
      expect(phone.folder.created, 1);
      expect(phone.folder.names(), isEmpty);
      expect(phone.state.last, isNull);
      // The first car, then: a backup.
      await phone.drive(1000);
      await phone.leave();
      expect(phone.folder.names(), hasLength(1));
    });

    test('kept when Revizo starts again', () async {
      phone = await Phone.start();
      await phone.choose();
      await phone.controller.setKept(BackupsKept.onlyLatest);
      phone.open();
      expect(phone.state.folder!.uri, FakeBackupFolder.drive.uri);
      expect(phone.state.folder!.name, 'Revizo');
      expect(phone.state.folder!.app, 'Google Drive');
      expect(phone.state.folder!.onPhone, isFalse);
      expect(phone.state.last, DateTime(2026, 12, 30, 18, 42));
      expect(phone.state.kept, BackupsKept.onlyLatest);
    });

    test(
      'an app that refuses or empties the first file gets another try',
      () async {
        phone = await Phone.start();
        phone.folder.refuses = 1;
        expect(await phone.choose(), FolderChoice.on);
        await phone.controller.turnOff();
        phone.folder.leavesEmpty = 1;
        phone.now = DateTime(2026, 12, 30, 19);
        expect(await phone.choose(), FolderChoice.on);
        expect(phone.folder.names(), hasLength(1));
        expect(phone.folder.content(phone.folder.names().single), isNotEmpty);
      },
    );
  });

  group('AC2: a folder that cannot be written to (R3, R4)', () {
    test(
      'leaves it off, gives the access back, leaves no empty file',
      () async {
        phone = await Phone.start();
        phone.folder.leavesEmpty = 9;
        expect(await phone.choose(), FolderChoice.refused);
        expect(phone.state.on, isFalse);
        expect(phone.state.busy, isFalse);
        expect(phone.folder.released, [FakeBackupFolder.drive.uri]);
        expect(phone.folder.names(), isEmpty);
      },
    );

    test('no app can show the picker', () async {
      phone = await Phone.start();
      phone.folder.noPicker = true;
      expect(await phone.controller.choose(), FolderChoice.refused);
      expect(phone.state.on, isFalse);
    });

    test(
      'with no car: files that cannot be deleted refuse the folder',
      () async {
        phone = await Phone.start(withCar: false);
        phone.folder.deleteFails = true;
        expect(await phone.choose(), FolderChoice.refused);
        expect(phone.state.on, isFalse);
      },
    );

    test('keeps the previous folder', () async {
      phone = await Phone.start();
      await phone.choose();
      phone.folder.refuses = 9;
      expect(await phone.choose(FakeBackupFolder.phone), FolderChoice.refused);
      expect(phone.state.folder, FakeBackupFolder.drive);
      expect(phone.state.last, isNotNull);
      expect(phone.folder.access, {FakeBackupFolder.drive.uri});
      // The same folder again, refused this time: its access stays.
      phone.folder.refuses = 9;
      expect(await phone.choose(), FolderChoice.refused);
      expect(phone.folder.access, {FakeBackupFolder.drive.uri});
      phone.folder.toChoose = null;
      expect(await phone.controller.choose(), FolderChoice.cancelled);
      expect(phone.state.folder, FakeBackupFolder.drive);
    });

    test('a new folder that works takes its place', () async {
      phone = await Phone.start();
      await phone.choose();
      final before = phone.folder.names();
      expect(await phone.choose(FakeBackupFolder.phone), FolderChoice.on);
      expect(phone.state.folder, FakeBackupFolder.phone);
      expect(phone.folder.access, {FakeBackupFolder.phone.uri});
      expect(phone.folder.names(FakeBackupFolder.phone), hasLength(1));
      expect(phone.folder.names(), before);
    });
  });

  group('AC3: leaving the app (R5, R7)', () {
    test('a file after a change, none without', () async {
      phone = await Phone.start();
      await phone.choose();
      await phone.leave(DateTime(2026, 12, 31, 9));
      expect(phone.folder.created, 1);
      await phone.drive(85000);
      await phone.leave(DateTime(2027, 1, 2, 9));
      expect(phone.folder.created, 2);
      expect(phone.state.last, DateTime(2027, 1, 2, 9));
      // Opened and left again.
      await phone.leave(DateTime(2027, 1, 3, 9));
      phone.open();
      await phone.leave(DateTime(2027, 1, 4, 9));
      expect(phone.folder.created, 2);
    });

    test('an empty garage never takes the place of a full one', () async {
      phone = await Phone.start();
      await phone.choose();
      final before = phone.folder.names();
      await phone.controller.setKept(BackupsKept.onlyLatest);
      await phone.repository.eraseEverything();
      await phone.leave(DateTime(2027, 1, 2, 9));
      expect(phone.folder.names(), before);
      expect(phone.state.waitingSince, isNull);
    });

    test('left twice at once: one file', () async {
      phone = await Phone.start();
      await phone.choose();
      await phone.drive(85000);
      phone.controller.backUp();
      await phone.leave(DateTime(2027, 1, 2, 9));
      expect(phone.folder.created, 2);
    });

    test('a change during a backup is in the next one', () async {
      phone = await Phone.start();
      await phone.choose();
      await phone.drive(85000);
      phone.folder.beforeWrite = () async {
        phone.folder.beforeWrite = null;
        await phone.drive(86000);
        phone.controller.backUp();
      };
      await phone.leave(DateTime(2027, 1, 2, 9));
      expect(phone.folder.created, 3);
    });
  });

  group('AC4: the files deleted (R10)', () {
    test('5 days, the latest of each, and nobody else’s', () async {
      phone = await Phone.start();
      phone.folder
        ..put('revizo-auto-2020-01-01-1000-c20e.json')
        ..put('revizo-backup-2020-01-01.json')
        ..put('holidays.jpg');
      await phone.choose();
      final code = phone.folder.code!;
      var mileage = 84200;
      Future<void> change(DateTime at) async {
        await phone.drive(mileage += 100);
        await phone.leave(at);
      }

      await change(DateTime(2026, 12, 30, 21, 10));
      for (final day in [2, 4, 5, 6]) {
        await change(DateTime(2027, 1, day, 9));
      }
      final others = ['holidays.jpg', 'revizo-auto-2020-01-01-1000-c20e.json'];
      expect(phone.folder.names(), [
        ...others,
        'revizo-auto-2026-12-30-2110-$code.json',
        for (final day in [2, 4, 5, 6])
          'revizo-auto-2027-01-0$day-0900-$code.json',
        'revizo-backup-2020-01-01.json',
      ]);
      await change(DateTime(2027, 1, 9, 9));
      expect(phone.folder.names(), [
        ...others,
        for (final day in [2, 4, 5, 6, 9])
          'revizo-auto-2027-01-0$day-0900-$code.json',
        'revizo-backup-2020-01-01.json',
      ]);
      // Only the latest: from the next backup.
      await phone.controller.setKept(BackupsKept.onlyLatest);
      expect(phone.folder.names(), hasLength(8));
      await change(DateTime(2027, 1, 10, 9));
      expect(phone.folder.names(), [
        ...others,
        'revizo-auto-2027-01-10-0900-$code.json',
        'revizo-backup-2020-01-01.json',
      ]);
    });

    test(
      'an old file that cannot be deleted does not spoil the backup',
      () async {
        phone = await Phone.start();
        await phone.choose();
        phone.folder.deleteFails = true;
        await phone.drive(85000);
        await phone.leave(DateTime(2026, 12, 30, 21, 10));
        expect(phone.state.last, DateTime(2026, 12, 30, 21, 10));
        expect(phone.state.waitingSince, isNull);
        expect(phone.folder.names(), hasLength(2));
      },
    );
  });

  group('AC5: an incomplete file (R9)', () {
    for (final (what, spoil) in <(String, void Function(FakeBackupFolder))>[
      ('left empty', (folder) => folder.leavesEmpty = 1),
      ('cut in half', (folder) => folder.cutsInHalf = 1),
      ('that cannot be read back', (folder) => folder.readFails = true),
      ('refused', (folder) => folder.refuses = 1),
    ]) {
      test('$what does not count and deletes nothing', () async {
        phone = await Phone.start();
        await phone.controller.setKept(BackupsKept.onlyLatest);
        await phone.choose();
        final good = phone.folder.names().single;
        final bytes = phone.folder.content(good);
        await phone.drive(85000);
        spoil(phone.folder);
        await phone.leave(DateTime(2027, 1, 2, 9));
        expect(phone.folder.names(), contains(good));
        expect(phone.folder.content(good), bytes);
        expect(phone.state.last, DateTime(2026, 12, 30, 18, 42));
        expect(phone.state.waitingSince, CalendarDate(2027, 1, 2));
      });
    }

    test(
      'cut short: deleted at the next opening, and a new one written',
      () async {
        phone = await Phone.start();
        await phone.choose();
        await phone.drive(85000);
        phone.folder.leavesEmpty = 1;
        await phone.leave(DateTime(2026, 12, 30, 21, 10));
        expect(phone.folder.names(), hasLength(2));
        phone.open();
        await phone.leave(DateTime(2026, 12, 31, 8));
        final code = phone.folder.code!;
        // The good file of the 30th stays, though an incomplete one was later.
        expect(phone.folder.names(), [
          'revizo-auto-2026-12-30-1842-$code.json',
          'revizo-auto-2026-12-31-0800-$code.json',
        ]);
        expect(phone.state.waitingSince, isNull);
      },
    );

    test('Revizo stopped while writing: seen at the next opening', () async {
      phone = await Phone.start();
      await phone.choose();
      await phone.drive(85000);
      Map<String, Object>? kept;
      phone.folder.beforeWrite = () async => kept ??= {
        for (final key in phone.prefs.getKeys()) key: phone.prefs.get(key)!,
      };
      phone.folder.leavesEmpty = 1;
      await phone.leave(DateTime(2027, 1, 2, 9));
      // What the phone had kept when Android stopped the app.
      final again = await Phone.start(folder: phone.folder, prefs: kept!);
      await again.drive(85000);
      expect(again.state.waitingSince, CalendarDate(2027, 1, 2));
      await again.leave(DateTime(2027, 1, 3, 9));
      expect(again.state.waitingSince, isNull);
      expect(phone.folder.names(), hasLength(2));
      for (final name in phone.folder.names()) {
        expect(phone.folder.content(name), isNotEmpty);
      }
    });

    test(
      'sent later by its app: it stays, as a backup like the others',
      () async {
        phone = await Phone.start();
        await phone.choose();
        await phone.drive(85000);
        phone.folder.readFails = true;
        await phone.leave(DateTime(2027, 1, 2, 9));
        phone.folder.readFails = false;
        await phone.drive(86000);
        await phone.leave(DateTime(2027, 1, 3, 9));
        expect(phone.folder.names(), hasLength(3));
      },
    );

    test(
      'turned off while writing: what the write says no longer matters',
      () async {
        phone = await Phone.start();
        await phone.choose();
        await phone.drive(85000);
        phone.folder.beforeWrite = () async {
          phone.folder.beforeWrite = null;
          await phone.controller.turnOff();
        };
        await phone.leave(DateTime(2027, 1, 2, 9));
        expect(phone.state.on, isFalse);
        expect(phone.state.waitingSince, isNull);
        expect(phone.state.last, isNull);
        expect(phone.prefs.getString(Keys.folderKey), isNull);
      },
    );
  });

  group('AC6: when it does not work (R11, R12)', () {
    test(
      'not confirmed at once, late after 7 days, gone once it works',
      () async {
        phone = await Phone.start();
        await phone.choose();
        phone.folder.access.clear();
        await phone.leave(DateTime(2027, 1, 1, 9));
        expect(phone.state.waitingSince, isNull, reason: 'nothing changed');
        await phone.drive(85000);
        await phone.leave(DateTime(2027, 1, 2, 9));
        await phone.leave(DateTime(2027, 1, 8, 9));
        expect(phone.state.waitingSince, CalendarDate(2027, 1, 2));
        expect(phone.state.isLate(CalendarDate(2027, 1, 8)), isFalse);
        expect(phone.state.isLate(CalendarDate(2027, 1, 9)), isTrue);
        expect(phone.state.missingSince, CalendarDate(2026, 12, 30));
        phone.open();
        expect(phone.state.isLate(CalendarDate(2027, 1, 9)), isTrue);
        phone.folder.access.add(FakeBackupFolder.drive.uri);
        await phone.leave(DateTime(2027, 1, 9, 9));
        expect(phone.state.waitingSince, isNull);
        expect(phone.state.last, DateTime(2027, 1, 9, 9));
      },
    );

    test('never a backup: the date of the first change', () async {
      phone = await Phone.start(withCar: false);
      await phone.choose();
      phone.folder.access.clear();
      await phone.drive(1000);
      await phone.leave(DateTime(2027, 1, 2, 9));
      expect(phone.state.missingSince, CalendarDate(2027, 1, 2));
    });
  });

  group('AC7: Turn off and Reset everything (R4, R14)', () {
    test('Turn off gives the access back and leaves the files', () async {
      phone = await Phone.start();
      await phone.choose();
      final files = phone.folder.names();
      final code = phone.folder.code;
      await phone.controller.turnOff();
      expect(phone.state.on, isFalse);
      expect(phone.folder.access, isEmpty);
      expect(phone.folder.names(), files);
      await phone.drive(85000);
      await phone.leave();
      expect(phone.folder.names(), files);
      phone.open();
      expect(phone.state.on, isFalse);
      // On again: still the same phone.
      phone.now = DateTime(2026, 12, 30, 21, 10);
      await phone.choose();
      expect(phone.folder.code, code);
      expect(phone.folder.names(), ['revizo-auto-2026-12-30-2110-$code.json']);
    });

    test('Reset everything also forgets the code', () async {
      phone = await Phone.start();
      await phone.choose();
      await phone.controller.setKept(BackupsKept.onlyLatest);
      final files = phone.folder.names();
      await phone.controller.reset();
      expect(phone.state.on, isFalse);
      expect(phone.state.kept, BackupsKept.lastDays);
      expect(phone.folder.access, isEmpty);
      expect(phone.folder.code, isNull);
      expect(phone.folder.names(), files);
      expect(
        phone.prefs.getKeys().where((key) => key.startsWith('autoBackup')),
        isEmpty,
      );
    });
  });

  test(
    'settings moved to a new phone: not confirmed, and a new code',
    () async {
      phone = await Phone.start();
      await phone.choose();
      final code = phone.folder.code;
      final moved = await Phone.start(
        prefs: {
          for (final key in phone.prefs.getKeys()) key: phone.prefs.get(key)!,
        },
      );
      moved.folder.folders.addAll(phone.folder.folders);
      // The same cars, but no access and no code of its own.
      await moved.leave(DateTime(2027, 1, 2, 9));
      expect(moved.state.waitingSince, CalendarDate(2027, 1, 2));
      await moved.leave(DateTime(2027, 1, 3, 9));
      expect(moved.state.waitingSince, CalendarDate(2027, 1, 2));
      await moved.controller.setKept(BackupsKept.onlyLatest);
      expect(await moved.choose(), FolderChoice.on);
      expect(moved.folder.code, isNot(code));
      // The old phone's file is still there.
      expect(
        moved.folder.names(),
        contains('revizo-auto-2026-12-30-1842-$code.json'),
      );
    },
  );

  // Found by a review before the release: each one lost a backup, a file or
  // the folder.
  group('no good backup and nobody else’s file is lost', () {
    test('a damaged code is drawn again, and other files stay', () async {
      phone = await Phone.start();
      phone.folder
        ..code = ''
        ..put('holidays.jpg', [1])
        ..put('notes.txt', [2]);
      await phone.choose();
      expect(phone.folder.code, matches(RegExp(r'^[0-9a-f]{4}$')));
      phone.folder
        ..code = ''
        ..refuses = 1;
      await phone.drive(85000);
      await phone.leave(DateTime(2027, 1, 2, 9));
      await phone.leave(DateTime(2027, 1, 3, 9));
      expect(phone.state.waitingSince, isNull);
      expect(phone.folder.names(), containsAll(['holidays.jpg', 'notes.txt']));
    });

    test('many failures in a row leave every good file', () async {
      phone = await Phone.start();
      await phone.choose();
      var mileage = 85000;
      for (final day in [2, 3, 4, 5]) {
        await phone.drive(mileage += 100);
        await phone.leave(DateTime(2027, 1, day, 9));
      }
      final good = phone.folder.names();
      expect(good, hasLength(5));
      await phone.drive(mileage += 100);
      for (var day = 6; day < 16; day++) {
        for (final hour in [8, 12, 16, 20]) {
          phone.folder.leavesEmpty = 1;
          await phone.leave(DateTime(2027, 1, day, hour));
        }
      }
      expect(phone.folder.names(), containsAll(good));
      await phone.leave(DateTime(2027, 1, 16, 9));
      // One day more: only the oldest good file goes, and the empty ones.
      expect(phone.folder.names(), [
        ...good.skip(1),
        'revizo-auto-2027-01-16-0900-${phone.folder.code}.json',
      ]);
    });

    test('back to the first folder at once: its access stays', () async {
      phone = await Phone.start();
      await phone.choose();
      // Asked again before the first change ends: it waits its turn.
      FolderChoice? tooSoon;
      phone.folder.beforeWrite = () async {
        phone.folder.beforeWrite = null;
        tooSoon = await phone.controller.choose();
      };
      expect(await phone.choose(FakeBackupFolder.phone), FolderChoice.on);
      expect(tooSoon, FolderChoice.cancelled);
      expect(await phone.choose(), FolderChoice.on);
      expect(phone.state.folder, FakeBackupFolder.drive);
      expect(phone.folder.access, {FakeBackupFolder.drive.uri});
    });

    test('Reset everything during the first backup: off it stays', () async {
      phone = await Phone.start();
      phone.folder.beforeWrite = () async {
        phone.folder.beforeWrite = null;
        await phone.controller.reset();
      };
      expect(await phone.choose(), FolderChoice.cancelled);
      expect(phone.state.on, isFalse);
      expect(phone.state.busy, isFalse);
      expect(phone.folder.access, isEmpty);
      expect(phone.folder.code, isNull);
      expect(phone.prefs.getString(Keys.folderKey), isNull);
    });

    test(
      'one that stays unreadable never replaces the good file of its day',
      () async {
        phone = await Phone.start();
        await phone.choose();
        final code = phone.folder.code!;
        final good = 'revizo-auto-2026-12-30-1842-$code.json';
        final doubtful = 'revizo-auto-2026-12-30-2110-$code.json';
        phone.folder.unreadable.add(doubtful);
        await phone.drive(85000);
        await phone.leave(DateTime(2026, 12, 30, 21, 10));
        await phone.leave(DateTime(2026, 12, 31, 8));
        expect(phone.state.last, DateTime(2026, 12, 31, 8));
        expect(phone.folder.names(), [
          good,
          doubtful,
          'revizo-auto-2026-12-31-0800-$code.json',
        ]);
      },
    );

    test('an old file that cannot be read does not hold the new one', () async {
      phone = await Phone.start();
      await phone.choose();
      final stuck = 'revizo-auto-2026-12-29-1000-${phone.folder.code}.json';
      phone.folder
        ..put(stuck)
        ..unreadable.add(stuck);
      await phone.drive(85000);
      await phone.leave(DateTime(2027, 1, 2, 9));
      expect(phone.state.last, DateTime(2027, 1, 2, 9));
      expect(phone.folder.names(), hasLength(3));
    });

    test('the folder is kept as a whole, never half of it', () async {
      phone = await Phone.start();
      await phone.choose();
      final keys = phone.prefs.getKeys().where(
        (key) => key.startsWith('autoBackup'),
      );
      expect(keys, {Keys.folderKey, Keys.confirmedKey});
      await phone.prefs.setString(Keys.folderKey, '{"uri":');
      phone.open();
      expect(phone.state.on, isFalse);
    });

    test('an empty file of the same minute goes, the good one stays', () async {
      phone = await Phone.start();
      phone.folder.leavesEmpty = 1;
      await phone.choose();
      final name = phone.folder.names().single;
      expect(phone.folder.content(name), isNotEmpty);
    });

    test('a test file and an access left behind are cleaned up', () async {
      phone = await Phone.start();
      await phone.choose();
      phone.folder
        ..put('revizo-auto-test-${phone.folder.code}.json')
        ..access.add(FakeBackupFolder.phone.uri);
      phone.open();
      await phone.controller.opened();
      expect(phone.folder.access, {FakeBackupFolder.drive.uri});
      await phone.drive(85000);
      await phone.leave(DateTime(2027, 1, 2, 9));
      expect(phone.folder.names(), hasLength(2));
      expect(phone.folder.names(), everyElement(startsWith('revizo-auto-202')));
    });
  });
}
