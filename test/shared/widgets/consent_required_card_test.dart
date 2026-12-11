import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lifeos/app/routes/consent_route_path.dart';
import 'package:lifeos/core/services/ai_gateway.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/widgets/consent_required_card.dart';

// LIFE-218 dilim 2: the contextual consent card.

const _text = 'Synthetic text, not user data';

/// Real gateway over a fixture transport that answers every POST with a 403.
class _Rig {
  _Rig(String body) {
    gateway = AiGatewayClient(
      enabled: true,
      endpoint: Uri.https('fixture.invalid', '/ai-gateway'),
      publishableKey: 'public-fixture',
      client: MockClient((request) async {
        requests.add(request);
        if (request.method == 'GET') {
          return http.Response(
            jsonEncode({
              'policyVersion': '30000000-0000-4000-8000-000000000001',
              'provider': 'synthetic',
              'model': 'fixture',
              'consentVersion': 'ai-text-v2',
              'dailyRequests': 2,
              'maxInputBytes': 1000,
            }),
            200,
          );
        }
        return http.Response(body, 403);
      }),
      session: () => const AiGatewaySession(
        '10000000-0000-4000-8000-000000000001',
        '20000000-0000-4000-8000-000000000001',
        'synthetic-access-token',
      ),
      epoch: () => _epoch,
      isWiping: () => false,
      consentAllows: (_, _) => true,
    );
  }
  static final Object _epoch = Object();
  final requests = <http.Request>[];
  late final AiGatewayClient gateway;
  int get posts => requests.where((r) => r.method == 'POST').length;

  Future<AiGatewayException> failingSend() async {
    final grant = await gateway.prepare(
      AiTextTask.ask,
      _text,
      approve: (_) async => true,
    );
    try {
      await gateway.execute(grant, AiTextTask.ask, _text);
    } on AiGatewayException catch (e) {
      return e;
    }
    fail('expected AiGatewayException');
  }
}

/// Home screen with one button that runs [onTap] with its context, plus a
/// stub consent-center route that records the location it was opened with.
Widget _app({
  required Future<void> Function(BuildContext) onTap,
  required List<String> visited,
  Locale locale = const Locale('en'),
}) {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              key: const ValueKey('go'),
              onPressed: () => onTap(context),
              child: const Text('go'),
            ),
          ),
        ),
      ),
      GoRoute(
        path: consentCenterPath,
        builder: (_, state) {
          visited.add(state.uri.toString());
          return const Scaffold(body: Text('consent-center'));
        },
      ),
    ],
  );
  return MaterialApp.router(
    routerConfig: router,
    locale: locale,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
  );
}

String _consentBody(List<String> missing) =>
    jsonEncode({'error': 'consent_required', 'missing': missing});

void main() {
  testWidgets('"Open permissions" goes to the consent center with missing, '
      'and nothing is resent', (tester) async {
    final rig = _Rig(_consentBody(['health', 'finance', 'xyz']));
    final e = (await tester.runAsync(rig.failingSend))!;
    final visited = <String>[];
    await tester.pumpWidget(
      _app(onTap: (c) => showConsentCardIfNeeded(c, e), visited: visited),
    );
    final before = rig.requests.length;

    await tester.tap(find.byKey(const ValueKey('go')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('consent-card-body')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('consent-card-body'))).data,
      contains('health, finance'),
    );
    expect(rig.requests.length, before, reason: 'card open: no network');

    await tester.tap(find.byKey(const ValueKey('consent-card-open')));
    await tester.pumpAndSettle();
    expect(visited, ['$consentCenterPath?missing=health,finance']);
    expect(find.text('consent-center'), findsOneWidget);
    expect(rig.requests.length, before, reason: 'no request after the card');
    expect(rig.posts, 1, reason: 'the rejected POST is not retried');
  });

  testWidgets('"Cancel" closes the card without navigating or sending', (
    tester,
  ) async {
    final rig = _Rig(_consentBody(['health']));
    final e = (await tester.runAsync(rig.failingSend))!;
    final visited = <String>[];
    await tester.pumpWidget(
      _app(onTap: (c) => showConsentCardIfNeeded(c, e), visited: visited),
    );
    final before = rig.requests.length;

    await tester.tap(find.byKey(const ValueKey('go')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('consent-card-dismiss')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('consent-card-body')), findsNothing);
    expect(visited, isEmpty);
    expect(rig.requests.length, before);
    expect(rig.posts, 1);
  });

  testWidgets('entitlement_required and empty missing never open the card', (
    tester,
  ) async {
    for (final body in [
      jsonEncode({
        'error': 'entitlement_required',
        'missing': ['health'],
      }),
      jsonEncode({'error': 'consent_required'}),
      _consentBody(['xyz']),
    ]) {
      final rig = _Rig(body);
      final e = (await tester.runAsync(rig.failingSend))!;
      bool? shown;
      await tester.pumpWidget(
        _app(
          onTap: (c) async => shown = await showConsentCardIfNeeded(c, e),
          visited: [],
        ),
      );
      await tester.tap(find.byKey(const ValueKey('go')));
      await tester.pumpAndSettle();
      expect(shown, isFalse, reason: body);
      expect(find.byKey(const ValueKey('consent-card-body')), findsNothing);
    }
  });

  test('every locale has non-empty card copy', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = lookupAppLocalizations(locale);
      for (final s in [
        l10n.consentCardTitle,
        l10n.consentCardBody('X'),
        l10n.consentCardOpen,
        l10n.consentCardClassNormal,
        l10n.consentCardClassHealth,
        l10n.consentCardClassFinance,
        l10n.consentCardClassRelationships,
      ]) {
        expect(s.trim(), isNotEmpty, reason: '$locale');
      }
      expect(l10n.consentCardBody('X'), contains('X'), reason: '$locale');
    }
  });
}
