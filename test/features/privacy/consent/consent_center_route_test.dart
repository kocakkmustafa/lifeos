import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/routes/consent_route_path.dart';
import 'package:lifeos/app/routes/settings_routes.dart';
import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/core/privacy/consent_service.dart';
import 'package:lifeos/core/privacy/consent_store.dart';
import 'package:lifeos/core/services/diagnostics_settings_provider.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/domain/consent/ai_task_consent.dart';
import 'package:lifeos/domain/consent/consent.dart';
import 'package:lifeos/features/privacy/consent/consent_center_screen.dart';
import 'package:lifeos/features/privacy/consent/consent_copy.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/l10n/app_localizations_tr.dart';
import 'package:lifeos/shared/design/app_theme.dart';

import '../../../helpers/consent_fixtures.dart';

class _Remote implements ConsentRemote {
  final calls = <String>[];
  @override
  Future<void> put({
    required String consentVersion,
    required List<String> scope,
    required String account,
  }) async => calls.add('PUT ${scope.join(',')}');
  @override
  Future<void> delete({required String account}) async => calls.add('DELETE');
}

Future<_Remote> _pumpApp(
  WidgetTester tester,
  String initial, {
  InMemoryConsentStore? store,
}) async {
  ConsentService.debugResetQueues();
  tester.view.physicalSize = const Size(900, 6000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final remote = _Remote();
  final router = GoRouter(
    initialLocation: initial,
    routes: [
      GoRoute(path: '/', builder: (_, _) => const SizedBox()),
      ...settingsRoutes,
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        consentStoreProvider.overrideWithValue(store ?? InMemoryConsentStore()),
        consentAccountIdProvider.overrideWithValue('user-a'),
        consentRemoteProvider.overrideWithValue(remote),
        consentEffectsProvider.overrideWithValue(const NoConsentEffects()),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildAppTheme(brightness: Brightness.light),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return remote;
}

bool _emphasized(WidgetTester tester, String code) {
  final card = tester.widget<Card>(find.byKey(ValueKey('consent-card-$code')));
  return card.shape != null;
}

bool _checked(WidgetTester tester, String key) =>
    tester.widget<CheckboxListTile>(find.byKey(ValueKey(key))).value!;

void main() {
  group('rota ve gezinme', () {
    testWidgets('Gizlilik > İzinler > merkez; "Şimdi değil" ağ isteği yapmaz', (
      tester,
    ) async {
      final remote = await _pumpApp(tester, '/settings/privacy');
      final tr = AppLocalizationsTr();
      expect(find.text(tr.privacyConsentCardTitle), findsOneWidget);

      final open = find.byKey(const ValueKey('privacy-consent-open'));
      await tester.ensureVisible(open);
      await tester.tap(open);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('consent-card-R1')), findsOneWidget);

      await tester.ensureVisible(
        find.byKey(const ValueKey('consent-R1-notnow')),
      );
      await tester.tap(find.byKey(const ValueKey('consent-R1-notnow')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('consent-card-R1')), findsNothing);
      expect(
        find.byKey(const ValueKey('privacy-consent-open')),
        findsOneWidget,
      );
      expect(remote.calls, isEmpty, reason: 'açma + Şimdi değil: ağ isteği 0');
    });

    test('yol sabiti', () {
      expect(consentCenterPath, '/settings/privacy/consent');
    });
  });

  group('?missing süzgeci', () {
    test('yalnız bilinen sınıf adları', () {
      expect(parseMissingClasses('health,finance'), {
        AiDataClass.health,
        AiDataClass.finance,
      });
      expect(parseMissingClasses('xyz'), isEmpty);
      expect(parseMissingClasses('xyz,relationships'), {
        AiDataClass.relationships,
      });
      expect(parseMissingClasses(null), isEmpty);
      expect(parseMissingClasses(''), isEmpty);
    });

    testWidgets(
      '?missing=health: R1 ve sağlık kartı vurgulu, finans seçili değil',
      (tester) async {
        await _pumpApp(tester, '$consentCenterPath?missing=health');
        expect(_emphasized(tester, 'R1'), isTrue);
        expect(_emphasized(tester, 'R6'), isTrue);
        expect(_emphasized(tester, 'R2'), isFalse);
        expect(_emphasized(tester, 'R3'), isFalse);
        expect(_checked(tester, 'consent-R1-finance'), isFalse);
      },
    );

    testWidgets(
      '?missing=finance: R1 finans ön seçili, rozet + semantik, kayıt yok',
      (tester) async {
        final store = InMemoryConsentStore();
        final remote = await _pumpApp(
          tester,
          '$consentCenterPath?missing=finance',
          store: store,
        );
        expect(_checked(tester, 'consent-R1-finance'), isTrue);
        expect(_checked(tester, 'consent-R1-relationships'), isFalse);
        expect(_emphasized(tester, 'R1'), isTrue);
        final badge = AppLocalizationsTr().consentRequiredBadge;
        expect(find.text(badge), findsOneWidget);
        expect(find.bySemanticsLabel(badge), findsOneWidget);
        expect(
          find.byKey(const ValueKey('consent-required-R1')),
          findsOneWidget,
        );
        expect(find.byKey(const ValueKey('consent-required-R3')), findsNothing);
        // Ön seçim kaydetmez, ağa çıkmaz.
        expect(store.read().entry(ConsentPurpose.aiTransfer), isNull);
        expect(remote.calls, isEmpty);
      },
    );

    testWidgets('?missing yokken rozet yok, kayıt ve ağ isteği yok', (
      tester,
    ) async {
      final store = InMemoryConsentStore();
      final remote = await _pumpApp(tester, consentCenterPath, store: store);
      expect(
        find.text(AppLocalizationsTr().consentRequiredBadge),
        findsNothing,
      );
      expect(store.read().entry(ConsentPurpose.aiTransfer), isNull);
      expect(remote.calls, isEmpty);
    });

    testWidgets(
      'yığınsız açılışta "Şimdi değil" Gizlilik ekranına gider, ağ 0',
      (tester) async {
        final remote = await _pumpApp(tester, consentCenterPath);
        expect(find.byKey(const ValueKey('consent-card-R1')), findsOneWidget);
        await tester.ensureVisible(
          find.byKey(const ValueKey('consent-R1-notnow')),
        );
        await tester.tap(find.byKey(const ValueKey('consent-R1-notnow')));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('consent-card-R1')), findsNothing);
        expect(
          find.byKey(const ValueKey('privacy-consent-open')),
          findsOneWidget,
        );
        expect(remote.calls, isEmpty);
      },
    );

    testWidgets('?missing=xyz yok sayılır', (tester) async {
      await _pumpApp(tester, '$consentCenterPath?missing=xyz');
      expect(_emphasized(tester, 'R1'), isFalse);
      expect(_emphasized(tester, 'R2'), isFalse);
      expect(_emphasized(tester, 'R6'), isFalse);
      expect(_checked(tester, 'consent-R1-finance'), isFalse);
      expect(_checked(tester, 'consent-R1-relationships'), isFalse);
    });
  });

  group('14 dil', () {
    test('her ConsentCopy alanı her dilde dolu', () {
      for (final locale in AppLocalizations.supportedLocales) {
        final c = ConsentCopy.fromL10n(lookupAppLocalizations(locale));
        final all = <String>[
          c.title,
          c.statusNotAsked,
          c.statusGranted,
          c.statusWithdrawn,
          c.statusNeedsReconsent,
          c.statusOtherAccount,
          c.scopeFinance,
          c.scopeRelationships,
          c.aiTasksTitle,
          c.taskOpen,
          c.taskClosed,
          c.extractionNeedsBoth,
          c.outcomeSignedOut,
          c.outcomeStorageFailed,
          c.outcomeServerPending,
          c.outcomeWithdrawnUnsaved,
          ...c.taskNames.values,
          ...c.requirementLabels.values,
          for (final p in c.purposes.values) ...[
            p.title,
            p.body,
            p.grant,
            p.withdraw,
            p.reconsent,
            p.notNow,
          ],
        ];
        expect(c.purposes.length, ConsentPurpose.values.length);
        expect(c.taskNames.length, 3);
        expect(c.requirementLabels.length, ConsentRequirement.values.length);
        for (final s in all) {
          expect(s.trim(), isNotEmpty, reason: '$locale');
        }
      }
    });

    test('Türkçe metin provisionalTr ile aynı (R1 gövdesi hariç)', () {
      final a = ConsentCopy.fromL10n(AppLocalizationsTr());
      final b = ConsentCopy.provisionalTr();
      for (final p in ConsentPurpose.values) {
        final x = a.purposes[p]!, y = b.purposes[p]!;
        if (p != ConsentPurpose.aiTransfer) expect(x.body, y.body);
        expect(x.title, y.title);
        expect(x.grant, y.grant);
        expect(x.withdraw, y.withdraw);
        expect(x.reconsent, y.reconsent);
        expect(x.notNow, y.notNow);
      }
      expect(a.title, b.title);
      expect(a.extractionNeedsBoth, b.extractionNeedsBoth);
      expect(a.outcomeServerPending, b.outcomeServerPending);
      expect(a.taskNames, b.taskNames);
      expect(a.requirementLabels, b.requirementLabels);
    });

    test('es/pt/zh takma adları es-419/pt-BR/zh-Hans ile aynı', () {
      for (final pair in const [
        [Locale('es'), Locale('es', '419')],
        [Locale('pt'), Locale('pt', 'BR')],
        [
          Locale('zh'),
          Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
        ],
      ]) {
        final a = ConsentCopy.fromL10n(lookupAppLocalizations(pair[0]));
        final b = ConsentCopy.fromL10n(lookupAppLocalizations(pair[1]));
        expect(
          a.purposes[ConsentPurpose.aiTransfer]!.body,
          b.purposes[ConsentPurpose.aiTransfer]!.body,
        );
        expect(a.outcomeServerPending, b.outcomeServerPending);
      }
    });
  });

  group('§5(a) çökme anahtarı ile merkez aynı kayıttan', () {
    late Directory tempDir;
    setUp(() async {
      useConsentOwner();
      tempDir = await Directory.systemTemp.createTemp('lifeos_consent_route_');
      await HiveService.initForTesting(tempDir.path);
    });
    tearDown(() async {
      await Hive.deleteFromDisk();
      await tempDir.delete(recursive: true);
    });

    test(
      'merkezden verme/geri çekme anahtarı da aynı yönde değiştirir',
      () async {
        ConsentService.debugResetQueues();
        final c = ProviderContainer(
          overrides: [
            consentAccountIdProvider.overrideWithValue('fixture-user'),
          ],
        );
        addTearDown(c.dispose);
        bool centerOn() =>
            c
                .read(consentSnapshotProvider)
                .status(
                  ConsentPurpose.crashReport,
                  accountId: 'fixture-user',
                ) ==
            ConsentStatus.granted;

        expect(c.read(crashReportingEnabledProvider), centerOn());
        expect(centerOn(), isFalse);

        await c
            .read(consentServiceProvider)
            .grant(ConsentPurpose.crashReport, source: 'consent.center');
        expect(centerOn(), isTrue);
        expect(c.read(crashReportingEnabledProvider), isTrue);

        await c
            .read(consentServiceProvider)
            .withdraw(ConsentPurpose.crashReport, source: 'consent.center');
        expect(centerOn(), isFalse);
        expect(c.read(crashReportingEnabledProvider), isFalse);

        // Ters yön: anahtardan verme merkezde de açık görünür.
        await c.read(crashReportingEnabledProvider.notifier).setEnabled(true);
        expect(centerOn(), isTrue);
      },
    );
  });
}
