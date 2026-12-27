// L2-080 — the same walk through the history for every kind of the story,
// over the REAL start, gate, port and reader: a saved record is listed with
// its values (also after a restart), corrected with one write, taken back,
// deleted only after the yes, brought back, and never seen or changed by
// another owner; for an account and for a guest. Invented values only.
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/application/story/story_correction_words.dart';
import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/shared/widgets/story_origin_line.dart';

import 'story_binding_harness.dart';

/// One kind (or one form of it) in the history.
class HistoryKindCase {
  const HistoryKindCase({
    required this.name,
    required this.kinds,
    required this.save,
    required this.fix,
    required this.said,
    this.prepare,
    this.store,
    this.fields,
    this.guest = true,
    this.deletes = true,
  });

  final String name;

  /// The kinds the story may use in this case.
  final List<StoryKind> Function() kinds;

  /// Saves one record as the story does, for [owner] (the signed-in one).
  final Future<void> Function(
    StoryBindingHarness h,
    StoryKinds kinds,
    String owner,
  )
  save;

  /// Rows that must be there before [save].
  final Future<void> Function(StoryBindingHarness h, String owner)? prepare;

  /// The corrected fields and their new values.
  final Map<String, Object?> fix;

  /// Sentences of the chat and the fields the form would change for the same
  /// correction. Empty = no sentence changes this record by a value; the chat
  /// opens the form as the record stands.
  final Map<String, Map<String, Object?>> said;

  /// What the app's own screen reads of the record now, as plain text; two
  /// equal answers = the same stored state. Null text = the record is gone.
  final Future<String?> Function(StoryBindingHarness h, String owner)? store;

  /// Fields the record must show before the correction.
  final Map<String, Object?>? fields;

  /// False only where a guest cannot have such a record at all.
  final bool guest;

  /// False only for a change of a record the story did not make.
  final bool deletes;
}

/// Saves the one item of [text] through the strip's own commit.
Future<void> saveText(
  StoryBindingHarness h,
  StoryKinds kinds,
  String owner,
  String text, {
  String kindId = '',
}) async {
  final commit = h.commit(kinds);
  final all = [
    for (final i in h.items(
      kinds,
      text,
      profileCurrency: 'USD',
      ownerRef: owner,
    ))
      if (kindId.isEmpty || i.proposal.kindId == kindId) i,
  ];
  expect(all, hasLength(1), reason: 'items of "$text"');
  final ready = await commit.prepare(all.single, h.now);
  final saved = await commit.choose(ready, ownerRefNow: owner, now: h.now);
  expect(saved.state, StripItemState.saved, reason: '${saved.note} $saved');
}

void historyKindTests(List<HistoryKindCase> cases) {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  setUp(h.setUp);
  tearDown(h.tearDown);

  String active() => ownerRefForScope(ScopeService.currentScope());

  for (final c in cases) {
    for (final guest in [false, if (c.guest) true]) {
      final who = guest ? 'guest' : 'account';
      final owner = guest ? 'guest' : storyBindingOwnerA;

      StoryHistory history() => StoryHistory(
        kinds: StoryKinds.forTest(c.kinds()),
        index: StoryHistoryIndexes.current!,
        journal: StoryJournalLookups.current!,
        activeOwner: active,
      );

      Future<HistoryRecord> saved() async {
        ScopeService.setCurrentUserId(guest ? null : 'user-a');
        expect(active(), owner);
        if (guest) {
          // On a phone this box is open: a guest's row may also stand
          // without a name.
          final meta = await Hive.openBox<Map>('app_meta');
          await meta.put('meta', <String, dynamic>{});
        }
        await c.prepare?.call(h, owner);
        await c.save(h, StoryKinds.forTest(c.kinds()), owner);
        return (await history().list(owner)).first;
      }

      Future<String?> stored() async => c.store?.call(h, owner);

      group('${c.name}, $who:', () {
        test('listed with its values, both changes offered', () async {
          final r = await saved();
          expect(r.state, c.deletes ? HistoryState.saved : isNotNull);
          expect(r.proposal, isNotNull, reason: 'the reader gives the record');
          expect(r.canCorrect, isTrue);
          expect(r.canDelete, c.deletes);
          expect(r.editable, containsAll(c.fix.keys));
          for (final e in (c.fields ?? const {}).entries) {
            expect(r.proposal!.field(e.key)?.value, e.value, reason: e.key);
          }
          final kind = c.kinds().firstWhere((k) => k.id == r.kindId);
          expect(kind.id, r.kindId);
          // Read again as after a restart: the same record.
          final again = (await history().list(owner)).first;
          expect(again.recordId, r.recordId);
          expect(again.proposal!.toJson(), r.proposal!.toJson());
        });

        test('a correction is one write; undo brings the old back', () async {
          final r = await saved();
          final before = await stored();
          final was = r.proposal!.toJson();
          Future<HistoryResult> tap() => history().correct(
            r,
            c.fix,
            ownerRefNow: owner,
            actionId: 'act-1',
            now: h.now,
          );
          final fix = await tap();
          expect(fix.status, HistoryStatus.applied, reason: '${fix.problems}');
          expect((await tap()).status, HistoryStatus.duplicate);
          final list = await history().list(owner);
          expect(list, hasLength(1), reason: 'never a second record');
          final now = list.single;
          expect(now.state, HistoryState.changed);
          expect(now.recordId, r.recordId);
          for (final e in c.fix.entries) {
            expect(now.proposal!.field(e.key)?.value, e.value, reason: e.key);
          }
          if (c.store != null) expect(await stored(), isNot(before));
          final undo = await history().undo(
            now,
            fix.journalId!,
            ownerRefNow: owner,
          );
          expect(undo.status, HistoryStatus.applied);
          final back = (await history().list(owner)).single;
          expect(back.proposal!.toJson(), was);
          expect(await stored(), before);
        });

        for (final MapEntry(key: words, value: fields) in c.said.entries) {
          test('"$words" gives the record the form gives', () async {
            final r = await saved();
            final was = await stored();
            // An English sentence as in an app that speaks English.
            final app = RegExp('^(change|make) ').hasMatch(words) ? 'en' : 'tr';
            final read = CorrectionWords(
              words,
              ownerRef: owner,
              now: h.now,
              appLanguage: app,
            );
            expect(read.isChange, isTrue, reason: 'the chat takes it as one');
            expect(history().saidOf(r, read), fields);
            Future<(Object?, String?)> after(HistoryResult fix) async {
              expect(fix.status, HistoryStatus.applied, reason: '$fix');
              final now = (await history().list(owner)).single;
              final got = (now.proposal!.toJson(), await stored());
              final undo = await history().undo(
                now,
                fix.journalId!,
                ownerRefNow: owner,
              );
              expect(undo.status, HistoryStatus.applied);
              expect(await stored(), was);
              return got;
            }

            final form = await after(
              await history().correct(
                r,
                fields,
                ownerRefNow: owner,
                actionId: 'form',
                now: h.now,
              ),
            );
            final chat = await after(
              await history().correctFromWords(
                r,
                words,
                ownerRefNow: owner,
                actionId: 'words',
                now: h.now,
                appLanguage: app,
              ),
            );
            expect(chat.$1, form.$1);
            expect(chat.$2, form.$2);
            if (c.store != null) expect(form.$2, isNot(was));
          });
        }

        if (c.deletes) {
          test('a deletion needs the yes; undo brings it back', () async {
            final r = await saved();
            final before = await stored();
            final was = r.proposal!.toJson();
            Future<HistoryResult> del(bool yes) => history().delete(
              r,
              confirmed: yes,
              ownerRefNow: owner,
              actionId: 'act-2',
              now: h.now,
            );
            expect((await del(false)).status, HistoryStatus.needsConfirm);
            expect(await stored(), before);
            final gone = await del(true);
            expect(gone.status, HistoryStatus.applied);
            expect(await stored(), isNull);
            final list = await history().list(owner);
            expect(list, hasLength(1));
            expect(list.single.state, HistoryState.deleted);
            expect(list.single.canCorrect, isFalse);
            final undo = await history().undo(
              list.single,
              gone.journalId!,
              ownerRefNow: owner,
            );
            expect(undo.status, HistoryStatus.applied);
            final back = (await history().list(owner)).single;
            expect(back.state, HistoryState.saved);
            expect(back.proposal!.toJson(), was);
            expect(await stored(), before);
          });
        }

        test('another owner sees nothing and changes nothing', () async {
          final r = await saved();
          final before = await stored();
          ScopeService.setCurrentUserId('user-b');
          const b = 'acct:user-b';
          expect(await history().list(b), isEmpty);
          expect(await history().list(owner), isEmpty);
          final reader = StoryRecordReaders.current[r.kindId]!;
          expect(await reader.current(b, r.recordId), isNull);
          expect(await reader.current(owner, r.recordId), isNull);
          for (final now in [owner, b]) {
            final fix = await history().correct(
              r,
              c.fix,
              ownerRefNow: now,
              actionId: 'act-3',
              now: h.now,
            );
            expect(fix.status, HistoryStatus.foreignOwner);
            final del = await history().delete(
              r,
              confirmed: true,
              ownerRefNow: now,
              actionId: 'act-4',
              now: h.now,
            );
            expect(
              del.status,
              c.deletes ? HistoryStatus.foreignOwner : HistoryStatus.notOffered,
            );
          }
          ScopeService.setCurrentUserId(guest ? null : 'user-a');
          expect(await stored(), before);
        });
      });
    }
  }
}
