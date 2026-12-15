// LIFE-019a: asistan metin mesajı ekran okuyucuya duyurulur; kullanıcının
// kendi mesajı duyurulmaz; uygulama kilitliyken hiçbir şey duyurulmaz.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/features/chat/chat_page.dart';
import 'package:lifeos/features/chat/chat_pending_store.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/today/domain/ai_providers.dart';
import 'package:lifeos/features/today/domain/ai_parse_service.dart';
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

class _UnknownParse implements AiParseService {
  @override
  bool get requiresSharing => false;
  @override
  void checkApproved(AiInput input, grant) {}
  @override
  Future<AiParseResult> parseApproved(AiInput input, grant) =>
      throw UnimplementedError();
  @override
  Future<AiParseResult> parse(AiInput input) async => const AiParseResult(
    confidence: .2,
    actions: [
      AiAction(type: 'unknown', date: '', data: {'type': 'unknown'}),
    ],
  );
}

/// Yanıtı dışarıdan tamamlanan ayrıştırıcı: istek sürerken uygulama kilitlenir.
class _HeldParse extends _UnknownParse {
  final gate = Completer<void>();
  @override
  Future<AiParseResult> parse(AiInput input) async {
    await gate.future;
    return super.parse(input);
  }
}

Future<List<Map<Object?, Object?>>> _pump(
  WidgetTester tester, {
  AiParseService? parse,
  ValueNotifier<bool>? unlocked,
}) async {
  final announcements = <Map<Object?, Object?>>[];
  tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<dynamic>(
    SystemChannels.accessibility,
    (message) async {
      final m = message as Map<Object?, Object?>;
      if (m['type'] == 'announce') announcements.add(m);
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger
        .setMockDecodedMessageHandler<dynamic>(
          SystemChannels.accessibility,
          null,
        ),
  );
  Object? value;
  final store = ChatPendingStore(
    read: (_) => value,
    write: (_, v) async => value = v,
  );
  final container = ProviderContainer(
    overrides: [
      aiAvailableProvider.overrideWith((ref) async => true),
      chatPendingStoreProvider.overrideWithValue(store),
      currencySymbolProvider.overrideWith((ref) async => '₺'),
      aiParseServiceProvider.overrideWithValue(parse ?? _UnknownParse()),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: buildAppTheme(),
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        // AppLockGate kilitte çocuğa TickerMode kapalı verir; burada aynısı.
        home: ValueListenableBuilder<bool>(
          valueListenable: unlocked ?? ValueNotifier(true),
          builder: (_, on, child) => TickerMode(enabled: on, child: child!),
          child: const ChatPage(),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return announcements;
}

void main() {
  testWidgets('asistan mesajı bir kez duyurulur, kullanıcı mesajı duyurulmaz', (
    tester,
  ) async {
    final announcements = await _pump(tester);
    await tester.enterText(
      find.byKey(const ValueKey('chat-input')),
      'asdf qwer',
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('chat-send')));
    await tester.pumpAndSettle();

    final spoken = announcements.map((m) => (m['data']! as Map)['message']);
    expect(spoken, hasLength(1));
    expect(spoken.single, contains('Bunu kayda çeviremedim'));
    expect(spoken, isNot(contains('asdf qwer')));
  });

  testWidgets('istek sürerken uygulama kilitlenirse yanıt duyurulmaz', (
    tester,
  ) async {
    final parse = _HeldParse();
    final unlocked = ValueNotifier(true);
    addTearDown(unlocked.dispose);
    final announcements = await _pump(tester, parse: parse, unlocked: unlocked);
    await tester.enterText(
      find.byKey(const ValueKey('chat-input')),
      'asdf qwer',
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('chat-send')));
    await tester.pump();
    unlocked.value = false; // kilit
    await tester.pump();
    parse.gate.complete();
    await tester.pumpAndSettle();

    expect(find.textContaining('Bunu kayda çeviremedim'), findsOneWidget);
    expect(announcements, isEmpty);
  });
}
