// LIFE-UI-04: Uyku ayrıntısı — yalnız gösterir; "Sohbette ekle" satırı var,
// kayıt formu (kaydırıcı, saat seçici, Kaydet) yok; yazı >= 12; 320 px ve 2x
// ölçekte taşma yok; Hafta/Ay seçici çalışır.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/shell/dock_sections.dart';
import 'package:lifeos/features/today/presentation/screens/sleep_front_screen.dart';
import 'package:lifeos/shared/design/life_kit.dart';

import 'ui04_harness.dart';

void main() {
  testWidgets('uyku: veri varken kahraman, grafik, içgörü ve sohbet satırı', (
    tester,
  ) async {
    final repo = MemoryEntries();
    seedSleep(repo);
    final pushed = await pumpUi04(tester, const SleepFrontScreen(), repo: repo);
    expect(find.text('Uyku ayrıntısı'), findsOneWidget);
    expect(find.byType(LifeHeroCard), findsOneWidget);
    expect(find.byType(LifeColumnChart), findsOneWidget);
    expect(find.byType(LifeInsightCard), findsOneWidget);
    expect(find.text('Hafta'), findsOneWidget);
    expect(find.text('Ay'), findsOneWidget);
    expect(find.text('Bu bir tıbbi tavsiye değildir.'), findsOneWidget);
    // Form kalktı.
    expect(find.byType(Slider), findsNothing);
    expect(find.byType(TextField), findsNothing);
    expect(find.byType(ElevatedButton), findsNothing);
    expect(find.textContaining('Kaydet'), findsNothing);
    // Sohbet satırı /chat açar.
    final link = find.byKey(const ValueKey('life-chat-link'));
    await tester.scrollUntilVisible(link, 200);
    expect(find.text('Sohbette ekle'), findsOneWidget);
    await tester.tap(link);
    await tester.pumpAndSettle();
    expect(pushed, ['/chat']);
    expect(repo.records.length, 21, reason: 'ekran hiçbir şey yazmaz');
  });

  testWidgets('uyku: veri yokken boş durum ve sohbet satırı', (tester) async {
    await pumpUi04(tester, const SleepFrontScreen(), repo: MemoryEntries());
    expect(find.textContaining('Henüz uyku kaydı yok'), findsOneWidget);
    expect(find.byType(LifeHeroCard), findsNothing);
    expect(find.byKey(const ValueKey('life-chat-link')), findsOneWidget);
  });

  testWidgets('uyku: veri yokken Uyanık satırı gizli, "0 dk" yazmaz', (
    tester,
  ) async {
    final repo = MemoryEntries();
    seedSleep(repo);
    await pumpUi04(tester, const SleepFrontScreen(), repo: repo);
    expect(find.text('Uyanık'), findsNothing);
    expect(find.text('Dün gece'), findsOneWidget);
  });

  testWidgets('uyku: yalnız sohbetin yazdığı uyku (sleepHours) da gösterilir', (
    tester,
  ) async {
    await pumpUi04(
      tester,
      const SleepFrontScreen(),
      repo: MemoryEntries(),
      aiSleep: {DateTime(2026, 11, 17): 450.0},
    );
    expect(find.textContaining('Henüz uyku kaydı yok'), findsNothing);
    expect(find.byType(LifeHeroCard), findsOneWidget);
    expect(find.text('Dün gece'), findsOneWidget);
  });

  testWidgets('uyku: son kayıt eskiyse başlık gerçek tarihi yazar', (
    tester,
  ) async {
    await pumpUi04(
      tester,
      const SleepFrontScreen(),
      repo: MemoryEntries(),
      aiSleep: {DateTime(2026, 11, 12): 420.0},
    );
    expect(find.text('Dün gece'), findsNothing);
    expect(find.text('Son kayıt · 12.11'), findsOneWidget);
  });

  testWidgets('uyku: Ay seçilince 30 gece grafiği çizilir', (tester) async {
    final repo = MemoryEntries();
    seedSleep(repo, nights: 10);
    await pumpUi04(tester, const SleepFrontScreen(), repo: repo);
    await tester.tap(find.text('Ay'));
    await tester.pumpAndSettle();
    final chart = tester.widget<LifeColumnChart>(find.byType(LifeColumnChart));
    expect(chart.values, hasLength(30));
    expect(chart.target, 7);
    expect(tester.takeException(), isNull);
  });

  for (final lang in ['tr', 'en']) {
    for (final b in Brightness.values) {
      testWidgets('uyku $lang $b: en küçük yazı 12', (tester) async {
        final repo = MemoryEntries();
        seedSleep(repo);
        await pumpUi04(
          tester,
          const SleepFrontScreen(),
          repo: repo,
          language: lang,
          brightness: b,
        );
        expectMinFont(tester);
      });
    }
    for (final scale in [1.0, 2.0]) {
      testWidgets('uyku $lang 320 px ölçek $scale taşmaz', (tester) async {
        final repo = MemoryEntries();
        seedSleep(repo);
        await pumpUi04(
          tester,
          const SleepFrontScreen(),
          repo: repo,
          language: lang,
          width: 320,
          scale: scale,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }

  test('dok: Sağlık ön ekranı ve ayrıntı yolları dok göstermez', () {
    for (final p in [
      '/today/health/sleep',
      '/today/health/hydration',
      '/health/sleep',
      '/life/mood',
    ]) {
      expect(dockSectionForPath(p), isNull, reason: p);
    }
    expect(dockSectionForPath('/health'), 'home');
  });

  // L2-103: every night has a score of its own; no second night is needed.
  List<String> scoresOf(WidgetTester tester, String key) => [
    for (final t in tester.widgetList<Text>(
      find.descendant(of: find.byKey(Key(key)), matching: find.byType(Text)),
    ))
      if (RegExp(r'\d+/100$').hasMatch(t.data ?? '')) t.data!.split(' ').last,
  ];

  testWidgets('L2-103: one single night has its score', (tester) async {
    await pumpUi04(
      tester,
      const SleepFrontScreen(),
      repo: MemoryEntries(),
      aiSleep: {DateTime(2026, 11, 17): 480.0},
    );
    expect(find.text('Uyku puanı'), findsOneWidget);
    expect(scoresOf(tester, 'sleep_last_score'), hasLength(1));
  });

  testWidgets('L2-103: each night its own score, whatever the others were', (
    tester,
  ) async {
    Future<List<String>> shown(
      Map<DateTime, double> nights, [
      String key = 'sleep_last_score',
    ]) async {
      await tester.pumpWidget(const SizedBox());
      await pumpUi04(
        tester,
        const SleepFrontScreen(),
        repo: MemoryEntries(),
        aiSleep: nights,
      );
      return scoresOf(tester, key);
    }

    final short = await shown({DateTime(2026, 11, 16): 240.0});
    final long = await shown({DateTime(2026, 11, 17): 480.0});
    expect(short, isNot(long));
    expect(
      await shown({
        DateTime(2026, 11, 16): 240.0,
        DateTime(2026, 11, 17): 480.0,
      }, 'sleep_other_nights'),
      short,
    );
  });

  testWidgets('L2-103: no night, no score', (tester) async {
    await pumpUi04(tester, const SleepFrontScreen(), repo: MemoryEntries());
    expect(find.text('Uyku puanı'), findsNothing);
  });
}
