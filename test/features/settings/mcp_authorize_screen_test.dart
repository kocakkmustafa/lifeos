// L2-167: the approval screen. Who asks, where the answer goes, areas,
// period, end of use and a sample are shown before the answer; a request the
// server does not know is never answered; allow and deny go back to the
// client once.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/crypto/mcp_envelope.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/mcp_access.dart';
import 'package:lifeos/features/settings/domain/mcp_authorize_request.dart';
import 'package:lifeos/features/settings/domain/mcp_connect_service.dart';
import 'package:lifeos/features/settings/mcp_authorize_screen.dart';
import 'package:lifeos/features/settings/mcp_snapshot_source.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';

const _resource = 'https://fixture.invalid/functions/v1/mcp';

class _Remote implements McpRemote {
  final asked = <String>[];
  final grants = <McpTokenRecord>[];
  @override
  bool get available => true;
  @override
  Future<String?> clientName({
    required String clientId,
    required String redirectUri,
  }) async {
    asked.add(clientId);
    return clientId == 'known-client' ? 'Known' : null;
  }

  @override
  Future<void> authorize({
    required McpAuthorizeRequest request,
    required McpTokenRecord record,
    required String codeSha256,
    required String keySha256,
    required String wrappedKey,
    required McpEnvelope envelope,
  }) async => grants.add(record);
  @override
  Future<void> refresh({
    required String tokenId,
    required Set<McpCategory> categories,
    required McpEnvelope envelope,
  }) async {}
  @override
  Future<void> revoke(String tokenId) async {}
  @override
  Future<List<McpAccessEntry>> accessLog(String tokenId) async => const [];
}

class _Vault implements McpKeyVault {
  @override
  Future<List<int>?> read(String tokenId) async => null;
  @override
  Future<void> write(String tokenId, List<int> key) async {}
  @override
  Future<void> delete(String tokenId) async {}
}

Uri _link({String client = 'known-client', String extra = ''}) => Uri.parse(
  'https://links.yulalab.com/lifeos/auth/mcp/authorize?response_type=code'
  '&client_id=$client&redirect_uri=https%3A%2F%2Fclient.example%2Fcb'
  '&code_challenge=${'A' * 43}&code_challenge_method=S256&state=s1'
  '&resource=${Uri.encodeComponent(_resource)}$extra',
);

/// A summary made by the same rules as the app's: the sleep of a platform
/// never in it.
Future<Map<String, Object?>> _source(Set<McpCategory> scope, int days) async {
  final now = DateTime.now();
  String day(int back) =>
      now.subtract(Duration(days: back)).toIso8601String().substring(0, 10);
  final excluded = await mcpPlatformHealthKinds([
    Cell(
      id: 'c1',
      family: CellFamily.measurement,
      domain: LifeDomain.health,
      kind: 'sleep',
      label: 'Sleep',
      occurredAt: now,
      recordedAt: now,
      provenance: Provenance.userStated,
      data: const {'source': 'healthkit'},
    ),
  ], (_) async => false);
  return buildMcpSnapshot(
    categories: scope,
    byKindDay: {
      'sleep': {day(0): 7},
      'mood': {day(0): 4, day(20): 2},
    },
    domains: const {'sleep': LifeDomain.health, 'mood': LifeDomain.life},
    labels: const {'sleep': 'Sleep', 'mood': 'Mood'},
    insights: const [],
    now: now,
    periodDays: days,
    excludedKinds: excluded,
  );
}

Future<(_Remote, List<Uri>)> _pump(
  WidgetTester tester, {
  required Uri? link,
  bool consent = true,
}) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = const Size(402, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final remote = _Remote();
  final opened = <Uri>[];
  var pending = link;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        mcpResourceProvider.overrideWithValue(_resource),
        mcpPendingRequestProvider.overrideWithValue(() {
          final u = pending;
          pending = null;
          return u;
        }),
        mcpAnswerLauncherProvider.overrideWithValue((uri) async {
          opened.add(uri);
          return true;
        }),
        mcpSnapshotSourceProvider.overrideWithValue(_source),
        mcpConnectServiceProvider.overrideWith(
          (ref) => McpConnectService(
            remote: remote,
            vault: _Vault(),
            consentGranted: () => consent,
            accountId: () => 'owner-a',
          ),
        ),
      ],
      child: const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: McpAuthorizeScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (remote, opened);
}

void main() {
  testWidgets('shows who, where, areas, period, end and a sample; allow '
      'answers the client once with a code', (tester) async {
    final (remote, opened) = await _pump(tester, link: _link());
    expect(
      find.text(
        'Known asks to read a summary of your records. '
        'The answer goes to client.example.',
      ),
      findsOneWidget,
    );
    // Sensitive areas start off; the person's own areas are on.
    final health = tester.widget<LifeChip>(
      find.byKey(const ValueKey('mcp-approve-area-health')),
    );
    expect(health.selected, isFalse);
    expect(
      tester
          .widget<LifeChip>(find.byKey(const ValueKey('mcp-approve-area-life')))
          .selected,
      isTrue,
    );
    expect(find.byKey(const ValueKey('mcp-approve-period-7')), findsOneWidget);
    expect(find.textContaining('15 minutes after Known'), findsOneWidget);
    expect(
      find.text('Data from Apple Health or Health Connect is never shared.'),
      findsOneWidget,
    );
    // The sample: 7 days, the person's mood only.
    expect(find.byKey(const ValueKey('mcp-approve-sample')), findsOneWidget);
    expect(find.textContaining('Mood ·'), findsOneWidget);
    expect(find.textContaining('Sleep'), findsNothing);

    // Choosing health too still leaves the platform's sleep out.
    await tester.tap(find.byKey(const ValueKey('mcp-approve-area-health')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Sleep ·'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('mcp-approve-allow')));
    await tester.pumpAndSettle();
    expect(remote.grants, hasLength(1));
    expect(remote.grants.single.label, 'Known');
    expect(opened, hasLength(1));
    expect(opened.single.host, 'client.example');
    expect(opened.single.queryParameters['state'], 's1');
    expect(
      opened.single.queryParameters['code'],
      matches(RegExp(r'^[A-Za-z0-9_-]{43}$')),
    );
    expect(find.byKey(const ValueKey('mcp-approve-done')), findsOneWidget);
  });

  testWidgets('deny answers access_denied; nothing is granted', (tester) async {
    final (remote, opened) = await _pump(tester, link: _link());
    await tester.tap(find.byKey(const ValueKey('mcp-approve-deny')));
    await tester.pumpAndSettle();
    expect(remote.grants, isEmpty);
    expect(opened.single.queryParameters['error'], 'access_denied');
    expect(opened.single.queryParameters.containsKey('code'), isFalse);
  });

  testWidgets('a client the server does not know is never answered', (
    tester,
  ) async {
    final (remote, opened) = await _pump(
      tester,
      link: _link(client: 'stranger'),
    );
    expect(find.byKey(const ValueKey('mcp-approve-refused')), findsOneWidget);
    expect(find.byKey(const ValueKey('mcp-approve-allow')), findsNothing);
    expect(remote.asked, ['stranger']);
    expect(opened, isEmpty);
  });

  testWidgets('a malformed request is refused before the server is asked', (
    tester,
  ) async {
    final (remote, opened) = await _pump(
      tester,
      link: _link(extra: '&scope=write%3Alife'),
    );
    expect(find.byKey(const ValueKey('mcp-approve-refused')), findsOneWidget);
    expect(remote.asked, isEmpty);
    expect(opened, isEmpty);
  });

  testWidgets('no request at all: refused', (tester) async {
    final (remote, opened) = await _pump(tester, link: null);
    expect(find.byKey(const ValueKey('mcp-approve-refused')), findsOneWidget);
    expect(remote.asked, isEmpty);
    expect(opened, isEmpty);
  });

  testWidgets('without the consent nothing is asked and nothing answered', (
    tester,
  ) async {
    final (remote, opened) = await _pump(tester, link: _link(), consent: false);
    expect(find.byKey(const ValueKey('mcp-approve-consent')), findsOneWidget);
    expect(remote.asked, isEmpty);
    expect(opened, isEmpty);
  });
}
