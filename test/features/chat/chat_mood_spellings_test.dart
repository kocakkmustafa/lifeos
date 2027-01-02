// L2-195: "ruh hâli 3" typed with the joined letter, without the mark, in
// capitals and with the mark as a character of its own (U+0302) brings the
// same mood card in the chat.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/features/chat/chat_page.dart';
import 'package:lifeos/features/chat/chat_pending_store.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/today/domain/capture_commit_service.dart';
import 'package:lifeos/features/today/domain/quick_capture_apply_service.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

import '../../support/in_memory_capture_candidate_store.dart';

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
  ) async => calls.add('health:$t');
  @override
  Future<void> setMood(int m, DateTime d) async => calls.add('mood:$m');
  @override
  Future<void> brainIngest(CaptureType t, double a, DateTime d) async {}
}

void main() {
  const spellings = {
    'joined letter': 'ruh h\u00e2li 3',
    'no mark': 'ruh hali 3',
    'capitals': 'RUH H\u00c2L\u0130 3',
    'separate mark': 'ruh ha\u0302li 3',
    'capitals, separate mark': 'RUH HA\u0302L\u0130 3',
  };

  /// The texts on the chat, the typed sentence written as one placeholder.
  Future<List<String>> cardFor(WidgetTester tester, String typed) async {
    final sinks = _Sinks();
    Object? pending;
    final container = ProviderContainer(
      overrides: [
        aiAvailableProvider.overrideWith((ref) async => false),
        chatPendingStoreProvider.overrideWithValue(
          ChatPendingStore(
            read: (_) => pending,
            write: (_, v) async => pending = v,
          ),
        ),
        currencySymbolProvider.overrideWith((ref) async => '₺'),
        currencyCodeProvider.overrideWith((ref) async => 'TRY'),
        captureCommitProvider.overrideWithValue(
          CaptureCommitService(
            store: InMemoryCaptureCandidateStore(),
            legacy: QuickCaptureApplyService(sinks),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildAppTheme(brightness: Brightness.light),
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ChatPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('chat-input')), typed);
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('chat-send')));
    await tester.pumpAndSettle();
    expect(find.text('Onayla'), findsOneWidget, reason: typed);
    final texts = [
      for (final w in tester.widgetList<Text>(find.byType(Text)))
        if (w.data != null) w.data!.replaceAll(typed, '<typed>'),
    ];
    await tester.tap(find.text('Onayla'));
    await tester.pumpAndSettle();
    expect(sinks.calls, ['mood:3'], reason: typed);
    return texts;
  }

  testWidgets('every spelling: the same card, and it saves mood 3', (
    tester,
  ) async {
    final cards = <String, List<String>>{};
    for (final MapEntry(key: name, value: typed) in spellings.entries) {
      cards[name] = await cardFor(tester, typed);
      await tester.pumpWidget(const SizedBox.shrink());
    }
    for (final name in spellings.keys) {
      expect(cards[name], cards['joined letter'], reason: name);
    }
  });
}
