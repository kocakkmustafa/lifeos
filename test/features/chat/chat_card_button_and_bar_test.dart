// L2-214 — the card's message about another currency names the button that
// stands under it, and a snack bar never covers the field.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/data/in_memory_semantic_index.dart';
import 'package:lifeos/features/chat/chat_page.dart';
import 'package:lifeos/features/chat/chat_pending_store.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/nehir/nehir_b_strings.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

import '../../support/capture_world.dart';

void main() {
  Future<AppLocalizations> open(WidgetTester t, String language) async {
    Object? notes;
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          aiAvailableProvider.overrideWith((ref) async => false),
          currencySymbolProvider.overrideWith((ref) async => r'$'),
          currencyCodeProvider.overrideWith((ref) async => 'USD'),
          brainServiceProvider.overrideWithValue(
            BrainService(
              repo: InMemoryBrainRepository(),
              index: InMemorySemanticIndex(),
            ),
          ),
          captureCandidateStoreProvider.overrideWithValue(
            CaptureWorld().candidates,
          ),
          chatPendingStoreProvider.overrideWithValue(
            ChatPendingStore(
              read: (_) => notes,
              write: (_, v) async => notes = v,
            ),
          ),
        ],
        child: MaterialApp(
          theme: buildAppTheme(brightness: Brightness.light),
          locale: Locale(language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ChatPage(),
        ),
      ),
    );
    await t.pumpAndSettle();
    return AppLocalizations.of(t.element(find.byType(ChatPage)))!;
  }

  final field = find.byKey(const ValueKey('chat-input'));

  testWidgets('3 euros on a dollar profile: the message names the button '
      'under it', (t) async {
    final l = await open(t, 'en');
    await t.enterText(field, 'I spent 3 euros on coffee');
    await t.pump();
    await t.tap(find.byKey(const ValueKey('chat-send')));
    await t.pumpAndSettle();
    expect(find.text(l.chatFix), findsOneWidget);
    expect(
      find.textContaining(
        'Your text says EUR, your profile is USD; it is not saved unless the '
        'unit is changed. Use Edit to change the amount or text.',
      ),
      findsOneWidget,
    );
  });

  test('every language carries the label it is given, in both messages', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final l = lookupAppLocalizations(locale);
      for (final text in [
        l.nehirCurrencyUnclear('[x]'),
        // As the card builds it, not the generated call: the order of its
        // three texts is what can go wrong.
        NehirB(l).currencyMismatchDetail('EUR', 'USD', dugme: '[x]'),
      ]) {
        expect('[x]'.allMatches(text), hasLength(1), reason: '$locale');
        expect(text.replaceAll('[x]', ''), isNot(contains(l.nehirFix)));
      }
      expect(
        NehirB(l).currencyMismatchDetail('EUR', 'USD', dugme: '[x]'),
        matches(RegExp(r'EUR.*USD.*\[x\]')),
        reason: '$locale: the text, the profile, then the button',
      );
    }
  });

  for (final keyboard in [0.0, 300.0]) {
    testWidgets('a snack bar stands above the field (keyboard $keyboard)', (
      t,
    ) async {
      t.view.viewInsets = FakeViewPadding(
        bottom: keyboard * t.view.devicePixelRatio,
      );
      addTearDown(t.view.reset);
      await open(t, 'en');
      ScaffoldMessenger.of(
        t.element(find.byType(ChatPage)),
      ).showSnackBar(const SnackBar(content: Text('bar')));
      await t.pumpAndSettle();
      expect(find.text('bar'), findsOneWidget);
      final screen = t.view.physicalSize.height / t.view.devicePixelRatio;
      expect(t.getRect(field).bottom, lessThanOrEqualTo(screen - keyboard));
      expect(
        t.getRect(find.byType(SnackBar)).bottom,
        lessThanOrEqualTo(t.getRect(field).top),
      );
      await t.pump(const Duration(seconds: 5));
      await t.pumpAndSettle();
    });
  }
}
