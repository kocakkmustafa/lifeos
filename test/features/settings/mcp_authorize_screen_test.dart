// L2-167: the approval screen. Who asks, where the answer goes, areas,
// period, end of use and a sample are shown before the answer; a request the
// server does not know is never answered; allow and deny go back to the
// client once.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/app/routes/consent_route_path.dart';
import 'package:lifeos/core/crypto/mcp_code_grant.dart';
import 'package:lifeos/core/crypto/mcp_envelope.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/features/brain/domain/mcp_access.dart';
import 'package:lifeos/features/settings/domain/mcp_authorize_request.dart';
import 'package:lifeos/features/settings/domain/mcp_connect_service.dart';
import 'package:lifeos/features/settings/mcp_authorize_screen.dart';
import 'package:lifeos/features/settings/mcp_snapshot_source.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';

const _resource = 'https://fixture.invalid/functions/v1/mcp';

/// What the client's terms say of training.
var _training = McpTraining.choice;

class _Remote implements McpRemote {
  final asked = <String>[];
  final grants = <McpTokenRecord>[];
  final codes = <String>[];
  void Function()? onAuthorize;
  @override
  bool get available => true;
  @override
  Future<McpClientFacts?> clientFacts({
    required String clientId,
    required String redirectUri,
  }) async {
    asked.add(clientId);
    return clientId == 'known-client'
        ? McpClientFacts(
            name: 'Known',
            country: 'US',
            terms: Uri.parse('https://client.example/terms'),
            training: _training,
          )
        : null;
  }

  @override
  Future<void> authorize({
    required McpAuthorizeRequest request,
    required McpTokenRecord record,
    required String codeSha256,
    required String keySha256,
    required String wrappedKey,
    required McpEnvelope envelope,
  }) async {
    grants.add(record);
    codes.add(codeSha256);
    onAuthorize?.call();
  }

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
/// How often a summary was made; a test may make the next one fail.
var _made = 0;
Object? _failNext;

Future<Map<String, Object?>> _source(Set<McpCategory> scope, int days) async {
  _made++;
  final fail = _failNext;
  _failNext = null;
  if (fail != null) throw fail;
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
      'screen_time': {day(0): 4, day(20): 2},
    },
    domains: const {'sleep': LifeDomain.health, 'screen_time': LifeDomain.life},
    labels: const {'sleep': 'Sleep', 'screen_time': 'Screen time'},
    insights: const [],
    now: now,
    periodDays: days,
    excludedKinds: excluded,
  );
}

/// The signed-in account; a test may change it while the screen is open.
class _Account extends Notifier<String?> {
  @override
  String? build() => 'owner-a';

  void signIn(String? id) => state = id;
}

final _account = NotifierProvider<_Account, String?>(_Account.new);

Future<(_Remote, List<Uri>)> _pump(
  WidgetTester tester, {
  required Uri? link,
  bool consent = true,
  bool openedTwice = false,
  double width = 402,
  double height = 1600,
  void Function(int asked)? onConsentAsked,
}) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final remote = _Remote();
  final opened = <Uri>[];
  _made = 0;
  var consentAsked = 0;
  var pending = link;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        mcpResourceProvider.overrideWithValue(_resource),
        mcpPendingRequestProvider.overrideWithValue(() {
          final u = pending;
          if (!openedTwice) pending = null;
          return u;
        }),
        mcpAnswerLauncherProvider.overrideWithValue((uri) async {
          opened.add(uri);
          return true;
        }),
        mcpPreviewProvider.overrideWithValue(
          (scope, days) async =>
              (summary: await _source(scope, days), withheld: 0),
        ),
        consentAccountIdProvider.overrideWith((ref) => ref.watch(_account)),
        mcpConnectServiceProvider.overrideWith(
          (ref) => McpConnectService(
            remote: remote,
            vault: _Vault(),
            consentGranted: () {
              onConsentAsked?.call(++consentAsked);
              return consent;
            },
            isAdult: () => true,
            accountId: () => ref.read(consentAccountIdProvider),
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

/// Its queue begins inside the clock of the test, so that pumping runs it.
void _freshLifecycle() {
  BackupLifecycle.debugResetForTesting();
  addTearDown(BackupLifecycle.debugResetForTesting);
}

/// One whole erase of the data of the device.
Future<void> _erase(WidgetTester tester) async {
  unawaited(BackupLifecycle.wipe(() async {}));
  expect(BackupLifecycle.isWiping, isTrue);
  await tester.pumpAndSettle();
  expect(BackupLifecycle.isWiping, isFalse);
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
    // L2-175: the country, whose terms hold, training, and the way there.
    expect(
      find.text(
        'Known is in this country: United States. '
        'What you allow leaves the app and goes there.',
      ),
      findsOneWidget,
    );
    expect(
      find.text(
        'What Known receives falls under its own terms, not those of LifeOS.',
      ),
      findsOneWidget,
    );
    expect(
      find.text(
        'By its terms, you choose in the settings of Known whether AI models '
        'may be trained on this data.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('mcp-approve-terms')));
    await tester.pumpAndSettle();
    expect(opened, [Uri.parse('https://client.example/terms')]);
    opened.clear();
    // Sensitive areas start off; the person's own areas are on.
    final finance = tester.widget<LifeChip>(
      find.byKey(const ValueKey('mcp-approve-area-finance')),
    );
    expect(finance.selected, isFalse);
    // L2-175: the health area is closed and not offered.
    expect(find.byKey(const ValueKey('mcp-approve-area-health')), findsNothing);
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
    // The sample: 7 days, the person's screen time only.
    expect(find.byKey(const ValueKey('mcp-approve-sample')), findsOneWidget);
    expect(find.textContaining('Screen time ·'), findsOneWidget);
    expect(find.textContaining('Sleep'), findsNothing);
    // Every kind that goes is named, not only the sample rows.
    expect(find.text('What goes, day by day: Screen time.'), findsOneWidget);
    expect(find.byKey(const ValueKey('mcp-approve-patterns')), findsNothing);

    final madeBefore = _made;
    await tester.tap(find.byKey(const ValueKey('mcp-approve-allow')));
    await tester.pumpAndSettle();
    // The shown summary is sealed; none is made again after it was shown.
    expect(_made, madeBefore);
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

  testWidgets('L2-175: a client that asks for health is not offered it', (
    tester,
  ) async {
    final (remote, opened) = await _pump(
      tester,
      link: _link(extra: '&scope=read%3Ahealth%20read%3Alife'),
    );
    expect(find.byKey(const ValueKey('mcp-approve-area-health')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('mcp-approve-allow')));
    await tester.pumpAndSettle();
    expect(remote.grants.single.categories, {McpCategory.life});
    expect(opened, hasLength(1));
  });

  for (final (training, says) in [
    (
      McpTraining.no,
      'By its terms, Known does not train AI models on this data.',
    ),
    (McpTraining.yes, 'By its terms, Known may train AI models on this data.'),
  ]) {
    testWidgets('L2-175: training ${training.name} is said as it is', (
      tester,
    ) async {
      _training = training;
      addTearDown(() => _training = McpTraining.choice);
      await _pump(tester, link: _link());
      expect(find.text(says), findsOneWidget);
    });
  }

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

  testWidgets('another account signed in while the screen is open never '
      'approves the request shown to the first', (tester) async {
    final (remote, opened) = await _pump(tester, link: _link());
    ProviderScope.containerOf(
      tester.element(find.byType(McpAuthorizeScreen)),
    ).read(_account.notifier).signIn('owner-b');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('mcp-approve-allow')));
    await tester.pumpAndSettle();
    expect(remote.grants, isEmpty);
    expect(opened, isEmpty);
    expect(find.byKey(const ValueKey('mcp-approve-refused')), findsOneWidget);
  });

  // The summary on the screen was read before the data of the device was
  // erased: it is not approved any more.
  testWidgets('data erased since the summary was shown: refused', (
    tester,
  ) async {
    _freshLifecycle();
    final (remote, opened) = await _pump(tester, link: _link());
    await _erase(tester);
    await tester.tap(find.byKey(const ValueKey('mcp-approve-allow')));
    await tester.pumpAndSettle();
    expect(remote.grants, isEmpty);
    expect(opened, isEmpty);
    expect(find.byKey(const ValueKey('mcp-approve-refused')), findsOneWidget);
  });

  testWidgets('while an erase runs: refused', (tester) async {
    _freshLifecycle();
    final (remote, opened) = await _pump(tester, link: _link());
    final end = Completer<void>();
    unawaited(BackupLifecycle.wipe(() => end.future));
    await tester.tap(find.byKey(const ValueKey('mcp-approve-allow')));
    await tester.pumpAndSettle();
    expect(remote.grants, isEmpty);
    expect(opened, isEmpty);
    expect(find.byKey(const ValueKey('mcp-approve-refused')), findsOneWidget);
    end.complete();
    await tester.pumpAndSettle();
    expect(BackupLifecycle.isWiping, isFalse);
  });

  testWidgets('a summary read while an erase ran is not approved after it', (
    tester,
  ) async {
    _freshLifecycle();
    final end = Completer<void>();
    unawaited(BackupLifecycle.wipe(() => end.future));
    final (remote, opened) = await _pump(tester, link: _link());
    end.complete();
    await tester.pumpAndSettle();
    expect(BackupLifecycle.isWiping, isFalse);
    await tester.tap(find.byKey(const ValueKey('mcp-approve-allow')));
    await tester.pumpAndSettle();
    expect(remote.grants, isEmpty);
    expect(opened, isEmpty);
    expect(find.byKey(const ValueKey('mcp-approve-refused')), findsOneWidget);
  });

  testWidgets('data erased between the tap and the sealing: refused', (
    tester,
  ) async {
    _freshLifecycle();
    final (remote, opened) = await _pump(
      tester,
      link: _link(),
      // Asked by the approval itself, after the tap was taken.
      onConsentAsked: (asked) {
        if (asked == 2) unawaited(BackupLifecycle.wipe(() async {}));
      },
    );
    await tester.tap(find.byKey(const ValueKey('mcp-approve-allow')));
    await tester.pumpAndSettle();
    expect(remote.grants, isEmpty);
    expect(opened, isEmpty);
    expect(find.byKey(const ValueKey('mcp-approve-refused')), findsOneWidget);
  });

  testWidgets('data erased while the server takes the approval: the client '
      'gets no code', (tester) async {
    _freshLifecycle();
    final (remote, opened) = await _pump(
      tester,
      link: _link(),
      openedTwice: true,
    );
    remote.onAuthorize = () => unawaited(BackupLifecycle.wipe(() async {}));
    await tester.tap(find.byKey(const ValueKey('mcp-approve-allow')));
    await tester.pumpAndSettle();
    expect(remote.grants, hasLength(1));
    expect(opened, isEmpty);
    expect(find.byKey(const ValueKey('mcp-approve-refused')), findsOneWidget);
    // The same link again: a new summary, a new approval, its own code.
    remote.onAuthorize = null;
    final made = _made;
    unawaited(
      Navigator.of(tester.element(find.byType(McpAuthorizeScreen))).push(
        MaterialPageRoute<void>(builder: (_) => const McpAuthorizeScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(_made, greaterThan(made));
    await tester.tap(find.byKey(const ValueKey('mcp-approve-allow')));
    await tester.pumpAndSettle();
    expect(remote.grants, hasLength(2));
    expect(remote.codes.toSet(), hasLength(2));
    expect(
      McpCodeGrant.codeSha256Hex(opened.single.queryParameters['code']!),
      remote.codes.last,
    );
  });

  testWidgets('a summary made again after the erase can be approved', (
    tester,
  ) async {
    _freshLifecycle();
    final (remote, opened) = await _pump(tester, link: _link());
    await _erase(tester);
    // Another period: the summary is read and shown again.
    await tester.tap(find.byKey(const ValueKey('mcp-approve-period-30')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('mcp-approve-allow')));
    await tester.pumpAndSettle();
    expect(remote.grants, hasLength(1));
    expect(remote.grants.single.periodDays, 30);
    expect(opened, hasLength(1));
  });

  testWidgets('a summary that could not be made shows so and cannot be '
      'allowed', (tester) async {
    _failNext = StateError('read failed');
    final (remote, opened) = await _pump(tester, link: _link());
    expect(
      find.byKey(const ValueKey('mcp-approve-sample-failed')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('mcp-approve-sample-empty')),
      findsNothing,
    );
    final allow = tester.widget<FilledButton>(
      find.byKey(const ValueKey('mcp-approve-allow')),
    );
    expect(allow.onPressed, isNull);
    await tester.tap(find.byKey(const ValueKey('mcp-approve-allow')));
    await tester.pumpAndSettle();
    expect(remote.grants, isEmpty);
    expect(opened, isEmpty);
  });

  testWidgets('L2-175: a request for the closed area alone says so and can '
      'only be refused', (tester) async {
    final (remote, opened) = await _pump(
      tester,
      link: _link(extra: '&scope=read%3Ahealth'),
    );
    expect(
      find.text(
        'Known asked for the health area. Health records are not shared with '
        'outside apps.',
      ),
      findsOneWidget,
    );
    for (final gone in ['allow', 'period-7', 'sample-empty']) {
      expect(find.byKey(ValueKey('mcp-approve-$gone')), findsNothing);
    }
    await tester.tap(find.byKey(const ValueKey('mcp-approve-deny')));
    await tester.pumpAndSettle();
    expect(remote.grants, isEmpty);
    expect(opened.single.queryParameters['error'], 'access_denied');
  });

  testWidgets('L2-175: asked for a closed and an open area, the closed one is '
      'named and the other can be given', (tester) async {
    await _pump(
      tester,
      link: _link(extra: '&scope=read%3Ahealth%20read%3Alife'),
    );
    expect(
      find.byKey(const ValueKey('mcp-approve-health-closed')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('mcp-approve-area-life')), findsOneWidget);
    expect(find.byKey(const ValueKey('mcp-approve-allow')), findsOneWidget);
  });

  testWidgets('L2-175: at the largest text the buttons grow with their words', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 3.1;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _pump(tester, link: _link(), width: 320, height: 30000);
    for (final key in ['terms', 'deny', 'allow']) {
      final button = find.byKey(ValueKey('mcp-approve-$key'));
      final words = find.descendant(of: button, matching: find.byType(Text));
      expect(
        tester.getSize(button).height,
        greaterThanOrEqualTo(tester.getSize(words).height),
      );
      expect(tester.getSize(words).height, greaterThan(48));
      final box = tester.getRect(button);
      final text = tester.getRect(words);
      expect(box.top <= text.top && box.bottom >= text.bottom, isTrue);
    }
  });

  testWidgets('L2-177: without the consent the way leads to the consent '
      'center', (tester) async {
    SharedPreferences.setMockInitialValues({});
    var pending = _link() as Uri?;
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const McpAuthorizeScreen()),
        GoRoute(
          path: consentCenterPath,
          builder: (_, _) => const Text('CONSENT CENTER'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          mcpResourceProvider.overrideWithValue(_resource),
          mcpPendingRequestProvider.overrideWithValue(() {
            final u = pending;
            pending = null;
            return u;
          }),
          mcpConnectServiceProvider.overrideWith(
            (ref) => McpConnectService(
              remote: _Remote(),
              vault: _Vault(),
              consentGranted: () => false,
              isAdult: () => true,
              accountId: () => 'owner-a',
            ),
          ),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('mcp-approve-consent-open')));
    await tester.pumpAndSettle();
    expect(find.text('CONSENT CENTER'), findsOneWidget);
  });
}
