// LIFE-036 · yaş kapısı ekranı: pasif düğme, 216 ay sınırı (sabit saat),
// kilit görünümü + dışa aktar, yalnız sonucun saklanması.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/onboarding/age_gate_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

// Sabit saat: 2026-12 (şimdiYıl*12+şimdiAy = 24324).
final _now = DateTime(2026, 12, 14);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory dir;

  // Hive gerçek G/Ç yapar: sahte zamanlayıcı altında takılmasın diye
  // runAsync içinde açılır ve kapanır.
  Future<void> real(WidgetTester t, Future<void> Function() f) async {
    await t.runAsync(f);
  }

  // Ekranın Hive yazımı sahte zamanlayıcı bölgesinde başlar; gerçek G/Ç'nin
  // bitmesi ile sahte mikro görevlerin akması dönüşümlü ilerletilir.
  Future<void> flushWrite(WidgetTester t) async {
    await real(t, () async {
      await t.tap(find.byKey(const Key('ageGateContinue')));
      for (var i = 0; i < 8; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        await t.pump(const Duration(milliseconds: 100));
      }
    });
  }

  Future<GoRouter> pumpGate(WidgetTester t, {String? preset}) async {
    await real(t, () async {
      dir = Directory.systemTemp.createTempSync('age_gate_screen_');
      await HiveService.initForTesting(dir.path);
      if (preset != null) await HiveService.writeAgeDeclaration(preset);
    });
    addTearDown(() async {
      await t.runAsync(() async {
        await Hive.close();
        if (dir.existsSync()) dir.deleteSync(recursive: true);
      });
    });
    // Açılır menü tembel kurulur; uzun bir yüzeyle 2000-2026 yılları görünür.
    t.view.physicalSize = const Size(800, 2000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final r = GoRouter(
      initialLocation: '/age-gate',
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Text('ROOT')),
        GoRoute(
          path: '/age-gate',
          builder: (_, _) => AgeGateScreen(now: () => _now),
        ),
        GoRoute(
          path: '/settings/export-all',
          builder: (_, _) => const Text('EXPORT'),
        ),
      ],
    );
    addTearDown(r.dispose);
    // The app always runs under a ProviderScope; the lock reads who is
    // signed in to offer account deletion or erasing this phone.
    await t.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          routerConfig: r,
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
        ),
      ),
    );
    await t.pumpAndSettle();
    return r;
  }

  Future<void> pick(WidgetTester t, Key field, String text) async {
    await t.tap(find.byKey(field));
    await t.pumpAndSettle();
    await t.tap(find.text(text).last);
    await t.pumpAndSettle();
  }

  bool continueEnabled(WidgetTester t) {
    final w = t.widget<InkWell>(
      find
          .descendant(
            of: find.byKey(const Key('ageGateContinue')),
            matching: find.byType(InkWell),
          )
          .first,
    );
    return w.onTap != null;
  }

  testWidgets('seçim yapılmadan düğme pasif; ikisi seçilince aktif', (t) async {
    await pumpGate(t);
    expect(continueEnabled(t), isFalse);
    await pick(t, const Key('ageGateYear'), '2000');
    expect(continueEnabled(t), isFalse);
    await pick(t, const Key('ageGateMonth'), 'June');
    expect(continueEnabled(t), isTrue);
  });

  testWidgets('216 ay: 2008-12 → adult (kök), yalnız sonuç saklanır', (
    t,
  ) async {
    await pumpGate(t);
    await pick(t, const Key('ageGateYear'), '2008');
    await pick(t, const Key('ageGateMonth'), 'December');
    await flushWrite(t);
    expect(HiveService.readAgeDeclaration(), 'adult');
    expect(find.text('ROOT'), findsOneWidget);
    // Yıl/ay saklanmadı: app_meta'da yalnız 'ageDeclaration' sonucu var.
    final meta = HiveService.readAppMeta()!;
    expect(meta['ageDeclaration'], 'adult');
    final dump = meta.toString();
    expect(dump.contains('2008'), isFalse);
    expect(meta.keys.where((k) => k.toLowerCase().contains('birth')), isEmpty);
  });

  testWidgets('215 ay: 2009-01 → under18, kilit görünümü + dışa aktar', (
    t,
  ) async {
    await pumpGate(t);
    await pick(t, const Key('ageGateYear'), '2009');
    await pick(t, const Key('ageGateMonth'), 'January');
    await flushWrite(t);
    expect(HiveService.readAgeDeclaration(), 'under18');
    expect(find.byKey(const Key('ageGateLocked')), findsOneWidget);
    expect(find.byKey(const Key('ageGateContinue')), findsNothing);
    expect(find.text('Export my data'), findsOneWidget);
    expect(HiveService.readAppMeta()!.toString().contains('2009'), isFalse);

    await t.tap(find.byKey(const Key('ageGateExport')));
    await t.pumpAndSettle();
    expect(find.text('EXPORT'), findsOneWidget);
  });

  test('outcomeFor sınırı: 215 ay under18, 216 ay adult', () {
    expect(
      AgeGateScreen.outcomeFor(now: _now, birthYear: 2009, birthMonth: 1),
      'under18',
    );
    expect(
      AgeGateScreen.outcomeFor(now: _now, birthYear: 2008, birthMonth: 12),
      'adult',
    );
  });

  testWidgets('önceden under18 kayıtlıysa ekran doğrudan kilit görünümü', (
    t,
  ) async {
    await pumpGate(t, preset: 'under18');
    expect(find.byKey(const Key('ageGateLocked')), findsOneWidget);
    expect(find.byKey(const Key('ageGateYear')), findsNothing);
  });
}
