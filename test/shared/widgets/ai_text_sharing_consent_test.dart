// AI consent v2 (A-2b): the per-request dialog names Anthropic, PBC (USA),
// the US transfer, purpose, possible health data, retention/training terms
// and the privacy policy, and only the explicit consent action sends.
// Synthetic transport only: no network, no provider key.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/core/services/ai_gateway.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/widgets/ai_text_sharing.dart';

AiGatewayClient _gateway(String provider, List<String> methods) {
  final client = MockClient((r) async {
    methods.add(r.method);
    return http.Response(
      jsonEncode({
        'policyVersion': '30000000-0000-4000-8000-000000000001',
        'provider': provider,
        'model': 'claude-haiku-5-5',
        'consentVersion': AiGatewayClient.consentVersion,
        'dailyRequests': 20,
        'maxInputBytes': 1000,
      }),
      200,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
  });
  final epoch = Object();
  return AiGatewayClient(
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

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump();
    await tester.runAsync(() async {});
  }
  await tester.pumpAndSettle();
}

Future<({AppLocalizations l10n, List<AiTextGrant?> results})> _open(
  WidgetTester tester, {
  required String provider,
  required List<String> methods,
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final results = <AiTextGrant?>[];
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        aiGatewayClientProvider.overrideWithValue(_gateway(provider, methods)),
      ],
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Consumer(
          builder: (context, ref, _) => Scaffold(
            body: TextButton(
              onPressed: () async => results.add(
                await requestAiTextSharing(
                  context,
                  ref,
                  AiTextTask.ask,
                  'Synthetic question about sleep',
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
  final l10n = AppLocalizations.of(tester.element(find.text('open')))!;
  await tester.tap(find.text('open'));
  await _settle(tester);
  return (l10n: l10n, results: results);
}

void main() {
  test('consent version is v3 on the client', () {
    expect(AiGatewayClient.consentVersion, 'ai-text-v3');
  });

  testWidgets('dialog discloses Anthropic, USA, health data, terms, policy', (
    tester,
  ) async {
    final methods = <String>[];
    final o = await _open(tester, provider: 'anthropic', methods: methods);
    expect(find.text(o.l10n.aiShareTitle), findsOneWidget);
    final body = o.l10n.aiShareBody(
      'Anthropic, PBC (USA)',
      'claude-haiku-5-5',
      20,
    );
    expect(find.text(body), findsOneWidget);
    expect(body, contains('United States or other countries'));
    expect(
      o.l10n.aiShareConsentLabel,
      contains('in the USA or in other countries'),
    );
    expect(body, contains('health'));
    expect(body, contains("According to Anthropic's commercial terms"));
    expect(find.textContaining('anthropic ('), findsNothing);
    expect(find.text(o.l10n.aiShareConsentLabel), findsOneWidget);
    // L2-177: where the text goes, from the one table, before it is sent.
    expect(
      find.text(
        'Where it goes: the LifeOS server (Supabase); '
        'Anthropic, PBC (USA), the online AI provider.',
      ),
      findsOneWidget,
    );
    expect(find.text(o.l10n.aiSharePrivacyLink), findsOneWidget);
    expect(find.text('Synthetic question about sleep'), findsOneWidget);
    expect(find.text(o.l10n.aiShareSend), findsOneWidget);
    expect(o.l10n.aiShareSend, 'I consent, send');
    expect(methods, ['GET'], reason: 'nothing is posted before consent');

    await tester.tap(find.text(o.l10n.aiShareSend));
    await _settle(tester);
    expect(o.results.single, isNotNull);
    expect(methods, ['GET'], reason: 'prepare() grants; it never posts');
  });

  testWidgets('cancel returns no grant', (tester) async {
    final methods = <String>[];
    final o = await _open(tester, provider: 'anthropic', methods: methods);
    await tester.tap(find.text(o.l10n.brainSettingsCancel));
    await _settle(tester);
    expect(o.results.single, isNull);
    expect(methods, ['GET']);
  });

  testWidgets('Turkish dialog uses the legal provider name and consent', (
    tester,
  ) async {
    final o = await _open(
      tester,
      provider: 'anthropic',
      methods: <String>[],
      locale: const Locale('tr'),
    );
    expect(
      find.textContaining('Anthropic, PBC (ABD) hizmetine'),
      findsOneWidget,
    );
    expect(find.text(o.l10n.aiShareConsentLabel), findsOneWidget);
    expect(o.l10n.aiShareSend, 'Onaylıyorum, gönder');
  });

  testWidgets('unknown provider ids are shown as reported', (tester) async {
    final o = await _open(tester, provider: 'other', methods: <String>[]);
    expect(
      find.text(o.l10n.aiShareBody('other', 'claude-haiku-5-5', 20)),
      findsOneWidget,
    );
  });
}
