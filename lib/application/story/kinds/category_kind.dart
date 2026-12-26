/// L2-069 — the category kind: "new category: meditation" / "yeni kategori:
/// meditasyon" / "meditasyon kategorisi ekle" becomes ONE proposal of a new
/// yes/no category (the categories screen's record: a tracker with a yes/no
/// value), its name from the person's words. The owner's existing names are
/// the dictionary: a category (or tracker) of the same name is never made
/// twice. The chat path adds no limit of its own; the product's limit is
/// checked by the writer, as for a tracker.
library;

import 'package:lifeos/application/story/kinds/tracker_kind.dart';
import 'package:lifeos/application/story/story_kind_support.dart';
import 'package:lifeos/domain/model_check/model_answer_sources.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// The store side of the kind (tracker family, L2-041): categories and
/// trackers live in one store, so their names share one dictionary.
abstract interface class CategoryStoryPort {
  /// Categories and trackers of [ownerRef]; null when unreadable now.
  List<KnownTracker>? existing(String ownerRef);

  /// The product's rule for one more active record of the store.
  bool allowsAnother(int activeNow);

  /// ONE journaled write of the new yes/no category with [c.key] as
  /// idempotency key into the scope of [c.ownerRef].
  Future<WriteResult> writeCategory(
    KindWriteContext c, {
    required String title,
  });
}

abstract final class CategoryStoryPorts {
  static CategoryStoryPort? current;
}

/// Name letters of a category: letters, inner spaces, apostrophe, hyphen.
const _name = r"[\p{L}][\p{L}\s'\-]{0,40}?";

/// Where a name said after the start words ends.
const _end = r'(?=\s*(?:[,.;!:?]|(?<![\p{L}])(?:and|ve)(?![\p{L}])|$))';

/// "ekle", "eklemek istiyorum", "oluşturmak", "aç": the verb as one word.
const _verb =
    r'(?:ekle(?:mek)?|oluştur(?:mak)?|aç(?:mak)?)(?![\p{L}])'
    r'(?:\s+(?:istiyorum|isterim)(?![\p{L}]))?';

/// Words that start a category, per language. Group 'name' is the category.
final _starts = <RegExp>[
  // en: "new category: meditation", "add a category called reading"
  RegExp(
    r'\b(?:new|add(?:\s+a)?(?:\s+new)?|create(?:\s+a)?(?:\s+new)?)\s+category(?![\p{L}])'
    r'\s*(?::|\b(?:called|named|for)\b)?\s*(?<name>'
    '$_name)$_end',
    caseSensitive: false,
    unicode: true,
  ),
  // tr: "yeni kategori: meditasyon", "kategori ekle: okuma"
  RegExp(
    r'(?<![\p{L}])(?:yeni\s+(?:bir\s+)?kategori(?![\p{L}])(?:\s+'
    '$_verb)?'
    r'|kategori(?![\p{L}])\s+'
    '$_verb)'
    // never a verb form or a wish alone as the name
    r'(?:\s*:\s*|\s+)(?!(?:ekle|oluştur|aç)\p{L}*(?:\s+(?:istiyorum|isterim))?\s*(?:[,.;!:?]|$))'
    r'(?!(?:istiyorum|isterim)(?![\p{L}]))(?<name>'
    '$_name)$_end',
    caseSensitive: false,
    unicode: true,
  ),
  // tr: "meditasyon kategorisi ekle", "okuma adında bir kategori oluştur"
  RegExp(
    '(?<name>$_name)'
    r'\s+(?:(?:adında|adlı|isimli)\s+)?(?:(?:yeni|bir)\s+)*kategori(?:si)?\s+'
    r'(?:ekle|oluştur|aç)(?![\p{L}])',
    caseSensitive: false,
    unicode: true,
  ),
];

/// Words before a Turkish start that say when or how, not what.
final _leadFiller = RegExp(
  r'^(?:(?:lütfen|bir|yeni|benim|bana|ben|kendime|şimdi|bugün|hemen|ayrıca|de|da|please|a|new|my)(?:\s+|$))+',
  caseSensitive: false,
  unicode: true,
);

class CategoryProposal extends Proposal {
  const CategoryProposal({
    required this.partIndex,
    required this.span,
    required this.title,
    this.savedId,
  });

  /// The saved category the name was read from (the history); null for a
  /// new one.
  final String? savedId;

  @override
  String get kindId => CategoryKind.kindId;
  @override
  final int partIndex;
  @override
  final SourceSpan span;
  final SourcedField title;

  String? get titleValue => title.value as String?;

  @override
  List<SourcedField> get fields => [title];

  @override
  Proposal withField(String key, Object? value) => switch (key) {
    'title' => CategoryProposal(
      partIndex: partIndex,
      span: span,
      savedId: savedId,
      title: SourcedField(
        key: 'title',
        spec: title.spec,
        value: value,
        conversion: SourceConversion.confirmed,
      ),
    ),
    _ => throw ArgumentError.value(key, 'key'),
  };

  @override
  Map<String, Object?> toJson() => {
    'kind': kindId,
    'part': partIndex,
    'span': [span.start, span.end],
    'title': titleValue,
  };
}

List<KnownTracker>? _read(CategoryStoryPort? port, String ownerRef) {
  try {
    return port?.existing(ownerRef);
  } on Object {
    return null; // a closed store (a wipe under way)
  }
}

class CategoryWriter implements KindWriter {
  CategoryWriter([this._port]);
  final CategoryStoryPort? _port;

  @override
  Future<KindWriteResult> write(Proposal p, KindWriteContext c) async {
    final port = _port ?? CategoryStoryPorts.current;
    if (port == null) return const KindWriteResult(StoryWriteStatus.noGate);
    if (p is! CategoryProposal) {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'kind');
    }
    final title = p.titleValue?.trim();
    if (changesStoryRow(c)) return _change(port, title, c);
    if (title == null || title.isEmpty) {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'asked');
    }
    final known = _read(port, c.ownerRef);
    if (known == null) {
      return const KindWriteResult(
        StoryWriteStatus.failed,
        error: 'unread',
        keySpent: false,
      );
    }
    // Checked again at write time (and inside the store's queue by the
    // port): a same-named record made in between is never doubled.
    final own = trackerIdOf(c.recordId);
    if (known.any(
      (t) => t.id != own && trackerNameKey(t.title) == trackerNameKey(title),
    )) {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'exists');
    }
    final r = await port.writeCategory(c, title: title);
    if (r.status == WriteStatus.rejected && r.error == 'noGate') {
      return const KindWriteResult(StoryWriteStatus.noGate);
    }
    if (r.status == WriteStatus.failed && r.journalId == null) {
      return KindWriteResult(
        StoryWriteStatus.failed,
        error: r.error,
        keySpent: false,
      );
    }
    return storyResultOf(r, own);
  }

  /// The new name of the saved category, or its way into the archive.
  Future<KindWriteResult> _change(
    CategoryStoryPort port,
    String? title,
    KindWriteContext c,
  ) async {
    final rows = port is TrackerRowStory ? port as TrackerRowStory : null;
    final why = rows == null ? 'op' : storyRowRefusal(c);
    if (why != null) {
      return KindWriteResult(StoryWriteStatus.rejected, error: why);
    }
    if (c.op == WriteOp.delete) {
      return storyRowResultOf(await rows!.archiveTracker(c), c.recordId);
    }
    if (title == null || title.isEmpty) {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'asked');
    }
    return storyRowResultOf(
      await rows!.amendTracker(c, title: title),
      c.recordId,
    );
  }

  /// A category has no derived rows.
  @override
  Future<void> settle(String ownerRef, String day) async {}
}

/// Active yes/no categories of the owner, as the categories screen counts.
class CategoryCountTotal implements KindTotal {
  CategoryCountTotal([this._port]);
  final CategoryStoryPort? _port;

  @override
  String get key => 'categories.active';

  @override
  Future<Map<String, num>> read(TotalQuery q) async {
    final known = _read(_port ?? CategoryStoryPorts.current, q.ownerRef);
    if (known == null) return const {};
    return {'count': known.where((t) => !t.archived && t.yesNo).length};
  }
}

class CategoryKind implements StoryKind {
  CategoryKind({CategoryStoryPort? port, this.release = KindRelease.off})
    : _port = port;

  static const kindId = 'category';
  final CategoryStoryPort? _port;

  @override
  String get id => kindId;
  @override
  int get version => 1;
  @override
  final KindRelease release;

  /// "yeni kategori eklemek istiyorum: yoga" routes as plan (a wish): the
  /// kind reads both; the person still chooses.
  @override
  Set<MessageRoute> get routes => const {
    MessageRoute.record,
    MessageRoute.plan,
  };
  @override
  Set<String> get replaces => const {};

  @override
  late final KindWriter writer = CategoryWriter(_port);

  @override
  late final List<KindTotal> totals = [CategoryCountTotal(_port)];

  @override
  List<Proposal> propose(StoryPart part, StoryContext ctx) {
    final text = part.text;
    for (final re in _starts) {
      final m = re.firstMatch(text);
      if (m == null) continue;
      final rawName = m.namedGroup('name')!;
      final name = rawName
          .trim()
          .replaceFirst(_leadFiller, '')
          .replaceAll(RegExp(r"[\s'\-]+$"), '')
          .replaceFirst(
            RegExp(r'\s+(?:için|adında|adlı|isimli)$', unicode: true),
            '',
          )
          .trim();
      if (name.isEmpty) continue;
      final whole = m.group(0)!;
      final groupAt = whole.startsWith(rawName)
          ? m.start
          : m.start + whole.lastIndexOf(rawName);
      final at = text.indexOf(name, groupAt);
      final placed = part.start >= 0 && at >= 0;
      final base = placed ? part.start : 0;
      return [
        CategoryProposal(
          partIndex: part.index,
          span: placed
              ? SourceSpan(base + m.start, base + m.end)
              : const SourceSpan(0, 0),
          title: SourcedField(
            key: 'title',
            spec: const TextSpec(maxLength: 60),
            value: placed ? name : null,
            span: placed
                ? SourceSpan(base + at, base + at + name.length)
                : null,
          ),
        ),
      ];
    }
    return const [];
  }

  /// A category carries no number: nothing for the model check.
  @override
  ModelRow toModelRow(Proposal p) => const ModelRow(values: [], missing: {});

  @override
  List<FieldProblem> validate(Proposal p, StoryContext ctx) {
    final c = p as CategoryProposal;
    final title = c.titleValue?.trim();
    final port = _port ?? CategoryStoryPorts.current;
    final known = _read(port, ctx.input.ownerRef);
    // Its own name is no other's; another's name is refused by the writer.
    final saved = c.savedId != null;
    final same =
        !saved &&
        title != null &&
        known != null &&
        known.any((k) => trackerNameKey(k.title) == trackerNameKey(title));
    return [
      if (title == null || title.isEmpty) const FieldProblem('title', 'asked'),
      if (title != null && title.length > 60)
        const FieldProblem('title', 'tooLong'),
      if (known == null) const FieldProblem('title', 'unchecked'),
      if (same) const FieldProblem('title', 'exists'),
      if (known != null &&
          !saved &&
          !same &&
          !port!.allowsAnother(known.where((k) => !k.archived).length))
        const FieldProblem('title', 'limit'),
    ];
  }

  /// The AI path has no category rows yet: nothing is taken from a model.
  @override
  Proposal? fromModel(
    Map<String, Object?> row,
    int partIndex,
    StoryContext ctx,
  ) => null;
}
