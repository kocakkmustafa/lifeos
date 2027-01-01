// L2-195: a Chinese sentence that asks for PSS-10 brings the first question.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/features/chat/chat_page.dart';
import 'package:lifeos/features/chat/chat_pending_store.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

void main() {
  testWidgets('[zh] "我们来做 PSS-10" brings question 1 of 10', (tester) async {
    Object? pending;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          aiAvailableProvider.overrideWith((ref) async => false),
          chatPendingStoreProvider.overrideWithValue(
            ChatPendingStore(
              read: (_) => pending,
              write: (_, v) async => pending = v,
            ),
          ),
        ],
        child: MaterialApp(
          theme: buildAppTheme(brightness: Brightness.light),
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ChatPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('chat-input')),
      '我们来做 PSS-10',
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('chat-send')));
    await tester.pumpAndSettle();
    final l10n = AppLocalizations.of(tester.element(find.byType(ChatPage)))!;
    expect(find.textContaining(l10n.healthPss10Question1), findsOneWidget);
    expect(find.textContaining('1/10'), findsOneWidget);
  });
}
