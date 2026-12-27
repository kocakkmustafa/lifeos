// L2-167: the approval screen names every kind that leaves the phone in the
// person's language, through the app's own summary source (nothing injected
// but the records): the app's word for a kind it writes, never the name it
// once stored in Turkish; a name the person wrote and a raw id without a word
// are not shown, do not go, and a plain sentence says so.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/crypto/mcp_envelope.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/domain/models/cross_module/routine.dart';
import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/domain/brain_repository.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/mcp_access.dart';
import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart';
import 'package:lifeos/features/settings/domain/mcp_authorize_request.dart';
import 'package:lifeos/features/settings/domain/mcp_connect_service.dart';
import 'package:lifeos/features/settings/mcp_authorize_screen.dart';
import 'package:lifeos/features/settings/mcp_snapshot_source.dart';
import 'package:lifeos/l10n/app_localizations.dart';

const _resource = 'https://fixture.invalid/functions/v1/mcp';

Cell _routineCell(String kind, String routineId, String label) => Cell(
  id: 'rt:$routineId:${_day(0)}',
  family: CellFamily.measurement,
  domain: LifeDomain.life,
  kind: kind,
  label: label,
  occurredAt: DateTime.now(),
  recordedAt: DateTime.now(),
  provenance: Provenance.userStated,
  data: {'value': 1.0, 'routineId': routineId, 'source': 'routine'},
);

class _Repo implements BrainRepository {
  @override
  Future<List<Cell>> queryCells({
    LifeDomain? domain,
    CellFamily? family,
    String? kind,
    DateTime? since,
    DateTime? until,
  }) async => [
    // The cell keeps an old name; the routine's own name now is 'Koşu'.
    _routineCell('routine_kosu', 'r-own', 'Eski ad'),
    _routineCell('routine_sabah', 'r-template', 'Sabah Rutini'),
    _routineCell('routine_ilk', 'r-setup', 'İlk rutin'),
  ];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Routine _routine(String id, String name, String meta) => Routine(
  id: id,
  moduleType: 'life',
  name: name,
  frequency: 'daily',
  frequencyType: 'daily',
  specificDays: '[]',
  critical: false,
  streakType: 'flexible',
  metadataJson: meta,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

class _Routines implements RoutineRepository {
  static final _all = {
    'r-own': _routine('r-own', 'Koşu', '{}'),
    'r-template': _routine(
      'r-template',
      'Sabah Rutini',
      '{"templateSource":{"templateId":"t1"}}',
    ),
    'r-setup': _routine(
      'r-setup',
      'İlk rutin',
      '{"intent":"health","source":"onboarding_v2"}',
    ),
  };

  @override
  Future<Routine?> byId(String id) async => _all[id];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Remote implements McpRemote {
  final grants = <McpTokenRecord>[];
  @override
  bool get available => true;
  @override
  Future<McpClientFacts?> clientFacts({
    required String clientId,
    required String redirectUri,
  }) async => McpClientFacts(
    name: 'Known',
    country: 'US',
    terms: Uri.parse('https://client.example/terms'),
    training: McpTraining.choice,
  );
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

String _day(int back) => DateTime.now()
    .subtract(Duration(days: back))
    .toIso8601String()
    .substring(0, 10);

/// The records as the brain view gives them: names stored in Turkish by the
/// app, routines (one the person named, one from a template, one from the
/// first-run setup) and a kind the app has no word for. The view's own
/// labels and routine kinds are not trusted for a person's name.
BrainInsightsView _view() => BrainInsightsView(
  insights: const [],
  labels: const {
    'screen_time': 'Ekran süresi',
    'reading': 'Okuma',
    'routine_kosu': 'Eski ad',
    'routine_sabah': 'Sabah Rutini',
    'routine_ilk': 'İlk rutin',
    'model_x': 'Ölçüm',
  },
  domains: const {
    'screen_time': LifeDomain.life,
    'reading': LifeDomain.education,
    'routine_kosu': LifeDomain.life,
    'routine_sabah': LifeDomain.life,
    'routine_ilk': LifeDomain.life,
    'model_x': LifeDomain.life,
  },
  series: const {},
  byKindDay: {
    'screen_time': {_day(0): 4},
    'reading': {_day(1): 3},
    'routine_kosu': {_day(2): 1},
    'routine_sabah': {_day(2): 1},
    'routine_ilk': {_day(3): 1},
    'model_x': {_day(0): 9},
  },
  routineKinds: const {
    'routine_kosu',
    'routine_sabah',
    'routine_ilk',
    'model_x',
  },
);

List<Override> _records(Locale locale) => [
  brainRepositoryProvider.overrideWithValue(_Repo()),
  routineRepositoryProvider.overrideWithValue(_Routines()),
  brainCrossMetricInsightsProvider.overrideWith((ref) async => _view()),
  mcpLocalizationsProvider.overrideWithValue(lookupAppLocalizations(locale)),
];

Uri _link() => Uri.parse(
  'https://links.yulalab.com/lifeos/auth/mcp/authorize?response_type=code'
  '&client_id=known-client&redirect_uri=https%3A%2F%2Fclient.example%2Fcb'
  '&code_challenge=${'A' * 43}&code_challenge_method=S256&state=s1'
  '&resource=${Uri.encodeComponent(_resource)}',
);

void main() {
  test(
    'the summary carries the words of the language, never a raw id',
    () async {
      final c = ProviderContainer(overrides: _records(const Locale('de')));
      addTearDown(c.dispose);
      final summary = await c.read(mcpSnapshotSourceProvider)({
        McpCategory.life,
        McpCategory.education,
      }, 7);
      final metrics = (summary['metrics']! as Map).cast<String, Map>();
      expect(
        metrics.keys,
        // L2-175: the routine the person named stays here: its name is
        // their own free text.
        unorderedEquals(['screen_time', 'reading']),
      );
      final de = lookupAppLocalizations(const Locale('de'));
      expect(metrics['screen_time']!['label'], de.brainMetricScreenTime);
      expect(metrics['reading']!['label'], de.brainMetricReading);
      expect(jsonEncode(summary), isNot(contains('Koşu')));
      expect(jsonEncode(summary), isNot(contains('routine_kosu')));
      final preview = c.read(mcpPreviewProvider);
      expect((await preview({McpCategory.life}, 7)).withheld, 4);
      // Nothing withheld when every kind has a word.
      expect((await preview({McpCategory.health}, 7)).withheld, 0);
    },
  );

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('the approval screen names what goes in $locale', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(402, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final remote = _Remote();
      var pending = _link() as Uri?;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ..._records(locale),
            mcpResourceProvider.overrideWithValue(_resource),
            mcpPendingRequestProvider.overrideWithValue(() {
              final u = pending;
              pending = null;
              return u;
            }),
            mcpAnswerLauncherProvider.overrideWithValue((uri) async => true),
            consentAccountIdProvider.overrideWith((ref) => 'owner-a'),
            mcpConnectServiceProvider.overrideWith(
              (ref) => McpConnectService(
                remote: remote,
                vault: _Vault(),
                consentGranted: () => true,
                isAdult: () => true,
                accountId: () => 'owner-a',
              ),
            ),
          ],
          child: MaterialApp(
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const McpAuthorizeScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final l10n = lookupAppLocalizations(locale);
      final kinds = tester
          .widget<Text>(find.byKey(const ValueKey('mcp-approve-kinds')))
          .data!;
      final words = [l10n.brainMetricReading, l10n.brainMetricScreenTime]
        ..sort();
      expect(kinds, l10n.mcpApproveKinds(words.join(', ')));
      final shown = [
        for (final t in tester.widgetList<Text>(find.byType(Text)))
          t.data ?? '',
      ].join('\n');
      expect(shown, isNot(contains('model_x')));
      for (final stored in [
        'Ölçüm',
        'Sabah Rutini',
        'İlk rutin',
        'Eski ad',
        // As a row of the sample; the word itself begins another one.
        'Koşu ·',
      ]) {
        expect(shown, isNot(contains(stored)));
      }
      if (locale.languageCode != 'tr') {
        expect(shown, isNot(contains('Ekran süresi')));
        expect(shown, isNot(contains('Okuma')));
      }
      expect(find.byKey(const ValueKey('mcp-approve-unnamed')), findsOneWidget);
      expect(find.text(l10n.mcpApproveUnnamed), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('mcp-approve-allow')));
      await tester.pumpAndSettle();
      expect(remote.grants, hasLength(1));
    });
  }
}
