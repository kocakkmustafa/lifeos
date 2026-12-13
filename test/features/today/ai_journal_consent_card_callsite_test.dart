import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/app/routes/consent_route_path.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/ai_gateway.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/today/presentation/screens/ai_journal_entry_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/shared/widgets/ai_text_sharing.dart'
    show aiGatewayMessage;

// LIFE-218 dilim 4: call-site test for the consent card on the AI journal
// screen (real gateway client over a fixture transport answering 403).

class _Premium extends PremiumService {
  const _Premium();
  @override
  bool hasAccess(PremiumFeature feature) => true;
}

class _Rig {
  _Rig(Map<String, Object?> postBody) {
    // Streaming mock: widget fake time must not wait on the body drain.
    client = MockClient.streaming((r, _) async {
      final isGet = r.method == 'GET';
      if (!isGet) posts++;
      final body = isGet
          ? {
              'policyVersion': '30000000-0000-4000-8000-000000000001',
              'provider': 'synthetic',
              'model': 'fixture',
              'consentVersion': 'ai-text-v2',
              'dailyRequests': 2,
              'maxInputBytes': 1000,
            }
          : postBody;
      return http.StreamedResponse(
        Stream.value(utf8.encode(jsonEncode(body))),
        isGet ? 200 : 403,
      );
    });
    final epoch = Object();
    gateway = AiGatewayClient(
      enabled: true,
      endpoint: Uri.https('fixture.invalid', '/gateway'),
      publishableKey: 'public-fixture',
      client: client,
      session: () => const AiGatewaySession('u', 's', 'synthetic-token'),
      epoch: () => epoch,
      isWiping: () => false,
      consentAllows: (_, _) => true,
    );
  }
  late final MockClient client;
  late final AiGatewayClient gateway;
  int posts = 0;
}

Future<AppLocalizations> _submit(
  WidgetTester tester,
  _Rig rig,
  List<String> visited,
) async {
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  addTearDown(db.close);
  addTearDown(rig.client.close);
  tester.view.physicalSize = const Size(800, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => const AiJournalEntryScreen()),
      GoRoute(
        path: consentCenterPath,
        builder: (_, state) {
          visited.add(state.uri.toString());
          return const Scaffold(body: Text('consent-center'));
        },
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        premiumServiceProvider.overrideWithValue(const _Premium()),
        aiGatewayClientProvider.overrideWithValue(rig.gateway),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        theme: buildAppTheme(),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await tester.pumpAndSettle();
  final l10n = AppLocalizations.of(
    tester.element(find.byType(AiJournalEntryScreen)),
  )!;
  await tester.enterText(find.byType(TextField), 'Synthetic journal input');
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  await tester.tap(find.text(l10n.aiJournalSubmitButton));
  // Sharing sheet appears first; approve it so the POST is sent.
  for (
    var i = 0;
    i < 20 && find.text(l10n.aiShareSend).evaluate().isEmpty;
    i++
  ) {
    await tester.pump();
    await tester.runAsync(() async {});
  }
  await tester.pumpAndSettle();
  await tester.tap(find.text(l10n.aiShareSend));
  // As in ai_gateway_journal_test: a fixed 20 real-async rounds, so the
  // 403 body is drained and the screen's error branch runs (stopping as
  // soon as the POST is counted left the response unprocessed).
  for (var i = 0; i < 20; i++) {
    await tester.pump();
    await tester.runAsync(() async {});
  }
  await tester.pumpAndSettle();
  return l10n;
}

void main() {
  const cardBody = ValueKey('consent-card-body');

  testWidgets('consent_required with missing: card shown, no error copy, '
      'one request, "open" goes to the consent center', (tester) async {
    final rig = _Rig({
      'error': 'consent_required',
      'missing': ['health', 'finance'],
    });
    final visited = <String>[];
    final l10n = await _submit(tester, rig, visited);

    expect(find.byKey(cardBody), findsOneWidget);
    expect(find.text(aiGatewayMessage(l10n, 'consent_required')), findsNothing);
    expect(rig.posts, 1);

    await tester.tap(find.byKey(const ValueKey('consent-card-open')));
    await tester.pumpAndSettle();
    expect(visited, ['$consentCenterPath?missing=health,finance']);
    expect(find.text('consent-center'), findsOneWidget);
    expect(rig.posts, 1, reason: 'no second request');
  });

  testWidgets('consent_required with missing: cancel closes the card, '
      'no navigation, no second request', (tester) async {
    final rig = _Rig({
      'error': 'consent_required',
      'missing': ['health'],
    });
    final visited = <String>[];
    final l10n = await _submit(tester, rig, visited);
    expect(find.byKey(cardBody), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('consent-card-dismiss')));
    await tester.pumpAndSettle();
    expect(find.byKey(cardBody), findsNothing);
    expect(visited, isEmpty);
    expect(find.byType(AiJournalEntryScreen), findsOneWidget);
    expect(find.text(aiGatewayMessage(l10n, 'consent_required')), findsNothing);
    expect(rig.posts, 1);
  });

  testWidgets('consent_required with empty missing: no card, existing '
      'message path kept', (tester) async {
    final rig = _Rig({'error': 'consent_required'});
    final visited = <String>[];
    final l10n = await _submit(tester, rig, visited);

    expect(find.byKey(cardBody), findsNothing);
    expect(
      find.text(aiGatewayMessage(l10n, 'consent_required')),
      findsOneWidget,
    );
    expect(visited, isEmpty);
    expect(rig.posts, 1);
  });
}
