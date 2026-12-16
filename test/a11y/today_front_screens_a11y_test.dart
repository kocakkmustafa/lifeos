// LIFE-019b: Bugün ön ekranlarında (uyku ayrıntısı, ruh hâli, yaşam tarzı
// günlüğü, yapay zekâ günlük girişi) açık/koyu temada erişilebilirlik
// kılavuzları (dokunma hedefi, etiket, metin karşıtlığı) ve 2x metin
// ölçeğinde taşma yok. HealthFrontPage uyku ekranı üzerinden kapsanır. Ağ yok;
// bellek içi sahte depolar, geçici şifreli Hive.
import 'dart:io';
import 'dart:math' as math;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_ce/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/data/in_memory_semantic_index.dart';
import 'package:lifeos/features/brain/mood_brain_controller.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/today/data/repositories/lifestyle_repository.dart';
import 'package:lifeos/features/today/domain/models/lifestyle_factor_model.dart';
import 'package:lifeos/features/today/domain/providers/ai_sleep_provider.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/presentation/screens/ai_journal_entry_screen.dart';
import 'package:lifeos/features/today/presentation/screens/lifestyle_journal_screen.dart';
import 'package:lifeos/features/today/presentation/screens/mood_tracker_screen.dart';
import 'package:lifeos/features/today/presentation/screens/sleep_front_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/shared/design/semantic_colors.dart';

import '../features/ui04/ui04_harness.dart'
    show MemoryEntries, seedSleep, ui04Today;
import '../support/stable_text_contrast_guideline.dart';

class _Premium extends PremiumService {
  const _Premium();
  @override
  bool hasAccess(PremiumFeature feature) => true;
}

Widget _uygulama(
  Widget home,
  List<dynamic> overrides, {
  required bool koyu,
  required double olcek,
}) {
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => home),
      GoRoute(
        path: '/chat',
        builder: (_, _) => const Scaffold(body: Text('chat-page')),
      ),
    ],
  );
  addTearDown(router.dispose);
  return ProviderScope(
    overrides: [...overrides],
    child: MaterialApp.router(
      theme: buildAppTheme(
        brightness: koyu ? Brightness.dark : Brightness.light,
      ),
      locale: const Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(olcek)),
        child: child!,
      ),
    ),
  );
}

typedef _Pompa =
    Future<void> Function(
      WidgetTester t, {
      required bool koyu,
      required double olcek,
    });

Future<void> _bekle(WidgetTester t) async {
  for (var i = 0; i < 6; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _bosalt(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  for (var i = 0; i < 8; i++) {
    await t.pump(const Duration(milliseconds: 500));
  }
}

/// Telefon genişliği; içerik tümüyle çizilsin diye uzun yüzey.
Size _yuzeyBoyutu(double olcek) => Size(390, olcek > 1 ? 9000 : 3600);

_Pompa _ekran(
  Widget Function() ekran,
  List<dynamic> Function() gecersiz,
  void Function() kanit,
) => (t, {required koyu, required olcek}) async {
  t.view.physicalSize = _yuzeyBoyutu(olcek);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(_uygulama(ekran(), gecersiz(), koyu: koyu, olcek: olcek));
  await _bekle(t);
  kanit();
};

final _tr = lookupAppLocalizations(const Locale('tr'));

late AppDatabase _db;

final _ekranlar = <String, _Pompa>{
  'Uyku ayrıntısı': _ekran(() => const SleepFrontScreen(), () {
    final repo = MemoryEntries();
    seedSleep(repo);
    return [
      dailyEntryRepositoryProvider.overrideWithValue(repo),
      todayDateProvider.overrideWith((ref) => ui04Today),
      hydrationGoalMlProvider.overrideWith((ref) => 2500),
      aiSleepMinutesProvider.overrideWith((ref) async => const {}),
    ];
  }, () => expect(find.text('Uyku ayrıntısı'), findsOneWidget)),
  'Ruh hâli': _ekran(
    () => const MoodTrackerScreen(),
    () => [
      moodBrainControllerProvider.overrideWithValue(
        MoodBrainController(
          BrainService(
            repo: InMemoryBrainRepository(),
            index: InMemorySemanticIndex(),
          ),
        ),
      ),
    ],
    () => expect(find.byType(MoodTrackerScreen), findsOneWidget),
  ),
  'Yaşam tarzı günlüğü': _ekran(
    () => const LifestyleJournalScreen(),
    () => [],
    () => expect(find.text(_tr.todayLifestyleTitle), findsWidgets),
  ),
  'Yapay zekâ günlük girişi': _ekran(
    () => const AiJournalEntryScreen(),
    () => [
      appDatabaseProvider.overrideWithValue(_db),
      premiumServiceProvider.overrideWithValue(const _Premium()),
    ],
    () => expect(find.byType(TextField), findsOneWidget),
  ),
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dizin;
  final sifre = HiveAesCipher(List<int>.generate(32, (i) => i + 1));

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    dizin = await Directory.systemTemp.createTemp('a11y_today_front_');
    EncryptedBoxOpener.debugCipherProvider = () async => sifre;
    await HiveService.initForTesting('${dizin.path}/hive', cipher: sifre);
    ScopeService.setCurrentUserId('a11y-user');
    await LifestyleRepository().save(
      LifestyleFactor(
        date: DateTime.now(),
        caffeineCups: 2,
        alcoholUnits: 1.5,
        screenTimeMinutes: 90,
        outdoorMinutes: 30,
        socialInteractions: 3,
        stressLevel: 6,
        notes: 'Sentetik yaşam tarzı notu',
      ),
    );
    _db = AppDatabase.forTesting(NativeDatabase.memory());
  });
  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    EncryptedBoxOpener.debugCipherProvider = null;
    await _db.close();
    await Hive.close();
    try {
      await dizin.delete(recursive: true);
    } catch (_) {}
  });

  testWidgets('Ruh hâli çipi: düğme, seçili durumu duyurulur, 48x48', (
    t,
  ) async {
    final h = t.ensureSemantics();
    try {
      await _ekranlar['Ruh hâli']!(t, koyu: false, olcek: 1);
      // İlk hâlde (karşıtlık kılavuzu testlerinin ölçtüğü hâl) Kaydet etkin;
      // yani yeni Kaydet yazı rengi o testlerde gerçekten ölçülür.
      final kaydet = find.widgetWithText(ElevatedButton, _tr.todaySaveButton);
      expect(kaydet, findsOneWidget);
      expect(t.widget<ElevatedButton>(kaydet).onPressed, isNotNull);
      final etiket = find.text(_tr.todayMoodEmotionHappy);
      expect(etiket, findsOneWidget);
      expect(
        t.getSemantics(etiket),
        matchesSemantics(
          label: _tr.todayMoodEmotionHappy,
          isButton: true,
          hasSelectedState: true,
          isSelected: false,
          hasTapAction: true,
        ),
      );
      final kutu = t.getSize(
        find.ancestor(of: etiket, matching: find.byType(GestureDetector)).first,
      );
      expect(kutu.width, greaterThanOrEqualTo(48));
      expect(kutu.height, greaterThanOrEqualTo(48));
      await t.ensureVisible(etiket);
      await t.tap(etiket);
      await _bekle(t);
      expect(
        t.getSemantics(etiket),
        matchesSemantics(
          label: _tr.todayMoodEmotionHappy,
          isButton: true,
          hasSelectedState: true,
          isSelected: true,
          hasTapAction: true,
        ),
      );

      // Stres tetikleyici çipi aynı anlamı taşır.
      final tetik = find.text(_tr.todayMoodTriggerWork);
      expect(tetik, findsOneWidget);
      expect(
        t.getSemantics(tetik),
        matchesSemantics(
          label: _tr.todayMoodTriggerWork,
          isButton: true,
          hasSelectedState: true,
          isSelected: false,
          hasTapAction: true,
        ),
      );

      // 5'li ruh hâli seçici: düğme + seçili durum; emoji okunmaz.
      final secici = find.byKey(const ValueKey('mood-form-mood-4'));
      await t.ensureVisible(secici);
      await t.tap(secici);
      await _bekle(t);
      expect(
        t.getSemantics(secici),
        matchesSemantics(
          label: _tr.todayMoodLabelGood,
          isButton: true,
          hasSelectedState: true,
          isSelected: true,
          hasTapAction: true,
        ),
      );
    } finally {
      await _bosalt(t);
      h.dispose();
    }
  });

  // LIFE-019b (kurucu kararı 2026-12-16): seçili duygu/tetikleyici çipinin
  // yazısı açık temada en az 4.5 karşıtlıkta. Hesap: çip zemini (rengin %15'i)
  // bgInset üstünde (temsilî kart zemini; aurora ışımasının tepesinde kart
  // biraz daha koyu olabilir, en kötü hesap ~4.87). Gerçek zemin sondaki
  // piksel ölçümüyle (stableTextContrastGuideline) ayrıca denetlenir.
  testWidgets('Ruh hâli: seçili çip yazısı açık temada en az 4.5 karşıtlık', (
    t,
  ) async {
    final h = t.ensureSemantics();
    try {
      await _ekranlar['Ruh hâli']!(t, koyu: false, olcek: 1);
      final etiketler = [
        _tr.todayMoodEmotionHappy,
        _tr.todayMoodEmotionPeaceful,
        _tr.todayMoodEmotionMotivated,
        _tr.todayMoodEmotionWorried,
        _tr.todayMoodEmotionStressed,
        _tr.todayMoodEmotionTired,
        _tr.todayMoodEmotionSad,
        _tr.todayMoodEmotionAngry,
        _tr.todayMoodEmotionFocused,
        _tr.todayMoodEmotionJoyful,
        _tr.todayMoodEmotionGrateful,
        _tr.todayMoodEmotionAnxious,
        _tr.todayMoodTriggerWork,
      ];
      for (final e in etiketler) {
        final f = find.text(e);
        await t.ensureVisible(f);
        await t.tap(f);
        await _bekle(t);
        expect(
          t.getSemantics(f),
          matchesSemantics(
            label: e,
            isButton: true,
            hasSelectedState: true,
            isSelected: true,
            hasTapAction: true,
          ),
        );
      }
      final zemin = LifePalette.light.bgInset;
      for (final e in etiketler) {
        final yazi = t.widget<Text>(find.text(e)).style!.color!;
        final kutu = t.widget<AnimatedContainer>(
          find.ancestor(
            of: find.text(e),
            matching: find.byType(AnimatedContainer),
          ),
        );
        final cipZemini = (kutu.decoration! as BoxDecoration).color!;
        final arka = Color.alphaBlend(cipZemini, zemin);
        final a = yazi.computeLuminance();
        final b = arka.computeLuminance();
        final oran = (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05);
        expect(oran, greaterThanOrEqualTo(4.5), reason: '$e: $oran');
      }
      // Gerçek piksel ölçümü: seçili çiplerle ekran karşıtlık kılavuzunu geçer.
      await expectLater(t, meetsGuideline(stableTextContrastGuideline));
    } finally {
      await _bosalt(t);
      h.dispose();
    }
  });

  // LIFE-019b (Üst kararı 2026-12-16, çip kararının aynı ilkesi): 5'li ruh hâli
  // seçicisinde seçili yazı açık temada en az 4.5 karşıtlıkta; koyu temada
  // yazı kendi renginde (çerçeve rengiyle aynı) kalır. Zemin hesabı çip
  // testindeki gibi bgInset üstünde rengin %15'i.
  for (final koyu in [false, true]) {
    testWidgets(
      'Ruh hâli: seçili seçici yazısı (${koyu ? 'koyu: renk aynı' : 'açık: en az 4.5'})',
      (t) async {
        final h = t.ensureSemantics();
        try {
          await _ekranlar['Ruh hâli']!(t, koyu: koyu, olcek: 1);
          final zemin = (koyu ? LifePalette.dark : LifePalette.light).bgInset;
          for (var mood = 1; mood <= 5; mood++) {
            final hedef = find.byKey(ValueKey('mood-form-mood-$mood'));
            await t.ensureVisible(hedef);
            await t.tap(hedef);
            await _bekle(t);
            final yazi = t
                .widget<Text>(
                  find.descendant(
                    of: hedef,
                    matching: find.byWidgetPredicate(
                      (w) =>
                          w is Text &&
                          w is! RichText &&
                          w.data != null &&
                          w.style?.fontSize == 10,
                    ),
                  ),
                )
                .style!
                .color!;
            final kutu = t.widget<AnimatedContainer>(
              find.descendant(
                of: hedef,
                matching: find.byType(AnimatedContainer),
              ),
            );
            final dekor = kutu.decoration! as BoxDecoration;
            final cerceve = (dekor.border! as Border).top.color;
            if (koyu) {
              expect(yazi, cerceve, reason: 'mood $mood');
              continue;
            }
            final arka = Color.alphaBlend(dekor.color!, zemin);
            final a = yazi.computeLuminance();
            final b = arka.computeLuminance();
            final oran = (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05);
            expect(
              oran,
              greaterThanOrEqualTo(4.5),
              reason: 'mood $mood: $oran',
            );
          }
          await expectLater(t, meetsGuideline(stableTextContrastGuideline));
        } finally {
          await _bosalt(t);
          h.dispose();
        }
      },
    );
  }

  for (final e in _ekranlar.entries) {
    for (final koyu in [false, true]) {
      group('${e.key} (${koyu ? 'koyu' : 'açık'})', () {
        final kilavuzlar = <String, AccessibilityGuideline Function()>{
          'Android dokunma hedefi': () => androidTapTargetGuideline,
          'iOS dokunma hedefi': () => iOSTapTargetGuideline,
          'etiketli dokunma hedefi': () => labeledTapTargetGuideline,
          // Kararlı karşıtlık: gradyan zeminde Linux CI'da stok kılavuz kararsız.
          'metin karşıtlığı': () => stableTextContrastGuideline,
        };
        for (final k in kilavuzlar.entries) {
          testWidgets(k.key, (t) async {
            final h = t.ensureSemantics();
            try {
              await e.value(t, koyu: koyu, olcek: 1);
              await expectLater(t, meetsGuideline(k.value()));
            } finally {
              await _bosalt(t);
              h.dispose();
            }
          });
        }
        testWidgets('2x metin ölçeği: taşma yok', (t) async {
          try {
            await e.value(t, koyu: koyu, olcek: 2);
            expect(t.takeException(), isNull);
          } finally {
            await _bosalt(t);
          }
        });
      });
    }
  }
}
