/// L2-062 — the expense kind: a spend or an income said in a story becomes
/// ONE proposal with its amount (money: minor units plus currency), its day
/// and the part's words as note. Nothing is guessed: an amount the rule path
/// does not read, a currency that is not clear and a day that is open are
/// asked.
library;

import 'package:lifeos/application/story/kinds/subscription_kind.dart';
import 'package:lifeos/application/story/story_kind_support.dart';
import 'package:lifeos/application/story/story_origin_store.dart';
import 'package:lifeos/domain/compute/quick_capture_spelled.dart'
    show readSpelledNumbers;
import 'package:lifeos/domain/capture/capture_candidate.dart'
    show CandidateKind, CaptureCandidate;
import 'package:lifeos/domain/capture/capture_candidate_days.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/domain/compute/quick_capture_claim.dart'
    show capturePayerOpen, captureRepeats;
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/domain/model_check/model_answer_sources.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// Digits after the point per ISO currency (the rest have two).
const _zeroDigit = {'JPY', 'KRW', 'IDR'};
int currencyDigits(String code) => _zeroDigit.contains(code)
    ? 0
    : _threeDigit.contains(code)
    ? 3
    : 2;

/// Currencies with three minor digits (ISO 4217).
const _threeDigit = {'BHD', 'IQD', 'JOD', 'KWD', 'LYD', 'OMR', 'TND'};

/// Above this a minor amount is no longer exact in a double: asked.
const _maxMinor = 1e15;

/// minor = round(amount x 10^digits); null when [amount] has more decimals
/// than the currency has (then the amount is asked).
int? toMinor(double amount, String currency) {
  var f = 1;
  for (var i = 0; i < currencyDigits(currency); i++) {
    f *= 10;
  }
  final m = amount * f;
  if (!m.isFinite || m <= 0 || m > _maxMinor) return null;
  final r = m.roundToDouble();
  return (m - r).abs() < 1e-6 ? r.toInt() : null;
}

double fromMinor(int minor, String currency) {
  var f = 1;
  for (var i = 0; i < currencyDigits(currency); i++) {
    f *= 10;
  }
  return minor / f;
}

class ExpenseProposal extends Proposal {
  const ExpenseProposal({
    required this.partIndex,
    required this.span,
    required this.income,
    required this.amount,
    required this.day,
    required this.note,
    required this.writtenAt,
    this.raw = '',
    this.dayPhrase,
    this.storyText = '',
    this.entity,
  });

  @override
  String get kindId => ExpenseKind.kindId;
  @override
  final int partIndex;
  @override
  final SourceSpan span;

  /// Money in (salary) or out (spend).
  final bool income;
  final SourcedField amount;
  final SourcedField day;
  final SourcedField note;

  /// The day the story was written: a story without a day speaks of it.
  final DateTime writtenAt;

  /// The proposal's own words (for the day rule).
  final String raw;

  /// The day words the rule path read in [raw].
  final String? dayPhrase;

  /// The story's text, so [withDay] can place the day words.
  final String storyText;

  /// L2-063: the person, account or place the words name. Null = the words
  /// name none of the owner's entities (no link, no question). One entity:
  /// linked, with the span of its name. Two or more of that name: asked
  /// ([EntitySpec.candidates]) until the person picks one or [NoEntity].
  final SourcedField? entity;

  /// The confirmed link; null for none, asked or [NoEntity].
  EntityRef? get entityRef =>
      entity?.value is EntityRef ? entity!.value as EntityRef : null;

  Money? get money => amount.value as Money?;
  String? get dayValue => day.value as String?;

  @override
  List<SourcedField> get fields => [amount, day, note, ?entity];

  @override
  CaptureDayPart? get dayPart => raw.isEmpty
      ? null
      : (raw: raw, record: true, document: false, ahead: false, sleep: false);

  @override
  Proposal withDay(ResolvedDay day) => _copy(
    day: storyDayField(
      day,
      writtenAt: writtenAt,
      text: storyText,
      near: span.start,
      phrase: dayPhrase,
    ),
  );

  @override
  Proposal withField(String key, Object? value) {
    // A value of the wrong type is never kept: the field is asked again.
    SourcedField fix(SourcedField f, bool ok) => SourcedField(
      key: f.key,
      spec: f.spec,
      value: ok ? value : null,
      conversion: SourceConversion.confirmed,
      checkFields: f.checkFields,
    );
    return switch (key) {
      'amount' => _copy(amount: fix(amount, value is Money)),
      'day' => _copy(day: fix(day, value is String)),
      'note' => _copy(note: fix(note, value is String)),
      // Only one of the offered entities, the linked one, or none of them:
      // never a link the words did not offer.
      'entity' when entity != null => _entityFix(value),
      _ => throw ArgumentError.value(key, 'key'),
    };
  }

  ExpenseProposal _copy({
    SourcedField? amount,
    SourcedField? day,
    SourcedField? note,
    SourcedField? entity,
  }) {
    return ExpenseProposal(
      partIndex: partIndex,
      span: span,
      income: income,
      amount: amount ?? this.amount,
      day: day ?? this.day,
      note: note ?? this.note,
      writtenAt: writtenAt,
      raw: raw,
      dayPhrase: dayPhrase,
      storyText: storyText,
      entity: entity ?? this.entity,
    );
  }

  ExpenseProposal _entityFix(Object? value) {
    final f = entity!;
    // The single linked entity is kept as it was offered (its own label).
    final v =
        (f.spec as EntitySpec).valueOf(value) ??
        (value is EntityRef && value == f.value ? f.value : null);
    return _copy(
      entity: SourcedField(
        key: f.key,
        spec: f.spec,
        value: v,
        conversion: SourceConversion.confirmed,
      ),
    );
  }

  /// A copy with the entity field [f] (the prepare step sets it).
  ExpenseProposal withEntity(SourcedField? f) => ExpenseProposal(
    partIndex: partIndex,
    span: span,
    income: income,
    amount: amount,
    day: day,
    note: note,
    writtenAt: writtenAt,
    raw: raw,
    dayPhrase: dayPhrase,
    storyText: storyText,
    entity: f,
  );

  @override
  Map<String, Object?> toJson() => {
    'kind': kindId,
    'part': partIndex,
    'span': [span.start, span.end],
    'income': income,
    'amount': money == null
        ? null
        : {'minor': money!.minor, 'currency': money!.currency},
    'day': dayValue,
    'note': note.value,
    if (entityRef != null) 'entity': entityRef!.toJson(),
  };
}

/// The one journaled write of a daily movement and its derived rows. The
/// finance family (L2-043) gives the real one; until then the app has none
/// and the writer answers noGate.
abstract interface class ExpenseMovementPort {
  /// ONE journaled Drift write (kind `finance_tx`) through [c.gate], with
  /// [c.key] as idempotency key and [c.recordId] as record id, into the scope
  /// of [c.ownerRef]; fails when the active scope differs.
  Future<WriteResult> writeMovement(
    KindWriteContext c, {
    required Money amount,
    required String day,
    required bool income,
    required String note,
  });

  /// Derived rows of [ownerRef]'s movements on [day] (Today strip row, brain
  /// cell): missing ones written, those of undone movements removed.
  Future<void> settle(String ownerRef, String day);

  /// Expense sums of the day and of the month of [day], by currency in minor
  /// units, read by the functions the finance screens use.
  Future<Map<String, num>> spend(String ownerRef, String day, TotalPeriod p);

  /// Saved movements of [ownerRef] on [day], as the screens read them.
  Future<List<ExistingRecord>> movementsOn(String ownerRef, String day);
}

/// The port the app binds at start (null = no finance family yet).
abstract final class ExpenseMovementPorts {
  static ExpenseMovementPort? current;
}

class ExpenseWriter implements KindWriter {
  ExpenseWriter([this._port]);
  final ExpenseMovementPort? _port;
  ExpenseMovementPort? get port => _port ?? ExpenseMovementPorts.current;

  @override
  Future<KindWriteResult> write(Proposal p, KindWriteContext c) async {
    final port = this.port;
    if (port == null) return const KindWriteResult(StoryWriteStatus.noGate);
    if (p is! ExpenseProposal) {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'kind');
    }
    final money = p.money, day = p.dayValue;
    if (money == null || day == null || money.minor <= 0) {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'asked');
    }
    final r = await port.writeMovement(
      c,
      amount: money,
      day: day,
      income: p.income,
      note: (p.note.value as String?) ?? '',
    );
    // Movements go through the main database gate: a failed write is rolled
    // back whole and leaves no journal row, so the key stays usable.
    return storyResultOf(r, c.recordId, failedLeavesNoRow: true);
  }

  @override
  Future<void> settle(String ownerRef, String day) async =>
      port?.settle(ownerRef, day);
}

class SpendTotal implements KindTotal {
  SpendTotal(this.period, [this._port]);
  final TotalPeriod period;
  final ExpenseMovementPort? _port;

  @override
  String get key => period == TotalPeriod.day ? 'spend.day' : 'spend.month';

  /// Calls the finance screens' own sums through the port (settled first).
  @override
  Future<Map<String, num>> read(TotalQuery q) async {
    final port = _port ?? ExpenseMovementPorts.current;
    if (port == null) return const {};
    await port.settle(q.ownerRef, q.day);
    return port.spend(q.ownerRef, q.day, period);
  }
}

class ExpenseKind implements StoryKind, KindDuplicates, KindPrepare {
  ExpenseKind({this._port, this.release = KindRelease.off, this._entities});

  static const kindId = 'expense';
  final ExpenseMovementPort? _port;
  final EntityDirectory? _entities;

  /// L2-063: the entity the proposal's own words name, read from the owner's
  /// directory. Renewed after every fix (the words may have changed); a link
  /// the person already confirmed or declined stays. No directory, an
  /// unreadable one, or no name in the words: no entity field.
  @override
  Future<Proposal> prepare(Proposal p, String ownerRef) async {
    if (p is! ExpenseProposal) return p;
    // Words the person changed no longer offer the old name: no link, also
    // not one chosen on the old words.
    final words = p.note.span == null ? '' : (p.note.value as String? ?? '');
    if (words.isEmpty) return p.withEntity(null);
    final f = p.entity;
    if (f != null && f.conversion == SourceConversion.confirmed) return p;
    final dir = _entities ?? EntityDirectories.current;
    if (dir == null) return p.withEntity(null);
    final List<EntityRef> all;
    try {
      all = await dir.entitiesOf(ownerRef);
    } on Object {
      return p.withEntity(null);
    }
    final m = entityMentionIn(words, all);
    if (m == null) return p.withEntity(null);
    final at = p.note.span!.start;
    final one = m.candidates.length == 1;
    return p.withEntity(
      SourcedField(
        key: 'entity',
        // The one linked entity is offered too: a fix chooses it or none.
        spec: EntitySpec(m.candidates),
        value: one ? m.candidates.single : null,
        span: one ? SourceSpan(at + m.start, at + m.end) : null,
      ),
    );
  }

  @override
  String get id => kindId;
  @override
  int get version => 1;
  @override
  final KindRelease release;
  @override
  Set<MessageRoute> get routes => const {MessageRoute.record};
  @override
  Set<String> get replaces => const {};

  @override
  late final KindWriter writer = ExpenseWriter(_port);

  @override
  late final List<KindTotal> totals = [
    SpendTotal(TotalPeriod.day, _port),
    SpendTotal(TotalPeriod.month, _port),
  ];

  @override
  List<Proposal> propose(StoryPart part, StoryContext ctx) {
    final cands = parseCaptureCandidates(
      part.text,
      now: ctx.now,
      dayFirst: ctx.input.dayFirst,
      languageCode: part.language,
      askRepeats: false,
    );
    final out = <Proposal>[];
    var from = 0;
    for (final c in cands) {
      if (c.kind != CandidateKind.expense && c.kind != CandidateKind.income) {
        continue;
      }
      final at = part.start < 0 ? -1 : placeOf(part.text, c.raw, from);
      if (at >= 0) from = at + c.raw.length;
      // A reading the context put in doubt is never placed: every field is
      // asked.
      final low = c.provenance.confidence <= CaptureCandidate.contextDoubt;
      final (told, :open) = cands.length == 1
          ? _withThingBefore(c, part, ctx)
          : (null, open: false);
      final read = _fromCandidate(c, part, low ? -1 : at, ctx, told: told);
      final p = open ? read.withField('amount', null) : read;
      // A payment that comes back is the subscription kind's to show; where
      // that gives no reading ("not cheap"), the amount is asked.
      final alone =
          c.kind == CandidateKind.expense &&
          captureRepeats(c.raw, bareRenewal: false) &&
          SubscriptionKind().propose(part, ctx).isEmpty;
      // "subscription renewed, sixty dollars but he paid me back": in digits
      // a subscription, so the words make no sure income of it.
      final shown = p.field('amount')?.value;
      final renewed =
          read.income &&
          shown is Money &&
          SubscriptionKind.inDigits(shown, ctx);
      out.add(alone || renewed ? p.withField('amount', null) : p);
    }
    return out;
  }

  /// "Rent paid today, \$1,850": a part that is only the amount is read with
  /// the thing before its comma, the way the quick entry reads it. Null when
  /// the words before say a number of their own or the whole is not sure;
  /// open when together they leave it open who paid ("my client called,
  /// deposited 600 dollars").
  (CaptureCandidate?, {bool open}) _withThingBefore(
    CaptureCandidate c,
    StoryPart part,
    StoryContext ctx,
  ) {
    const none = (null, open: false);
    if (part.index == 0 || part.start < 0 || c.amount == null) return none;
    final before = ctx.parts[part.index - 1];
    if (before.start < 0) return none;
    final end = before.start + before.text.length;
    final text = ctx.input.text;
    if (end > part.start ||
        !RegExp(r'^\s*[,:]?\s*$').hasMatch(text.substring(end, part.start)) ||
        captureOnlyTakenBack(before.text) ||
        RegExp(r'\d').hasMatch(readSpelledNumbers(before.text).text)) {
      return none;
    }
    final both = text.substring(before.start, part.start + part.text.length);
    final whole = parseCaptureCandidates(
      both,
      now: ctx.now,
      dayFirst: ctx.input.dayFirst,
      languageCode: part.language,
      askRepeats: false,
    );
    // One candidate: the reader joined them, so the part is only an amount.
    if (whole.length != 1) return none;
    final w = whole.single;
    if (w.kind != CandidateKind.expense && w.kind != CandidateKind.income ||
        w.amount != c.amount) {
      return none;
    }
    if (captureAmountSure(w, languageCode: part.language, now: ctx.now)) {
      return (w, open: false);
    }
    return (null, open: capturePayerOpen(both, languageCode: part.language));
  }

  ExpenseProposal _fromCandidate(
    CaptureCandidate c,
    StoryPart part,
    int at,
    StoryContext ctx, {
    CaptureCandidate? told,
  }) {
    final input = ctx.input;
    final placed = part.start >= 0 && at >= 0;
    final start = placed ? part.start + at : (part.start >= 0 ? part.start : 0);
    final span = placed
        ? SourceSpan(start, start + c.raw.length)
        : (part.span ?? const SourceSpan(0, 0));
    final explicit = captureExplicitCurrencyCode(
      c.raw,
      profileCurrency: input.profileCurrency,
    );
    final needsMark = captureNeedsCurrencyContext(
      CapturedEntry(type: CaptureType.expense, raw: c.raw),
    );
    // A bare "\$" while the person chose no currency: the amount stays as
    // told, its currency is asked ('' = told amount, currency asked; the
    // check blocks it and the fix sheet asks only the currency).
    final signAsked =
        !input.currencyChosen &&
        explicit != null &&
        captureBareDollarSign(c.raw);
    final currency = signAsked
        ? currencyAsked
        : explicit ?? (needsMark ? null : input.profileCurrency);
    // An amount the reader is not sure of (a separator read two ways, a
    // condition, another person) is asked, never kept.
    final value =
        told != null ||
            captureAmountSure(c, languageCode: part.language, now: ctx.now)
        ? c.amount
        : null;
    final minor = value == null || currency == null
        ? null
        : toMinor(value, currency);
    final place = placed && value != null
        ? numberSpan(c.raw, start, value)
        : null;
    final amount = SourcedField(
      key: 'amount',
      spec: const MoneySpec(),
      value: minor == null ? null : Money(minor, currency!),
      span: minor == null ? null : place?.$1,
      conversion: minor == null
          ? SourceConversion.asWritten
          : explicit == null
          ? SourceConversion.profileCurrency
          : (place?.$2 ?? SourceConversion.wordsToNumber),
      checkFields: const {SourceField.amount, SourceField.currency},
    );
    final noteText = placed ? c.raw : part.text;
    final p = ExpenseProposal(
      partIndex: part.index,
      span: span,
      income: (told ?? c).kind == CandidateKind.income,
      amount: amount,
      day: storyDayField(
        (date: null, ask: false, named: false),
        writtenAt: input.writtenAt,
        text: input.text,
        near: span.start,
      ),
      note: SourcedField(
        key: 'note',
        spec: const TextSpec(),
        value: noteText,
        span: placed ? span : part.span,
      ),
      writtenAt: input.writtenAt,
      raw: placed ? (told?.raw ?? c.raw) : '',
      dayPhrase: ctx.dayOf(told?.raw ?? c.raw).phrase,
      storyText: input.text,
    );
    // Not placed: every field asked (no words to point at).
    return placed ? p : _asked(p);
  }

  ExpenseProposal _asked(ExpenseProposal p) {
    final a = ExpenseProposal(
      partIndex: p.partIndex,
      span: const SourceSpan(0, 0),
      income: p.income,
      amount: const SourcedField(
        key: 'amount',
        spec: MoneySpec(),
        checkFields: {SourceField.amount, SourceField.currency},
      ),
      day: const SourcedField(
        key: 'day',
        spec: DaySpec(),
        checkFields: {SourceField.day},
      ),
      note: const SourcedField(key: 'note', spec: TextSpec()),
      writtenAt: p.writtenAt,
    );
    return a;
  }

  @override
  ModelRow toModelRow(Proposal p) {
    final e = p as ExpenseProposal;
    final money = e.money;
    return ModelRow(
      values: [
        if (money != null)
          ModelValue(
            'amount',
            fromMinor(money.minor, money.currency),
            ValueUnit.money,
          ),
      ],
      type: e.income ? CaptureType.income : CaptureType.expense,
      money: true,
      currency: e.amount.conversion == SourceConversion.profileCurrency
          ? null
          : money?.currency,
      missing: {if (money == null) 'amount': SourceField.amount},
      day: parseStoryDay(e.dayValue),
      dayKey: 'day',
    );
  }

  @override
  List<FieldProblem> validate(Proposal p, StoryContext ctx) {
    final e = p as ExpenseProposal;
    final money = e.money;
    final day = parseStoryDay(e.dayValue);
    final today = DateTime(ctx.now.year, ctx.now.month, ctx.now.day);
    return [
      if (money == null) const FieldProblem('amount', 'asked'),
      if (money != null && money.minor <= 0)
        const FieldProblem('amount', 'notPositive'),
      if (money != null && money.currency.length != 3)
        const FieldProblem('amount', 'currency'),
      if (e.dayValue == null) const FieldProblem('day', 'asked'),
      if (e.dayValue != null && day == null)
        const FieldProblem('day', 'notADay'),
      if (day != null && day.isAfter(today))
        const FieldProblem('day', 'future'),
      if (((e.note.value as String?) ?? '').length > 200)
        const FieldProblem('note', 'tooLong'),
      if (e.entity != null && e.entity!.value == null)
        const FieldProblem('entity', 'choose'),
    ];
  }

  @override
  Proposal? fromModel(
    Map<String, Object?> row,
    int partIndex,
    StoryContext ctx,
  ) {
    if (row['type'] != 'finance_tx') return null;
    final data = row['data'];
    if (data is! Map) return null;
    // No guessed direction: a row without its type is not taken.
    final tx = data['tx_type'];
    if (tx != 'expense' && tx != 'income') return null;
    final input = ctx.input;
    final part = partIndex >= 0 ? ctx.parts[partIndex] : null;
    final placed = part != null && part.start >= 0;
    final amountRaw = data['amount'];
    final value = amountRaw is num && amountRaw.isFinite && amountRaw > 0
        ? amountRaw.toDouble()
        : null;
    final given = data['currency'];
    final code = given is String && RegExp(r'^[A-Za-z]{3}$').hasMatch(given)
        ? given.toUpperCase()
        : null;
    // A currency the model gave that is not a code is asked, never the
    // profile's.
    final currency = given == null ? input.profileCurrency : code;
    // The amount counts only when the part's words hold exactly this number.
    final sourced = placed && value != null && readsAsWritten(part.text, value);
    final minor = !sourced || currency == null
        ? null
        : toMinor(value, currency);
    final place = minor == null
        ? null
        : numberSpan(part!.text, part.start, value!);
    final date = row['date'];
    final day = date is String && parseStoryDay(date) != null ? date : null;
    final span = part?.span ?? const SourceSpan(0, 0);
    final p = ExpenseProposal(
      partIndex: partIndex,
      span: span,
      income: tx == 'income',
      amount: SourcedField(
        key: 'amount',
        spec: const MoneySpec(),
        value: minor == null ? null : Money(minor, currency!),
        span: place?.$1,
        conversion: given == null
            ? SourceConversion.profileCurrency
            : SourceConversion.asWritten,
        checkFields: const {SourceField.amount, SourceField.currency},
      ),
      day: day != null
          ? SourcedField(
              key: 'day',
              spec: const DaySpec(),
              value: day,
              conversion: SourceConversion.dayWords,
              checkFields: const {SourceField.day},
            )
          : placed
          ? storyDayField(
              (date: null, ask: false, named: false),
              writtenAt: input.writtenAt,
              text: input.text,
              near: part.start,
            )
          : const SourcedField(
              key: 'day',
              spec: DaySpec(),
              checkFields: {SourceField.day},
            ),
      note: SourcedField(
        key: 'note',
        spec: const TextSpec(),
        value: part?.text ?? '',
        span: part?.span,
      ),
      writtenAt: input.writtenAt,
      // No model day: the part's own day words decide (resolved with the
      // whole story), never the day it was written silently.
      raw: day == null && placed ? part.text : '',
      dayPhrase: day == null && placed ? ctx.dayOf(part.text).phrase : null,
      storyText: input.text,
    );
    return p;
  }

  // ── Doubles (requests/L2-151.md 3.3) ─────────────────────────────

  @override
  Future<List<ExistingRecord>> existingOn(String ownerRef, String day) async {
    final port = _port ?? ExpenseMovementPorts.current;
    return port == null ? const [] : port.movementsOn(ownerRef, day);
  }

  /// Same day, same amount and currency, same direction (the summary of a
  /// saved movement is 'expense|income <minor> <currency> <day>').
  @override
  bool same(Proposal p, ExistingRecord e) {
    if (p is! ExpenseProposal || e.kindId != kindId) return false;
    final m = p.money;
    if (m == null || p.dayValue == null) return false;
    return e.summary == movementSummary(p.income, m, p.dayValue!);
  }

  @override
  bool sameProposal(Proposal a, Proposal b) =>
      a is ExpenseProposal &&
      b is ExpenseProposal &&
      a.income == b.income &&
      a.money != null &&
      a.money == b.money &&
      a.dayValue != null &&
      a.dayValue == b.dayValue;
}

/// The summary a saved movement carries for [ExpenseKind.same].
String movementSummary(bool income, Money m, String day) =>
    '${income ? 'income' : 'expense'} ${m.minor} ${m.currency} $day';
