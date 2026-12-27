// Desk 19 return: the AI card never waits for a finance store that does not
// answer. An entry without money gets its card at once; an entry with money
// waits at most the short limit, then its card comes with the currency
// unknown (never guessed, never an endless wait).
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/app/di/today_providers.dart';
import 'package:lifeos/features/chat/chat_page.dart';
import 'package:lifeos/features/chat/chat_pending_store.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/today/domain/ai_answer_sources.dart';
import 'package:lifeos/features/today/domain/ai_entry_apply_service.dart';
import 'package:lifeos/features/today/domain/ai_parse_service.dart';
import 'package:lifeos/features/today/domain/ai_providers.dart';
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// A finance store that never answers, or answers [code].
class _SilentPlanning extends Fake implements FinancePlanningRepository {
  _SilentPlanning([this.code]);
  final String? code;
  int asked = 0;
  @override
  Future<String?> profileCurrency() {
    asked++;
    return code == null ? Completer<String?>().future : Future.value(code);
  }
}

/// Today as the model writes it (the text names no day: no day is asked).
String _today() {
  final d = DateTime.now();
  return '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

class _Parse implements AiParseService {
  @override
  bool get requiresSharing => false;
  @override
  void checkApproved(AiInput input, grant) {}
  @override
  Future<AiParseResult> parseApproved(AiInput input, grant) =>
      throw UnimplementedError();
  @override
  Future<AiParseResult> parse(AiInput input) async => AiParseResult(
    confidence: .9,
    actions: [
      if (input.rawText.contains('su'))
        const AiAction(
          type: 'health_log',
          date: '2026-11-18',
          data: {'type': 'health_log', 'water_ml': 500},
        )
      else
        AiAction(
          type: 'finance_tx',
          date: _today(),
          data: const {
            'type': 'finance_tx',
            'amount': 12,
            'currency': 'TRY',
            'category': 'coffee',
          },
        ),
    ],
  );
}

class _Apply implements AiEntryApplyService {
  int applied = 0;
  @override
  Future<int> apply(
    AiParseResult result, {
    required AiAnswerSource source,
    void Function()? checkCurrent,
    String? photoText,
    void Function()? onPhotoTextNotKept,
  }) async {
    applied++;
    return 1;
  }
}

void main() {
  late _SilentPlanning planning;
  late _Apply apply;

  Future<void> open(WidgetTester t, {String? code}) async {
    planning = _SilentPlanning(code);
    apply = _Apply();
    Object? pending;
    final container = ProviderContainer(
      overrides: [
        aiAvailableProvider.overrideWith((ref) async => true),
        chatPendingStoreProvider.overrideWithValue(
          ChatPendingStore(
            read: (_) => pending,
            write: (_, v) async => pending = v,
          ),
        ),
        currencySymbolProvider.overrideWith((ref) async => '₺'),
        financePlanningRepoProvider.overrideWithValue(planning),
        aiParseServiceProvider.overrideWithValue(_Parse()),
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

  Future<void> send(WidgetTester t, String text) async {
    await t.enterText(find.byKey(const ValueKey('chat-input')), text);
    await t.pump();
    await t.tap(find.byKey(const ValueKey('chat-send')));
    // Well below the limit.
    for (var i = 0; i < 3; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('a water note gets its card at once, while the finance store '
      'is silent', (t) async {
    await open(t);
    await send(t, '500 ml su içtim');
    expect(find.text('Onayla'), findsOneWidget);
  });

  testWidgets('a money note waits at most the limit, then its card comes; the '
      'currency is not guessed', (t) async {
    await open(t);
    await send(t, '12 TL kahve');
    expect(find.text('Onayla'), findsNothing, reason: 'still within limit');
    await t.pump(const Duration(seconds: 2));
    await t.pumpAndSettle();
    expect(find.text('Onayla'), findsOneWidget);
    expect(planning.asked, greaterThan(0));
    await t.tap(find.text('Onayla'), warnIfMissed: false);
    await t.pumpAndSettle();
    expect(apply.applied, 0, reason: 'no write with a guessed currency');
  });

  testWidgets('control: the same money note with the store answering TRY is '
      'written (the check above is not met by something else)', (t) async {
    await open(t, code: 'TRY');
    await send(t, '12 TL kahve');
    await t.pumpAndSettle();
    await t.tap(find.text('Onayla'));
    await t.pumpAndSettle();
    expect(apply.applied, 1);
  });
}
