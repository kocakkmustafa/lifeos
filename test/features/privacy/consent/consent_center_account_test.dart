// L2-023: izin ekranı ve çökme raporu anahtarı, hesap değişimi ve hızlı
// dokunuşlarda.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/core/privacy/consent_service.dart';
import 'package:lifeos/core/privacy/consent_store.dart';
import 'package:lifeos/core/services/diagnostics_settings_provider.dart';
import 'package:lifeos/domain/consent/consent.dart';
import 'package:lifeos/features/privacy/consent/consent_center.dart';
import 'package:lifeos/features/privacy/consent/consent_copy.dart';

/// Yazımı [gate] açılana dek bekletir.
class _SlowStore extends InMemoryConsentStore {
  Completer<void>? gate;

  @override
  Future<bool> write(ConsentSnapshot snapshot) async {
    await gate?.future;
    return super.write(snapshot);
  }
}

void main() {
  const r1 = ConsentPurpose.aiTransfer;
  final account = StateProvider<String?>((ref) => 'user-a');
  late _SlowStore store;
  late ProviderContainer container;

  setUp(() {
    ConsentService.debugResetQueues();
    store = _SlowStore();
    container = ProviderContainer(
      overrides: [
        consentStoreProvider.overrideWithValue(store),
        consentEffectsProvider.overrideWithValue(const NoConsentEffects()),
        consentAccountIdProvider.overrideWith((ref) => ref.watch(account)),
      ],
    );
  });
  tearDown(() => container.dispose());

  Future<void> pump(WidgetTester tester) async {
    ConsentService.debugResetQueues();
    tester.view.physicalSize = const Size(900, 6000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: ConsentCenter(copy: ConsentCopy.provisionalTr()),
            ),
          ),
        ),
      ),
    );
  }

  Finder key(String k) => find.byKey(ValueKey(k));

  testWidgets("A'nın ekrandaki seçimi B'nin iznine karışmaz", (tester) async {
    await pump(tester);
    await tester.tap(key('consent-R1-finance'));
    await tester.pumpAndSettle();
    container.read(account.notifier).state = 'user-b';
    await tester.pumpAndSettle();
    await tester.tap(key('consent-R1-grant'));
    await tester.pumpAndSettle();
    expect(store.read().entry(r1, accountId: 'user-b')!.aiScope, isEmpty);
    expect(store.read().entry(r1, accountId: 'user-a'), isNull);
  });

  testWidgets("A'nın geç biten kararının notu B'ye gösterilmez", (
    tester,
  ) async {
    await pump(tester);
    store.gate = Completer<void>();
    await tester.tap(key('consent-R1-grant'));
    await tester.pump();
    container.read(account.notifier).state = 'user-b';
    await tester.pump();
    store.gate!.complete();
    await tester.pumpAndSettle();
    expect(store.read().isGranted(r1, accountId: 'user-a'), isTrue);
    expect(store.read().isGranted(r1, accountId: 'user-b'), isFalse);
    expect(key('consent-note-R1'), findsNothing);
  });

  testWidgets('geri çek, hemen ardından kapsam dokunuşu: izin kapalı kalır; '
      'iki kapsam dokunuşu birbirini ezmez', (tester) async {
    await pump(tester);
    await tester.tap(key('consent-R1-grant'));
    await tester.pumpAndSettle();
    // Yeniden çizim beklemeden iki dokunuş.
    await tester.tap(key('consent-R1-finance'));
    await tester.tap(key('consent-R1-relationships'));
    await tester.pumpAndSettle();
    expect(store.read().entry(r1, accountId: 'user-a')!.aiScope, {
      AiDataClass.finance,
      AiDataClass.relationships,
    });
    await tester.tap(key('consent-R1-withdraw'));
    await tester.tap(key('consent-R1-finance'));
    await tester.pumpAndSettle();
    expect(store.read().isGranted(r1, accountId: 'user-a'), isFalse);
  });

  test('çökme raporu anahtarı: hızlı aç-kapat, kapat düşmez', () async {
    store.gate = Completer<void>();
    final toggle = container.read(crashReportingEnabledProvider.notifier);
    final on = toggle.setEnabled(true);
    final off = toggle.setEnabled(false);
    store.gate!.complete();
    await Future.wait([on, off]);
    expect(
      store.read().status(ConsentPurpose.crashReport, accountId: 'user-a'),
      ConsentStatus.withdrawn,
    );
  });
}
