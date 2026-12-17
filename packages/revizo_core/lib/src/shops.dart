/// Online shops whose search a part reference opens (ADR 0006). No
/// affiliation, no tracking: the address is the shop's public search with
/// the reference, and nothing else.
enum PartShop {
  oscaro('oscaro', 'Oscaro', 'https://www.oscaro.com/search', 'q'),
  autodoc('autodoc', 'Autodoc', 'https://www.auto-doc.fr/search', 'keyword'),
  misterAuto(
    'mister_auto',
    'Mister Auto',
    'https://www.mister-auto.com/nwsearch/',
    'q',
  ),
  amazon('amazon', 'Amazon', 'https://www.amazon.fr/s', 'k'),
  ebay('ebay', 'eBay', 'https://www.ebay.fr/sch/i.html', '_nkw');

  const PartShop(this.key, this.displayName, this._search, this._parameter);

  /// Stable name, stored in the device settings.
  final String key;

  /// The shop's name, the same in every language.
  final String displayName;

  final String _search;
  final String _parameter;

  /// The shop preferred until the person chooses another.
  static const preferredByDefault = PartShop.oscaro;

  /// The search page for [reference], trimmed, spaces collapsed.
  Uri searchUri(String reference) {
    final query = reference.trim().replaceAll(RegExp(r'\s+'), ' ');
    return Uri.parse(_search).replace(queryParameters: {_parameter: query});
  }

  static PartShop fromKey(String? key) => values.firstWhere(
    (shop) => shop.key == key,
    orElse: () => preferredByDefault,
  );
}
