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

/// The name of field [field] of [kindId].
typedef StoryFieldWords =
    String Function(
      AppLocalizations l,
      String locale,
      String kindId,
      String field,
    );

/// The strip's own words of options and units, bound at start
/// (`correction_learning_binding.dart`), so this shared layer reads them
/// without depending on the strip. Unbound = the history card's plain
/// sentence, and no rule is offered.
abstract final class StoryValueWordPorts {
  static StoryOptionWords? option;
  static StoryQuantityWords? quantity;
  static StoryFieldWords? field;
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
      final words = StoryValueWordPorts.quantity?.call(s, locale, q);
      if (words == null || words.trim().isEmpty) {
        return s.storyHistoryValueOther;
      }
      // The strip's words round to three decimals: every digit is put back.
      return words.replaceFirst(
        NumberFormat.decimalPattern(locale).format(v),
        n,
      );
  }
}

/// [v] as a number the form can be typed over: no grouping, the decimal sign
/// of the language.
String formNumber(double v, String locale) {
  final t = v == v.roundToDouble() && v.abs() < 1e15
      ? v.toStringAsFixed(0)
      : v.toString();
  return t.replaceAll('.', _signs(locale).$1);
}

/// The number [raw] says in [locale]; null when it is none. One separator
/// before exactly three digits is read as the language reads it ("1.500" is
/// 1500 in Turkish and 1.5 in English).
double? readFormNumber(String raw, String locale) {
  // Digits of another script count as digits (Arabic 250 is 250).
  var t = String.fromCharCodes([
    for (final c in raw.trim().runes)
      switch (c) {
        >= 0x660 && <= 0x669 => c - 0x660 + 0x30,
        >= 0x6f0 && <= 0x6f9 => c - 0x6f0 + 0x30,
        >= 0x966 && <= 0x96f => c - 0x966 + 0x30,
        >= 0x9e6 && <= 0x9ef => c - 0x9e6 + 0x30,
        0x66b => 0x2e,
        _ => c,
      },
  ]).replaceAll(RegExp(r'[\s\u00a0\u202f\u066c]'), '');
  final (decimal, group) = _signs(locale);
  final grouped = RegExp(r'^[1-9]\d{0,2}([.,])\d{3}(\1\d{3})*$').firstMatch(t);
  if (grouped != null) {
    final sign = grouped.group(1)!;
    final once = sign.allMatches(t).length == 1;
    if (!once || (sign == group && sign != decimal)) {
      t = t.replaceAll(sign, '');
    }
  } else if (t.contains('.') && t.contains(',')) {
    // Both signs: the last one is the decimal sign.
    final last = t.lastIndexOf('.') > t.lastIndexOf(',') ? '.' : ',';
    t = t.replaceAll(last == '.' ? ',' : '.', '');
  }
  t = t.replaceAll(',', '.');
  final n = RegExp(r'^\d+(\.\d+)?$').hasMatch(t) ? double.tryParse(t) : null;
  return n != null && n.isFinite ? n : null;
}

(String, String) _signs(String locale) {
  try {
    final s = NumberFormat.decimalPattern(locale).symbols;
    return (s.DECIMAL_SEP, s.GROUP_SEP);
  } on Object {
    return ('.', ',');
  }
}
