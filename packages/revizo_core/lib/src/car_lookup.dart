import 'calendar_date.dart';
import 'car_makes.dart';

/// The pages a car's page opens in the browser to see the car online
/// (spec 0013, ADR 0010). Only the make and model go in an address: never
/// the plate, the VIN or anything else about the person (R6).
abstract final class CarLookup {
  /// HistoVec's home page: the owner gets the report there (R2).
  static final histovec = Uri.parse('https://histovec.interieur.gouv.fr/');

  /// L'argus' general pages, when the make is not in the list (R4).
  static final argusSheets = Uri.parse(
    'https://www.largus.fr/fiche-technique.html',
  );
  static final argusPrices = Uri.parse(
    'https://www.largus.fr/cote/voitures-particulieres.html',
  );

  /// How old a car L'argus still covers, in years (R7).
  static const argusMaxAge = 15;

  /// Whether L'argus covers a car first registered on [firstRegistration]
  /// [today]: not once it is more than 15 years old, that is from the day
  /// after its 15th anniversary. An unknown date is covered (R7).
  static bool argusCovers({
    required CalendarDate? firstRegistration,
    required CalendarDate today,
  }) =>
      firstRegistration == null ||
      today <= firstRegistration.addMonths(12 * argusMaxAge);

  /// Names that L'argus writes differently from the list of spec 0009,
  /// list name to L'argus' name (R3). Filled when people report a wrong
  /// link: agents do not crawl L'argus to check (ADR 0010).
  static const argusNames = <String, String>{};

  /// L'argus' technical sheet of [make] and [model]: the model's page,
  /// or the make's when the model is not in the list, or the general page
  /// when the make is not either (R3, R4).
  static Uri argusSheet({required String make, required String model}) {
    final listed = _listed(make, model);
    return switch (listed) {
      (make: final make?, model: final model?) => _argus([
        'fiche-technique',
        make,
        '$model.html',
      ]),
      (make: final make?, model: null) => _argus([
        'fiche-technique',
        '$make.html',
      ]),
      _ => argusSheets,
    };
  }

  /// L'argus' price guide of [make] and [model]: the model's page, or
  /// the general page (R3, R4).
  static Uri argusPrice({required String make, required String model}) {
    final listed = _listed(make, model);
    return switch (listed) {
      (make: final make?, model: final model?) => _argus([
        'cote',
        'voitures-particulieres',
        make,
        '$model.html',
      ]),
      _ => argusPrices,
    };
  }

  /// Whether the make, and the model, are in the list, and their names as
  /// L'argus writes them.
  static ({String? make, String? model}) _listed(String make, String model) {
    final listed = CarMakes.named(make.trim());
    if (listed == null) return (make: null, model: null);
    // A generation opens its family's page (spec 0015, R5).
    final family = listed.familyOf(model.trim());
    return (
      make: _argusName(listed.name),
      model: family == null ? null : _argusName(family),
    );
  }

  static String _argusName(String name) => argusNames[name] ?? name;

  /// Path segments are URL-encoded: "Citroën" becomes "Citro%C3%ABn".
  static Uri _argus(List<String> segments) =>
      Uri(scheme: 'https', host: 'www.largus.fr', pathSegments: segments);
}
