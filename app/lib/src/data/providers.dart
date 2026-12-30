import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:revizo_core/revizo_core.dart';
import 'package:revizo_data/revizo_data.dart';

/// The open database. Opened in `main()` and overridden in the
/// [ProviderScope]; tests override it with an in-memory database.
final databaseProvider = Provider<RevizoDatabase>(
  (ref) => throw UnimplementedError('Override in ProviderScope'),
);

final repositoryProvider = Provider<GarageRepository>(
  (ref) => GarageRepository(ref.watch(databaseProvider)),
);

/// Every car, entry and part, again after each change.
final garageProvider = StreamProvider<Garage>(
  (ref) => ref.watch(repositoryProvider).watchGarage(),
);

/// Where today comes from; tests replace it.
final clockProvider = Provider<CalendarDate Function()>(
  (ref) => CalendarDate.today,
);

/// The date and time now, for the automatic backups; tests replace it.
final nowProvider = Provider<DateTime Function()>((ref) => DateTime.now);
