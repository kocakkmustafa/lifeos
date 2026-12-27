/// L2-080 — what the words of a correction ("make yesterday's coffee 3 euros",
/// "change Netflix to Netflix family") say about ONE saved record, by rules on
/// the device. It reads and decides nothing else: which record is meant is
/// asked elsewhere, and nothing is written here.
///
/// A value is given only when the words say it in one way. A number nobody can
/// place, a second number, another unit or another currency give nothing, so
/// the form opens as the record stands. The day in the words tells which
/// record is meant; it never moves the record.
library;

import 'package:lifeos/application/story/kinds/expense_kind.dart'
    show fromMinor, toMinor;
import 'package:lifeos/application/story/story_kind_support.dart' show storyDay;
import 'package:lifeos/domain/compute/quick_capture_numbers.dart'
    show readGroupedNumbers;
import 'package:lifeos/domain/compute/quick_capture_parser.dart'
    show captureDayOf, captureExplicitCurrencyCode;
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_pipeline.dart' show storyContextOf;
import 'package:lifeos/domain/story/story_types.dart';

/// The words of a correction, read once per kind and currency.
class CorrectionWords {
  CorrectionWords(
    String words, {
    required this.ownerRef,
    required this.now,
    this.appLanguage,
  }) : text = _plainDigits(words.trim());

  final String text;
  final String ownerRef;
  final DateTime now;
  final String? appLanguage;

  final _contexts = <String?, StoryContext>{};
  final _readings = <(String, String?), List<Proposal>>{};

  /// The context of the words with every change part offered as a record: the
  /// kinds read records only.
  StoryContext _context(String? currency) => _contexts.putIfAbsent(
    currency,
    () {
      final ctx = storyContextOf(
        StoryInput(
          inputId: 'history',
          text: text,
          ownerRef: ownerRef,
          writtenAt: now,
          appLanguage: appLanguage,
          profileCurrency: currency,
        ),
        now,
      );
      RoutedPart read(RoutedPart p) => p.route == MessageRoute.change
          ? RoutedPart(p.text, MessageRoute.record, p.language, day: p.day)
          : p;
      return StoryContext(
        input: ctx.input,
        routed: RoutedMessage(ctx.routed.text, [
          for (final p in ctx.routed.parts) read(p),
        ], ctx.routed.language),
        parts: [
          for (final p in ctx.parts) StoryPart(read(p.part), p.index, p.start),
        ],
        days: ctx.days,
        now: ctx.now,
        dayOf: ctx.dayOf,
      );
    },
  );

  /// The words order a change, by the one router.
  late final bool isChange = routeMessage(
    text,
    appLanguage: appLanguage,
    now: now,
  ).has(MessageRoute.change);

  String get language => _context(null).routed.language;

  /// What [kind] itself reads from the words.
  List<Proposal> readings(StoryKind kind, {String? currency}) =>
      _readings.putIfAbsent((kind.id, currency), () {
        final ctx = _context(currency);
        return [
          for (final part in ctx.parts)
            if (part.route == MessageRoute.record)
              for (final p in kind.propose(part, ctx))
                if (p.kindId == kind.id) p,
        ];
      });

  /// The new values for the record that holds [saved]; [editable] as the form
  /// offers them (null = its amounts, numbers and texts).
  Map<String, Object?> valuesFor(
    Proposal saved,
    StoryKind kind, {
    Set<String>? editable,
  }) {
    final fields = [
      for (final f in saved.fields)
        if (f.key != 'day' &&
            (editable?.contains(f.key) ??
                (f.spec is MoneySpec ||
                    f.spec is QuantitySpec ||
                    f.spec is TextSpec)))
          f,
    ];
    final currency = [
      for (final f in saved.fields)
        if (f.value case final Money m) m.currency,
    ].firstOrNull;
    final read = _read(fields, saved, kind, currency);
    if (read == null) return const {};
    if (read.isNotEmpty) return read;
    final number = _numbered(fields);
    if (number == null) return const {};
    if (number.isNotEmpty) return number;
    final date = _dated(fields);
    return date.isNotEmpty ? date : _renamed(fields);
  }

  /// The kind's own reading: null when it leaves a number over that is not
  /// the old value (which one is meant is not guessed), empty when it reads
  /// nothing new.
  Map<String, Object?>? _read(
    List<SourcedField> fields,
    Proposal saved,
    StoryKind kind,
    String? currency,
  ) {
    final all = readings(kind, currency: currency);
    if (all.length != 1) return const {};
    final p = all.single;
    final first = text.indexOf(RegExp(r'\d'));
    final out = <String, Object?>{};
    for (final f in fields) {
      final said = p.field(f.key);
      final v = said?.value;
      if (said == null || v == null || said.span == null) continue;
      if (f.spec is TextSpec || v == f.value) continue;
      // "make lunch 350 g": the choice before the number tells which record is
      // meant. Behind it ("15 a year") it belongs to the new value.
      if (f.spec is ChoiceSpec && first >= 0 && said.span!.start < first) {
        continue;
      }
      if (v is Money && v.currency != currency) return null;
      out[f.key] = v;
    }
    if (out.isEmpty) return out;
    final day = _dayAt();
    for (final n in _number.allMatches(text)) {
      final at = SourceSpan(n.start, n.end);
      if (day != null && day.overlaps(at)) continue;
      if (p.fields.any((f) => f.value != null && _covers(f.span, at))) continue;
      final v = _value(n.group(0)!);
      if (v == null || !saved.fields.any((f) => _amount(f) == v)) return null;
    }
    return out;
  }

  static bool _covers(SourceSpan? s, SourceSpan at) =>
      s != null && s.start <= at.start && at.end <= s.end;

  /// The days a sentence names hold digits that are no value.
  SourceSpan? _dayAt() {
    final phrase = _context(null).dayOf(text).phrase.trim();
    final at = phrase.isEmpty ? -1 : text.indexOf(phrase);
    return at < 0 ? null : SourceSpan(at, at + phrase.length);
  }

  /// The numbers of the words, each put into the one field it can belong to by
  /// its unit; null when a number fits nowhere or two fit the same place.
  Map<String, Object?>? _numbered(List<SourcedField> fields) {
    final targets = [
      for (final f in fields)
        if (_amount(f) != null) f,
    ];
    final day = _dayAt();
    final said = day == null
        ? text
        : text.replaceRange(day.start, day.end, ' ' * (day.end - day.start));
    final code = captureExplicitCurrencyCode(said);
    final plain = readGroupedNumbers(
      said,
      currencies: {?code},
      languageCode: language,
    );
    final numbers = _number.allMatches(plain.text).toList();
    if (numbers.isEmpty) return const {};
    if (plain.unclear) return null;
    final out = <String, Object?>{};
    for (final n in numbers) {
      final v = _value(n.group(0)!);
      if (v == null) return null;
      final (unit, times) = _unitAfter(plain.text.substring(n.end));
      final money =
          unit == null &&
          code != null &&
          _hasCurrency(plain.text, n.start, n.end);
      var fits = [
        for (final f in targets)
          if (switch (f.value) {
            Money(:final currency) =>
              unit == null && (code == null || money && code == currency),
            Quantity(unit: final u) => !money && _in(u, v, unit, times) != null,
            _ => false,
          })
            f,
      ];
      // The old value beside the new one ("5 not 4", "from 5 to 4").
      if (fits.any((f) => _amount(f) == _said(f, v, unit, times))) continue;
      // "from 5 to 7 dollars": the currency is said once, at the new value.
      if (fits.isEmpty && unit == null && targets.any((f) => _amount(f) == v)) {
        continue;
      }
      // "12 shares": a count, not the amount of money beside it.
      if (fits.length > 1 && _wordAfter.hasMatch(plain.text.substring(n.end))) {
        fits = [
          for (final f in fits)
            if (f.value case Quantity(unit: 'unit')) f,
        ];
      }
      if (fits.length != 1 || out.containsKey(fits.single.key)) return null;
      final f = fits.single;
      final value = switch (f.value) {
        Money(:final currency) => _moneyOf(v, currency),
        Quantity(unit: final u) => Quantity(_in(u, v, unit, times)!, u),
        _ => null,
      };
      if (value == null) return null;
      out[f.key] = value;
    }
    return out;
  }

  /// A written date ("01.03.2029") for the one date the record holds besides
  /// its own day: a warranty, a next payment. "Yesterday" names the record.
  Map<String, Object?> _dated(List<SourcedField> fields) {
    final dates = [
      for (final f in fields)
        if (f.spec is DaySpec) f,
    ];
    // Read far ahead: a date with its year is the same on any day, and one to
    // come is left open by the day reader.
    final day = captureDayOf(
      text,
      now: DateTime(now.year + 200),
      languageCode: language,
    );
    final date = day.date;
    if (dates.length != 1 || date == null) return const {};
    if (!day.phrase.contains(RegExp(r'\d{4}'))) return const {};
    final f = dates.single, v = storyDay(date);
    return v == f.value ? const {} : {f.key: v};
  }

  /// "<old name> to <new name>" in the order of the language, for the one name
  /// the record holds that stands whole in the words.
  Map<String, Object?> _renamed(List<SourcedField> fields) {
    final hits = <(SourcedField, String)>[];
    for (final f in fields) {
      final v = f.value;
      if (f.spec is! TextSpec || v is! String || v.trim().isEmpty) continue;
      final at = RegExp(
        // Chinese and Japanese write no gap before a name.
        '(?<!(?![\\p{Script=Han}\\p{Script=Hiragana}\\p{Script=Katakana}])'
        '[\\p{L}\\p{N}])${RegExp.escape(v.trim())}',
        unicode: true,
        caseSensitive: false,
      ).firstMatch(text);
      if (at != null) hits.add((f, text.substring(at.end)));
    }
    if (hits.length != 1) return const {};
    final (f, rest) = hits.single;
    final said = rest.replaceFirst(_please, '');
    // A short sentence does not always show its language: its own first, then
    // the others. Each needs its word right behind the whole old name.
    final own = _to[routeBaseLanguage(language)];
    RegExpMatch? m;
    for (final to in [?own, ..._to.values]) {
      m ??= RegExp(to, unicode: true, caseSensitive: false).firstMatch(said);
    }
    final name = m?.group(1)?.replaceAll(_quotes, '').trim() ?? '';
    if (name.isEmpty ||
        name == (f.value as String).trim() ||
        captureDayOf(name, now: now, languageCode: language).dateOnly ||
        RegExp(r'^[\d.,:/%\s-]+$').hasMatch(name) ||
        name.length > (f.spec as TextSpec).maxLength) {
      return const {};
    }
    return {f.key: name};
  }

  static double? _amount(SourcedField f) => switch (f.value) {
    Money(:final minor, :final currency) => fromMinor(minor, currency),
    Quantity(:final value) => value,
    _ => null,
  };

  static double? _said(SourcedField f, double v, String? unit, double times) =>
      switch (f.value) {
        Quantity(unit: final u) => _in(u, v, unit, times),
        _ => v,
      };

  static Money? _moneyOf(double v, String currency) {
    final minor = toMinor(v, currency);
    return minor == null ? null : Money(minor, currency);
  }

  /// [v] said with [unit] in the unit [own] a record keeps; null when the two
  /// do not measure the same. Hours are kept as hours or as minutes.
  static double? _in(String own, double v, String? unit, double times) =>
      unit == null || unit == own
      ? v * times
      : own == 'h' && unit == 'min'
      ? v * times / 60
      : null;
}

/// Digits of another script as plain digits, one for one.
String _plainDigits(String s) => s.replaceAllMapped(RegExp('[٠-٩۰-۹०-९]'), (m) {
  final c = m[0]!.codeUnitAt(0);
  final zero = c >= 0x966
      ? 0x966
      : c >= 0x6f0
      ? 0x6f0
      : 0x660;
  return '${c - zero}';
});

final _number = RegExp(r'(?<![\d.,:])\d+(?:[.,:]\d+)*');

/// null for a time or a date.
double? _value(String s) => RegExp(r'^\d+(?:[.,]\d+)?$').hasMatch(s)
    ? double.tryParse(s.replaceAll(',', '.'))
    : null;

/// The currency of the sentence stands beside this number.
bool _hasCurrency(String text, int start, int end) {
  final before = text.substring(0, start).trimRight();
  final after = text.substring(end).trimLeft();
  final sign = before.isEmpty ? '' : before.substring(before.length - 1);
  final word = RegExp(r'^\S+').firstMatch(after)?.group(0) ?? '';
  return captureExplicitCurrencyCode('${sign}1') != null ||
      captureExplicitCurrencyCode('1 $word') != null;
}

/// Unit words after a number: the unit the kinds keep and its factor. A word
/// that is not here says no unit.
const _units = <(String, String, double)>[
  (
    r'dakika\p{L}*|dakka|dk|dak|minut\p{L}*|mins?|menit|دقيق\p{L}*|دقائق|मिनट|'
        '分钟|分鐘|分|분',
    'min',
    1,
  ),
  (
    r'saat\p{L}*|hours?|hrs?|h|stunden?|std|horas?|heures?|ore|ora|godzin\p{L}*|'
        'jam|ساع\\p{L}*|घंटे|घंटा|小时|小時|時間|시간',
    'min',
    60,
  ),
  (r'kcal|kalori\p{L}*|calori\p{L}*|kalorien|cal', 'kcal', 1),
  (r'kilometre\p{L}*|kilometers?|km', 'km', 1),
  (r'kilogram\p{L}*|kilos?|kilo\p{L}*|kg', 'kg', 1),
  (r'gram\p{L}*|gr|g', 'g', 1),
  (r'cm|santim\p{L}*|centimet\p{L}*', 'cm', 1),
  (r'mmhg', 'mmHg', 1),
  (r'bpm', 'bpm', 1),
  (r'ml|mililitre\p{L}*|millilit\p{L}*', 'ml', 1),
  (r'litre\p{L}*|liters?|litros?|litri|litr\p{L}*|lt|l', 'ml', 1000),
];

final _unitRe = [
  for (final (words, unit, times) in _units)
    (
      RegExp(
        '^\\s*(?:$words)(?![\\p{L}\\p{M}])',
        unicode: true,
        caseSensitive: false,
      ),
      unit,
      times,
    ),
];

(String?, double) _unitAfter(String rest) {
  for (final (re, unit, times) in _unitRe) {
    if (re.hasMatch(rest)) return (unit, times);
  }
  return (null, 1);
}

/// [text] without its numbers and the unit words behind them: what is left can
/// name a record, "30 minutes" can not.
String withoutAmounts(String text) {
  final out = StringBuffer();
  var from = 0;
  for (final n in _number.allMatches(text)) {
    if (n.start < from) continue;
    out.write(text.substring(from, n.start));
    from = n.end;
    for (final (re, _, _) in _unitRe) {
      final m = re.firstMatch(text.substring(from));
      if (m == null) continue;
      from += m.end;
      break;
    }
  }
  return '$out${text.substring(from)}';
}

final _wordAfter = RegExp(r'^\s+\p{L}{2,}', unicode: true);
final _quotes = RegExp('["“”„«»「」『』]');
final _please = RegExp(
  r'(?:,?\s+(?:please|bitte|por favor|per favore|prosze|proszę|lütfen|'
  r"s['’]il (?:te|vous) pla[iî]t))?[.!?。！]*$",
  caseSensitive: false,
);

/// After the old name: how each language says what it becomes.
const _to = <String, String>{
  'en': r'^\s+(?:to|into)\s+(.+)$',
  'de': r'^\s+(?:in|zu|auf)\s+(.+?)(?:\s+(?:um|ändern))?$',
  'es': r'^\s+(?:a|por)\s+(.+)$',
  'fr': r'^\s+(?:en|par|pour)\s+(.+)$',
  'it': r'^\s+(?:in|con)\s+(.+)$',
  'pt': r'^\s+(?:para|por)\s+(.+)$',
  'pl': r'^\s+na\s+(.+)$',
  'id': r'^\s+(?:jadi|menjadi|ke)\s+(.+)$',
  'tr':
      r"^(?:['’]?\p{L}{1,4})?\s+(?:yerine\s+)?(.+?)\s+"
      r'(?:olarak(?:\s+\p{L}+)?|yap\p{L}*)$',
  'ar': r'^\s+(?:إلى|الى)\s+(.+)$',
  'hi': r'^\s+को\s+(.+?)\s+(?:में\s+)?(?:बदल|कर)[\p{L}\p{M}]*(?:\s+\S+)?$',
  'ja': r'^\s*(?:を|から)\s*(.+?)(?:に(?:変|修正|直|し)|へ変).*$',
  'ko': r'^(?:을|를|에서)\s*(.+?)(?:으로|로)\s*(?:바꿔|변경|수정|고쳐).*$',
  'zh': r'^\s*(?:改成|改为|改為|换成|換成)\s*(.+)$',
};
