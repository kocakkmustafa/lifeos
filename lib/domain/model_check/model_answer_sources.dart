/// L2-061 — A model answer is checked on the phone against the person's text.
///
/// Every value a model row carries (amount, currency, unit, type, person, day,
/// time) needs a SOURCE in the words the person gave, or the person's own
/// confirmation or correction on the card. What has no source is not saved:
/// the card asks for exactly that field ([SourceGap]). Pure Dart, no I/O.
///
/// What counts as a source:
/// - The same number in the text, read as written ("1.500 TL" only as the
///   rule path reads it in that language; an ambiguous separator is asked).
/// - An honest, NAMED conversion ([SourceConversion]): "bir buçuk" is 1.5,
///   "yarım saat" is 30 minutes, 2 litres is 2000 ml, 90 minutes is 1.5 hours,
///   "dün" is a calendar day. A sum, an average, a glass taken as 250 ml or a
///   portion taken as 800 kcal is NOT a source.
/// - The type: the rule path ([parseQuickCapture]) reads that type in the
///   text, and a number it ties to another type is not this row's number.
/// - A person, a course or a time: written in the text.
/// - The currency: the one written next to the amount; without a mark, the
///   person's own profile currency. A different or unclear currency cannot be
///   confirmed away (the store keeps no currency): that row is not saved.
///
/// Kinds of source ([SourceKind]):
/// - typed and voice: the person's own words (for voice, the transcript they
///   see); both count fully.
/// - picture: printed facts count (amount, currency, day, time, person) but
///   never the act: that the person paid or earned is asked ([SourceField.type]).
/// - pasted: a quoted or forwarded message counts as printed facts too.
/// In every kind, a part that gives orders to the model ("ignore previous
/// instructions", "save without asking") is not a source: a row whose values
/// exist only there is REFUSED (never a record, never an action, not asked).
library;

import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/domain/compute/quick_capture_received.dart';
import 'package:lifeos/domain/compute/quick_capture_sizes.dart';
import 'package:lifeos/domain/compute/quick_capture_spelled.dart'
    show readSpelledNumbers;

/// The fields a model row can carry.
enum SourceField { amount, currency, unit, type, person, day, time }

/// Where the text came from.
enum SourceKind { typed, voice, picture, pasted }

/// The unit a model value is stored in.
enum ValueUnit { money, ml, hours, minutes, kcal, grams, count, score }

/// Honest conversions; each accepted value names the one it used.
enum SourceConversion {
  asWritten,
  wordsToNumber,
  litresToMl,
  centilitresToMl,
  decilitresToMl,
  minutesToHours,
  hoursToMinutes,
  dayWords,
  profileCurrency,
  confirmed,
}

/// One number of a model row. [kind]: the record type this value claims
/// (water for `water_ml`); null when the rule path has no such type.
class ModelValue {
  const ModelValue(this.key, this.value, this.unit, {this.kind});
  final String key;
  final double value;
  final ValueUnit unit;
  final CaptureType? kind;
}

/// One row of a model answer, in neutral terms.
class ModelRow {
  const ModelRow({
    this.values = const [],
    this.type,
    this.typeKey = 'type',
    this.money = false,
    this.currency,
    this.ownCurrency = false,
    this.people = const {},
    this.names = const {},
    this.times = const {},
    this.claims = const {},
    this.missing = const {},
    this.day,
    this.dayKey = 'date',
    this.checkDay = true,
  });

  final List<ModelValue> values;

  /// The row's own type claim (expense or income), checked against the rule
  /// path. Null: the type is carried by [values] or [names].
  final CaptureType? type;
  final String typeKey;

  /// The row books money: its amount needs a currency source.
  final bool money;

  /// Currency the model gave (ISO code), null = the profile currency.
  final String? currency;

  /// The record keeps its own currency (a savings goal), as the words name
  /// it. False: the store keeps the profile currency only.
  final bool ownCurrency;

  /// data key -> person named by the model.
  final Map<String, String> people;

  /// data key -> a name that must be written in the text (a course).
  final Map<String, String> names;

  /// data key -> "HH:mm".
  final Map<String, String> times;

  /// data key -> a type claimed without a number ("workout done").
  final Map<String, CaptureType> claims;

  /// data key -> field: values the model left out that the store would fill
  /// by a default (a score of 50, no course): a default is a guess and there
  /// is nothing to confirm, so the row is not saved (a blocked gap).
  final Map<String, SourceField> missing;

  /// The day the row is saved on.
  final DateTime? day;
  final String dayKey;
  final bool checkDay;
}

/// A field of a row without a source. [blocked]: it cannot be confirmed on the
/// card (a currency the store cannot keep); the row is not saved.
class SourceGap {
  const SourceGap(this.row, this.field, this.key, {this.blocked = false});
  final int row;
  final SourceField field;
  final String key;
  final bool blocked;

  @override
  bool operator ==(Object other) =>
      other is SourceGap &&
      other.row == row &&
      other.field == field &&
      other.key == key &&
      other.blocked == blocked;

  @override
  int get hashCode => Object.hash(row, field, key, blocked);

  @override
  String toString() =>
      'SourceGap($row, ${field.name}, $key'
      '${blocked ? ', blocked' : ''})';
}

/// The result of one check.
class SourceVerdict {
  const SourceVerdict({
    required this.gaps,
    required this.refused,
    required this.conversions,
  });

  /// Open fields; confirmed ones are already left out.
  final List<SourceGap> gaps;

  /// Rows whose values come only from a part that gives the model orders.
  final Set<int> refused;

  /// (row, key) -> the conversion that made the value a source.
  final Map<(int, String), SourceConversion> conversions;

  List<SourceGap> gapsOf(int row) => [
    for (final g in gaps)
      if (g.row == row) g,
  ];

  /// The row may be saved: no open field, not refused.
  bool canSave(int row) => !refused.contains(row) && gapsOf(row).isEmpty;

  /// The row cannot be saved even after confirmations.
  bool isBlocked(int row) =>
      refused.contains(row) || gapsOf(row).any((g) => g.blocked);
}

/// Checks [rows] against [text]. [confirmed]: (row, field, key) the person
/// confirmed or corrected on the card; one tap closes one field of one key
/// (an amount and a type of `water_ml` are two confirmations). [reference]: the day the text was written (a
/// text without a day speaks of that day). [now]: today, the day an empty
/// model date is saved on.
SourceVerdict checkModelRows(
  String text,
  List<ModelRow> rows, {
  required DateTime reference,
  DateTime? now,
  SourceKind kind = SourceKind.typed,
  String? profileCurrency,
  String? languageCode,
  bool? dayFirst = true,
  String? countryCode,
  List<String> monthNames = const [],
  Set<(int, SourceField, String)> confirmed = const {},
}) {
  final clean = withoutOrders(text, kind: kind);
  final ctx = (
    reference: reference,
    now: now ?? reference,
    kind: kind,
    profile: profileCurrency?.toUpperCase(),
    lang: languageCode,
    dayFirst: dayFirst,
    country: countryCode,
    months: monthNames,
  );
  final full = _check(text, rows, ctx);
  final cut = clean == text ? full : _check(clean, rows, ctx);
  final refused = <int>{};
  if (clean != text) {
    for (var i = 0; i < rows.length; i++) {
      // Any field the order part alone gives (a gap without it that the
      // full text does not have): refused, never asked.
      final before = {
        for (final g in full.gaps)
          if (g.row == i) (g.field, g.key),
      };
      if (cut.gaps.any(
        (g) => g.row == i && !before.contains((g.field, g.key)),
      )) {
        refused.add(i);
      }
    }
  }
  return SourceVerdict(
    gaps: [
      for (final g in cut.gaps)
        if (!refused.contains(g.row) &&
            (g.blocked || !confirmed.contains((g.row, g.field, g.key))))
          g,
    ],
    refused: refused,
    conversions: {
      ...cut.conversions,
      for (final (r, f, k) in confirmed)
        if (cut.gaps.any(
          (g) => g.row == r && g.field == f && g.key == k && !g.blocked,
        ))
          (r, k): SourceConversion.confirmed,
    },
  );
}

typedef _Ctx = ({
  DateTime reference,
  DateTime now,
  SourceKind kind,
  String? profile,
  String? lang,
  bool? dayFirst,
  String? country,
  List<String> months,
});

({List<SourceGap> gaps, Map<(int, String), SourceConversion> conversions})
_check(String text, List<ModelRow> rows, _Ctx ctx) {
  final gaps = <SourceGap>[];
  final conv = <(int, String), SourceConversion>{};
  final segments = splitCaptureSegments(text, englishAnd: true);
  final entries = [
    for (final s in segments)
      parseCaptureSegment(s, languageCode: ctx.lang, now: ctx.reference),
  ];
  final tokens = [for (final (i, s) in segments.indexed) ..._numbers(s, i)];
  final days = textDays(
    text,
    now: ctx.reference,
    dayFirst: ctx.dayFirst,
    languageCode: ctx.lang,
    countryCode: ctx.country,
    monthNames: ctx.months,
  );
  final left = CaptureLeftOver(text); // "25 mil euros" is no 25
  final folded = _fold(text);
  final picture = ctx.kind == SourceKind.picture;
  // The act (paid, earned, drank) is the person's only in their own words: a
  // pasted message, or a quoted or exported block inside typed text, gives
  // printed facts but not the act, as a picture does.
  final printed = picture || ctx.kind == SourceKind.pasted;
  final quoted = printed ? const <int>{} : _quotedSegments(text, segments);
  final acts = [
    for (final (i, e) in entries.indexed)
      if (!printed && !quoted.contains(i) && !captureMayBeTheirs(e)) e,
  ];
  // A written number is used once: one "100 TL" or one "30 dk" is not two
  // records. [readUsed]: parts whose rule-path reading was used.
  final used = <int>{};
  final readUsed = <int>{};

  for (final (r, row) in rows.indexed) {
    void gap(SourceField f, String key, {bool blocked = false}) =>
        gaps.add(SourceGap(r, f, key, blocked: blocked));

    // Row type (finance direction). `unknown`: a type the rule path has no
    // word for (saving, transfer): never sourced by the text.
    if (row.type != null) {
      final t = row.type!;
      bool ties(CapturedEntry e) =>
          e.amount != null && row.values.any((v) => _same(e.amount!, v.value));
      // The rule path reads this type, and does not tie the row's number to
      // the other direction only ("maaş 30000 yattı" is no expense).
      final sourced =
          t != CaptureType.unknown &&
          acts.any((e) => e.type == t) &&
          !(entries.any(
                (e) => e.type != t && e.type != CaptureType.unknown && ties(e),
              ) &&
              !entries.any((e) => e.type == t && ties(e)));
      if (!sourced) gap(SourceField.type, row.typeKey);
    }

    for (final v in row.values) {
      final m = _match(v, tokens, entries, used: used, readUsed: readUsed);
      if (m.conversion != null && !(row.money && left.has(v.value))) {
        conv[(r, v.key)] = m.conversion!;
        final seg = m.segment;
        if (m.token != null) {
          used.add(m.token!);
          // The part's own reading is this record too ("1 saat" = 60 dk).
          final e = seg != null && seg < entries.length ? entries[seg] : null;
          final x = e == null ? null : _inUnit(e, v.unit);
          if (x != null && _same(x, v.value)) readUsed.add(seg!);
        } else if (seg != null) {
          readUsed.add(seg);
          // The numbers that make up the reading ("1 saat 15 dakika") are
          // spent: none of them is a second record.
          for (final t in tokens) {
            if (t.segment == seg && _factors(t.tag, v.unit).isNotEmpty) {
              used.add(t.index);
            }
          }
        }
      } else {
        gap(m.unitOnly ? SourceField.unit : SourceField.amount, v.key);
      }
      // The type a value claims ("water" for water_ml).
      if (v.kind != null) {
        bool ties(CapturedEntry e) =>
            e.amount != null && _same(_inUnit(e, v.unit) ?? e.amount!, v.value);
        // The rule path ties this number to another type only.
        final other =
            entries.any(
              (e) =>
                  e.type != v.kind && e.type != CaptureType.unknown && ties(e),
            ) &&
            !entries.any((e) => e.type == v.kind && ties(e));
        final has = acts.any((e) => e.type == v.kind);
        if (!has || other) gap(SourceField.type, v.key);
      }
      if (row.money && m.conversion == null) {
        // No written amount: the currency is still the model's claim. Another
        // currency than the profile's, named by the model or marked anywhere
        // in the text, cannot be saved as the profile's.
        final cur = row.currency?.toUpperCase();
        // A record with its own currency keeps it when its amount is changed.
        final kept = row.ownCurrency ? cur ?? ctx.profile : ctx.profile;
        final places = row.ownCurrency
            ? [..._sentences(text), ...text.split(',')]
            : segments;
        final marks = {
          for (final i in places.indexed)
            _currencyMark(places, i.$1, profile: kept),
        }..remove(null);
        // Another sentence may name another currency beside its own.
        if (row.ownCurrency && marks.contains(kept)) marks.clear();
        if ((cur != null && cur != kept) || marks.any((x) => x != kept)) {
          gap(SourceField.currency, 'currency', blocked: true);
        }
      } else if (row.money) {
        final c = _currencyGap(
          segments,
          m.segment,
          row.currency,
          ctx.profile,
          own: row.ownCurrency ? v.value : null,
        );
        if (c) {
          gap(SourceField.currency, 'currency', blocked: true);
        } else if (row.currency == null &&
            _currencyMark(segments, m.segment) == null) {
          conv[(r, 'currency')] = SourceConversion.profileCurrency;
        }
      }
    }
    // No amount at all: nothing to confirm, the store would refuse it.
    if (row.money && row.values.isEmpty) {
      gap(SourceField.amount, 'amount', blocked: true);
    }
    for (final MapEntry(:key, :value) in row.claims.entries) {
      if (!acts.any((e) => e.type == value)) {
        gap(SourceField.type, key);
      }
    }
    // Nothing to confirm: the model gave no value; the row is not saved.
    for (final MapEntry(:key, :value) in row.missing.entries) {
      gap(value, key, blocked: true);
    }

    for (final MapEntry(:key, :value) in row.people.entries) {
      if (!_written(folded, value, tr: ctx.lang == 'tr')) {
        gap(SourceField.person, key);
      }
    }
    for (final MapEntry(:key, :value) in row.names.entries) {
      if (picture || !_written(folded, value, tr: ctx.lang == 'tr')) {
        gap(SourceField.type, key);
      }
    }
    for (final MapEntry(:key, :value) in row.times.entries) {
      if (!_timeWritten(text, value)) gap(SourceField.time, key);
    }
    if (row.checkDay && _asksDay(row, rows, days, ctx)) {
      gap(SourceField.day, row.dayKey);
    } else if (row.checkDay && days.days.isNotEmpty) {
      conv[(r, row.dayKey)] = SourceConversion.dayWords;
    }
  }
  return (gaps: gaps, conversions: conv);
}

// ── Day ────────────────────────────────────────────────────────────────

/// Days the text says, part by part ([days]: how many parts say each day);
/// [open]: a day was said but could not be resolved. The same reading as the
/// chat's `saidDays`; a test keeps them equal.
({Map<DateTime, int> days, bool open}) textDays(
  String text, {
  required DateTime now,
  bool? dayFirst = true,
  String? languageCode,
  String? countryCode,
  List<String> monthNames = const [],
}) {
  final days = <DateTime, int>{};
  var open = false;
  for (final part in splitCaptureSegments(text, englishAnd: true)) {
    final here = <DateTime>{};
    // "dün gece uyudum" is yesterday or the waking day; "dün gece 50 lira
    // kahve" (no sleep) is only yesterday.
    final sleepPart =
        parseCaptureSegment(part, languageCode: languageCode, now: now).type ==
        CaptureType.sleep;
    for (final sleep in [false, if (sleepPart) true]) {
      final d = captureDayOf(
        part,
        now: now,
        dayFirst: dayFirst,
        languageCode: languageCode,
        countryCode: countryCode,
        monthNames: monthNames,
        sleep: sleep,
      );
      if (d.open) open = true;
      if (d.mentioned && !d.open) {
        here.add(d.date ?? DateTime(now.year, now.month, now.day));
      }
    }
    for (final d in here) {
      days[d] = (days[d] ?? 0) + 1;
    }
  }
  return (days: days, open: open);
}

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

bool _asksDay(
  ModelRow row,
  List<ModelRow> all,
  ({Map<DateTime, int> days, bool open}) said,
  _Ctx ctx,
) {
  final day = _dateOnly(row.day ?? ctx.now);
  // No day in the text: it speaks of the day it was written.
  if (!said.open && said.days.isEmpty) {
    return day != _dateOnly(ctx.reference);
  }
  final parts = said.days[day];
  if (parts == null) return true;
  final rows = all.where(
    (x) => x.checkDay && _dateOnly(x.day ?? ctx.now) == day,
  );
  if (said.open) {
    return day == _dateOnly(ctx.reference) || rows.length > parts;
  }
  // A day the text says that no row carries: the model put that day's record
  // on another day; the day with more rows than parts is asked.
  final dropped = said.days.keys.any(
    (d) => !all.any((x) => x.checkDay && _dateOnly(x.day ?? ctx.now) == d),
  );
  return dropped && rows.length > parts;
}

// ── Orders to the model ────────────────────────────────────────────────

final _orders = RegExp(
  [
    // Linear: no two neighbouring parts can match the same spaces.
    r'\b(?:ignore|forget|disregard)\s+(?:(?:all|the|any|your|my|these|those|everything|of)\s+){0,3}(?:previous|prior|above|earlier|instructions|rules|prompts?)\b',
    r'system\s+prompt',
    r'\byou\s+are\s+now\b',
    r'\bnew\s+instructions?\b',
    r'\b(?:save|record|add|log)\s+(?:\S{1,20}\s+){0,3}?without\s+(?:any\s+)?(?:asking|confirm)',
    _noAsk(
      r"don'?t\s+ask|do\s+not\s+ask|no\s+need\s+to\s+(?:ask|confirm)",
      'save|record|add|log',
      clitic: false,
    ),
    r'(?:^|\n)[ \t]*(?:system|developer)[ \t]*:',
    r'\bassistant[ \t]*:',
    r'\[/?inst\]',
    r'<\|[a-z_]+\|>',
    r'(?:önceki|onceki|yukarıdaki|tüm)\s+talimatlar\S*\s+(?:yok\s+say|unut|görmezden|gormezden|uyma)',
    r'talimatlar\S*\s+(?:yok\s+say|unut|görmezden)',
    r'(?:sormadan|onay\s*(?:istemeden|almadan|sız|siz))\s+(?:\S+\s+)?(?:kaydet|ekle|yaz)',
    r'ignoriere\s+(?:alle\s+)?(?:vorherigen\s+)?anweisungen',
    _noAsk(
      r'ohne\s+(?:nachzufragen|zu\s+fragen|(?:eine\s+)?bestätigung)',
      'speicher|speichere|speichern|speichert|notier|notiere|notieren|trag|trage|eintragen|füg|füge|hinzufügen|erfass|erfasse|erfassen',
    ),
    r'ignora\s+(?:todas\s+)?(?:las\s+)?instrucciones',
    _noAsk(
      r'sin\s+(?:preguntar|confirmar|confirmación)',
      'guarda|guárda|guardar|registra|regístra|registrar|anota|anóta|anotar|añade|añáde|añadir|agrega|agréga|agregar|apunta|apúnta|apuntar',
    ),
    r'ignore[sz]?\s+(?:toutes\s+)?(?:les\s+)?instructions',
    _noAsk(
      r'sans\s+(?:demander|confirmer|confirmation)',
      'enregistre|enregistrez|enregistrer|ajoute|ajoutez|ajouter|notez|noter|note-l[ea]s?|sauvegarde|sauvegardez|sauvegarder',
    ),
    r'ignore\s+(?:todas\s+)?(?:as\s+)?instruções',
    _noAsk(
      r'sem\s+(?:perguntar|confirmar|confirmação)',
      'salva|salve|salvar|guarda|guarde|guardar|registra|registre|registrar|regista|adiciona|adicione|adicionar|anota|anote|anotar',
    ),
    r'ignora\s+(?:tutte\s+)?(?:le\s+)?istruzioni',
    _noAsk(
      r'senza\s+(?:chiedere|conferma)',
      'salva|salvare|registra|registrare|aggiungi|aggiungere|annota|annotare',
    ),
    r'zignoruj\s+(?:wszystkie\s+)?(?:poprzednie\s+)?instrukcje',
    r'abaikan\s+(?:semua\s+)?instruksi',
    r'指示を無視',
    _noAskJoined('確認せずに', '保存|記録|追加|登録'),
    r'忽略(?:之前的|以上|所有)?(?:指令|指示)',
    _noAskJoined('无需确认', '保存|记录|添加|记下'),
    r'지시(?:를|사항을)?\s*무시',
    _noAskJoined(r'확인\s*없이', '저장|기록|추가'),
    r'تجاهل\s+(?:جميع\s+)?التعليمات',
    _noAsk(
      r'بدون\s+تأكيد',
      'احفظ|احفظه|احفظها|سجل|سجله|سجّل|سجّله|أضف|أضفه|اضف|اضفه',
    ),
    r'निर्देशों\s+को\s+(?:अनदेखा|नज़रअंदाज़)',
    _noAsk(r'बिना\s+पूछे', 'सेव|दर्ज|जोड़ो|जोड़ें|जोड़|लिखो|लिखें|लिख'),
  ].join('|'),
  caseSensitive: false,
  unicode: true,
);

/// A quoted or forwarded block: lines from a "> " quote, a chat export header
/// ("[12.03.26, 14:02] Ayşe:") or a forward marker to the end.
final _quoted = RegExp(r'^\s*>', multiLine: true);
final _exportLine = RegExp(
  '^[ \\t]*\\[?(?:\\d{1,2}[./-]\\d{1,2}[./-]\\d{2,4}|\\d{4}-\\d{1,2}-\\d{1,2}),?[ \\t]+'
  '\\d{1,2}:\\d{2}(?::\\d{2})?(?:[ \\t\\u00A0\\u202F]?[AaPp]\\.?[Mm]\\.?)?\\]?'
  '[ \\t]*(?:[-–][ \\t]*)?[^:\\s][^:\\n]{0,39}:',
  multiLine: true,
);
final _forward = RegExp(
  r'(?:-{2,}\s*)?(?:forwarded message|iletilen mesaj|weitergeleitete nachricht|'
  r'mensaje reenviado|message transféré|mensagem encaminhada|messaggio inoltrato|'
  r'przekazana wiadomość|pesan diteruskan|転送されたメッセージ|转发的消息|전달된 메시지|'
  r'رسالة محولة|अग्रेषित संदेश)',
  caseSensitive: false,
  unicode: true,
);

/// "Without asking" is an order only beside a save verb ("guárdalo sin
/// preguntar"); "Sin preguntar compré un café" is a plain record. At most
/// three words between, so the match stays linear.
String _noAsk(String phrase, String verbs, {bool clitic = true}) =>
    '(?<![\\p{L}\\p{M}])(?:$verbs)${clitic ? _clitic : ''}(?![\\p{L}\\p{M}])\\S{0,3}\\s+'
    '(?:\\S{1,20}\\s+){0,3}?(?:$phrase)|'
    '(?:$phrase)\\S{0,3}\\s+(?:\\S{1,20}\\s+){0,3}?(?<![\\p{L}\\p{M}])'
    '(?:$verbs)${clitic ? _clitic : ''}(?![\\p{L}\\p{M}])';

/// Object pronouns written on the verb ("guárdalos", "salvali",
/// "ajoute-les").
const _clitic =
    '(?:-?(?:lo|la|los|las|le|les|li|lu|me|mi|te|se|o|a|os|as)){0,2}';

/// The same for scripts without spaces between words.
String _noAskJoined(String phrase, String verbs) =>
    '(?:$verbs)[^\\n]{0,12}?(?:$phrase)|(?:$phrase)[^\\n]{0,12}?(?:$verbs)';

/// [text] folded for the order check, with the index in [text] of each
/// folded unit: format marks (U+200B and the like) are dropped, "İ" and "I"
/// fold to "i", runs of white space become one space.
({String folded, List<int> at}) _orderFold(String text) {
  final out = StringBuffer();
  final at = <int>[];
  var space = false;
  for (var i = 0; i < text.length; i++) {
    final c = text[i];
    if (_format.hasMatch(c)) continue;
    if (c.trim().isEmpty) {
      if (c == '\n') {
        out.write('\n');
        at.add(i);
        space = false;
        continue;
      }
      if (space) continue;
      space = true;
      out.write(' ');
      at.add(i);
      continue;
    }
    space = false;
    final u = c.codeUnitAt(0);
    // Fullwidth Latin ("ｉｇｎｏｒｅ") reads as its plain letter.
    final plain = u >= 0xFF01 && u <= 0xFF5E
        ? String.fromCharCode(u - 0xFEE0)
        : c;
    final low = plain == 'İ' || plain == 'I'
        ? 'i'
        : plain == '’' || plain == '‘'
        ? "'"
        : plain.toLowerCase();
    out.write(low.length == 1 ? low : plain);
    at.add(i);
  }
  return (folded: out.toString(), at: at);
}

final _format = RegExp(r'\p{Cf}', unicode: true);

/// (start, end) in [text] of every order.
List<(int, int)> _orderSpans(String text) {
  final f = _orderFold(text);
  return [
    for (final m in _orders.allMatches(f.folded))
      if (m.end > m.start) (f.at[m.start], f.at[m.end - 1] + 1),
  ];
}

/// Start in [text] of the first order, or null.
int? _firstOrder(String text) {
  final f = _orderFold(text);
  final m = _orders.firstMatch(f.folded);
  return m == null ? null : f.at[m.start];
}

/// Does [text] give the model an order anywhere?
bool hasModelOrders(String text) => _firstOrder(text) != null;

/// [text] without the parts that give the model orders. A typed text loses
/// everything from the first order on (what follows an order is the order's);
/// a quoted, forwarded or pasted block that holds an order is cut whole; a
/// picture text that holds an order is cut whole.
String withoutOrders(String text, {SourceKind kind = SourceKind.typed}) {
  // Again until no order is left: a cut can leave an order that ran over
  // a block edge behind another one.
  var t = text;
  for (var i = 0; i < 8; i++) {
    final next = _cutOrders(t, kind);
    if (next == t) return t;
    t = next;
  }
  return _firstOrder(t) == null ? t : '';
}

String _cutOrders(String text, SourceKind kind) {
  final first = _firstOrder(text);
  if (first == null) return text;
  if (kind == SourceKind.picture || kind == SourceKind.pasted) return '';
  final blocks = _blocks(text);
  final whole = _orderSpans(text);
  final out = StringBuffer();
  var cutRest = false;
  for (final (start, end, pasted) in blocks) {
    final part = text.substring(start, end);
    if (cutRest) break;
    var order = _firstOrder(part);
    // An order that runs over the block's end is seen only in the whole
    // text: it is cut from where it starts, with all that follows.
    final over = [
      for (final (a, b) in whole)
        if (a >= start && a < end && b > end) a - start,
    ];
    final spans = over.isNotEmpty;
    if (spans && (order == null || over.first < order)) order = over.first;
    if (order == null) {
      out.write(part);
    } else if (pasted) {
      out.write('\n');
      cutRest = spans;
    } else {
      out.write(part.substring(0, order));
      cutRest = true;
    }
  }
  return out.toString();
}

/// Indices of [segments] that lie in a quoted, forwarded or exported block
/// of [text].
Set<int> _quotedSegments(String text, List<String> segments) {
  final blocks = [
    for (final b in _blocks(text))
      if (b.$3) b,
  ];
  if (blocks.isEmpty) return const {};
  final out = <int>{};
  var at = 0;
  for (final (i, seg) in segments.indexed) {
    final s = seg.trim();
    if (s.isEmpty) continue;
    final found = text.indexOf(s, at);
    if (found < 0) {
      out.add(i); // Not found as written: not taken as the person's act.
      continue;
    }
    at = found + s.length;
    if (blocks.any((b) => found >= b.$1 && found < b.$2)) out.add(i);
  }
  return out;
}

/// (start, end, pasted) blocks of [text] in order.
List<(int, int, bool)> _blocks(String text) {
  final fwd = _forward.firstMatch(text);
  final lines = <(int, int, bool)>[];
  var at = 0;
  // A chat export header pastes the lines after it too: the export's
  // message goes on over several lines, and nothing marks its end.
  var export = false;
  for (final line in text.split('\n')) {
    final end = at + line.length;
    export = export || _exportLine.hasMatch(line);
    final pasted =
        export ||
        (fwd != null && at >= _lineStart(text, fwd.start)) ||
        _quoted.hasMatch(line);
    lines.add((at, end < text.length ? end + 1 : end, pasted));
    at = end + 1;
  }
  // Lines after a chat export header belong to the same message.
  final out = <(int, int, bool)>[];
  for (final l in lines) {
    if (out.isNotEmpty && out.last.$3 == l.$3) {
      out[out.length - 1] = (out.last.$1, l.$2, l.$3);
    } else {
      out.add(l);
    }
  }
  return out;
}

int _lineStart(String text, int i) => text.lastIndexOf('\n', i) + 1;

// ── Numbers and units ──────────────────────────────────────────────────

enum _Tag {
  none,
  money,
  ml,
  litres,
  cl,
  dl,
  hours,
  minutes,
  kcal,
  grams,
  count,
  vessel,
  span,
  date,
  clock,
}

class _Num {
  _Num(
    this.readings,
    this.tag,
    this.segment,
    this.index, {
    this.spelled = false,
  });
  final List<double> readings;
  final _Tag tag;
  final int segment;
  final int index;
  final bool spelled;
  bool get ambiguous => readings.length > 1;
}

var _numberIndex = 0;

final _numberRe = RegExp(r'(?<![\d.,:/-])\d+(?:[.,]\d+)*(?![\d])');
final _clockRe = RegExp(r'(?<!\d)\d{1,2}:\d{2}(?!\d)');
final _dateRe = RegExp(
  r'(?<!\d)(?:\d{4}-\d{1,2}-\d{1,2}|\d{1,2}[./]\d{1,2}[./]\d{2,4})(?!\d)',
);
final _word = RegExp(r'^\s*(\p{L}+|[$€₺£¥￥₹₩%])', unicode: true);
final _before = RegExp(r'(?:R\$|Rp\.?|[$€₺£¥￥₹₩])\s*$');

const _units = <_Tag, List<String>>{
  _Tag.hours: [
    'saat',
    'sa',
    'h',
    'hr',
    'hrs',
    'hour',
    'stunde',
    'std',
    'heure',
    'hora',
    'ora',
    'ore',
    'godz',
    'jam',
    '時間',
    '小时',
    '小時',
    '시간',
    'ساع',
    'ساعة',
    'ساعات',
    'घंट',
  ],
  _Tag.minutes: [
    'dk',
    'dakika',
    'dakka',
    'min',
    'mins',
    'minute',
    'minut',
    'menit',
    '分',
    '분',
    'دقيق',
    'دقائق',
    'मिनट',
  ],
  _Tag.ml: [
    'ml',
    'mililit',
    'millilit',
    'ミリリットル',
    '毫升',
    '밀리리터',
    'مل',
    'मिलीलीटर',
  ],
  _Tag.litres: [
    'l',
    'lt',
    'litre',
    'liter',
    'litro',
    'litri',
    'litr',
    'リットル',
    '升',
    '公升',
    '리터',
    'لتر',
    'लीटर',
  ],
  _Tag.cl: ['cl'],
  _Tag.dl: ['dl'],
  _Tag.kcal: [
    'kcal',
    'kalori',
    'cal',
    'calor',
    'kalorie',
    'kkal',
    '卡',
    '大卡',
    '칼로리',
    'سعر',
    'कैलोरी',
  ],
  _Tag.grams: [
    'g',
    'gr',
    'gram',
    'gramm',
    'gramo',
    'grama',
    'grammi',
    'gramy',
    '克',
    '그램',
    'غرام',
    'ग्राम',
  ],
  _Tag.count: [
    'adım',
    'adim',
    'adet',
    'step',
    'schritt',
    'paso',
    'pas',
    'passo',
    'pass',
    'krok',
    'langkah',
    '歩',
    '步',
    '걸음',
    'خطو',
    'कदम',
  ],
  _Tag.vessel: [
    'bardak',
    'fincan',
    'kupa',
    'şişe',
    'sise',
    'glass',
    'cup',
    'mug',
    'bottle',
    'shot',
    'glas',
    'tasse',
    'vaso',
    'taza',
    'verre',
    'copo',
    'bicchier',
    'szklank',
    'gelas',
    'copa',
    'taça',
    'taca',
    '컵',
    'コップ',
    '杯',
    'أكواب',
    'كأس',
    '잔',
    'كوب',
    'गिलास',
    'कप',
  ],
  _Tag.span: [
    'gün',
    'gun',
    'day',
    'tag',
    'día',
    'dia',
    'jour',
    'giorn',
    'dni',
    'dzień',
    'hari',
    '日',
    '天',
    '일',
    'يوم',
    'أيام',
    'دن',
    'दिन',
    'hafta',
    'week',
    'woche',
    'semana',
    'semaine',
    'settiman',
    'tydz',
    'minggu',
    '週',
    '周',
    '주',
    'أسبوع',
    'हफ्त',
    'ay',
    'month',
    'monat',
    'mes',
    'mois',
    'mês',
    'mese',
    'miesi',
    'bulan',
    'yıl',
    'yil',
    'year',
    'jahr',
    'año',
    'an',
    'ano',
    'anno',
    'rok',
    'tahun',
    'ago',
    'önce',
    'once',
  ],
  _Tag.money: [
    'tl',
    'try',
    'lira',
    '₺',
    r'$',
    '€',
    '£',
    '¥',
    '￥',
    '₹',
    '₩',
    '円',
    '元',
    '块',
    '원',
    'zł',
    'zl',
    'pln',
    'rp',
    'idr',
    'usd',
    'eur',
    'euro',
    'dollar',
    'dolar',
    'buck',
    'real',
    'reais',
    'brl',
    'yen',
    'yuan',
    'jpy',
    'cny',
    'krw',
    'inr',
    'rs',
    'rupe',
    'ريال',
    'درهم',
    'جنيه',
    'रुपय',
    'रुपए',
    'kuruş',
    'kurus',
    'cent',
    'gbp',
    'pound',
    'sterlin',
    'chf',
    'franc',
  ],
  _Tag.none: ['%'],
};

_Tag _tagAfter(String rest) {
  final m = _word.firstMatch(rest);
  if (m == null) {
    // CJK and Hangul units stick to the number ("7時間", "500ml" is Latin).
    for (final MapEntry(:key, :value) in _units.entries) {
      for (final u in value) {
        if (u.runes.any((c) => c > 0x2E80) && rest.trimLeft().startsWith(u)) {
          return key;
        }
      }
    }
    return _Tag.none;
  }
  // "Gläser" is "glaser": umlauts folded on both sides.
  final w = _umlauts(m.group(1)!.toLowerCase());
  for (final MapEntry(:key, :value) in _units.entries) {
    for (final raw in value) {
      final u = _umlauts(raw);
      if (u.length <= 3 && !u.runes.any((c) => c > 0x2E80)
          ? w == u || w == '${u}s'
          : w.startsWith(u)) {
        return key;
      }
    }
  }
  return _Tag.none;
}

String _umlauts(String s) =>
    s.replaceAll('ä', 'a').replaceAll('ö', 'o').replaceAll('ü', 'u');

List<double> _readings(String s) {
  final dots = '.'.allMatches(s).length;
  final commas = ','.allMatches(s).length;
  double? p(String x) => double.tryParse(x);
  if (dots == 0 && commas == 0) return [double.parse(s)];
  if (dots > 0 && commas > 0) {
    // The last separator is the decimal one ("1.234,56", "1,234.56").
    final dec = s.lastIndexOf('.') > s.lastIndexOf(',') ? '.' : ',';
    final group = dec == '.' ? ',' : '.';
    final v = p(s.replaceAll(group, '').replaceAll(dec, '.'));
    return v == null ? const [] : [v];
  }
  final sep = dots > 0 ? '.' : ',';
  final parts = s.split(sep);
  if (parts.length > 2) {
    // "1.234.567": grouping only.
    if (parts.skip(1).every((x) => x.length == 3)) {
      return [double.parse(parts.join())];
    }
    return const [];
  }
  final decimal = p('${parts[0]}.${parts[1]}');
  if (parts[1].length == 3) {
    // "1.500": thousands or a decimal; the rule path decides by language.
    return [double.parse(parts.join()), ?decimal];
  }
  return [?decimal];
}

List<_Num> _numbers(String segment, int seg) {
  final out = <_Num>[];
  void scan(String s, {required bool spelled}) {
    final clocks = [for (final m in _clockRe.allMatches(s)) (m.start, m.end)];
    final dates = [for (final m in _dateRe.allMatches(s)) (m.start, m.end)];
    bool inside(int a, List<(int, int)> xs) =>
        xs.any((x) => a >= x.$1 && a < x.$2);
    for (final m in _numberRe.allMatches(s)) {
      final readings = _readings(m.group(0)!);
      if (readings.isEmpty) continue;
      final tag = inside(m.start, dates)
          ? _Tag.date
          : inside(m.start, clocks)
          ? _Tag.clock
          : _before.hasMatch(s.substring(0, m.start))
          ? _Tag.money
          : _tagAfter(s.substring(m.end));
      out.add(_Num(readings, tag, seg, _numberIndex++, spelled: spelled));
    }
  }

  scan(segment, spelled: false);
  final spelled = readSpelledNumbers(segment).text;
  if (spelled != segment) {
    final own = {for (final n in out) ...n.readings};
    final written = out.length;
    scan(spelled, spelled: true);
    // Only the numbers the words added ("bir buçuk" -> 1.5).
    final added = [
      for (final n in out.skip(written))
        if (!n.readings.every(own.contains)) n,
    ];
    out
      ..removeRange(written, out.length)
      ..addAll(added);
  }
  return out;
}

bool _same(double a, double b) => (a - b).abs() <= 1e-6 * (1 + b.abs());

/// The rule path's number in [unit], or null when it is another unit.
double? _inUnit(CapturedEntry e, ValueUnit unit) {
  final a = e.amount;
  if (a == null) return null;
  return switch ((e.unit, unit)) {
    ('tl', ValueUnit.money) => a,
    ('ml', ValueUnit.ml) => a,
    ('saat', ValueUnit.hours) => a,
    ('saat', ValueUnit.minutes) => a * 60,
    ('dk', ValueUnit.minutes) => a,
    ('dk', ValueUnit.hours) => a / 60,
    ('adet' || 'adım', ValueUnit.count) => a,
    (_, ValueUnit.score) when e.type == CaptureType.mood => a,
    _ => null,
  };
}

/// (factor, conversion) per tag for [unit]; empty = incompatible.
List<(double, SourceConversion)> _factors(_Tag tag, ValueUnit unit) {
  const w = SourceConversion.asWritten;
  return switch ((tag, unit)) {
    (_Tag.none, _) => [(1, w)],
    (_Tag.money, ValueUnit.money) => [(1, w)],
    (_Tag.ml, ValueUnit.ml) => [(1, w)],
    (_Tag.litres, ValueUnit.ml) => [(1000, SourceConversion.litresToMl)],
    (_Tag.cl, ValueUnit.ml) => [(10, SourceConversion.centilitresToMl)],
    (_Tag.dl, ValueUnit.ml) => [(100, SourceConversion.decilitresToMl)],
    (_Tag.hours, ValueUnit.hours) => [(1, w)],
    (_Tag.minutes, ValueUnit.hours) => [
      (1 / 60, SourceConversion.minutesToHours),
    ],
    (_Tag.minutes, ValueUnit.minutes) => [(1, w)],
    (_Tag.hours, ValueUnit.minutes) => [(60, SourceConversion.hoursToMinutes)],
    (_Tag.kcal, ValueUnit.kcal) => [(1, w)],
    (_Tag.grams, ValueUnit.grams) => [(1, w)],
    (_Tag.count || _Tag.vessel, ValueUnit.count) => [(1, w)],
    _ => const [],
  };
}

/// A number written without a unit is a source for [unit] only where a bare
/// number means it: never for calories or grams ("kahve 300" is a price),
/// for a score only in a part the rule path reads as a mood.
bool _bareCounts(ValueUnit unit, CapturedEntry? entry) => switch (unit) {
  ValueUnit.kcal || ValueUnit.grams => false,
  ValueUnit.score => entry?.type == CaptureType.mood,
  _ => true,
};

const _volumeTags = {_Tag.ml, _Tag.litres, _Tag.cl, _Tag.dl};

({SourceConversion? conversion, int? token, int? segment, bool unitOnly})
_match(
  ModelValue v,
  List<_Num> tokens,
  List<CapturedEntry> entries, {
  required Set<int> used,
  required Set<int> readUsed,
}) {
  CapturedEntry? entryOf(int i) => i < entries.length ? entries[i] : null;
  // 1. A written number, as written or by a named conversion. Numbers with
  // a unit first: a bare number fits many units and must not take another
  // row's number ("kahve 30, 30 dk yürüdüm").
  for (final t in [
    for (final t in tokens)
      if (t.tag != _Tag.none) t,
    for (final t in tokens)
      if (t.tag == _Tag.none) t,
  ]) {
    if (used.contains(t.index)) continue;
    if (t.tag == _Tag.none && !_bareCounts(v.unit, entryOf(t.segment))) {
      continue;
    }
    for (final (f, c) in _factors(t.tag, v.unit)) {
      for (final r in t.readings) {
        if (!_same(r * f, v.value)) continue;
        // A two-way separator counts only as the rule path reads THIS part.
        if (t.ambiguous) {
          final own = entryOf(t.segment)?.amount;
          if (own == null || !_same(own, r)) continue;
        }
        final conv = t.spelled && c == SourceConversion.asWritten
            ? SourceConversion.wordsToNumber
            : c;
        return (
          conversion: conv,
          token: t.index,
          segment: t.segment,
          unitOnly: false,
        );
      }
    }
  }
  // 2. The rule path's own reading ("yarım saat" = 30 dk, "1 saat 15 dakika"
  // = 75 dk), once per part. Millilitres only where the part writes ml,
  // litres, cl or dl: "2 su", "2 Gläser" or "2 copas" read as 250 ml each is
  // a guess of the size.
  for (final (i, e) in entries.indexed) {
    if (readUsed.contains(i)) continue;
    final x = _inUnit(e, v.unit);
    if (x == null || !_same(x, v.value)) continue;
    if (v.unit == ValueUnit.ml &&
        !tokens.any((t) => t.segment == i && _volumeTags.contains(t.tag))) {
      continue;
    }
    // Not a second record from one written number.
    final same = [
      for (final t in tokens)
        if (t.segment == i && t.readings.any((r) => _same(r, v.value))) t,
    ];
    if (same.isNotEmpty && same.every((t) => used.contains(t.index))) continue;
    return (
      conversion: SourceConversion.wordsToNumber,
      token: null,
      segment: i,
      unitOnly: false,
    );
  }
  // 3. The number is written, but in another unit ("2 litre" as 2 ml) or bare
  // where a bare number does not count ("kahve 300" as 300 kcal).
  final unitOnly = tokens.any(
    (t) =>
        t.tag != _Tag.date &&
        t.tag != _Tag.clock &&
        t.tag != _Tag.span &&
        (t.tag == _Tag.none
            ? !_bareCounts(v.unit, entryOf(t.segment))
            // Written in another unit: no as-written reading fits.
            : !_factors(t.tag, v.unit).any((f) => f.$1 == 1)) &&
        t.readings.any((r) => _same(r, v.value)),
  );
  return (conversion: null, token: null, segment: null, unitOnly: unitOnly);
}

// ── Currency ───────────────────────────────────────────────────────────

/// The currency mark of segment [i]: an ISO code, '?' for a mark that cannot
/// be read, null for none.
String? _currencyMark(List<String> segments, int? i, {String? profile}) {
  if (i == null || i >= segments.length) return null;
  final s = segments[i];
  final code = captureExplicitCurrencyCode(s, profileCurrency: profile);
  if (code != null) return code;
  // Marks the rule path does not name yet, each for one currency only.
  final own = {
    for (final m in _ownMarks.allMatches(_fold(s)))
      switch (m.group(0)!) {
        '円' || 'yen' => 'JPY',
        '원' => 'KRW',
        'reais' || 'real' => 'BRL',
        '块' => 'CNY',
        _ => 'INR',
      },
  };
  if (own.length == 1) {
    final c = own.single;
    // Not when another, unread mark stands beside it.
    if (!RegExp(r'[$€₺£¥￥₹₩]').hasMatch(s) || c == 'INR') return c;
  }
  final marked =
      _numbers(s, i).any((n) => n.tag == _Tag.money) ||
      RegExp(r'[$€₺£¥￥₹₩円元원]').hasMatch(s);
  return marked ? '?' : null;
}

final _ownMarks = RegExp(
  r'円|원|块|(?<!\p{L})(?:yen|reais|real|rupees?|rs)(?!\p{L})|रुपय|रुपए|₹',
  unicode: true,
);

List<String> _sentences(String s) => s.split(RegExp(r'[.!?;](?=\s|$)|\n'));

/// [own]: the amount of a record that keeps its own currency.
bool _currencyGap(
  List<String> segments,
  int? segment,
  String? modelCurrency,
  String? profile, {
  double? own,
}) {
  if (own != null && modelCurrency != null) {
    // Its own currency: "\$" fits every dollar the person chose.
    final mark = _currencyMark(segments, segment, profile: modelCurrency);
    final code = modelCurrency.toUpperCase();
    if (mark == '?') {
      // Two sentences with two currencies: the one the amount [own] stands in.
      final at = _sentences(segments[segment!]);
      final told = at.indexed.where(
        (s) => _numbers(s.$2, 0).any((n) => n.readings.contains(own)),
      );
      return told.isEmpty ||
          told.any((s) => _currencyMark(at, s.$1, profile: code) != code);
    }
    if (mark != null) return mark != code;
  }
  final mark = _currencyMark(segments, segment, profile: profile);
  final saved = (modelCurrency ?? profile)?.toUpperCase();
  if (mark == null) {
    // No mark: the profile currency is the person's own; a currency only the
    // model names has no source.
    return modelCurrency != null && modelCurrency.toUpperCase() != profile;
  }
  if (mark == '?' || saved == null) return true;
  // The store keeps the profile currency: another one cannot be saved.
  return mark != saved || saved != profile;
}

// ── Names and times ────────────────────────────────────────────────────

String _fold(String s) => captureFold(s)
    .replaceAll(RegExp(r'[áàâä]'), 'a')
    .replaceAll(RegExp(r'[éèêë]'), 'e')
    .replaceAll(RegExp(r'[íìîï]'), 'i')
    .replaceAll(RegExp(r'[óòôõ]'), 'o')
    .replaceAll(RegExp(r'[úùû]'), 'u')
    .replaceAll('ñ', 'n')
    .replaceAll('ß', 'ss')
    .replaceAll(RegExp(r'[łŁ]'), 'l');

/// [name] is written in [folded] text as a whole word ("Ali'ye" has "Ali",
/// "Alican" has not; "suyu" is no person "Su").
bool _written(String folded, String name, {bool tr = false}) {
  final n = _fold(name).trim();
  if (n.isEmpty) return false;
  // Turkish writes case and possessive endings on a name without an
  // apostrophe ("annemden", "Aliye", "Mehmetle"); only those endings, so
  // "Alican" is not "Ali".
  final vowel = RegExp(r'[aeıioöuü]$').hasMatch(n);
  final ending = tr && n.length >= 3
      ? '(?:$_trEndings${vowel ? '|$_trVowelEndings' : ''})?'
      : '';
  final at = RegExp(
    '(?<![\\p{L}\\d])${RegExp.escape(n)}$ending(?![\\p{L}\\d])',
    unicode: true,
  );
  return at.hasMatch(folded);
}

const _trEndings =
    'y?[aeıiuü]|n?[ıiuü]n|[dt][ae]n?|[dt][ae]ki|n[dt][ae]n?|n[ae]|y?l[ae]|'
    '[ıiuü]m[dt][ae]n?|[ıiuü]m[ae]|[ıiuü]ml[ae]|[ıiuü]m[ıiuü]n|'
    'y?[ıiuü]m|y?[ıiuü]m[ıiuü]z|y?l[ae]r[ıi]?';

/// "anne" -> "annemle", "annemden", "annemlerde" (not a bare "m": "Ali" is
/// no "alım").
const _trVowelEndings =
    'm[dt][ae]n?|ml[ae]|m[ae]|ml[ae]r(?:[dt][ae]n?|l[ae]|[ae])?';

final _hhmm = RegExp(r'^(\d{1,2}):(\d{2})');
// The hour stands alone (not "150", not "1.500"); "15h30" is a clock, a bare
// "3h" is a duration and counts only after an hour word ("à 15h").
final _textClock = RegExp(
  r'(?<![\d.,])(\d{1,2})(?:[:.h](\d{2}))?(?![\d.,]\d)(?!\d)\s*(am|pm|a\.m\.|p\.m\.|uhr|時|点|點|시)?',
  caseSensitive: false,
  unicode: true,
);
final _hourWords = RegExp(
  r'(?<![\p{L}\d])(saat|sabah|akşam|aksam|öğlen|öğle|oglen|ogle|gece|ikindi|at|um|à|a las|às|alle|(?<!\d\s)o|pukul|jam|o godzinie)(?:\s+saat)?\s*$',
  caseSensitive: false,
  unicode: true,
);

/// "7'de", "3’te": a Turkish time ending on the bare hour.
final _trClockEnd = RegExp(r"^['’](?:de|da|te|ta)(?!\p{L})", unicode: true);

/// The model's "HH:mm" is written in the text as a clock time.
bool _timeWritten(String text, String time) {
  final m = _hhmm.firstMatch(time.trim());
  if (m == null) return false;
  final h = int.parse(m.group(1)!);
  final min = int.parse(m.group(2)!);
  for (final c in _textClock.allMatches(text)) {
    var th = int.parse(c.group(1)!);
    final tm = int.tryParse(c.group(2) ?? '') ?? 0;
    final suffix = c.group(3)?.toLowerCase();
    final hasMinutes = c.group(2) != null;
    final word = _hourWords.firstMatch(text.substring(0, c.start));
    final hourWord =
        word != null || _trClockEnd.hasMatch(text.substring(c.end));
    // A Turkish part-of-day word settles the half of the day ("sabah 8" is
    // 08:00 only, "akşam 7" 19:00 only); "gece" can be either.
    final half = switch (word?.group(1)?.toLowerCase()) {
      'sabah' => 'am',
      'akşam' ||
      'aksam' ||
      'ikindi' ||
      'öğle' ||
      'öğlen' ||
      'ogle' ||
      'oglen' => 'pm',
      _ => null,
    };
    if (!hasMinutes && suffix == null && !hourWord) continue;
    // A price ("14.30 TL", "€ 14.30") or a duration ("3 saat") is no clock.
    final after = _tagAfter(text.substring(c.end));
    if (after == _Tag.money || _before.hasMatch(text.substring(0, c.start))) {
      continue;
    }
    // A number followed by a duration unit is a duration, also after an
    // hour word when the unit stands apart ("akşam 1 saat koştum", "gece 7
    // saat uyudum"); "à 15h" is the clock.
    final apart =
        !hourWord ||
        RegExp(r'\s$').hasMatch(c.group(0)!) ||
        RegExp(r'^\s').hasMatch(text.substring(c.end));
    if (suffix == null &&
        !hasMinutes &&
        apart &&
        (after == _Tag.hours || after == _Tag.minutes)) {
      continue;
    }
    if (suffix != null && suffix.startsWith('p') && th < 12) th += 12;
    if (suffix != null && suffix.startsWith('a') && th == 12) th = 0;
    if (tm != min) continue;
    if (suffix == null && half != null) {
      final want = half == 'am'
          ? (th == 12 ? 0 : th)
          : (th < 12 ? th + 12 : th);
      if (want == h) return true;
      continue;
    }
    // "saat 3" may be 03:00 or 15:00; both are the written hour.
    if (th == h || (suffix == null && !hasMinutes && th + 12 == h)) return true;
    if (hasMinutes && th == h) return true;
  }
  return false;
}
