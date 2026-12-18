/// What a car runs on.
enum Fuel {
  petrol('petrol'),
  diesel('diesel'),
  hybrid('hybrid'),
  pluginHybrid('plugin_hybrid'),
  electric('electric'),
  lpg('lpg'),
  other('other');

  const Fuel(this.key);

  /// Stable name, stored in the database and in backups.
  final String key;

  static Fuel? fromKey(String? key) {
    if (key == null) return null;
    for (final fuel in values) {
      if (fuel.key == key) return fuel;
    }
    return Fuel.other;
  }
}
