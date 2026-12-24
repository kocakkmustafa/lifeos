import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/domain/consent/consent.dart';
import 'package:lifeos/features/health/integrations/health_platform_service.dart';
import 'package:lifeos/features/health/integrations/health_sync_provider.dart';
import 'package:lifeos/features/health/widgets/health_connect_card.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import '../../helpers/consent_fixtures.dart';

class _NativeReadFixture extends HealthPlatformServiceStub {
  _NativeReadFixture({required this.apple});

  final bool apple;
  int steps = 0;
  int fetchCount = 0;
  Completer<int>? stepGate;
  final requests = <List<HealthDataType>>[];

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<Map<HealthDataType, HealthPermissionStatus>> requestPermissions(
    List<HealthDataType> types,
  ) async {
    requests.add(List.of(types));
    return checkPermissions(types);
  }

  @override
  Future<Map<HealthDataType, HealthPermissionStatus>> checkPermissions(
    List<HealthDataType> types,
  ) async {
    return {
      for (final type in types)
        type: apple
            ? HealthPermissionStatus.notDetermined
            : type == HealthDataType.steps
            ? HealthPermissionStatus.authorized
            : HealthPermissionStatus.denied,
    };
  }

  @override
  Future<int> fetchSteps(DateTime from, DateTime to) async {
    fetchCount++;
    return stepGate == null ? steps : await stepGate!.future;
  }
}

void main() {
  late Directory directory;
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('lifeos_apple_status_');
    final cipher = HiveAesCipher(List.generate(32, (index) => index));
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
    await HiveService.initForTesting(directory.path, cipher: cipher);
    ScopeService.setCurrentUserId(null);
  });
  tearDown(() async {
    await Hive.close();
    EncryptedBoxOpener.debugCipherProvider = null;
    ScopeService.setCurrentUserId(null);
    await directory.delete(recursive: true);
  });

  for (final platform in [
    TargetPlatform.iOS,
    TargetPlatform.macOS,
    TargetPlatform.android,
  ]) {
    for (final language in ['en', 'tr']) {
      for (final brightness in Brightness.values) {
        for (final scale in [1.0, 2.0]) {
          for (final compact in [false, true]) {
            testWidgets(
              '$platform $language $brightness scale=$scale compact=$compact '
              'does not infer Apple read grants from a completed request',
              (tester) async {
                debugDefaultTargetPlatformOverride = platform;
                tester.view.physicalSize = const Size(320, 1200);
                tester.view.devicePixelRatio = 1;
                addTearDown(tester.view.reset);
                final apple = platform != TargetPlatform.android;
                final native = _NativeReadFixture(apple: apple);
                ProviderContainer freshContainer() => ProviderContainer(
                  overrides: [
                    healthPlatformServiceProvider.overrideWithValue(native),
                    ...consentOverrides(granted: {ConsentPurpose.health}),
                  ],
                );
                var container = freshContainer();
                final semantics = tester.ensureSemantics();
                final status = language == 'en'
                    ? 'Access request completed'
                    : 'Erişim isteği tamamlandı';
                final body = language == 'en'
                    ? 'Manage read access in Apple Health. LifeOS cannot check '
                          'which data types you allowed.'
                    : 'Okuma erişimini Apple Sağlık\'tan yönet. LifeOS, hangi veri '
                          'türlerine izin verdiğini doğrulayamaz.';
                final connected = language == 'en' ? '✓ Connected' : '✓ Bağlı';
                final sync = language == 'en' ? 'Sync now' : 'Şimdi senkronla';
                Future<void> showCard() async {
                  await tester.pumpWidget(
                    UncontrolledProviderScope(
                      container: container,
                      child: MaterialApp(
                        theme: buildAppTheme(brightness: brightness),
                        locale: Locale(language),
                        localizationsDelegates:
                            AppLocalizations.localizationsDelegates,
                        supportedLocales: AppLocalizations.supportedLocales,
                        builder: (context, child) => MediaQuery(
                          data: MediaQuery.of(
                            context,
                          ).copyWith(textScaler: TextScaler.linear(scale)),
                          child: child!,
                        ),
                        home: Scaffold(
                          body: SingleChildScrollView(
                            padding: const EdgeInsets.all(20),
                            child: HealthConnectCard(compact: compact),
                          ),
                        ),
                      ),
                    ),
                  );
                  await tester.pumpAndSettle();
                }

                void expectHonestStatus() {
                  expect(
                    find.text(connected),
                    apple ? findsNothing : findsOneWidget,
                  );
                  expect(
                    find.text(status),
                    apple ? findsOneWidget : findsNothing,
                  );
                  expect(
                    find.text(body),
                    apple ? findsOneWidget : findsNothing,
                  );
                  expect(tester.takeException(), isNull);
                  if (apple) {
                    final card = tester.getRect(find.byType(HealthConnectCard));
                    for (final label in [status, body]) {
                      final finder = find.text(label);
                      final text = tester.widget<Text>(finder);
                      expect(text.maxLines, isNull);
                      expect(text.textScaler, isNull);
                      final paragraph = tester.renderObject<RenderParagraph>(
                        finder,
                      );
                      expect(paragraph.didExceedMaxLines, isFalse);
                      expect(
                        paragraph.textScaler.scale(text.style!.fontSize!),
                        text.style!.fontSize! * scale,
                      );
                      final rect = tester.getRect(finder);
                      expect(rect.left, greaterThanOrEqualTo(card.left));
                      expect(rect.right, lessThanOrEqualTo(card.right));
                      expect(rect.bottom, lessThanOrEqualTo(card.bottom));
                    }
                  }
                }

                try {
                  await showCard();
                  expect(find.text(status), findsNothing);
                  expect(find.text(connected), findsNothing);
                  expect(
                    find.widgetWithText(
                      FilledButton,
                      language == 'en' ? 'Connect' : 'Bağlan',
                    ),
                    findsOneWidget,
                  );
                  final result = await tester.runAsync(
                    () => container.read(healthSyncProvider.notifier).connect(),
                  );
                  expect(result, isTrue);
                  await tester.pumpAndSettle();
                  expect(native.requests.single, [
                    HealthDataType.steps,
                    HealthDataType.sleepAnalysis,
                    HealthDataType.workout,
                  ]);
                  expect(
                    native.requests.single,
                    isNot(contains(HealthDataType.heartRateVariability)),
                  );
                  expect(
                    container.read(healthSyncProvider).dailyData?.steps,
                    0,
                  );
                  expect(
                    HiveService.readSecureSetting('health_connected'),
                    isTrue,
                  );
                  expectHonestStatus();

                  native.steps = 1234;
                  final pendingSteps = Completer<int>();
                  native.stepGate = pendingSteps;
                  final beforeFetch = native.fetchCount;
                  final button = find.widgetWithText(FilledButton, sync);
                  await tester.ensureVisible(button);
                  await tester.pumpAndSettle();
                  expect(button.hitTestable(), findsOneWidget);
                  await tester.tap(button);
                  await tester.pump(const Duration(milliseconds: 100));
                  expect(
                    container.read(healthSyncProvider).syncInProgress,
                    isTrue,
                  );
                  expect(
                    tester
                        .widget<FilledButton>(find.byType(FilledButton))
                        .onPressed,
                    isNull,
                  );
                  expect(
                    find.byType(CircularProgressIndicator),
                    findsOneWidget,
                  );
                  expectHonestStatus();
                  pendingSteps.complete(1234);
                  native.stepGate = null;
                  await tester.pumpAndSettle();
                  expect(native.fetchCount, beforeFetch + 1);
                  expect(
                    container.read(healthSyncProvider).dailyData?.steps,
                    1234,
                  );
                  expectHonestStatus();
                  expect(find.textContaining('1234'), findsOneWidget);

                  await tester.pumpWidget(const SizedBox.shrink());
                  container.dispose();
                  container = freshContainer();
                  await showCard();
                  expect(container.read(healthSyncProvider).connected, isTrue);
                  expect(
                    container.read(healthSyncProvider).dailyData?.steps,
                    1234,
                  );
                  expect(native.requests, hasLength(1));
                  expectHonestStatus();
                  expect(find.textContaining('1234'), findsOneWidget);
                } finally {
                  await tester.pumpWidget(const SizedBox.shrink());
                  semantics.dispose();
                  container.dispose();
                  debugDefaultTargetPlatformOverride = null;
                }
              },
            );
          }
        }
      }
    }
  }
}
