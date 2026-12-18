/// The catalogue of maintenance operations and part types (ADR 0003,
/// spec 0006). The same list serves both: an oil change is an operation,
/// and engine oil the part with the same name.
///
/// [key] is stored: never rename or reuse one. Adding a value needs its
/// icon and its names in both languages in the app.
enum CatalogueItem {
  oilChange('oil_change'),
  oilFilter('oil_filter'),
  airFilter('air_filter'),
  cabinFilter('cabin_filter'),
  fuelFilter('fuel_filter'),
  brakePads('brake_pads'),
  brakeDiscs('brake_discs'),
  tyres('tyres'),
  shockAbsorbers('shock_absorbers'),
  timingBelt('timing_belt'),
  battery('battery'),
  sparkPlugs('spark_plugs'),
  airConditioning('air_conditioning'),
  coolant('coolant'),
  wipers('wipers'),
  bulbs('bulbs'),
  clutch('clutch'),
  roadworthinessTest('roadworthiness_test'),
  other('other');

  const CatalogueItem(this.key);

  /// Stable name, stored in the database and in backups.
  final String key;

  /// Whether it is also a part type, which can have a reference. A
  /// roadworthiness test is not a part.
  bool get isPart => this != roadworthinessTest;

  /// The part types, in catalogue order.
  static List<CatalogueItem> get parts =>
      values.where((item) => item.isPart).toList();

  /// The item stored as [key]; an unknown key, from a newer version,
  /// reads as [other].
  static CatalogueItem fromKey(String key) => values.firstWhere(
    (item) => item.key == key,
    orElse: () => CatalogueItem.other,
  );
}
