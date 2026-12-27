/// L2-080 — what the words of a correction ("make yesterday's coffee 3 euros",
/// "change Netflix to Netflix family") say about ONE saved record, by rules on
/// the device. It reads and decides nothing else: which record is meant is
/// asked elsewhere, and nothing is written here.
///
/// A value is given only when the words say it in one way. A number counts only
/// when what stands around it is understood: "2 glasses", "2 dollars more",
/// "10%", "5 or 7", another currency or a second number give nothing, so the
/// form opens as the record stands. A number inside a name is no value. The day in the words tells which
/// record is meant; it never moves the record.
library;

import 'package:lifeos/application/story/kinds/expense_kind.dart'
    show fromMinor, toMinor;
import 'package:lifeos/application/story/story_kind_support.dart' show storyDay;
import 'package:lifeos/domain/compute/quick_capture_numbers.dart'
    show readGroupedNumbers;
import 'package:lifeos/domain/compute/quick_capture_parser.dart'
    show
        CaptureType,
        CapturedEntry,
        captureCurrencyMatches,
        captureDayOf,
        captureExplicitCurrencyCode;
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/routing/route_language.dart';
import 'package:lifeos/domain/routing/route_rules.dart';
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
    // The names the record holds are no place to look for a value.
    var plain = text;
    for (final f in saved.fields) {
      final v = switch (f.value) {
        final String v when f.spec is TextSpec => v.trim(),
        EntityRef(:final label) => label.trim(),
        _ => '',
      };
      if (!_letter.hasMatch(withoutAmounts(v))) continue;
      plain = plain.replaceAllMapped(_whole(v), (m) => ' ' * m[0]!.length);
    }
    if (_dayAt() case final day?) {
      plain = plain.replaceRange(
        day.start,
        day.end,
        ' ' * (day.end - day.start),
      );
    }
    final sure =
        !_relative.hasMatch(plain) &&
        !_signed.hasMatch(plain) &&
        _sameCurrency(plain, currency);
    final name = _renamed(fields);
    if (name.isNotEmpty) {
      // "Netflix 4K" is a name; "Cinema 12" could be a name or an amount.
      final n = sure ? _numbered(fields, plain, currency) : null;
      return n == null || n.isEmpty ? name : const {};
    }
    if (!sure) return const {};
    final read = _read(fields, saved, kind, currency, plain);
    if (read == null) return const {};
    if (read.isNotEmpty) return read;
    final number = _numbered(fields, plain, currency);
    if (number == null) return const {};
    return number.isNotEmpty ? number : _dated(fields);
  }

  /// The kind's own reading: null when it leaves a number over that is not
  /// the old value (which one is meant is not guessed), empty when it reads
  /// nothing new.
  Map<String, Object?>? _read(
    List<SourcedField> fields,
    Proposal saved,
    StoryKind kind,
    String? currency,
    String plain,
  ) {
    final all = readings(kind, currency: currency);
    if (all.length != 1) return const {};
    final p = all.single;
    final first = plain.indexOf(RegExp(r'\d'));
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
      // Read out of a name the record holds.
      final at = said.span!;
      if ((v is Money || v is Quantity) &&
          at.end <= plain.length &&
          RegExp(r'\d').hasMatch(text.substring(at.start, at.end)) &&
          !RegExp(r'\d').hasMatch(plain.substring(at.start, at.end))) {
        return null;
      }
      out[f.key] = v;
    }
    if (out.isEmpty) return out;
    final numbers = _number.allMatches(plain).toList();
    for (final (i, n) in numbers.indexed) {
      final at = SourceSpan(n.start, n.end);
      if (p.fields.any((f) => f.value != null && _covers(f.span, at))) continue;
      final v = _value(n.group(0)!);
      if (v == null ||
          !saved.fields.any((f) => _amount(f) == v) ||
          !_besideNew(plain, numbers, i)) {
        return null;
      }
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

  /// The numbers of [said], each put into the one field it can belong to by
  /// its unit; null when a number fits nowhere or two fit the same place.
  Map<String, Object?>? _numbered(
    List<SourcedField> fields,
    String said,
    String? currency,
  ) {
    final targets = [
      for (final f in fields)
        if (_amount(f) != null) f,
    ];
    final code = captureExplicitCurrencyCode(said, profileCurrency: currency);
    final plain = readGroupedNumbers(
      said,
      currencies: {?code},
      languageCode: language,
    );
    final numbers = _number.allMatches(plain.text).toList();
    if (numbers.isEmpty) return const {};
    if (plain.unclear) return null;
    final out = <String, Object?>{};
    for (final (i, n) in numbers.indexed) {
      final v = _value(n.group(0)!);
      if (v == null || _tied.hasMatch(plain.text.substring(0, n.start))) {
        return null;
      }
      final rest = plain.text.substring(n.end);
      final (unit, times) = _unitAfter(rest);
      final money =
          unit == null &&
          code != null &&
          _hasCurrency(plain.text, n.start, n.end, currency);
      // A word nobody knows may be the count of a holding ("12 shares"), never
      // an amount of money or of a unit that has its own words.
      final counted = unit == null && !money && !_understood(rest);
      final fits = [
        for (final f in targets)
          if (switch (f.value) {
            Money() =>
              unit == null &&
                  !counted &&
                  (code == null || money) &&
                  // "1,500" in a currency whose separators nobody tells apart.
                  !RegExp(r'[.,]\d{3}$').hasMatch(n.group(0)!),
            Quantity(unit: final u) =>
              !money &&
                  (!counted || !_ownWords.contains(u)) &&
                  _in(u, v, unit, times) != null,
            _ => false,
          })
            f,
      ];
      // The old value beside the new one ("5 not 4", "from 5 to 4"); its
      // currency may be said once, at the new value.
      if (fits.any((f) => _amount(f) == _said(f, v, unit, times)) ||
          fits.isEmpty && !counted && unit == null && _isOld(targets, v)) {
        if (numbers.length > 1 && !_besideNew(plain.text, numbers, i)) {
          return null;
        }
        continue;
      }
      if (fits.length != 1 || out.containsKey(fits.single.key)) return null;
      // "5, not 4" for a record that holds 5: 4 is what it shall not be.
      if (_denied.hasMatch(plain.text.substring(0, n.start))) return null;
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

  static bool _isOld(List<SourcedField> targets, double v) =>
      targets.any((f) => _amount(f) == v);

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
      final at = _whole(v.trim()).firstMatch(text);
      if (at != null) hits.add((f, text.substring(at.end)));
    }
    if (hits.length != 1) return const {};
    final (f, rest) = hits.single;
    final said = rest.replaceFirst(_please, '');
    // A short sentence does not always show its language: its own and the
    // app's, then those whose own word orders the change in it.
    final own = routeBaseLanguage(language), folded = routeFold(text);
    final order = _changeIn(text, folded);
    if (order.isEmpty && !isChange) return const {};
    RegExpMatch? m;
    for (final lang in {own, routeBaseLanguage(appLanguage), ...order}) {
      final to = _to[lang];
      if (to == null) continue;
      m ??= RegExp(to, unicode: true, caseSensitive: false).firstMatch(said);
    }
    final name = m?.group(1)?.replaceAll(_quotes, '').trim() ?? '';
    if (name.isEmpty ||
        name == (f.value as String).trim() ||
        // A second order or another record in the same words.
        _context(null).parts.length > 1 ||
        _changeIn(name, routeFold(name)).isNotEmpty ||
        RegExp(r'^\P{L}*\d', unicode: true).hasMatch(name) ||
        !_letter.hasMatch(withoutAmounts(name)) ||
        !_sameCurrency(name, null) ||
        _valueWord.hasMatch(name) ||
        captureDayOf(name, now: now, languageCode: language).mentioned ||
        // "Netflix family'yi ...": the words mean a longer name.
        RegExp(r"['’]\p{L}{1,4}\s", unicode: true).hasMatch(name) ||
        name.length > (f.spec as TextSpec).maxLength) {
      return const {};
    }
    return {f.key: name};
  }

  /// The languages whose own word orders a change in [said].
  static List<String> _changeIn(String said, String folded) => [
    for (final MapEntry(:key, value: rules) in kRouteRules.entries)
      if (rules.change case final change?)
        if (RegExp(
          '(?<!\\p{L})(?:$change)(?!\\p{L})',
          unicode: true,
          caseSensitive: false,
        ).hasMatch(folded))
          key,
    for (final MapEntry(:key, value: rules) in kRouteRulesCjk.entries)
      if (rules.change case final change?)
        if (RegExp(change, unicode: true).hasMatch(said)) key,
  ];

  /// No currency is said, or the one the record holds.
  static bool _sameCurrency(String said, String? currency) =>
      captureCurrencyMatches(
        CapturedEntry(type: CaptureType.expense, raw: said),
        currency,
      );

  /// [name] standing whole in the words. Chinese and Japanese write no gap
  /// before a name.
  static RegExp _whole(String name) => RegExp(
    '(?<!(?![\\p{Script=Han}\\p{Script=Hiragana}\\p{Script=Katakana}])'
    '[\\p{L}\\p{N}])${RegExp.escape(name)}',
    unicode: true,
    caseSensitive: false,
  );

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
      unit == null || unit == own || unit == '%' && own == 'percent'
      ? v * times
      : own == 'h' && unit == 'min'
      ? v * times / 60
      : null;
}

/// Digits and separators of another script as plain ones, one for one.
String _plainDigits(String s) =>
    s.replaceAllMapped(RegExp('[٠-٩۰-۹०-९０-９٫٬．]'), (m) {
      final c = m[0]!.codeUnitAt(0);
      if (m[0] == '٫' || m[0] == '．') return '.';
      if (m[0] == '٬') return ',';
      final zero = [0xff10, 0x966, 0x6f0, 0x660].firstWhere((z) => c >= z);
      return '${c - zero}';
    });

final _letter = RegExp(r'\p{L}', unicode: true);

/// A number that hangs on a sign or a Latin letter is no plain value.
final _tied = RegExp(r'(?:[-−–+/~#]\s*|[A-Za-z])$');

/// "-5", "5-7", "+3"; a time span ("23:00-7:00") is the kind's to read.
final _signed = RegExp(r'[-−–+]\s*\d+(?![\d.]*:)');

/// Words that say by how much, not what the value becomes.
final _relative = RegExp(
  r'(?<![\p{L}\p{M}])(?:'
  r'more|less|add|extra|plus|minus|by|increase|decrease|raise|reduce|half|'
  r'double|twice|cheaper|off|drop|cut|subtract|deduct|bump|discount|'
  r'zam|indir\p{L}*|çıkar\p{L}*|ucuz\p{L}*|pahalı\p{L}*|billiger|teurer|'
  r'rabatt|barato|caro|descuento|desconto|sconto|taniej|drożej|diskon|'
  r'بزيادة|بخصم|बढ़ा\p{L}*|घटा\p{L}*|'
  r'mehr|weniger|erhöh\p{L}*|reduzier\p{L}*|senk\p{L}*|doppelt|'
  r'más|menos|añad\p{L}*|suma|sumar|aument\p{L}*|reduc\p{L}*|doble|mitad|'
  r'moins|ajout\p{L}*|augment\p{L}*|rédui\p{L}*|moitié|'
  r'più|meno|aggiung\p{L}*|riduc\p{L}*|ridur\p{L}*|metà|doppio|'
  r'mais|adicion\p{L}*|acrescent\p{L}*|reduz\p{L}*|metade|dobro|'
  r'więcej|mniej|dodaj\p{L}*|zwiększ\p{L}*|zmniejsz\p{L}*|'
  r'lebih|kurang\p{L}*|tambah\p{L}*|'
  r'daha|fazla|eksik|ekle\p{L}*|art[ıi]r\p{L}*|azalt\p{L}*|düşür\p{L}*|'
  r'yar[ıi]ya|'
  r'أكثر|أقل|أضف|زد|ज़्यादा|ज्यादा|कम|जोड़\p{L}*|더|추가\p{L}*)'
  r'(?![\p{L}\p{M}])|増や|減ら|上げ|下げ|安く|高く|올려|내려|涨|漲|降|便宜|足し|多く|少なく|もっと|늘려|줄여|多|少|加|减|減|增',
  unicode: true,
  caseSensitive: false,
);

/// What may stand right behind a number that is said without its unit.
bool _understood(String rest) =>
    _plainEnd.hasMatch(rest) || _joint.hasMatch(rest);
final _plainEnd = RegExp(
  r"^\s*(?:$|[.,;!?。！、)»”]|['’]\p{L}{1,4}(?!\p{L}))",
  unicode: true,
);
final _joint = RegExp(
  r'^\s*(?:(?:to|into|not|instead|please|'
  r'zu|auf|in|nicht|statt|ändern|um|bitte|a|en|por|no|à|par|pas|non|invece|'
  r'para|não|em|na|nie|zamiast|proszę|ke|jadi|menjadi|bukan|'
  r'değil|yerine|yap\p{L}*|olarak|olsun|düzelt\p{L}*|değiştir\p{L}*|'
  r'إلى|الى|ليس|بدل|से|को|में|कर[\p{L}\p{M}]*|बदल[\p{L}\p{M}]*|नहीं|thanks|thx|ok|okay)(?![\p{L}\p{M}])|'
  r'に|へ|から|じゃな|ではな|으로|로|에서|말고|改|换|換|不是|而)',
  unicode: true,
  caseSensitive: false,
);

/// The old value told beside the new one: at most one word joins the two and
/// it is no "or" / "and"; else the words name a choice or another record.
bool _besideNew(String said, List<RegExpMatch> numbers, int i) {
  bool joined(int a, int b) {
    var between = said.substring(numbers[a].end, numbers[b].start);
    for (final (re, _, _) in _unitRe) {
      between = between.replaceFirst(re, '');
    }
    final first = _wordAt.firstMatch(between);
    if (first != null && _isCurrency(first[1]!)) {
      // "5 liradan 7 liraya": the ending itself says "from".
      if (RegExp(r'[dt][ae]n$').hasMatch(first[1]!)) return true;
      between = between.substring(first.end);
    }
    between = between.replaceFirst('instead of', 'instead');
    return _letter.hasMatch(between) &&
        RegExp(r'[\p{L}\p{M}]+', unicode: true).allMatches(between).length ==
            1 &&
        !RegExp(r'[-–/;]').hasMatch(between) &&
        !_choice.hasMatch(between);
  }

  return i + 1 < numbers.length && joined(i, i + 1) ||
      i > 0 && joined(i - 1, i);
}

final _denied = RegExp(
  r'(?<!\p{L})(?:not|instead of|nicht|statt|no|non|pas|não|nie|zamiast|bukan|'
  r'ليس|بدل)\s*$|不是\s*$',
  unicode: true,
  caseSensitive: false,
);

/// A period or a number in words is a value, never a new name.
final _valueWord = RegExp(
  r'^(?:yearly|annual(?:ly)?|monthly|weekly|daily|quarterly|yıllık|aylık|'
  r'haftalık|günlük|jährlich|monatlich|wöchentlich|täglich|anual|mensual|'
  r'mensal|semanal|annuel|mensuel|hebdomadaire|annuale|mensile|settimanale|'
  r'roczn\p{L}*|miesięczn\p{L}*|tygodniow\p{L}*|tahunan|bulanan|mingguan|'
  r'سنوي\p{L}*|شهري\p{L}*|أسبوعي\p{L}*|सालाना|वार्षिक|मासिक|साप्ताहिक|'
  r'年額|月額|毎年|毎月|毎週|年払い|月払い|매년|매월|매주|연간|월간|每年|每月|每周|按年|按月|'
  r'one|two|three|four|five|six|seven|eight|nine|ten|bir|iki|üç|dört|beş|'
  r'altı|yedi|sekiz|dokuz|on)$',
  unicode: true,
  caseSensitive: false,
);

final _choice = RegExp(
  r'(?<!\p{L})(?:or|and|oder|und|o|u|y|e|ou|et|lub|albo|i|atau|dan|veya|ve|'
  r'أو|و|या|और)(?!\p{L})|か|と|또는|이나|하고|或|和|与|還是|还是',
  unicode: true,
  caseSensitive: false,
);

final _number = RegExp(r'(?<![\d.,:])\d+(?:[.,:]\d+)*');

/// null for a time or a date.
double? _value(String s) => RegExp(r'^\d+(?:[.,]\d+)?$').hasMatch(s)
    ? double.tryParse(s.replaceAll(',', '.'))
    : null;

/// The currency of the sentence stands beside this number.
bool _hasCurrency(String text, int start, int end, String? currency) {
  final before = text.substring(0, start).trimRight();
  final after = text.substring(end).trimLeft();
  final sign = RegExp(r'\S+$').firstMatch(before)?.group(0) ?? '';
  final word = RegExp(r'^\S+').firstMatch(after)?.group(0) ?? '';
  return _isCurrency(word, currency) ||
      captureExplicitCurrencyCode('$sign 1', profileCurrency: currency) != null;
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

/// The units a word above can say, and percent with its sign.
final _ownWords = {'h', '%', 'percent', for (final (_, u, _) in _units) u};

(String?, double) _unitAfter(String rest) {
  if (RegExp(r'^\s*[%٪％]').hasMatch(rest)) return ('%', 1);
  for (final (re, unit, times) in _unitRe) {
    if (re.hasMatch(rest)) return (unit, times);
  }
  return (null, 1);
}

/// [text] without its numbers and the unit or currency words beside them: what
/// is left can name a record, "30 minutes" and "20 dollars" can not.
String withoutAmounts(String text) {
  final out = StringBuffer();
  var from = 0;
  for (final n in _number.allMatches(text)) {
    if (n.start < from) continue;
    out.write(
      text
          .substring(from, n.start)
          .replaceFirstMapped(
            _wordBefore,
            (m) => _isCurrency(m[1]!) ? '' : m[0]!,
          ),
    );
    from = n.end;
    final next = _wordAt.firstMatch(text.substring(from));
    if (next != null && _isCurrency(next[1]!)) from += next.end;
    for (final (re, _, _) in _unitRe) {
      final m = re.firstMatch(text.substring(from));
      if (m == null) continue;
      from += m.end;
      break;
    }
  }
  return '$out${text.substring(from)}';
}

final _wordBefore = RegExp(r'([\p{L}\p{M}\p{Sc}]+)\s*$', unicode: true);
final _wordAt = RegExp(r'^\s*([\p{L}\p{M}\p{Sc}]+)', unicode: true);
bool _isCurrency(String word, [String? currency]) =>
    captureExplicitCurrencyCode('1 $word', profileCurrency: currency) != null ||
    // "5 liradan": the Turkish ending of the old value.
    captureExplicitCurrencyCode(
          '1 ${word.replaceFirst(RegExp(r"['’]?[dt][ae]n$"), '')}',
          profileCurrency: currency,
        ) !=
        null;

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
      r"^(?:['’]?\p{L}{1,4})?\s+(?:yerine\s+|\p{L}+(?:[ıiuü]n[ıiuü])\s+)?(.+?)\s+"
      r'(?:olarak(?:\s+\p{L}+)?|yap\p{L}*)$',
  'ar': r'^\s+(?:إلى|الى)\s+(.+)$',
  'hi': r'^\s+को\s+(.+?)\s+(?:में\s+)?(?:बदल|कर)[\p{L}\p{M}]*(?:\s+\S+)?$',
  'ja': r'^\s*(?:を|から)\s*(.+?)(?:に(?:変|修正|直|し)|へ変).*$',
  'ko': r'^(?:을|를|에서)\s*(.+?)(?:으로|로)\s*(?:바꿔|변경|수정|고쳐).*$',
  'zh': r'^\s*(?:改成|改为|改為|换成|換成)\s*(.+)$',
};
