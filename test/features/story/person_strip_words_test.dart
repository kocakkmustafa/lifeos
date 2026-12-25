// L2-083 — the strip's words for a person item: two cards of one name are
// told apart by their own labels, "none" of the person kind is a new person,
// an entity value never shows as a raw id.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/person_kind.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/story/confirm_strip.dart';
import 'package:lifeos/features/story/confirm_strip_view.dart';
import 'package:lifeos/features/story/strip_words.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import 'confirm_strip_test.dart' show Gate, now, story;
import 'confirm_strip_view_test.dart' show app;

void main() {
  screen();
  final l = lookupAppLocalizations(const Locale('en'));
  const c1 = EntityRef(
    kind: EntityKind.person,
    id: 'c1',
    label: 'Ayşe · 2026-10-01 · from school',
  );
  const c2 = EntityRef(
    kind: EntityKind.person,
    id: 'c2',
    label: 'Ayşe · 2026-11-02 · from work',
  );
  final spec = EntitySpec(const [c1, c2]);

  final w = StripWords(l, 'en');

  test('options of a person card: own labels and a new person', () {
    expect(spec.options.map((o) => w.option('person', 'card', spec, o)), [
      c1.label,
      c2.label,
      'A new person',
    ]);
  });

  test('another kind keeps its own words for "none"', () {
    expect(
      w.option('expense', 'entity', spec, noEntityOption),
      l.stripEntityNone,
    );
    expect(w.option('expense', 'entity', spec, entityOptionOf(c2)), c2.label);
  });

  test('the value "none" of a person item is a new person', () {
    final f = SourcedField(key: 'card', spec: spec, value: const NoEntity());
    expect(w.value('person', f), 'A new person');
    expect(w.value('expense', f), l.stripEntityNone);
  });

  test('kind and field names of the person item', () {
    expect(w.kind('person'), 'Person');
    expect(w.field('person', 'name'), 'Name');
    expect(w.field('person', 'card'), 'Which person?');
    expect(w.field('expense', 'note'), l.stripFieldNote);
  });
}

class _Port implements PersonStoryPort {
  final writes = <(String, bool)>[];

  @override
  Set<String> enabledSensitive() => const {'relationships'};

  @override
  Future<List<EntityRef>> cardsNamed(
    String ownerRef,
    String name, {
    String? day,
    String? snippet,
  }) async => name == 'Ayşe' ? const [_c1, _c2] : const [];

  @override
  Future<WriteResult> write(
    KindWriteContext c, {
    required String name,
    required bool isRole,
    required String cardId,
    required bool isNew,
    required String day,
    required String snippet,
  }) async {
    writes.add((cardId, isNew));
    return WriteResult(status: WriteStatus.applied, journalId: 'j-${c.key}');
  }
}

const _c1 = EntityRef(
  kind: EntityKind.person,
  id: 'c1',
  label: 'Ayşe · 2026-10-01 · from school',
);
const _c2 = EntityRef(
  kind: EntityKind.person,
  id: 'c2',
  label: 'Ayşe · 2026-11-02 · from work',
);

void screen() {
  testWidgets('on the strip: save asks which Ayşe, the two show their own '
      'labels and a new person; the picked one is written', (t) async {
    final port = _Port();
    final gate = Gate();
    final kinds = StoryKinds.forTest([PersonKind(port: port)]);
    final strip = ConfirmStrip(
      commit: StoryCommit(
        kinds: kinds,
        activeOwner: () => 'acct:a',
        isUndone: (j) async => gate.undone.contains(j),
        gate: () => gate,
      ),
      kinds: kinds,
      clock: () => now,
    );
    await strip.add(
      proposeStory(story("Ayşe'yle yürüdük"), kinds.all, now: now),
      ownerRef: 'acct:a',
    );
    final id = strip.items.single.itemId;
    await t.pumpWidget(
      app(ConfirmStripView(strip: strip, ownerRefNow: () => 'acct:a')),
    );
    expect(find.text('Person'), findsOneWidget);
    await t.tap(find.byKey(ValueKey('strip-save-$id')));
    await t.pumpAndSettle();
    expect(port.writes, isEmpty, reason: 'never joined by itself');
    expect(find.text('Which person?:'), findsOneWidget);

    await t.tap(find.byKey(ValueKey('strip-fix-$id')));
    await t.pumpAndSettle();
    expect(find.text(_c1.label), findsOneWidget);
    expect(find.text(_c2.label), findsOneWidget);
    expect(find.text('A new person'), findsOneWidget);
    await t.tap(
      find.byKey(ValueKey('strip-field-option-${entityOptionOf(_c2)}')),
    );
    await t.tap(find.byKey(const ValueKey('strip-field-done')));
    await t.pumpAndSettle();
    expect(find.text(_c2.label), findsOneWidget);
    expect(find.textContaining('EntityRef'), findsNothing);

    await t.tap(find.byKey(ValueKey('strip-save-$id')));
    await t.pumpAndSettle();
    expect(port.writes, [('c2', false)]);
  });
}
