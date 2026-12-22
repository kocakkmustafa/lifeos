// LIFE-UI-08c — AI kapalıyken sohbet: ilaç/takviye planı ve alışkanlık. Kriz
// önce; doz/sıklık/ad uydurulmaz; onaysız yazım yok; ağ/AI yok.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/application/providers/clock_provider.dart';
import 'package:lifeos/domain/core/clock.dart';
import 'package:lifeos/features/chat/chat_page.dart';
import 'package:lifeos/features/chat/chat_pending_store.dart';
import 'package:lifeos/features/chat/local_life_intent.dart';
import 'package:lifeos/features/health/data/models/med_management_model.dart';
import 'package:lifeos/features/health/data/repositories/meds_management_repository.dart';
import 'package:lifeos/features/health/providers/health_management_providers.dart';
import 'package:lifeos/features/life/data/repositories/habit_repository.dart';
import 'package:lifeos/features/life/domain/models/habit_models.dart';
import 'package:lifeos/features/life/providers/habit_provider.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

class _MemMeds extends MedsManagementRepository {
  final items = <MedManagementModel>[];
  int saves = 0;
  @override
  List<MedManagementModel> load() => List.of(items);
  @override
  Future<void> saveAll(List<MedManagementModel> list) async {
    saves++;
    items
      ..clear()
      ..addAll(list);
  }
}

class _MemHabits extends HabitRepository {
  final habits = <Habit>[];
  final done = <String>{};
  int toggles = 0;
  DateTime? toggledDay;
  @override
  Future<void> ensureBoxOpen() async {}
  @override
  Future<List<Habit>> getHabits() async => List.of(habits);
  @override
  Future<Habit> addHabit(Habit habit) async {
    habits.add(habit);
    return habit;
  }

  @override
  bool isHabitDone(String habitId, DateTime date) => done.contains(habitId);
  @override
  Future<void> toggleHabit(String habitId, DateTime date) async {
    toggles++;
    toggledDay = date;
    done.contains(habitId) ? done.remove(habitId) : done.add(habitId);
  }
}

class _MovingClock implements Clock {
  _MovingClock(this.value);
  DateTime value;
  @override
  DateTime now() => value;
}

class _Mem {
  Object? value;
  late final store = ChatPendingStore(
    read: (_) => value,
    write: (_, v) async => value = v,
  );
}

class _Env {
  _Env(this.meds, this.habits, this.mem);
  final _MemMeds meds;
  final _MemHabits habits;
  final _Mem mem;
}

const _habitIds = ['walk'];

Future<_Env> _pump(
  WidgetTester tester, {
  String lang = 'tr',
  Clock clock = const SystemClock(),
}) async {
  final meds = _MemMeds();
  final habits = _MemHabits()
    ..habits.add(Habit(id: _habitIds.first, name: 'Yürüyüş'));
  final mem = _Mem();
  var network = false;
  final container = ProviderContainer(
    overrides: [
      clockProvider.overrideWithValue(clock),
      aiAvailableProvider.overrideWith((ref) async => false),
      chatPendingStoreProvider.overrideWithValue(mem.store),
      medsManagementRepoProvider.overrideWithValue(meds),
      habitRepositoryProvider.overrideWithValue(habits),
      aiGatewayClientProvider.overrideWith((ref) {
        network = true;
        throw StateError('AI kapalıyken ağ istemcisi okunmamalı');
      }),
    ],
  );
  addTearDown(container.dispose);
  addTearDown(() => expect(network, isFalse));
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: buildAppTheme(brightness: Brightness.light),
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const ChatPage(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return _Env(meds, habits, mem);
}

Future<void> _send(WidgetTester tester, String text) async {
  await tester.enterText(find.byKey(const ValueKey('chat-input')), text);
  await tester.pump();
  await tester.tap(find.byKey(const ValueKey('chat-send')));
  await _settle(tester);
}

Future<void> _settle(WidgetTester tester) => tester.pumpAndSettle();

final _habits = [const HabitInfo('walk', 'Yürüyüş')];
LocalLifeParse _p(String t) => parseLocalLife(t, habits: _habits);

void main() {
  group('ayrıştırıcı (saf)', () {
    test('TR/EN ilaç planı örnekleri', () {
      final cases = <(String, String, String, String)>[
        ('günde 1 kez 500 mg metformin ekle', 'metformin', '500 mg', 'daily'),
        (
          'her gün sabah 1000 IU D vitamini kullanıyorum',
          'D vitamini',
          '1000 IU',
          'daily',
        ),
        ('add metformin 500 mg every day', 'metformin', '500 mg', 'daily'),
        ('I take 200 mg magnesium every day', 'magnesium', '200 mg', 'daily'),
        (
          'haftada bir 50000 IU D vitamini ekle',
          'D vitamini',
          '50000 IU',
          'weekly',
        ),
      ];
      for (final (t, name, dose, freq) in cases) {
        final r = _p(t);
        expect(r.meds, hasLength(1), reason: t);
        expect(r.meds.single.name, name, reason: t);
        expect(r.meds.single.dose, dose, reason: t);
        expect(r.meds.single.frequency, freq, reason: t);
      }
      expect(_p('her gün sabah 5 mg X ilacı kullanıyorum').meds.single.timing, [
        'morning',
      ]);
    });

    test('doz/sıklık/ad eksik → soru, aday yok', () {
      var r = _p('her gün metformin ilacı ekle');
      expect(r.meds, isEmpty);
      expect(r.asks.single.reason, LifeAskReason.medNoDose);
      r = _p('500 mg metformin ekle');
      expect(r.meds, isEmpty);
      expect(r.asks.single.reason, LifeAskReason.medNoFrequency);
      r = _p('her gün 500 mg ilaç ekle');
      expect(r.meds, isEmpty);
      expect(r.asks.map((a) => a.reason), contains(LifeAskReason.medNoName));
    });

    test('tek seferlik alım / başkası / alakasız → tanınmaz', () {
      for (final t in [
        'metformin 500 mg aldım',
        'took 500 mg metformin',
        'annemin ilacını ekle 500 mg her gün',
        'market 200 TL',
        'hemoglobin 13,5',
        'bugün 7 saat uyudum',
      ]) {
        expect(_p(t).recognized, isFalse, reason: t);
      }
    });

    test('alışkanlık ekle / yaptım / eksik', () {
      var r = _p('alışkanlık ekle: kitap okumak');
      expect(r.habitAdds.single.name, 'kitap okumak');
      expect(r.habitAdds.single.weeklyTarget, isNull);
      r = _p('add habit: meditation 3 days a week');
      expect(r.habitAdds.single.name, 'meditation');
      expect(r.habitAdds.single.weeklyTarget, 3);
      r = _p('alışkanlık ekle');
      expect(r.habitAdds, isEmpty);
      expect(r.asks.single.reason, LifeAskReason.habitNoName);
      r = _p('alışkanlık ekle: yoga haftada');
      expect(r.asks.single.reason, LifeAskReason.habitNoWeeklyCount);
      r = _p('yürüyüş yaptım');
      expect(r.habitDones.single.habitId, 'walk');
      r = _p('alışkanlık yaptım');
      expect(r.asks.single.reason, LifeAskReason.habitNotFound);
      expect(_p('koşu yaptım').recognized, isFalse);
    });

    test('olumsuz → hedged', () {
      expect(_p('yürüyüş yapmadım yaptım').habitDones.single.hedged, isTrue);
    });
  });

  group('sohbet', () {
    for (final (lang, text, approve) in [
      ('tr', 'günde 1 kez 500 mg metformin ekle', 'Onayla'),
      ('en', 'add metformin 500 mg every day', 'Approve'),
    ]) {
      testWidgets('[$lang] ilaç: kart, onaysız yazım yok, onayda TEK kayıt', (
        tester,
      ) async {
        final e = await _pump(tester, lang: lang);
        await _send(tester, text);
        expect(find.text(approve), findsOneWidget);
        expect(e.meds.items, isEmpty);
        expect(e.mem.store.load(), isEmpty);
        await tester.tap(find.text(approve));
        await tester.tap(find.text(approve), warnIfMissed: false);
        await _settle(tester);
        expect(e.meds.items, hasLength(1));
        expect(e.meds.saves, 1);
        expect(e.meds.items.single.name, 'metformin');
        expect(e.meds.items.single.dose, '500 mg');
        expect(e.meds.items.single.isActive, isTrue);
      });
    }

    testWidgets('doz eksik → soru, kart ve kayıt yok', (tester) async {
      final e = await _pump(tester);
      await _send(tester, 'her gün metformin ilacı ekle');
      expect(find.text('Onayla'), findsNothing);
      expect(find.textContaining('doz yazılmamış'), findsOneWidget);
      expect(e.meds.items, isEmpty);
    });

    testWidgets('aynı ilaç zaten planda → ikinci kart yok', (tester) async {
      final e = await _pump(tester);
      await _send(tester, 'günde 1 kez 500 mg metformin ekle');
      await tester.tap(find.text('Onayla'));
      await tester.pumpAndSettle();
      await _send(tester, 'günde 1 kez 500 mg metformin ekle');
      expect(find.text('Onayla'), findsNothing);
      expect(find.textContaining('zaten var'), findsOneWidget);
      expect(e.meds.items, hasLength(1));
    });

    testWidgets('Düzelt: kayıt yok', (tester) async {
      final e = await _pump(tester);
      await _send(tester, 'günde 1 kez 500 mg metformin ekle');
      await tester.tap(find.text('Düzelt'));
      await tester.pumpAndSettle();
      expect(e.meds.items, isEmpty);
    });

    testWidgets('alışkanlık ekle → gerçek depoda görünür, TEK kayıt', (
      tester,
    ) async {
      final e = await _pump(tester);
      await _send(tester, 'alışkanlık ekle: kitap okumak');
      expect(find.text('Onayla'), findsOneWidget);
      expect(e.habits.habits, hasLength(1));
      await tester.tap(find.text('Onayla'));
      await _settle(tester);
      final list = e.habits.habits;
      expect(list.map((h) => h.name), contains('kitap okumak'));
      expect(list, hasLength(2));
    });

    testWidgets('yürüyüş yaptım → onayda işaretlenir; ikinci kez kart yok', (
      tester,
    ) async {
      final e = await _pump(tester);
      await _send(tester, 'yürüyüş yaptım');
      expect(e.habits.isHabitDone('walk', DateTime.now()), isFalse);
      await tester.tap(find.text('Onayla'));
      await _settle(tester);
      expect(e.habits.isHabitDone('walk', DateTime.now()), isTrue);
      await _send(tester, 'yürüyüş yaptım');
      expect(find.text('Onayla'), findsNothing);
      expect(e.habits.toggles, 1);
    });

    testWidgets('gece yarısını aşan kart işaretlediği günü gösterir', (
      tester,
    ) async {
      final clock = _MovingClock(DateTime(2026, 12, 21, 23, 58));
      final e = await _pump(tester, clock: clock);
      await _send(tester, 'yürüyüş yaptım');
      clock.value = DateTime(2026, 12, 22, 0, 2);
      await tester.pump();
      expect(find.textContaining('21 Ara 2026'), findsOneWidget);
      expect(find.textContaining('bugün'), findsNothing);
      await tester.tap(find.text('Onayla'));
      await _settle(tester);
      expect(DateUtils.dateOnly(e.habits.toggledDay!), DateTime(2026, 12, 21));
    });

    testWidgets('kriz metni yerel yaşam ayrıştırmasına girmez', (tester) async {
      final e = await _pump(tester);
      await _send(
        tester,
        'günde 1 kez 500 mg metformin ekle, intihar etmek istiyorum',
      );
      expect(find.byKey(const ValueKey('crisis-support')), findsOneWidget);
      expect(find.text('Onayla'), findsNothing);
      expect(e.meds.items, isEmpty);
      expect(e.mem.store.load(), isEmpty);
    });
  });

  group('inceleme düzeltmeleri (PR #323)', () {
    LocalLifeParse p(String t, {List<HabitInfo> h = const []}) =>
        parseLocalLife(t, habits: h);
    test('su/adet/ml ilaç sayılmaz (08a su yolu korunur)', () {
      for (final t in [
        '500 ml su ekle',
        'bugün 500 ml su ekle',
        'Sabah 500 ml su ekle',
        'Takvime 2 adet toplantı ekle',
        'her gün 2 tane görev ekle',
        'Her sabah 2 adet yumurta yemeye başladım',
        'her gün 20 g protein kullanıyorum',
      ]) {
        expect(p(t).recognized, isFalse, reason: t);
      }
    });
    test('birim doza ait: 1 kapsül Aspirin 100 mg', () {
      final r = p('Her gün 1 kapsül Aspirin 100 mg ekle');
      expect(r.meds.single.dose, '1 kapsül');
    });
    test('günde/haftada birden çok kez → sıklığı sor', () {
      for (final t in [
        'Haftada 2 kez 500 mg metformin kullanıyorum',
        'Günde 3 kez 500 mg metformin ekle',
      ]) {
        final r = p(t);
        expect(r.meds, isEmpty, reason: t);
        expect(r.asks.single.reason, LifeAskReason.medNoFrequency, reason: t);
      }
    });
    test('olumsuz/bırakma cümlesi kart üretmez', () {
      for (final t in [
        "I don't take 500 mg medication daily",
        'I stopped taking 500 mg vitamin C daily',
        'Her gün 500 mg vitamin C kullanmıyorum',
      ]) {
        expect(p(t).recognized, isFalse, reason: t);
      }
    });
    test('başkasına ait: kedi/koca/for mom', () {
      for (final t in [
        'Kedimin ilacını ekle: her gün 5 mg',
        'Kocam her gün 500 mg vitamin C kullanıyor',
        'add 500 mg vitamin C daily for mom',
      ]) {
        expect(p(t).recognized, isFalse, reason: t);
      }
    });
    test('2. tur: sayı doz ise sıklık değil; haftalık öncelik; ’ ; para', () {
      expect(p('Günde 500 mg metformin kullanıyorum').meds, hasLength(1));
      expect(p('Günde 1000 IU D3 ekle').meds, hasLength(1));
      expect(
        p(
          'Haftada bir sabah 70 mg alendronat kullanıyorum',
        ).meds.single.frequency,
        'weekly',
      );
      expect(p('I don’t take 500 mg medication daily').recognized, isFalse);
      expect(p('İlaç için 150 TL harcama ekle').recognized, isFalse);
      expect(p('vitamin için 200 TL ekle').recognized, isFalse);
      expect(
        p('1 kapsül Aspirin 100 mg ekle her gün').meds.single.name,
        'Aspirin',
      );
    });
    test('alışkanlık adı "kez" kalıntısı taşımaz', () {
      final r = p('Alışkanlık ekle: haftada 3 kez yürüyüş');
      expect(r.habitAdds.single.name, 'yürüyüş');
      expect(r.habitAdds.single.weeklyTarget, 3);
    });
    test('habit-done: önek eşleşmesi ve geçmiş gün', () {
      const h = [HabitInfo('1', 'Kitap')];
      expect(p('kitaplığı topladım, ödevi yaptım', h: h).recognized, isFalse);
      expect(p('Dün kitap yaptım', h: h).recognized, isFalse);
      expect(p('kitap yaptım', h: h).habitDones, hasLength(1));
    });
  });
}
