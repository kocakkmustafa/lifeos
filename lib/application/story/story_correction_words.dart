/// L2-080 — what the words of a correction ("make yesterday's coffee 3 euros",
/// "change Netflix to Netflix family") say about ONE saved record, by rules on
/// the device. It reads and decides nothing else: which record is meant is
/// asked elsewhere, and nothing is written here. Only the words line of the form
/// asks for values, and shows them beside the old ones before Save.
///
/// A value is given only when EVERY word of the sentence is understood: the
/// order, the record, at most its old value, and one new value in the record's
/// own currency or unit ([correctionShapes]). Anything else, known or not
/// ("2 dollars more", "3 euros 50", "don't", "1'250"), gives nothing, so the
/// form opens as the record stands. The day in the words tells which record
/// is meant; it never moves the record.
library;

import 'package:lifeos/application/story/kinds/expense_kind.dart'
    show fromMinor, toMinor;
import 'package:lifeos/application/story/story_correction_shapes.dart';
import 'package:lifeos/application/story/story_kind_support.dart' show storyDay;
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

  /// A change and nothing else: no deletion, nothing refused ("don't").
  bool get isPlainOrder =>
      isChange && !_refused.hasMatch(text) && !_deletes.hasMatch(text);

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

  /// Words that are no order ("3 litres", "tutar 300 dolar") hold one plain
  /// amount and nothing that turns it round, sizes it or adds to it.
  bool isPlainAmount(String? currency) {
    final day = _dayAt();
    final said = day == null ? text : _mark(text, day, ' ');
    if (_relative.hasMatch(said) || _refused.hasMatch(said)) return false;
    final numbers = _numberRun.allMatches(said).toList();
    if (numbers.isEmpty) return true;
    if (numbers.length > 1) return false;
    final n = numbers.single;
    if (correctionNumber(
          n[0]!,
          routeBaseLanguage(language),
          currency,
          money: currency != null,
        ) ==
        null) {
      return false;
    }
    if (RegExp(r'[-−–+~#/*]\s*$').hasMatch(said.substring(0, n.start))) {
      return false;
    }
    final next = _signAfter.firstMatch(said.substring(n.end));
    return next == null || _known(next[1]!, currency).$1 != null;
  }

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
    final name = _renamed(fields);
    if (name.isNotEmpty) return name;
    final found = <String, Map<String, Object?>>{};
    for (final lang in correctionShapes.keys) {
      final v = _shaped(lang, fields, saved, kind, currency);
      if (v != null) found['$v'] = v;
    }
    // Two languages that read it differently: not guessed.
    return found.length == 1 ? found.values.single : const {};
  }

  /// The sentence as [lang] orders a change, every word understood; null when
  /// it is not one, empty when it says what the record holds already.
  Map<String, Object?>? _shaped(
    String lang,
    List<SourcedField> fields,
    Proposal saved,
    StoryKind kind,
    String? currency,
  ) {
    final shape = correctionShapes[lang]!;
    var said = text;
    if (_dayAt() case final day?) said = _mark(said, day, kSaidDay);
    // What the kind itself reads as the choice the record holds ("weight",
    // "lunch", "a month"); the first number divides the two places.
    final all = readings(kind, currency: currency);
    if (all.length == 1) {
      final number = said.indexOf(RegExp(r'\d'));
      for (final f in all.single.fields) {
        final at = f.span;
        if (f.spec is! ChoiceSpec || f.value == null || at == null) continue;
        if (at.end > said.length || at.end - at.start < 2) continue;
        if (f.value != saved.field(f.key)?.value) continue;
        if (RegExp(r'\d').hasMatch(said.substring(at.start, at.end))) continue;
        said = _mark(
          said,
          at,
          number >= 0 && at.start > number ? kSaidPeriod : kSaidName,
        );
      }
    }
    for (final f in saved.fields) {
      final phrases = _choiceWords['${f.value}'];
      if (f.spec is! ChoiceSpec || phrases == null) continue;
      final number = said.indexOf(RegExp(r'\d'));
      said = said.replaceAllMapped(phrases, (m) {
        final behind = number >= 0 && m.start > number;
        // A period stands behind the amount, a name before it.
        if (behind != (f.key == 'period')) return m[0]!;
        return (behind ? kSaidPeriod : kSaidName) * m[0]!.length;
      });
    }
    said = _names(said, lang, saved);
    final values = <_SaidValue>[];
    said = _marked(said, lang, currency, values);
    // Marks keep the length while they are set; now each is one sign.
    said = said.replaceAllMapped(
      RegExp('([$kSaidDay$kSaidPeriod$kSaidName])(?:\\s*\\1)*'),
      (m) => m[1]!,
    );
    final m = shape.firstMatch(said.trim());
    if (m == null) return null;
    _SaidValue? at(String group) {
      final c = m.groupNames.contains(group) ? m.namedGroup(group) : null;
      return c == null || c.isEmpty
          ? null
          : values[c.codeUnitAt(0) - kSaidValue];
    }

    if (m.namedGroup('date') != null) return _dated(fields);
    final to = at('to');
    if (to == null) return null;
    if (to.pair case (final a, final b)) {
      final (up, low) = (saved.field('upper'), saved.field('lower'));
      if (up?.value is! Quantity || low?.value is! Quantity) return null;
      if (at('was') != null || at('old') != null || at('not') != null) {
        return null;
      }
      return {
        for (final (f, v) in [(up!, a), (low!, b)])
          if (_amount(f) != v && fields.any((x) => x.key == f.key))
            f.key: Quantity(v, (f.value! as Quantity).unit),
      };
    }
    final fits = [
      for (final f in fields)
        if (to.fits(f)) f,
    ];
    if (fits.length != 1) return null;
    final f = fits.single;
    // The value that is told beside the new one is the one the record holds.
    for (final old in [at('was'), at('old'), at('not')]) {
      if (old != null && (!old.fits(f) || old.value != _amount(f))) return null;
    }
    final value = switch (f.value) {
      Money(:final currency) => _moneyOf(to.value, currency),
      Quantity(:final unit) => Quantity(to.value, unit),
      _ => null,
    };
    if (value == null) return null;
    return value == f.value ? const {} : {f.key: value};
  }

  static String _mark(String s, SourceSpan at, String mark) =>
      s.replaceRange(at.start, at.end, mark * (at.end - at.start));

  /// [said] with the words that name the record marked: a name it holds, or a
  /// word of the text it was saved from, as [lang] writes it in a sentence.
  String _names(String said, String lang, Proposal saved) {
    var out = said;
    final words = <String>{};
    for (final f in saved.fields) {
      final v = switch (f.value) {
        final String v when f.spec is TextSpec => withoutAmounts(v).trim(),
        EntityRef(:final label) => label.trim(),
        _ => '',
      };
      if (!_letter.hasMatch(v)) continue;
      if (_unitAfter(v).$1 != null) continue;
      final held = f.value is String ? (f.value! as String).trim() : v;
      for (final name in {held, v}) {
        out = out.replaceAllMapped(
          _whole(name),
          (m) => kSaidName * m[0]!.length,
        );
      }
      // "coffee and cake", the foods of a meal: one word is one part of it.
      if (saved.kindId == 'meal' || _several.hasMatch(v)) continue;
      for (final w in _word.allMatches(v)) {
        if (w[0]!.length >= 3 && !_never.hasMatch(w[0]!)) {
          words.add(routeFold(w[0]!));
        }
      }
    }
    if (saved.kindId == 'workout') words.addAll(_workoutWords(words));
    if (saved.field('upper') != null) {
      words.addAll(const ['tansiyon', 'blood', 'pressure']);
    }
    return out.replaceAllMapped(_word, (m) {
      final w = routeFold(m[0]!);
      final own = lang == 'tr'
          ? words.any(
              (r) =>
                  [for (var n = r.length; n >= 3; n--) r.substring(0, n)].any(
                    (stem) =>
                        w.startsWith(stem) &&
                        (w == stem && stem == r ||
                            w != stem &&
                                _trCase.hasMatch(w.substring(stem.length))),
                  ),
            )
          : words.contains(w);
      return own ? kSaidName * m[0]!.length : m[0]!;
    });
  }

  /// What a workout is called beside the word it was told with.
  static Set<String> _workoutWords(Set<String> held) => {
    'workout',
    'antrenman',
    'egzersiz',
    if (held.any({'run', 'ran', 'running', 'jog'}.contains)) ...{
      'run',
      'ran',
      'running',
    },
    if (held.any((w) => w.startsWith('kos'))) 'kosu',
  };

  /// [said] with every number that is one whole amount marked, its currency or
  /// unit with it. A number that is not stays, and no shape knows a digit.
  static String _marked(
    String said,
    String lang,
    String? currency,
    List<_SaidValue> values,
  ) {
    final out = StringBuffer();
    var from = 0;
    for (final n in _numberRun.allMatches(said)) {
      if (n.start < from) continue;
      var before = said.substring(from, n.start);
      final after = said.substring(n.end);
      String? code, unit;
      // A sign or a code before it: "$3", "EUR 3".
      final lead = _signBefore.firstMatch(before);
      if (lead != null) {
        code = _codeOf(lead[1]!, currency);
        if (code != null) before = before.substring(0, lead.start);
      }
      var end = n.end;
      var suffix = '';
      final next = _signAfter.firstMatch(after);
      if (next != null) {
        final (word, size) = _known(next[1]!, currency);
        if (word != null) {
          if (code != null) {
            out.write(said.substring(from, n.end));
            from = n.end;
            continue;
          }
          final (u, times) = _unitAfter(word);
          if (u != null && times == 1) {
            unit = u;
          } else if (u == null) {
            code = _codeOf(word, currency);
          }
          if (unit != null || code != null) {
            end = n.end + next.start + next[0]!.length - next[1]!.length + size;
            suffix = word;
          }
        }
      }
      final ending = _numberCase.firstMatch(said.substring(end));
      if (lang == 'tr' && ending != null) {
        suffix = ending[0]!;
        end += ending.end;
      }
      final pair = _pair.firstMatch(n[0]!);
      final value = pair != null
          ? double.parse(pair[1]!)
          : correctionNumber(
              n[0]!,
              lang,
              code ?? currency,
              money: unit == null && currency != null,
            );
      final tied =
          RegExp(
            r'[-−–+~#/*]\s*$|[\p{sc=Latin}\p{sc=Arabic}\d.,]$',
            unicode: true,
          ).hasMatch(before) ||
          code != null && currency == null;
      if (value == null || tied || value <= 0 && pair == null) {
        out.write(said.substring(from, n.end));
        from = n.end;
        continue;
      }
      values.add(
        _SaidValue(
          value,
          code,
          unit,
          pair == null ? null : (value, double.parse(pair[2]!)),
        ),
      );
      out
        ..write(before)
        ..writeCharCode(kSaidValue + values.length - 1);
      if (lang == 'tr' && _fromCase.hasMatch(suffix)) out.write(kSaidFrom);
      from = end;
    }
    return '$out${said.substring(from)}';
  }

  /// The currency or unit word [run] begins with, and its length: a script
  /// without spaces has no edge after it.
  static (String?, int) _known(String run, String? currency) {
    bool known(String w) =>
        _codeOf(w, currency) != null || _unitAfter(w).$1 != null;
    // "USDに": the letters of one script are the word.
    final latin = RegExp(r'^\p{sc=Latin}+', unicode: true).firstMatch(run)?[0];
    if (latin != null) return known(latin) ? (latin, latin.length) : (null, 0);
    if (!_asian.hasMatch(run))
      return known(run) ? (run, run.length) : (null, 0);
    // The shortest word that is one: what follows belongs to the sentence.
    for (final whole in const ['分钟', '分鐘']) {
      if (run.startsWith(whole)) return (whole, 2);
    }
    for (var n = 1; n <= run.length && n <= 4; n++) {
      if (known(run.substring(0, n))) return (run.substring(0, n), n);
    }
    return (null, 0);
  }

  /// The currency [word] says; another one than the record's says itself.
  static String? _codeOf(String word, String? currency) {
    final plain = word.replaceFirst(RegExp(r"['’]?[dt][ae]n$"), '');
    for (final w in {word, plain}) {
      final code = captureExplicitCurrencyCode(
        '1 $w',
        profileCurrency: currency,
      );
      if (code != null) return _sameCurrency('1 $w', currency) ? code : '?';
    }
    return null;
  }

  /// The days a sentence names hold digits that are no value.
  SourceSpan? _dayAt() {
    final phrase = _context(null).dayOf(text).phrase.trim();
    final at = phrase.isEmpty ? -1 : text.indexOf(phrase);
    return at < 0 ? null : SourceSpan(at, at + phrase.length);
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
      final at = _whole(v.trim()).firstMatch(text);
      if (at != null) hits.add((f, text.substring(at.end)));
    }
    if (hits.length != 1 || _refused.hasMatch(text)) return const {};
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
    final old = (f.value as String).trim();
    final lead = text.substring(0, text.length - rest.length);
    // "to twenty", "to paused": a name only when the words call it one, stand
    // in quotes, or give the old name with more.
    final wider =
        name.toLowerCase().startsWith('${old.toLowerCase()} ') &&
        !_relative.hasMatch(name) &&
        !_valueWord.hasMatch(name.substring(old.length).trim()) &&
        _word.allMatches(name.substring(old.length)).length <= 3 &&
        !RegExp(
          r'(?<![\p{L}\d])\d+(?![\p{L}\d])',
          unicode: true,
        ).hasMatch(name);
    if (!correctionLead(lead, old) ||
        !(wider || _quoted.hasMatch(said) || correctionNames(lead, said))) {
      return const {};
    }
    if (name.isEmpty ||
        name == old ||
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

  static Money? _moneyOf(double v, String currency) {
    final minor = toMinor(v, currency);
    return minor == null ? null : Money(minor, currency);
  }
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

/// Percent as each script writes it.
final _percentSigns = String.fromCharCodes(const [0x25, 0x66a, 0xff05]);

final _letter = RegExp(r'\p{L}', unicode: true);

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

final _deletes = RegExp(
  r'(?<!\p{L})(?:delet\p{L}*|remov\p{L}*|erase\p{L}*|undo|geri\s+al\p{L}*|quita\p{L}*|'
  r'retire\p{L}*|annul\p{L}*|togli\p{L}*|remova\p{L}*|skasuj\p{L}*|'
  r'cofnij\p{L}*|batalkan|डिलीट|sil\p{L}*|kald[ıi]r\p{L}*|lösch\p{L}*|'
  r'entfern\p{L}*|borra\p{L}*|elimin\p{L}*|supprim\p{L}*|efface\p{L}*|'
  r'cancel(?:l\p{L}*|ed|ing|a\p{L}*)?|apag\p{L}*|exclu\p{L}*|usuń|usun\p{L}*|hapus\p{L}*|'
  r'و?(?:[اأ]حذف|[اأ]مسح|[اأإ]لغ(?:اء|ي|وا)?)(?:ها|ه)?|हटा\p{L}*|मिटा\p{L}*)(?!\p{L})|削除|消し|消す|取り消|取消|삭제|지워|취소|撤销|撤銷|删|刪',
  unicode: true,
  caseSensitive: false,
);

/// Words that turn a value round, or say a part or a size of it in words.
final _refused = RegExp(
  r"(?<![\p{L}\p{M}])(?:not|never|no|don['’]?t|wasn['’]?t|isn['’]?t|without|"
  r'instead|wrong|hundred|thousand|million|tip|about|over|under|nicht|kein\p{L}*|'
  r'statt|falsch|nie|sin|sans|pas|non|senza|não|nao|sem|bez|bukan|tidak|'
  r'değil\p{L}*|degil\p{L}*|yanl[ıi]ş|bin|yüz|milyon|buçuk|yarım|kuruş|bahşiş|'
  r'küsur|olmas[ıi]n|yapma|ليس|غير|بدون|नहीं|मत|बिना)(?![\p{L}\p{M}])|'
  r'ない|なし|じゃな|아니|안\s|말고|不是|不要|没|沒|½|¼|¾',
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

final _number = RegExp(r'(?<![\d.,:])\d+(?:[.,:]\d+)*');

/// An amount said in the words: its currency or its unit, when told.
class _SaidValue {
  const _SaidValue(this.value, this.code, this.unit, this.pair);
  final double value;
  final String? code, unit;

  /// "124/79".
  final (double, double)? pair;

  /// It can be the value of [f]: the same currency or the same unit, or none
  /// told. Nothing is converted.
  bool fits(SourcedField f) => switch (f.value) {
    Money(:final currency) =>
      unit == null && (code == null || code == currency),
    Quantity(unit: final own) =>
      code == null &&
          (unit == null || unit == own || unit == 'percent' && own == '%'),
    _ => false,
  };
}

final _asian = RegExp(
  r'^[\p{sc=Han}\p{sc=Hiragana}\p{sc=Katakana}\p{sc=Hangul}]',
  unicode: true,
);

/// What a choice a record holds is called in the words, and nothing wider.
final _choiceWords = <String, RegExp>{
  for (final (value, words) in const [
    ('storyMealBreakfast', r'breakfast|kahvalt[ıi](?:y[ıi]|m[ıi])'),
    ('storyMealLunch', r'lunch|öğle(?:n)?\s+yemeğ(?:in|im)?i'),
    ('storyMealDinner', r'dinner|akşam\s+yemeğ(?:in|im)?i'),
    ('storyMealSnack', r'snack|atıştırmal[ıi]ğ(?:ım)?ı'),
    ('storyBodyWeight', r'weight|kilo(?:m)?u'),
    ('storyBodyFat', r'body\s+fat|(?:vücut\s+)?yağ\s+oran[ıi]m?[ıi]'),
    ('storyBodyWaist', r'waist|bel(?:im)?i'),
    ('storyBodyHips', r'hips?|kalça(?:m[ıi]|y[ıi])'),
    ('storyBodyChest', r'chest|göğs(?:üm)?ü'),
    ('storyBodyNeck', r'neck|boyn(?:um)?u'),
    ('weekly', r'(?:a|per|every|each)\s+week|weekly'),
    ('monthly', r'(?:a|per|every|each)\s+month|monthly'),
    ('yearly', r'(?:a|per|every|each)\s+year|yearly'),
  ])
    value: RegExp(
      '(?<![\\p{L}\\p{M}])(?:$words)(?![\\p{L}\\p{M}])',
      unicode: true,
      caseSensitive: false,
    ),
};

/// More than one thing in one text.
final _several = RegExp(
  r'[,;+&/、،]|(?<![\p{L}\p{M}])(?:and|with|ve|ile|und|mit|y|con|et|avec|e|com|'
  r'i|z|dan|dengan|و|مع|और)(?![\p{L}\p{M}])|と|和|跟|랑|하고',
  unicode: true,
  caseSensitive: false,
);

final _word = RegExp(r'[\p{L}\p{M}]+', unicode: true);

/// Never a name, also when the record was told with it.
final _never = RegExp(
  r'^(?:not?|don|the|for|and|more|less|half|without|değil|degil|yok|ama|ve|'
  r'veya|daha|yarım|bir|iki|üç)$',
  caseSensitive: false,
);

/// The endings of a Turkish noun that is changed, folded: "kahveyi",
/// "kahvemi", "kahvenin". Not the one of a place to add to ("kahveye").
final _trCase = RegExp(
  r'^(?:y?[iıuü]|[iıuü]?m[iıuü]?(?:n[iıuü]n)?|n?[iıuü]n[iıuü]?)$',
);

/// Every sign a written number can hold: "1'250", "7:30", "3/4".
final _numberRun = RegExp(r"\d(?:[\d.,:/'’٬]*\d)?");
final _pair = RegExp(r'^(\d{2,3})/(\d{2,3})$');
final _signBefore = RegExp(
  r'(?<![\p{L}\p{Sc}])([A-Za-z]{0,3}\p{Sc}|[A-Z]{3})\s?$',
  unicode: true,
);
final _signAfter = RegExp(
  "^\\s?((?:[$_percentSigns]|\\p{Sc}|[\\p{L}\\p{M}]+))",
  unicode: true,
);
final _numberCase = RegExp(
  r"^['’](?:y?[aeıiuü]|n[ae]|[dt][ae]n)(?!\p{L})",
  unicode: true,
);
final _fromCase = RegExp(r'[dt][ae]n$');
final _quoted = RegExp('["“”„«»「」『』]');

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
  (r'percent|yüzde', 'percent', 1),
  (r'shares?|hisse\p{L}*|adet\p{L}*', 'unit', 1),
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
  if (RegExp('^\\s*[$_percentSigns]').hasMatch(rest)) return ('percent', 1);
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
