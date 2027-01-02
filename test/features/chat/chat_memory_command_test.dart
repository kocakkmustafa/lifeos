// L2-096 — a memory command said in the real chat reaches the real memory
// store through the real binding: "forget that ..." removes the one fact
// after the person's yes, for this owner only; no, a closed dialog, an
// account switch before the yes, the switch off: nothing changes. The
// command is never kept as a draft, never a card, never sent to the model.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/app/di/memory_chat_control_binding.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/memory_facts_service.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/domain/ai/memory_fact.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/features/chat/chat_page.dart';
import 'package:lifeos/features/chat/chat_pending_store.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/story/story_surface.dart';
import 'package:lifeos/features/today/domain/capture_commit_service.dart';
import 'package:lifeos/features/today/domain/quick_capture_apply_service.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/l10n/app_localizations_en.dart';
import 'package:lifeos/l10n/app_localizations_tr.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/in_memory_capture_candidate_store.dart';

/// The memory box in memory: the real service reads and writes it.
class _Box extends Fake implements Box<Map> {
  final data = <String, Map>{};
  @override
  bool get isOpen => true;
  @override
  Iterable<dynamic> get keys => data.keys.toList();
  @override
  Iterable<Map> get values => data.values;
  @override
  bool containsKey(dynamic key) => data.containsKey(key);
  @override
  Map? get(dynamic key, {Map? defaultValue}) => data[key] ?? defaultValue;
  @override
  Future<void> delete(dynamic key) async => data.remove(key);
  @override
  Future<void> put(dynamic key, Map value) async => data[key as String] = value;
  @override
  Future<void> flush() async {}
}

/// The mentor notice is set again after a change; here it only counts.
class _Notices extends Fake implements RoutineNotificationService {
  var rearmed = 0;
  @override
  Future<void> rearmMentorNotice() async => rearmed++;
}

class _Sinks implements QuickCaptureSinks {
  final calls = <String>[];
  @override
  Future<void> addExpense(double a, String? n, DateTime d) async =>
      calls.add('expense');
  @override
  Future<void> addFinance(String t, double a, String? n, DateTime d) async =>
      calls.add(t);
  @override
  Future<void> addHealthEntry(
    String t,
    double v,
    String? u,
    DateTime d,
  ) async => calls.add('health');
  @override
  Future<void> setMood(int m, DateTime d) async => calls.add('mood');
  @override
  Future<void> brainIngest(CaptureType t, double a, DateTime d) async {}
}

class _Env {
  _Env(this.box, this.sinks, this.pending);
  final _Box box;
  final _Sinks sinks;
  final List<Object?> pending;
  final notices = _Notices();
  var scope = 'A';
  final owners = ValueNotifier<int>(0);
  var network = false;

  Map? row(String scope, String id) => box.data['$scope::$id'];
  bool gone(String scope, String id) => row(scope, id)?['deleted'] == true;
}

Map<String, Object?> _fact(String id, String content, {bool pending = false}) =>
    MemoryFact(
      id: id,
      content: content,
      addedAt: '2026-12-01T10:00:00.000',
      derivedKey: pending ? 'k-$id' : null,
      pending: pending,
    ).toMap();

Future<_Env> _pump(
  WidgetTester tester, {
  String lang = 'tr',
  bool aiOn = false,
  bool bind = true,
}) async {
  SharedPreferences.setMockInitialValues({});
  MemoryFactsService.resetQueueForTest();
  final box = _Box();
  // A and B hold facts of the same words: only the owner's may change.
  box.data['A::a1'] = _fact('a1', 'Kahve sevmiyorum');
  box.data['A::a2'] = _fact('a2', 'I live in Ankara');
  box.data['A::a3'] = _fact('a3', 'Ankara’da çalışıyorum');
  box.data['A::p1'] = _fact('p1', 'Kahve uykunu bozuyor', pending: true);
  box.data['B::b1'] = _fact('b1', 'Kahve sevmiyorum');
  final env = _Env(box, _Sinks(), []);
  final svc = MemoryFactsService.forTesting(
    () => box,
    scope: () => env.scope,
    legacyOwner: (_) => null,
  );
  Object? pendingValue;
  final store = ChatPendingStore(
    read: (_) => pendingValue,
    write: (_, v) async {
      pendingValue = v;
      env.pending.add(v);
    },
  );
  final container = ProviderContainer(
    overrides: [
      memoryFactsServiceProvider.overrideWithValue(svc),
      routineNotificationServiceProvider.overrideWithValue(env.notices),
      aiAvailableProvider.overrideWith((ref) async => aiOn),
      chatPendingStoreProvider.overrideWithValue(store),
      currencySymbolProvider.overrideWith((ref) async => '₺'),
      currencyCodeProvider.overrideWith((ref) async => 'TRY'),
      captureCommitProvider.overrideWithValue(
        CaptureCommitService(
          store: InMemoryCaptureCandidateStore(),
          legacy: QuickCaptureApplyService(env.sinks),
        ),
      ),
      aiGatewayClientProvider.overrideWith((ref) {
        env.network = true;
        throw StateError('a memory command never reaches the model');
      }),
    ],
  );
  addTearDown(container.dispose);
  // The REAL binding, with its switch given on.
  bindMemoryChatCommands(
    on: bind,
    ownerNow: () => env.scope,
    ownerChanges: env.owners,
  );
  addTearDown(() => StorySurface.onCommand = null);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: buildAppTheme(brightness: Brightness.light),
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const ChatPage(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return env;
}

Future<void> _send(WidgetTester tester, String text) async {
  await tester.enterText(find.byKey(const ValueKey('chat-input')), text);
  await tester.pump();
  await tester.tap(find.byKey(const ValueKey('chat-send')));
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.tap(find.byKey(ValueKey(key)));
  await tester.pumpAndSettle();
}

void main() {
  final tr = AppLocalizationsTr();
  final en = AppLocalizationsEn();

  testWidgets('"unut: kahve" asks with the one fact; yes forgets it for '
      'this owner only', (tester) async {
    final e = await _pump(tester);
    await _send(tester, 'unut: kahve sevmiyorum');
    expect(find.text(tr.memoryChatForgetAsk('Kahve sevmiyorum')), findsOne);
    expect(e.gone('A', 'a1'), isFalse, reason: 'nothing before the yes');
    await _tap(tester, 'memory-confirm-yes');
    expect(e.gone('A', 'a1'), isTrue);
    expect(e.row('B', 'b1')?['deleted'], isNot(true), reason: 'B untouched');
    expect(e.gone('A', 'a2'), isFalse);
    expect(find.text(tr.memoryChatDone), findsOne);
    expect(find.text('unut: kahve sevmiyorum'), findsOne, reason: 'bubble');
    expect(e.sinks.calls, isEmpty);
    expect(e.pending, isEmpty, reason: 'never a pending note');
    expect(e.network, isFalse);
    expect(e.notices.rearmed, 1, reason: 'the mentor notice follows memory');
  });

  testWidgets('"forget that ..." in English with the model on: the same, '
      'no model call', (tester) async {
    final e = await _pump(tester, lang: 'en', aiOn: true);
    await _send(tester, 'forget that I live in Ankara');
    expect(find.text(en.memoryChatForgetAsk('I live in Ankara')), findsOne);
    await _tap(tester, 'memory-confirm-yes');
    expect(e.gone('A', 'a2'), isTrue);
    expect(e.gone('A', 'a1'), isFalse);
    expect(find.text(en.memoryChatDone), findsOne);
    expect(e.network, isFalse);
  });

  testWidgets('no in the dialog changes nothing', (tester) async {
    final e = await _pump(tester);
    await _send(tester, 'unut: kahve sevmiyorum');
    await _tap(tester, 'memory-confirm-no');
    expect(e.gone('A', 'a1'), isFalse);
    expect(find.text(tr.memoryChatUnchanged), findsOne);
  });

  testWidgets('a dialog closed outside changes nothing', (tester) async {
    final e = await _pump(tester);
    await _send(tester, 'unut: kahve sevmiyorum');
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(e.gone('A', 'a1'), isFalse);
    expect(find.text(tr.memoryChatUnchanged), findsOne);
  });

  testWidgets('an account switch before the yes: nothing written, nothing '
      'said', (tester) async {
    final e = await _pump(tester);
    await _send(tester, 'unut: kahve sevmiyorum');
    e.scope = 'B';
    await _tap(tester, 'memory-confirm-yes');
    e.scope = 'A';
    expect(e.gone('A', 'a1'), isFalse);
    expect(e.row('B', 'b1')?['deleted'], isNot(true));
    expect(find.text(tr.memoryChatDone), findsNothing);
    expect(find.text(tr.memoryChatNotFound), findsNothing);
    expect(find.text(tr.memoryChatFailed), findsNothing);
  });

  testWidgets('several facts fit: the person picks one, then says yes', (
    tester,
  ) async {
    final e = await _pump(tester);
    await _send(tester, 'unut: ankara');
    expect(find.text(tr.memoryChatChoose), findsOne);
    expect(e.gone('A', 'a2') || e.gone('A', 'a3'), isFalse);
    await _tap(tester, 'memory-choose-a3');
    expect(
      find.text(tr.memoryChatForgetAsk('Ankara’da çalışıyorum')),
      findsOne,
    );
    await _tap(tester, 'memory-confirm-yes');
    expect(e.gone('A', 'a3'), isTrue);
    expect(e.gone('A', 'a2'), isFalse);
  });

  testWidgets('cancel in the choice changes nothing', (tester) async {
    final e = await _pump(tester);
    await _send(tester, 'unut: ankara');
    await _tap(tester, 'memory-choose-cancel');
    expect(e.gone('A', 'a2') || e.gone('A', 'a3'), isFalse);
    expect(find.text(tr.memoryChatUnchanged), findsOne);
  });

  testWidgets('a correction shows the new words and writes them on yes', (
    tester,
  ) async {
    final e = await _pump(tester);
    await _send(tester, 'düzelt: Kahve -> Çay');
    expect(
      find.text(tr.memoryChatCorrectAsk('Kahve sevmiyorum', 'Çay sevmiyorum')),
      findsOne,
    );
    expect(e.row('A', 'a1')?['content'], 'Kahve sevmiyorum');
    await _tap(tester, 'memory-confirm-yes');
    expect(e.row('A', 'a1')?['content'], 'Çay sevmiyorum');
    expect(e.row('B', 'b1')?['content'], 'Kahve sevmiyorum');
  });

  testWidgets('show lists the owner\'s memory: no offer, nothing of B', (
    tester,
  ) async {
    await _pump(tester);
    await _send(tester, 'benim hakkımda ne biliyorsun?');
    final shown = find.textContaining(tr.memoryChatKnows);
    expect(shown, findsOne);
    final text = (tester.widget(shown) as Text).data ?? '';
    expect(text, contains('Kahve sevmiyorum'));
    expect(text, contains('I live in Ankara'));
    expect(text, isNot(contains('uykunu')), reason: 'an offer is no memory');
    expect('Kahve sevmiyorum'.allMatches(text), hasLength(1));
  });

  testWidgets('an offer cannot be forgotten from the chat', (tester) async {
    final e = await _pump(tester);
    await _send(tester, 'unut: uykunu bozuyor');
    expect(find.text(tr.memoryChatNotFound), findsOne);
    expect(e.gone('A', 'p1'), isFalse);
  });

  testWidgets('with the switch off the sentence goes the old way', (
    tester,
  ) async {
    final e = await _pump(tester, bind: false);
    await _send(tester, 'unut: kahve sevmiyorum');
    expect(find.byKey(const ValueKey('memory-confirm-yes')), findsNothing);
    expect(e.gone('A', 'a1'), isFalse);
  });

  testWidgets('the dialog closes by itself when the account changes', (
    tester,
  ) async {
    final e = await _pump(tester);
    await _send(tester, 'unut: kahve sevmiyorum');
    expect(find.byKey(const ValueKey('memory-confirm-yes')), findsOne);
    e.scope = 'B';
    e.owners.value++;
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('memory-confirm-yes')), findsNothing);
    expect(find.text(tr.memoryChatUnchanged), findsNothing);
    e.scope = 'A';
    expect(e.gone('A', 'a1'), isFalse);
  });

  testWidgets('a fact changed while the dialog was open is not written', (
    tester,
  ) async {
    final e = await _pump(tester);
    await _send(tester, 'düzelt: Kahve -> Çay');
    e.box.data['A::a1'] = _fact('a1', 'Kahve sevmiyorum artık');
    await _tap(tester, 'memory-confirm-yes');
    expect(e.row('A', 'a1')?['content'], 'Kahve sevmiyorum artık');
    expect(find.text(tr.memoryChatNotFound), findsOne);
  });

  testWidgets('a correction no fact fits stays the chat\'s own (a record '
      'correction), no memory answer', (tester) async {
    await _pump(tester);
    await _send(tester, 'düzelt: su 3 -> 2');
    expect(find.byKey(const ValueKey('memory-confirm-yes')), findsNothing);
    expect(find.text(tr.memoryChatNotFound), findsNothing);
  });

  testWidgets('"hafızayı kapat" switches all learning off', (tester) async {
    await _pump(tester);
    await _send(tester, 'hafızayı kapat');
    expect(find.text(tr.memoryChatDone), findsOne);
    final prefs = await SharedPreferences.getInstance();
    expect(MemoryLearningPreference.isOn(prefs), isFalse);
  });

  testWidgets('an owner without facts hears that nothing is known', (
    tester,
  ) async {
    final e = await _pump(tester);
    e.scope = 'C';
    await _send(tester, 'benim hakkımda ne biliyorsun?');
    expect(find.text(tr.memoryChatKnowsNothing), findsOne);
  });

  test('the switch is on in release: the binding hands sentences over; off, '
      'nothing', () {
    addTearDown(() => StorySurface.onCommand = null);
    bindMemoryChatCommands();
    expect(StorySurface.onCommand, isNotNull);
    bindMemoryChatCommands(on: false);
    expect(StorySurface.onCommand, isNull);
  });
}
