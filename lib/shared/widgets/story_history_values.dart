/// L2-080 — the words of one value on a history card, in the words and
/// number form of the app language. A told number keeps all its digits
/// ([lifeExact]); a value of a type this file does not know reads as a plain
/// sentence, never as an object's text.
library;

import 'package:intl/intl.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart'
    show currencyDigits, fromMinor;
import 'package:lifeos/application/story/story_kind_support.dart'
    show parseStoryDay;
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_format.dart';

/// The shown words of [f]; null when it is not shown on the card's line
/// (asked, a free text shown as the person's own words, "none of them").
String? historyValueText(
  SourcedField f, {
  required AppLocalizations s,
  required String locale,
}) {
  final v = f.value;
  if (v == null || v == '') return null;
  // Every kind of field is decided here: a new one breaks the build.
  switch (f.spec) {
    case TextSpec():
      return null;
    case EntitySpec():
      return switch (v) {
        EntityRef(:final label) when label.trim().isNotEmpty => label,
        NoEntity() => null,
        _ => s.storyHistoryValueOther,
      };
    case MoneySpec():
      return v is Money ? _money(v, locale) : s.storyHistoryValueOther;
    case QuantitySpec():
      return v is Quantity ? _quantity(v, s, locale) : s.storyHistoryValueOther;
    case DaySpec():
      final d = v is String && v.length == 10 ? parseStoryDay(v) : null;
      return d == null
          ? s.storyHistoryValueOther
          : _format(DateFormat.yMMMd, locale, d, v as String);
    case TimeSpec():
      final m = v is String ? RegExp(r'^(\d{2}):(\d{2})$').firstMatch(v) : null;
      final hh = m == null ? null : int.parse(m.group(1)!);
      final mm = m == null ? null : int.parse(m.group(2)!);
      if (hh == null || mm == null || hh > 23 || mm > 59) {
        return s.storyHistoryValueOther;
      }
      return _format(
        DateFormat.Hm,
        locale,
        DateTime(2000, 1, 1, hh, mm),
        v as String,
      );
    case ChoiceSpec():
      // An option is a key of the kind; its words come with the strip's
      // words. Never the key itself.
      return s.storyHistoryValueOther;
  }
}

/// [d] by [f] in [locale]; without the date words of the language (not
/// loaded yet) the plain [fallback] the record keeps ('2026-12-23', '07:30').
String _format(
  DateFormat Function(String) f,
  String locale,
  DateTime d,
  String fallback,
) {
  try {
    return f(locale).format(d);
  } on Object {
    return fallback;
  }
}

String _money(Money m, String locale) {
  try {
    return NumberFormat.simpleCurrency(
      locale: locale,
      name: m.currency,
      decimalDigits: currencyDigits(m.currency),
    ).format(fromMinor(m.minor, m.currency));
  } on Object {
    return '${lifeExact(fromMinor(m.minor, m.currency), locale: locale)} '
        '${m.currency}';
  }
}

/// The units a story record keeps: water in millilitres, sleep in hours.
/// Another unit has no words here yet: a plain sentence.
String _quantity(Quantity q, AppLocalizations s, String locale) {
  if (!q.value.isFinite) return s.storyHistoryValueOther;
  final n = lifeExact(q.value, locale: locale);
  return switch (q.unit) {
    'ml' => s.aiSummaryWater(n),
    'h' => s.weeklyValueHours(n),
    _ => s.storyHistoryValueOther,
  };
}
