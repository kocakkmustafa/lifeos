/// L2-083 — the person kind: "Ayşe'yle kahve içtim", "met Anna", "annemi
/// aradım" offer the person as a card of the people screen. Nothing is
/// stored before the person chooses the item, and the item always asks (it
/// is on no list of things saved without asking).
///
/// Equal names never join by themselves: when the owner already has a card
/// of that name (one or more), the item asks which one it is, or a new
/// person; only the card the person picks gets the mention. With no card of
/// that name the item offers a new card, still only on the person's choose.
///
/// Offered only while the person said yes to relationships in memory and
/// learning is on (the rule of `suggestPeople`, L2-096); off = nothing is
/// offered and nothing stored changes. Words of a temporary chat are never
/// kept: its mention holds the day only.
library;

import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:lifeos/application/story/kinds/saved_row_change.dart';
import 'package:lifeos/application/story/story_history.dart' show savedField;
import 'package:lifeos/application/story/story_kind_support.dart'
    show storyResultOf;
import 'package:lifeos/domain/model_check/model_answer_sources.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/brain/domain/people_suggest.dart';

/// Longest name kept.
const kPersonNameMax = 60;

/// Error of the port when the active scope is not the write's owner.
const kPersonForeignOwner = 'owner';

/// The kind's port to the people cards (bound by `bindPersonStoryPort`).
abstract interface class PersonStoryPort {
  /// The memory categories the person turned on, empty while learning is
  /// off or the answer is not read yet.
  Set<String> enabledSensitive();

  /// [ownerRef]'s cards of [name] (case folded), each labelled so two of one
  /// name can be told apart; empty for another owner than the active one.
  /// The card [except] is left out: it is the one this story item made
  /// itself (a retry), not another person. Every other card of the name is
  /// returned, also one that holds the same words.
  Future<List<EntityRef>> cardsNamed(
    String ownerRef,
    String name, {
    String? except,
  });

  /// ONE journaled write: a new card [cardId] ([isNew]) or the mention added
  /// to the owner's card [cardId].
  Future<WriteResult> write(
    KindWriteContext c, {
    required String name,
    required bool isRole,
    required String cardId,
    required bool isNew,
    required String day,
    required String snippet,
  });
}

/// What a store of people cards offers the history beside its port. A port
/// without it takes no correction and no deletion. The record is what ONE
/// story said of the person (the mention that names it), on a card it made
/// or on a card kept before.
abstract interface class PersonStoryEditor {
  /// The card that holds the words of [recordId]; null when no card of
  /// [ownerRef] does.
  Future<PersonProposal?> saved(String ownerRef, String recordId);

  /// The card the story made under another name, while nothing else is on
  /// it. Rejected 'exists' when another card of the owner has the name,
  /// 'kept' when the card is not the story's alone.
  Future<WriteResult> renameCard(
    KindWriteContext c, {
    required String name,
    required bool isRole,
  });

  /// Moves the story's own words to the owner's card [cardId] of the same
  /// name. No card is made, renamed or deleted, other words stay.
  Future<WriteResult> move(KindWriteContext c, {required String cardId});

  /// Takes the story's own words off their card; the card goes with them
  /// only when the story made it and nothing else is on it.
  Future<WriteResult> remove(KindWriteContext c);
}

/// The id of the card a story item creates: from its record id, never
/// random, so a retry finds the same card (32 hex, the cards' id form).
String personCardIdOf(String storyRecordId) =>
    sha256.convert(utf8.encode(storyRecordId)).toString().substring(0, 32);

abstract final class PersonStoryPorts {
  static PersonStoryPort? current;
}

class PersonProposal extends Proposal {
  const PersonProposal({
    required this.partIndex,
    required this.span,
    required this.name,
    this.card,
    required this.isRole,
    required this.day,
    required this.snippet,
    this.cardFor,
    this.saved = false,
  });

  /// What a story said of a person, as the history corrects it. A card of
  /// the story alone shows its name; on any other card [cards] are the
  /// owner's cards of that name ([on] is the one it is on), by their ids.
  factory PersonProposal.saved({
    required String name,
    required bool isRole,
    required String day,
    String? on,
    List<EntityRef> cards = const [],
  }) => PersonProposal(
    partIndex: 0,
    span: const SourceSpan(0, 0),
    name: savedField('name', PersonKind._nameSpec, name),
    card: on == null
        ? null
        : savedField(
            'card',
            ChoiceSpec(
              [for (final c in cards) c.id],
              names: {for (final c in cards) c.id: c.label},
            ),
            on,
          ),
    isRole: isRole,
    day: day,
    snippet: '',
    cardFor: name,
    saved: true,
  );

  /// Read back by the history ([PersonProposal.saved]).
  final bool saved;

  /// The fields a correction may change: the name of a card of the story
  /// alone, else the card when the owner has another one of the name.
  Set<String> get changeable => switch (card?.spec) {
    null => const {'name'},
    final ChoiceSpec s when s.options.length > 1 => const {'card'},
    _ => const {},
  };

  @override
  String get kindId => PersonKind.kindId;
  @override
  final int partIndex;
  @override
  final SourceSpan span;

  /// The person's name or role as written (value: String).
  final SourcedField name;

  /// Which card: an [EntityRef] of the owner, [NoEntity] = a new person,
  /// null value = asked. The field itself is null until the owner's cards
  /// were read ([PersonKind.prepare], which also runs at every choose).
  final SourcedField? card;
  final bool isRole;

  /// 'yyyy-MM-dd' of the story.
  final String day;

  /// The words kept on the card's mention ('' for a temporary chat).
  final String snippet;

  /// The name [card] was found for; another name finds the cards again.
  final String? cardFor;

  String? get nameValue => name.value as String?;
  Object? get cardValue => card?.value;

  @override
  List<SourcedField> get fields => [name, ?card];

  @override
  Proposal withField(String key, Object? value) {
    switch (key) {
      case 'name':
        final ok =
            value is String &&
            value.trim().isNotEmpty &&
            value.trim().length <= kPersonNameMax;
        return _copy(
          name: SourcedField(
            key: 'name',
            spec: name.spec,
            value: ok ? value.trim() : null,
            conversion: SourceConversion.confirmed,
            checkFields: name.checkFields,
          ),
          // Another name is another person: the cards are read again.
          clearCard: true,
          isRole: ok && value.trim() == nameValue ? isRole : false,
        );
      case 'card':
        final f = card;
        if (f == null) return this;
        final spec = f.spec;
        // An option of the strip, or a card's own id (a learned rule keeps
        // the id): only a card among THIS owner's cards for the name.
        final v = switch (spec) {
          EntitySpec() =>
            spec.valueOf(value) ??
                spec.candidates.where((c) => c.id == value).firstOrNull,
          final ChoiceSpec s => s.options.contains(value) ? value : null,
          _ => null,
        };
        return _copy(
          card: SourcedField(
            key: 'card',
            spec: spec,
            value: v,
            conversion: SourceConversion.confirmed,
          ),
        );
      default:
        throw ArgumentError.value(key, 'key');
    }
  }

  /// The same proposal with [card] found for the current name.
  PersonProposal withCard(SourcedField card) =>
      _copy(card: card, cardFor: nameValue);

  PersonProposal _copy({
    SourcedField? name,
    SourcedField? card,
    String? cardFor,
    bool clearCard = false,
    bool? isRole,
  }) => PersonProposal(
    partIndex: partIndex,
    span: span,
    name: name ?? this.name,
    card: clearCard ? null : (card ?? this.card),
    isRole: isRole ?? this.isRole,
    day: day,
    snippet: snippet,
    cardFor: clearCard ? null : (cardFor ?? this.cardFor),
    saved: saved,
  );

  @override
  Map<String, Object?> toJson() => {
    'kind': kindId,
    'part': partIndex,
    'span': [span.start, span.end],
    'name': nameValue,
    'isRole': isRole,
    'card': switch (cardValue) {
      final EntityRef e => e.id,
      NoEntity() => 'new',
      final String id => id,
      _ => null,
    },
    'day': day,
  };
}

class PersonWriter implements KindWriter {
  PersonWriter([this._port]);
  final PersonStoryPort? _port;

  @override
  Future<KindWriteResult> write(Proposal p, KindWriteContext c) async {
    final port = _port ?? PersonStoryPorts.current;
    if (port == null) return const KindWriteResult(StoryWriteStatus.noGate);
    if (p is! PersonProposal) {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'kind');
    }
    final Object asked = port;
    if (c.op == WriteOp.delete || c.correction) {
      if (asked is! PersonStoryEditor || !namesStandingRow(c)) {
        return const KindWriteResult(StoryWriteStatus.rejected, error: 'op');
      }
      // Taking words away needs no answer of memory.
      if (c.op == WriteOp.delete) return _answer(await asked.remove(c), c);
    }
    // The answer of memory is read again at the write: relationships or all
    // learning turned off after the offer stores nobody.
    if (!port.enabledSensitive().contains('relationships')) {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'off');
    }
    final name = p.nameValue?.trim();
    if (c.correction && asked is PersonStoryEditor) {
      if (p.card != null) {
        final to = p.cardValue;
        return to is String
            ? _answer(await asked.move(c, cardId: to), c)
            : const KindWriteResult(StoryWriteStatus.rejected, error: 'asked');
      }
      if (name == null || name.isEmpty || name.length > kPersonNameMax) {
        return const KindWriteResult(StoryWriteStatus.rejected, error: 'asked');
      }
      return _answer(
        await asked.renameCard(c, name: name, isRole: p.isRole),
        c,
      );
    }
    final card = p.cardValue;
    // A card not answered, or answered for another name, is never guessed.
    if (name == null ||
        name.isEmpty ||
        name.length > kPersonNameMax ||
        p.cardFor != p.nameValue ||
        (card is! EntityRef && card is! NoEntity)) {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'asked');
    }
    final cardId = card is EntityRef ? card.id : personCardIdOf(c.recordId);
    final r = await port.write(
      c,
      name: name,
      isRole: p.isRole,
      cardId: cardId,
      isNew: card is NoEntity,
      day: p.day,
      snippet: p.snippet,
    );
    if (r.status == WriteStatus.rejected && r.error == kPersonForeignOwner) {
      return const KindWriteResult(StoryWriteStatus.foreignOwner);
    }
    return storyResultOf(r, cardId);
  }

  static KindWriteResult _answer(WriteResult r, KindWriteContext c) =>
      savedRowResult(r, c, foreignOwner: kPersonForeignOwner);

  /// A card has no derived rows.
  @override
  Future<void> settle(String ownerRef, String day) async {}
}

class PersonKind implements StoryKind, KindPrepareOwn {
  PersonKind({PersonStoryPort? port, this.release = KindRelease.off})
    // The parameter is public, the field is private.
    // ignore: prefer_initializing_formals
    : _port = port;

  static const kindId = 'person';
  final PersonStoryPort? _port;
  PersonStoryPort? get _bound => _port ?? PersonStoryPorts.current;

  @override
  String get id => kindId;
  @override
  int get version => 1;
  @override
  final KindRelease release;

  /// Something done with someone, or planned with someone.
  @override
  Set<MessageRoute> get routes => const {
    MessageRoute.record,
    MessageRoute.plan,
  };

  @override
  Set<String> get replaces => const {};

  @override
  late final KindWriter writer = PersonWriter(_port);

  @override
  List<KindTotal> get totals => const [];

  static const _nameSpec = TextSpec(maxLength: kPersonNameMax);

  /// The card field before the owner's cards are read: asked.
  static SourcedField askedCard(List<EntityRef> candidates) =>
      SourcedField(key: 'card', spec: EntitySpec(candidates));

  static String _dayOf(DateTime t) =>
      '${t.year.toString().padLeft(4, '0')}-'
      '${t.month.toString().padLeft(2, '0')}-'
      '${t.day.toString().padLeft(2, '0')}';

  @override
  List<Proposal> propose(StoryPart part, StoryContext ctx) {
    final port = _bound;
    if (port == null ||
        part.start < 0 ||
        ctx.input.origin == StoryOrigin.example) {
      return const [];
    }
    final found = suggestPeople(
      part.text,
      enabledSensitive: port.enabledSensitive(),
    );
    final out = <Proposal>[];
    var t = part.text.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (t.length > 140) t = '${t.substring(0, 140).trimRight()}…';
    for (final s in found) {
      // A role takes its suffixes ("annemi", "annemle"), as suggestPeople
      // reads it; a name stays a whole word.
      final m = RegExp(
        s.isRole
            ? '(?<![\\p{L}])${RegExp.escape(s.name)}'
            : '(?<![\\p{L}])${RegExp.escape(s.name)}(?![\\p{L}])',
        caseSensitive: s.isRole ? false : true,
        unicode: true,
      ).firstMatch(part.text);
      if (m == null) continue;
      final at = SourceSpan(part.start + m.start, part.start + m.end);
      out.add(
        PersonProposal(
          partIndex: part.index,
          span: at,
          name: SourcedField(
            key: 'name',
            spec: _nameSpec,
            value: m.group(0),
            span: at,
            checkFields: const {SourceField.type},
          ),
          isRole: s.isRole,
          day: _dayOf(ctx.input.writtenAt),
          snippet: ctx.input.temporary ? '' : t,
        ),
      );
    }
    return out;
  }

  /// The owner's cards of the name: none = a new person (shown, chosen by
  /// the person's tap); one or more = asked, never joined by itself. What
  /// was shown or picked for this name stays.
  @override
  Future<Proposal> prepare(Proposal p, String ownerRef) =>
      _prepare(p, ownerRef, null);

  /// As [prepare]; the card the item writes under [recordId] is its own.
  @override
  Future<Proposal> prepareOwn(Proposal p, String ownerRef, String recordId) =>
      _prepare(p, ownerRef, personCardIdOf(recordId));

  Future<Proposal> _prepare(Proposal p, String ownerRef, String? own) async {
    if (p is! PersonProposal) return p;
    final name = p.nameValue;
    // What the person saw is what is written: a card found or picked for
    // this name stays (the step runs again at choose; a retry must not turn
    // the card it just made into a question).
    // A "new person" the person did not pick (none existed when it was
    // shown) is checked again: a card of the name made meanwhile is asked.
    final unpicked =
        p.cardValue is NoEntity &&
        p.card?.conversion != SourceConversion.confirmed;
    if (p.cardValue != null && p.cardFor == name && !unpicked) return p;
    final port = _bound;
    if (port == null || name == null) return p.withCard(askedCard(const []));
    final List<EntityRef> same;
    try {
      same = await port.cardsNamed(ownerRef, name, except: own);
    } on Object {
      return p.withCard(askedCard(const []));
    }
    if (same.isNotEmpty) return p.withCard(askedCard(same));
    return p.withCard(
      SourcedField(
        key: 'card',
        spec: EntitySpec(const []),
        value: const NoEntity(),
        span: p.name.span,
        conversion: p.name.span == null
            ? SourceConversion.confirmed
            : SourceConversion.asWritten,
      ),
    );
  }

  @override
  ModelRow toModelRow(Proposal p) {
    final n = (p as PersonProposal).nameValue;
    return ModelRow(
      names: {'name': ?n},
      missing: {if (n == null) 'name': SourceField.type},
      checkDay: false,
    );
  }

  @override
  List<FieldProblem> validate(Proposal p, StoryContext ctx) {
    final x = p as PersonProposal;
    final n = x.nameValue?.trim();
    final c = x.cardValue;
    return [
      if (n == null || n.isEmpty) const FieldProblem('name', 'asked'),
      if (n != null && n.length > kPersonNameMax)
        const FieldProblem('name', 'tooLong'),
      // Not read yet: the choose reads the cards first (and asks then).
      if (x.card != null &&
          ((x.saved ? c is! String : c is! EntityRef && c is! NoEntity) ||
              x.cardFor != x.nameValue))
        const FieldProblem('card', 'asked'),
    ];
  }

  /// The rule path only: a model never names a person to be stored.
  @override
  Proposal? fromModel(
    Map<String, Object?> row,
    int partIndex,
    StoryContext ctx,
  ) => null;
}
