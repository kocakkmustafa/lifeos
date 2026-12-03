// LIFE-193 (Kapı K4): AI geçidinin ret yanıtları sohbette DOĞRU yere gider.
// Abone olan kullanıcıya sunucuda rıza kaydı eksikken (403 consent_required) ya
// da rıza okunamazken (503 consent_unavailable) satın alma ekranı AÇILMAZ;
// ödeme duvarı yalnız açık entitlement_required yanıtında açılır.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/core/services/ai_gateway.dart';
import 'package:lifeos/core/services/subscription_service.dart';
import 'package:lifeos/features/chat/chat_page.dart';
import 'package:lifeos/features/chat/chat_pending_store.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/paywall/paywall_screen.dart';
import 'package:lifeos/features/today/domain/ai_parse_service.dart';
import 'package:lifeos/features/today/domain/ai_providers.dart';
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

/// Geçit reddini simüle eden ayrıştırıcı; `code` geçidin istemci kodudur.
class _RefusingParse implements AiParseService {
  _RefusingParse(this.code);
  final String code;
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
    throw AiGatewayException(code);
  }
}

class _Mem {
  Object? value;
  late final store = ChatPendingStore(
    read: (_) => value,
    write: (_, v) async => value = v,
  );
}

Future<void> _send(WidgetTester tester, String code) async {
  final mem = _Mem();
  final parse = _RefusingParse(code);
  final container = ProviderContainer(
    overrides: [
      aiAvailableProvider.overrideWith((ref) async => true),
      // Pozitif kontrolde ödeme duvarı gerçek mağazayı başlatmasın (hermetik).
      subscriptionProductsProvider.overrideWith(
        (ref) async => const <SubscriptionProduct>[],
      ),
      chatPendingStoreProvider.overrideWithValue(mem.store),
      currencySymbolProvider.overrideWith((ref) async => '₺'),
      aiParseServiceProvider.overrideWithValue(parse),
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
  await tester.enterText(
    find.byKey(const ValueKey('chat-input')),
    'bugün 500 ml su içtim',
  );
  await tester.pump();
  await tester.tap(find.byKey(const ValueKey('chat-send')));
  await tester.pumpAndSettle();
  expect(parse.calls, 1, reason: 'ayrıştırıcı gerçekten çağrıldı');
}

void main() {
  for (final code in ['consent_required', 'consent_unavailable']) {
    testWidgets('abone + $code: satın alma ekranı AÇILMAZ, metin korunur', (
      tester,
    ) async {
      await _send(tester, code);
      expect(
        find.byType(PaywallScreen),
        findsNothing,
        reason: 'rıza sorunu ödeme sorunu değildir',
      );
      expect(find.byType(ChatPage), findsOneWidget);
      // Sabit, hatayı gizlemeyen AI-kullanılamıyor mesajı sohbette görünür.
      expect(find.textContaining('Metniniz korundu'), findsWidgets);
    });
  }

  testWidgets(
    'pozitif kontrol: açık entitlement_required ödeme duvarını açar',
    (tester) async {
      await _send(tester, 'entitlement_required');
      expect(find.byType(PaywallScreen), findsOneWidget);
    },
  );
}
