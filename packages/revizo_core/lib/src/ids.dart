import 'package:uuid/uuid.dart';

/// Identifiers for Revizo records.
///
/// Records are UUIDs, never database auto-increments, so that a backup
/// restored on another phone keeps every link between them.
abstract final class RevizoIds {
  static const _uuid = Uuid();

  /// A new random id (UUID v7, ordered by creation time).
  static String newId() => _uuid.v7();
}
