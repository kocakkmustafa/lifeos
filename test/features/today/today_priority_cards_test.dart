// LIFE-P0-04 — Bugün öncelik kartları: boş durumda bölüm yok; dolu durumda
// kartlar + gerekçe + dokununca kaynak sheet'i; sağlık izni reddedilse de çalışır.
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/app/di/today_providers.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/today/entities/today_view_model.dart';
import 'package:lifeos/features/health/integrations/health_platform_service.dart';
import 'package:lifeos/features/health/integrations/health_sync_provider.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/features/today/today_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import 'package:lifeos/domain/consent/consent.dart';
import '../../helpers/consent_fixtures.dart';
import '../../support/in_memory_capture_candidate_store.dart';

class _DeniedHealth extends HealthPlatformServiceStub {
  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<Map<HealthDataType, HealthPermissionStatus>> requestPermissions(
    List<HealthDataType> types,
  ) async => {for (final t in types) t: HealthPermissionStatus.denied};

  @override
  Future<int> fetchSteps(DateTime from, DateTime to) =>
      throw StateError('izin reddedildi');
}

CaptureCandidate _confirmed(
  CandidateKind kind,
  int plusDays,
  String raw,
  String ref,
) {
  final n = DateTime.now();
  return CaptureCandidate(
    kind: kind,
    raw: raw,
    date: DateTime(n.year, n.month, n.day + plusDays),
    status: CandidateStatus.confirmed,
    provenance: SourceProvenance(
      source: CaptureSource.parsedAi,
      sourceRef: ref,
      createdAt: n,
      confidence: 1,
      userConfirmed: true,
      confirmedAt: n,
    ),
  );
}

const _vm = TodayViewModel(
  cards: [],
  overallProgress: 0.0,
  dayCompleted: false,
  dateKey: '2026-11-08',
  requiredCount: 0,
  completedCount: 0,
  routineCards: [],
  hasAnyHealth: true,
  hasEducation: false,
  hasFinance: false,
  hasLife: false,
);

final _shotKey = GlobalKey();

Future<void> _pump(
  WidgetTester tester,
  InMemoryCaptureCandidateStore store, {
  HealthPlatformService? health,
}) async {
  tester.view.physicalSize = const Size(402, 874);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authUserProvider.overrideWith((ref) => Stream.value(null)),
        ...consentOverrides(granted: {ConsentPurpose.health}),
        healthPlatformServiceProvider.overrideWithValue(
          health ?? HealthPlatformServiceStub(),
        ),
        captureCandidateStoreProvider.overrideWithValue(store),
        todayViewModelProvider.overrideWith((ref) => _vm),
      ],
      child: MaterialApp(
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: RepaintBoundary(key: _shotKey, child: const TodayScreen()),
      ),
    ),
  );
  for (var i = 0; i < 2; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Kanıt görüntüsü: yalnız YULA_SHOT_DIR verilirse yazılır (repoya png girmez).
Future<void> _shot(WidgetTester tester, String name) async {
  final dir = Platform.environment['YULA_SHOT_DIR'];
  if (dir == null) return;
  await tester.runAsync(() async {
    final boundary =
        _shotKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    await File('$dir/$name.png').writeAsBytes(data!.buffer.asUint8List());
  });
  // Gerçek zaman geçerken başlayan, ekranla ilgisiz yeniden-deneme zamanlayıcıları.
  await tester.pump(const Duration(seconds: 10));
}

void main() {
  setUpAll(() {
    Hive.init(Directory.systemTemp.createTempSync('today_priority_').path);
  });

  testWidgets('boş durum: öncelik bölümü hiç çizilmez, sahte öneri yok', (
    tester,
  ) async {
    await _pump(tester, InMemoryCaptureCandidateStore());
    expect(find.byKey(const ValueKey('today-priority-section')), findsNothing);
    expect(find.text('Önce bunlar'), findsNothing);
    expect(find.byKey(const ValueKey('life-chat-link')), findsOneWidget);
    await _shot(tester, 'bos-durum');
  });

  testWidgets('başka sahibin onaylı adayı görünmez: bölüm çizilmez', (
    tester,
  ) async {
    final store = InMemoryCaptureCandidateStore();
    // Depo yalnız canPersist yazar; başka sahibin onaylısı bu sahibe görünmez.
    await store.write(
      _confirmed(CandidateKind.bill, 1, 'başkasının faturası', 'o1'),
      ownerRef: 'acct:baska',
    );
    await _pump(tester, store);
    expect(find.byKey(const ValueKey('today-priority-section')), findsNothing);
    expect(find.text('başkasının faturası'), findsNothing);
  });

  testWidgets('dolu durum: kartlar sıralı, gerekçeli; dokununca kaynak sheet', (
    tester,
  ) async {
    final store = InMemoryCaptureCandidateStore();
    final owner = currentCaptureOwnerRef();
    for (final c in [
      _confirmed(CandidateKind.warranty, 20, 'Buzdolabı garantisi', 'w1'),
      _confirmed(CandidateKind.bill, -2, 'İnternet faturası', 'b1'),
      _confirmed(CandidateKind.appointment, 1, 'Diş randevusu', 'a1'),
    ]) {
      expect((await store.write(c, ownerRef: owner)).written, isTrue);
    }
    await _pump(tester, store);

    expect(
      find.byKey(const ValueKey('today-priority-section')),
      findsOneWidget,
    );
    expect(find.text('Önce bunlar'), findsOneWidget);
    // Sıra: gecikmiş fatura > yarın randevu > garanti.
    final y = [
      for (final t in [
        'İnternet faturası',
        'Diş randevusu',
        'Buzdolabı garantisi',
      ])
        tester.getTopLeft(find.text(t)).dy,
    ];
    expect(y[0], lessThan(y[1]));
    expect(y[1], lessThan(y[2]));
    // Gerekçeler (l10n, TR).
    expect(find.text('Fatura: 2 gün gecikti'), findsOneWidget);
    expect(find.text('Randevu: yarın'), findsOneWidget);
    expect(find.text('Garanti 20 gün sonra bitiyor'), findsOneWidget);
    await _shot(tester, 'dolu-durum');

    // Dokununca kaynak ayrıntı sheet'i.
    await tester.tap(find.text('İnternet faturası'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const ValueKey('today-priority-sheet')), findsOneWidget);
    expect(find.text('Yazdığın'), findsOneWidget);
    expect(find.text('Tür'), findsOneWidget);
    expect(find.text('Tarih'), findsOneWidget);
    expect(find.text('Kaynak'), findsOneWidget);
    expect(find.text('Onay zamanı'), findsOneWidget);
    expect(find.text('Yazından okundu'), findsOneWidget);
    await _shot(tester, 'kaynak-sheet');
  });

  testWidgets('sağlık izni reddedilse bile kartlar çalışır, ekran çökmez', (
    tester,
  ) async {
    final store = InMemoryCaptureCandidateStore();
    await store.write(
      _confirmed(CandidateKind.bill, 0, 'Elektrik faturası', 'b9'),
      ownerRef: currentCaptureOwnerRef(),
    );
    final denied = _DeniedHealth();
    await _pump(tester, store, health: denied);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(TodayScreen)),
    );
    final ok = await tester.runAsync(
      () => container.read(healthSyncProvider.notifier).connect(),
    );
    expect(ok, isFalse); // izin yok
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(tester.takeException(), isNull);
    expect(find.text('Elektrik faturası'), findsOneWidget);
    expect(find.text('Fatura: bugün'), findsOneWidget);
  });

  testWidgets('kart semantik dokunma eylemi sunar ve kaynak sheet\'ini açar', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final store = InMemoryCaptureCandidateStore();
    await store.write(
      _confirmed(CandidateKind.bill, 1, 'Su faturası', 's1'),
      ownerRef: currentCaptureOwnerRef(),
    );
    await _pump(tester, store);
    final card = find.bySemanticsLabel(RegExp('Su faturası'));
    expect(card, findsOneWidget);
    // Çocuk InkWell'in eylemi excludeSemantics ile silinir; eylem kartın
    // kendi Semantics'inde olmalı (TalkBack/VoiceOver).
    tester.semantics.tap(find.semantics.byLabel(RegExp('Su faturası')));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const ValueKey('today-priority-sheet')), findsOneWidget);
    handle.dispose();
  });

  testWidgets(
    'hesap değişirken yükleme sürerken önceki sahibin kartı görünmez',
    (tester) async {
      ScopeService.setCurrentUserId('prio-a');
      addTearDown(() => ScopeService.setCurrentUserId(null));
      final store = _GatedStore();
      await store.write(
        _confirmed(CandidateKind.bill, 0, 'A faturası', 'ga'),
        ownerRef: currentCaptureOwnerRef(),
      );
      await _pump(tester, store);
      expect(find.text('A faturası'), findsOneWidget);

      // B'nin sorgusu tamamlanmadan: A'nın ham metni B'nin altında görünmemeli.
      store.gate = Completer<void>();
      ScopeService.setCurrentUserId('prio-b');
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text('A faturası'), findsNothing);
      expect(
        find.byKey(const ValueKey('today-priority-section')),
        findsNothing,
      );

      store.gate!.complete();
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text('A faturası'), findsNothing); // B'nin onaylı adayı yok
    },
  );
}

/// confirmedFor'u dışarıdan tutulabilen aday deposu (yükleme ara durumu için).
class _GatedStore extends InMemoryCaptureCandidateStore {
  Completer<void>? gate;

  @override
  Future<List<CaptureCandidate>> confirmedFor(String ownerRef) async {
    final g = gate;
    if (g != null) await g.future;
    return super.confirmedFor(ownerRef);
  }
}
