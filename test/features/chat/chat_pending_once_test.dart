// L2-054 gap (a): a pending note is marked before its records are written;
// a note still marked after a cut is never written again by itself.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/app/di/today_providers.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/features/chat/chat_page.dart';
import 'package:lifeos/features/chat/chat_pending_store.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/today/domain/ai_answer_sources.dart';
import 'package:lifeos/features/today/domain/ai_entry_apply_service.dart';
import 'package:lifeos/features/today/domain/ai_parse_service.dart';
import 'package:lifeos/features/today/domain/ai_providers.dart';
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';
import 'package:lifeos/l10n/app_localizations.dart';

class _Parse implements AiParseService {
  int calls = 0;
  @override
  bool get requiresSharing => false;
  @override
  void checkApproved(AiInput input, grant) {}
  @override
  Future<AiParseResult> parseApproved(AiInput input, grant) =>
      throw UnimplementedError();
  @override
  Future<AiParseResult> parse(AiInput input) async {
    calls++;
    return const AiParseResult(
      confidence: .9,
      actions: [
        AiAction(
          type: 'health_log',
          date: '2026-11-18',
          data: {'type': 'health_log', 'water_ml': 500},
        ),
      ],
    );
  }
}

/// [onApply] sees the store at the moment of the write.
class _Apply implements AiEntryApplyService {
  _Apply(this.onApply, {this.result = 1});
  final void Function() onApply;
  final int result;
  int applied = 0;
  Completer<void>? hold;
  @override
  Future<int> apply(
    AiParseResult result, {
    required AiAnswerSource source,
    void Function()? checkCurrent,
    String? photoText,
    void Function()? onPhotoTextNotKept,
  }) async {
    final h = hold;
    if (h != null) await h.future;
    applied++;
    onApply();
    return this.result;
  }
}

class _Mem {
  Object? value;
  bool failWrites = false;

  /// Runs once, inside the next store write (the mark is being stored).
  void Function()? duringWrite;
  late final store = ChatPendingStore(
    read: (_) => value,
    write: (_, v) async {
      final d = duringWrite;
      duringWrite = null;
      d?.call();
      if (!failWrites) value = v;
    },
  );
}

Future<void> _pump(WidgetTester t, _Mem mem, _Parse parse, _Apply apply) async {
  final container = ProviderContainer(
    overrides: [
      aiAvailableProvider.overrideWith((ref) async => true),
      chatPendingStoreProvider.overrideWithValue(mem.store),
      currencySymbolProvider.overrideWith((ref) async => '₺'),
      aiParseServiceProvider.overrideWithValue(parse),
      aiEntryApplyServiceProvider.overrideWithValue(apply),
    ],
  );
  addTearDown(container.dispose);
  await t.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(
        locale: Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ChatPage(),
      ),
    ),
  );
  await t.pumpAndSettle();
}

Future<_Mem> _mem({DateTime? started}) async {
  final mem = _Mem();
  await mem.store.save([
    ChatPendingNote(
      id: 'p1',
      text: '500 ml su içtim',
      createdAt: DateTime(2026, 11, 18),
      startedAt: started,
    ),
  ]);
  return mem;
}

void main() {
  test('the mark survives the store; an unreadable mark counts as set', () {
    final n = ChatPendingNote(
      id: 'a',
      text: 'x',
      createdAt: DateTime(2026),
      startedAt: DateTime(2026, 1, 2),
    );
    final back = ChatPendingNote.fromJson(n.toJson())!;
    expect(back.startedAt, DateTime(2026, 1, 2));
    expect(
      ChatPendingNote.fromJson({...n.toJson(), 'started': 'x'})!.startedAt,
      isNotNull,
    );
    expect(
      ChatPendingNote.fromJson(n.withStarted(null).toJson())!.startedAt,
      isNull,
    );
  });

  testWidgets('approve: the note is marked in the store before the write, '
      'removed after it', (t) async {
    final mem = await _mem();
    DateTime? markedAtWrite;
    final apply = _Apply(
      () => markedAtWrite = mem.store.load().single.startedAt,
    );
    await _pump(t, mem, _Parse(), apply);
    await t.tap(find.text('Şimdi işle'));
    await t.pumpAndSettle();
    await t.tap(find.text('Onayla'));
    await t.pumpAndSettle();
    expect(apply.applied, 1);
    expect(markedAtWrite, isNotNull);
    expect(mem.store.load(), isEmpty);
  });

  testWidgets('a note marked before a cut is not written again by itself; '
      'send again only on the person\'s word', (t) async {
    final mem = await _mem(started: DateTime(2026, 11, 18, 9));
    final parse = _Parse();
    final apply = _Apply(() {});
    await _pump(t, mem, parse, apply);
    await t.tap(find.text('Şimdi işle'));
    await t.pumpAndSettle();
    expect(parse.calls, 0);
    expect(apply.applied, 0);
    expect(find.textContaining('kaydedilmiş olabilir'), findsOneWidget);
    expect(find.text('Onayla'), findsNothing);
    expect(mem.store.load(), hasLength(1));
    // Asking again does not process it either, nor repeats the message.
    await t.tap(find.text('Şimdi işle'));
    await t.pumpAndSettle();
    expect(parse.calls, 0);
    expect(find.textContaining('kaydedilmiş olabilir'), findsOneWidget);

    await t.tap(find.text('Yeniden gönder'));
    await t.pumpAndSettle();
    expect(parse.calls, 1);
    expect(apply.applied, 0); // a card, nothing written before approve
    // The mark stays until a card of it writes: a cut now still warns.
    expect(mem.store.load().single.startedAt, isNotNull);
    await t.tap(find.text('Onayla'));
    await t.pumpAndSettle();
    expect(apply.applied, 1);
    expect(mem.store.load(), isEmpty);
  });

  testWidgets('two cards of one note: while one writes, the other writes '
      'nothing', (t) async {
    final mem = await _mem();
    final apply = _Apply(() {})..hold = Completer<void>();
    await _pump(t, mem, _Parse(), apply);
    await t.tap(find.text('Şimdi işle'));
    await t.pumpAndSettle();
    await t.tap(find.text('Şimdi işle'));
    await t.pumpAndSettle();
    expect(find.text('Onayla'), findsNWidgets(2));
    await t.tap(find.text('Onayla').first);
    await t.pump();
    await t.tap(find.text('Onayla').last);
    await t.pump();
    apply.hold!.complete();
    await t.pumpAndSettle();
    expect(apply.applied, 1);
    expect(mem.store.load(), isEmpty);
  });

  testWidgets('a marked note: a second plain approve is refused', (t) async {
    final mem = await _mem();
    final apply = _Apply(() {});
    await _pump(t, mem, _Parse(), apply);
    await t.tap(find.text('Şimdi işle'));
    await t.pumpAndSettle();
    // Marked meanwhile (e.g. by another card whose write was cut).
    await mem.store.save([
      mem.store.load().single.withStarted(DateTime(2026, 11, 18, 9)),
    ]);
    final c = ProviderScope.containerOf(t.element(find.text('Onayla')));
    c.invalidate(chatPendingNotesProvider);
    await t.pumpAndSettle();
    await t.tap(find.text('Onayla'));
    await t.pumpAndSettle();
    expect(apply.applied, 0);
    expect(mem.store.load(), hasLength(1));
  });

  testWidgets('delete of a marked note removes it, writes nothing', (t) async {
    final mem = await _mem(started: DateTime(2026, 11, 18, 9));
    final apply = _Apply(() {});
    await _pump(t, mem, _Parse(), apply);
    await t.tap(find.text('Şimdi işle'));
    await t.pumpAndSettle();
    await t.tap(find.text('Notu sil'));
    await t.pumpAndSettle();
    expect(mem.store.load(), isEmpty);
    expect(apply.applied, 0);
  });

  testWidgets('nothing written: the mark is taken off, the note stays', (
    t,
  ) async {
    final mem = await _mem();
    final apply = _Apply(() {}, result: 0);
    await _pump(t, mem, _Parse(), apply);
    await t.tap(find.text('Şimdi işle'));
    await t.pumpAndSettle();
    await t.tap(find.text('Onayla'));
    await t.pumpAndSettle();
    expect(apply.applied, 1);
    final n = mem.store.load().single;
    expect(n.startedAt, isNull);
  });

  testWidgets('the mark cannot be stored: nothing is written', (t) async {
    final mem = await _mem();
    final apply = _Apply(() {});
    await _pump(t, mem, _Parse(), apply);
    await t.tap(find.text('Şimdi işle'));
    await t.pumpAndSettle();
    mem.failWrites = true;
    await t.tap(find.text('Onayla'));
    await t.pumpAndSettle();
    expect(apply.applied, 0);
    expect(find.textContaining('Hiçbir şey yazılmadı'), findsOneWidget);
    expect(mem.store.load(), hasLength(1));
  });

  testWidgets('the account changes while the mark is stored: nothing is '
      'written, the mark stays with the note', (t) async {
    final mem = await _mem();
    final apply = _Apply(() {});
    await _pump(t, mem, _Parse(), apply);
    addTearDown(() => ScopeService.setCurrentUserId(null));
    await t.tap(find.text('Şimdi işle'));
    await t.pumpAndSettle();
    mem.duringWrite = () => ScopeService.setCurrentUserId('acct-b');
    await t.tap(find.text('Onayla'));
    await t.pumpAndSettle();
    expect(apply.applied, 0);
    expect(mem.store.load().single.startedAt, isNotNull);
  });

  test('another account: its own notes are shown and changed, the old '
      "account's notes are never written under its key", () async {
    final byKey = <String, Object?>{};
    final store = ChatPendingStore(
      read: (k) => byKey[k],
      write: (k, v) async => byKey[k] = v,
    );
    final c = ProviderContainer(
      overrides: [chatPendingStoreProvider.overrideWithValue(store)],
    );
    addTearDown(() {
      c.dispose();
      ScopeService.setCurrentUserId(null);
    });
    ScopeService.setCurrentUserId('acct-a');
    final sub = c.listen(chatPendingNotesProvider, (_, _) {});
    addTearDown(sub.close);
    final notes = c.read(chatPendingNotesProvider.notifier);
    expect(await notes.add('500 ml su içtim'), isTrue);
    final idA = c.read(chatPendingNotesProvider).single.id;
    final keyA = store.key;
    ScopeService.setCurrentUserId('acct-b');
    expect(c.read(chatPendingNotesProvider), isEmpty);
    expect(
      await c.read(chatPendingNotesProvider.notifier).markStarted(idA),
      isFalse,
    );
    await c.read(chatPendingNotesProvider.notifier).remove(idA);
    expect(byKey[store.key], isNull);
    expect(byKey[keyA], isA<String>());
  });
}
