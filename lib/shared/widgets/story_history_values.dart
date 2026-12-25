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

/// The words of option [option] of field [field] of [kindId]; null = none.
typedef StoryOptionWords =
    String? Function(
      AppLocalizations l,
      String locale,
      String kindId,
      String field,
      FieldSpec? spec,
      String option,
    );

/// [q] with its number for the language and its unit in words.
typedef StoryQuantityWords =
    String Function(AppLocalizations l, String locale, Quantity q);

/// The strip's own words of options and units, bound at start
/// (`correction_learning_binding.dart`), so this shared layer reads them
/// without depending on the strip. Unbound = the history card's plain
/// sentence, and no rule is offered.
abstract final class StoryValueWordPorts {
  static StoryOptionWords? option;
  static StoryQuantityWords? quantity;
}

/// The shown words of [f]; null when it is not shown on the card's line
/// (asked, a free text shown as the person's own words, "none of them").
///
/// [kindId] (the record's kind) lets an option of the kind read by its own
/// label; without it only a name the person gave reads.
String? historyValueText(
  SourcedField f, {
  required AppLocalizations s,
  required String locale,
  String? kindId,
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
        // The option form of a candidate ('entity:<kind>:<id>').
        String() => switch ((f.spec as EntitySpec).valueOf(v)) {
          EntityRef(:final label) when label.trim().isNotEmpty => label,
          NoEntity() => null,
          _ => s.storyHistoryValueOther,
        },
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
    case ChoiceSpec(:final names):
      // An option is a key of the kind: only a name the person gave the
      // thing it stands for is shown, never the key itself.
      final name = v is String ? names[v] : null;
      if (name != null && name.trim().isNotEmpty) return name;
      final label = v is String && kindId != null
          ? StoryValueWordPorts.option?.call(
              s,
              locale,
              kindId,
              f.key,
              f.spec,
              v,
            )
          : null;
      return label != null && label.trim().isNotEmpty
          ? label
          : s.storyHistoryValueOther;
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

/// The units a story record keeps: water in millilitres, sleep in hours
/// (kept as minutes: whole minutes read as hours and minutes, so 400 minutes
/// is "6 h 40 min", never an endless decimal). Another unit has no words
/// here yet: a plain sentence.
String _quantity(Quantity q, AppLocalizations s, String locale) {
  final v = q.value;
  if (!v.isFinite || v < 0) return s.storyHistoryValueOther;
  // lifeExact gives every digit; a number it can only write in exponent
  // form is not shown as such.
  final n = lifeExact(v, locale: locale);
  if (n.contains('e')) return s.storyHistoryValueOther;
  switch (q.unit) {
    case 'ml':
      return s.aiSummaryWater(n);
    case 'h':
      final minutes = v * 60;
      final whole = minutes.roundToDouble();
      // Only the noise of the minutes-to-hours division is taken away.
      if ((minutes - whole).abs() > 1e-9) return s.stripUnitHours(n);
      final hh = whole ~/ 60, mm = (whole % 60).toInt();
      final h = lifeExact(hh, locale: locale);
      final m = lifeExact(mm, locale: locale);
      if (mm == 0) return s.stripUnitHours(h);
      if (hh == 0) return s.stripUnitMinutes(m);
      return '${s.stripUnitHours(h)} ${s.stripUnitMinutes(m)}';
    default:
      return s.storyHistoryValueOther;
  }
}
