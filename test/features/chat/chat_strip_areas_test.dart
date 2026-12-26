// Device desk 19, point C, on the real chat screen (see the harness): the
// area screen under the chat shows what the strip wrote at once, and what an
// undo took away, without a restart.
//
// Why the older tests did not see it: the binding tests read the stored rows
// straight from the database; no test kept an area screen alive under the
// chat, where its lists had already been read and nothing read them again.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/assets/providers/assets_providers.dart';
import 'package:lifeos/features/assets/screens/assets_list_screen.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';

import 'chat_strip_desk_harness.dart';

void main() {
  final d = ChatDesk();
  setUp(d.setUp);
  tearDown(d.tearDown);

  // The list is read again after the write; its new rows come once read.
  Future<void> reloaded(WidgetTester t, bool Function(int) done) async {
    for (var i = 0; i < 400; i++) {
      final v = d.container.read(assetsListProvider);
      if (v case AsyncData(:final value) when done(value.length)) return;
      await ChatDesk.settle(t, rounds: 1);
    }
  }

  testWidgets('Assets open under the chat: the fridge saved in the chat is '
      'there at once', (t) async {
    await d.openChatOver(t, const AssetsListScreen());
    await d.send(t, 'I bought a fridge with a two-year warranty');
    expect(ChatDesk.saveEnabled(t), isTrue);
    await t.tap(ChatDesk.save());
    await ChatDesk.settleUntil(t, ChatDesk.undo());
    await d.backFromChat(t);
    expect(find.textContaining('fridge'), findsWidgets);
    await d.closeChat(t);
  });

  testWidgets('saved, then undone in the chat: the Assets list under it '
      'follows both at once', (t) async {
    await d.openChatOver(t, const AssetsListScreen());
    await d.send(t, 'I bought a fridge with a two-year warranty');
    await t.tap(ChatDesk.save());
    await ChatDesk.settleUntil(t, ChatDesk.undo());
    await reloaded(t, (n) => n == 1);
    expect(d.container.read(assetsListProvider).value, hasLength(1));
    await t.tap(ChatDesk.undo());
    // Undone: the undo button goes (the item offers again or Save).
    for (var i = 0; i < 400 && ChatDesk.undo().evaluate().isNotEmpty; i++) {
      await ChatDesk.settle(t, rounds: 1);
    }
    await reloaded(t, (n) => n == 0);
    expect(d.container.read(assetsListProvider).value, isEmpty);
    await d.backFromChat(t);
    expect(find.textContaining('fridge'), findsNothing);
    await d.closeChat(t);
  });

  testWidgets('a budget told in the chat is in the budget list at once', (
    t,
  ) async {
    await d.openChat(t);
    // The budget screen's list, read before the chat writes (alive).
    final sub = d.container.listen(budgetsProvider, (_, _) {});
    await ChatDesk.settle(t);
    expect(sub.read().value, isEmpty);
    await d.send(t, 'set a monthly grocery budget of 400 USD');
    expect(ChatDesk.saveEnabled(t), isTrue);
    await t.tap(ChatDesk.save());
    await ChatDesk.settleUntil(t, ChatDesk.undo());
    for (var i = 0; i < 400 && (sub.read().value?.length ?? 0) != 1; i++) {
      await ChatDesk.settle(t, rounds: 1);
    }
    expect(sub.read().value, hasLength(1));
    sub.close();
    await d.closeChat(t);
  });
}
