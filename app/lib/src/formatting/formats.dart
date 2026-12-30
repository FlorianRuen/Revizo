import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:revizo_core/revizo_core.dart';

String _locale(BuildContext context) =>
    Localizations.localeOf(context).toLanguageTag();

// French groups thousands with a narrow no-break space (U+202F), which the
// fallback font draws almost without width: a no-break space keeps the gap.
String _spaces(String text) => text.replaceAll('\u202F', '\u00A0');

/// "84,200 km" / "84 200 km".
String formatMileage(BuildContext context, int kilometres) =>
    formatMileageIn(_locale(context), kilometres);

/// [formatMileage] in [locale], away from a widget: notifications.
String formatMileageIn(String locale, int kilometres) =>
    '${_spaces(NumberFormat.decimalPattern(locale).format(kilometres))}\u00A0km';

/// A mileage as typed in a field: "84200" grouped as the language does.
String formatMileageInput(BuildContext context, int kilometres) =>
    _spaces(NumberFormat.decimalPattern(_locale(context)).format(kilometres));

/// A whole number, grouped as the language does: "1,000" / "1 000".
String formatWhole(BuildContext context, int value) =>
    _spaces(NumberFormat.decimalPattern(_locale(context)).format(value));

/// "€89.90" / "89,90 €".
String formatMoney(BuildContext context, Money money) =>
    formatMoneyIn(_locale(context), money);

/// [formatMoney] in [locale], away from a widget: the PDF history.
String formatMoneyIn(String locale, Money money) => _spaces(
  NumberFormat.simpleCurrency(
    locale: locale,
    name: money.currency.code,
    decimalDigits: money.currency.decimals,
  ).format(money.minor / money.currency.minorPerMajor),
);

/// A cost as typed in a field: "89,90" / "89.90".
String formatMoneyInput(BuildContext context, Money money) {
  final format = NumberFormat.decimalPatternDigits(
    locale: _locale(context),
    decimalDigits: money.currency.decimals,
  );
  return _spaces(format.format(money.minor / money.currency.minorPerMajor));
}

DateTime _asDateTime(CalendarDate date) =>
    DateTime(date.year, date.month, date.day);

/// "Mar 2, 2026" / "2 mars 2026".
String formatDate(BuildContext context, CalendarDate date) =>
    formatDateIn(_locale(context), date);

/// [formatDate] in [locale], away from a widget: notifications.
String formatDateIn(String locale, CalendarDate date) =>
    DateFormat.yMMMd(locale).format(_asDateTime(date));

/// "March 2026" / "mars 2026".
String formatMonthYear(BuildContext context, CalendarDate date) =>
    DateFormat.yMMMM(_locale(context)).format(_asDateTime(date));

/// "Mar 2026" / "mars 2026", for chart axes.
String formatShortMonthYear(BuildContext context, CalendarDate date) =>
    DateFormat.yMMM(_locale(context)).format(_asDateTime(date));

/// "December 30, 2026" / "30 décembre 2026".
String formatLongDate(BuildContext context, CalendarDate date) =>
    DateFormat.yMMMMd(_locale(context)).format(_asDateTime(date));

/// "18:42", in every language.
String formatTime(BuildContext context, DateTime at) =>
    DateFormat.Hm(_locale(context)).format(at);
