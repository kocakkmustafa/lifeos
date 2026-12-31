// LIFE-UI-08c2 — AI kapalıyken sohbet: çeyrek hedefi, çeyrek planı, şükran.
// Kriz önce; belirsiz alan sorulur; onaysız yazım yok; var olan satır ezilmez.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/application/providers/clock_provider.dart';
import 'package:lifeos/domain/core/clock.dart';
import 'package:lifeos/core/storage/gratitude_journal_store.dart';
import 'package:lifeos/features/chat/chat_life_providers.dart';
import 'package:lifeos/features/chat/chat_page.dart';
import 'package:lifeos/features/chat/chat_pending_store.dart';
import 'package:lifeos/features/chat/local_life_intent.dart';
import 'package:lifeos/features/health/data/models/med_management_model.dart';
import 'package:lifeos/features/health/data/repositories/meds_management_repository.dart';
import 'package:lifeos/features/health/providers/health_management_providers.dart';
import 'package:lifeos/features/life/data/repositories/habit_repository.dart';
import 'package:lifeos/features/life/data/repositories/quarterly_plan_repository.dart';
import 'package:lifeos/features/life/domain/models/habit_models.dart';
import 'package:lifeos/features/life/domain/models/quarterly_plan_models.dart';
import 'package:lifeos/features/life/providers/habit_provider.dart';
import 'package:lifeos/features/life/providers/quarterly_plan_provider.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

class _MemPlans extends QuarterlyPlanRepository {
  final plans = <QuarterlyPlan>[];
  int saves = 0;
  @override
  Future<void> ensureBoxOpen() async {}
  @override
  Future<QuarterlyPlan?> getActivePlan() async {
    for (final p in plans) {
      if (p.isActive) return p;
    }
    return null;
  }

  @override
  Future<List<QuarterlyPlan>> getAllPlans() async => List.of(plans);
  @override
  Future<void> savePlan(QuarterlyPlan plan) async {
    saves++;
    plans
      ..removeWhere((e) => e.id == plan.id)
      ..add(plan);
  }
}

class _MemGratitude implements GratitudeJournalStore {
  @override
  Future<int> deleteOwn(String scope) async => 0;

  final days = <String, List<String>>{};
  int writes = 0;
  @override
  Future<List<String>> readDay(String day) async =>
      List.of(days[day] ?? ['', '', '']);
  @override
  Future<void> writeDay(String day, List<String> values) async {
    writes++;
    days[day] = List.of(values);
  }

  @override
  Future<void> deleteAll() async => days.clear();
}

class _MemMeds extends MedsManagementRepository {
  final items = <MedManagementModel>[];
  @override
  List<MedManagementModel> load() => List.of(items);
  @override
  Future<void> saveAll(List<MedManagementModel> list) async {
    items
      ..clear()
      ..addAll(list);
  }
}

class _MemHabits extends HabitRepository {
  final habits = <Habit>[];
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
  bool isHabitDone(String habitId, DateTime date) => false;
}

class _Mem {
  Object? value;
  late final store = ChatPendingStore(
    read: (_) => value,
    write: (_, v) async => value = v,
  );
}

class _Env {
  _Env(this.plans, this.grat, this.meds, this.habits, this.mem);
  final _MemPlans plans;
  final _MemGratitude grat;
  final _MemMeds meds;
  final _MemHabits habits;
  final _Mem mem;
}

QuarterlyPlan _activePlan({List<QuarterlyGoal> goals = const []}) {
  final n = DateTime.now();
  return QuarterlyPlan(
    id: 'p1',
    title: 'aktif',
    startDate: n.subtract(const Duration(days: 10)),
    endDate: n.add(const Duration(days: 60)),
    goals: goals,
  );
}

class _MovingClock implements Clock {
  _MovingClock(this.at);
  DateTime at;
  @override
  DateTime now() => at;
}

Future<_Env> _pump(
  WidgetTester tester, {
  Clock? clock,
  String lang = 'tr',
  QuarterlyPlan? plan,
  List<String>? gratToday,
}) async {
  final plans = _MemPlans();
  if (plan != null) plans.plans.add(plan);
  final grat = _MemGratitude();
  if (gratToday != null) {
    grat.days[DateTime.now().toIso8601String().substring(0, 10)] = gratToday;
  }
  final meds = _MemMeds();
  final habits = _MemHabits();
  final mem = _Mem();
  var network = false;
  final container = ProviderContainer(
    overrides: [
      aiAvailableProvider.overrideWith((ref) async => false),
      if (clock != null) clockProvider.overrideWithValue(clock),
      chatPendingStoreProvider.overrideWithValue(mem.store),
      medsManagementRepoProvider.overrideWithValue(meds),
      habitRepositoryProvider.overrideWithValue(habits),
      quarterlyPlanRepositoryProvider.overrideWithValue(plans),
      chatGratitudeStoreProvider.overrideWithValue(grat),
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
  return _Env(plans, grat, meds, habits, mem);
}

Future<void> _send(WidgetTester tester, String text) async {
  await tester.enterText(find.byKey(const ValueKey('chat-input')), text);
  await tester.pump();
  await tester.tap(find.byKey(const ValueKey('chat-send')));
  await tester.pumpAndSettle();
}

String get _today => DateTime.now().toIso8601String().substring(0, 10);

void main() {
  group('ayrıştırıcı (saf)', () {
    test('hedef: TR/EN ad + tek sayı', () {
      var r = parseLocalLife('hedef ekle: 12 kitap oku');
      expect(r.goals.single.target, 12);
      expect(r.goals.single.unit, 'kitap');
      expect(r.goals.single.title, '12 kitap oku');
      r = parseLocalLife('add goal: run 100 km');
      expect(r.goals.single.target, 100);
      expect(r.goals.single.unit, 'km');
      r = parseLocalLife('Çeyrek planına hedef ekle: 5 kilo ver');
      expect(r.goals.single.target, 5);
    });

    test('hedef: ad/değer eksik veya belirsiz → soru, aday yok', () {
      var r = parseLocalLife('hedef ekle');
      expect(r.goals, isEmpty);
      expect(r.asks.single.reason, LifeAskReason.goalNoName);
      r = parseLocalLife('hedef ekle: kitap oku');
      expect(r.goals, isEmpty);
      expect(r.asks.single.reason, LifeAskReason.goalNoTarget);
      r = parseLocalLife('hedef ekle: 10 kitap ve 5 makale');
      expect(r.asks.single.reason, LifeAskReason.goalNoTarget);
      // Yıl hedef değeri sayılmaz.
      r = parseLocalLife('hedef ekle: 2026 yılında 3 sertifika al');
      expect(r.goals.single.target, 3);
    });

    test('çeyrek planı: çeyrek açık yazılmalı', () {
      var r = parseLocalLife('2026 Q4 planı oluştur');
      expect(r.plans.single.title, '2026 Q4');
      r = parseLocalLife('create quarterly plan for Q2 2027');
      expect(r.plans.single.title, '2027 Q2');
      r = parseLocalLife('3. çeyrek planı oluştur');
      expect(r.plans.single.quarter, 3);
      r = parseLocalLife('çeyrek planı oluştur');
      expect(r.plans, isEmpty);
      expect(r.asks.single.reason, LifeAskReason.planNoQuarter);
      r = parseLocalLife('create a quarterly plan');
      expect(r.asks.single.reason, LifeAskReason.planNoQuarter);
    });

    test('şükran: metin şart; var olan günü ezmez (kart sonra)', () {
      var r = parseLocalLife('şükran: ailem sağlıklı');
      expect(r.gratitudes.single.text, 'ailem sağlıklı');
      r = parseLocalLife('Gratitude: a warm coffee');
      expect(r.gratitudes.single.text, 'a warm coffee');
      r = parseLocalLife("I'm grateful for my friends");
      expect(r.gratitudes.single.text, 'my friends');
      r = parseLocalLife('I’m grateful for my health');
      expect(r.gratitudes.single.text, 'my health');
      r = parseLocalLife('annem için şükrediyorum');
      expect(r.gratitudes.single.text, 'annem');
      r = parseLocalLife('şükran günlüğüne ekle');
      expect(r.gratitudes, isEmpty);
      expect(r.asks.single.reason, LifeAskReason.gratitudeNoText);
      r = parseLocalLife('şükran:');
      expect(r.asks.single.reason, LifeAskReason.gratitudeNoText);
    });

    test('olumsuz/geçmiş/başkasına ait/soru → kart yok', () {
      for (final t in [
        'dün hedef ekle: 10 kitap',
        'yarın hedef ekle: 10 kitap',
        'hedef ekle: 10 kitap mı?',
        'annemin hedefi: hedef ekle 10 kitap',
        'geçen çeyrek planı oluştur Q3',
        'dün şükran: ailem',
        'annem şükran: sağlık',
        "I'm not grateful for this",
        'my mom is grateful for me? ',
        'her şey için şükran ?',
      ]) {
        final r = parseLocalLife(t);
        expect(
          r.goals.isEmpty && r.plans.isEmpty && r.gratitudes.isEmpty,
          isTrue,
          reason: t,
        );
      }
    });

    test('inceleme 1: -ma/-me olumsuzu ve istememe kart üretmez', () {
      for (final t in [
        '2026 Q4 planını oluşturmadım',
        'Q4 planı oluşturmak istemiyorum',
        'hedef ekle: 10 kitap eklemedim',
        'hedef ekle: 10 kitap yapmayacağım',
        'şükran: ailem, yazmak istemiyorum',
        'şükretmedim şükran: ailem',
        "I didn't create the Q4 plan",
      ]) {
        final r = parseLocalLife(t);
        expect(
          r.goals.isEmpty && r.plans.isEmpty && r.gratitudes.isEmpty,
          isTrue,
          reason: t,
        );
      }
    });

    test('inceleme 2: binlik ayırıcı; ondalık kalır', () {
      expect(
        parseLocalLife('hedef: günde 10.000 adım').goals.single.target,
        10000,
      );
      expect(
        parseLocalLife('hedef ekle: 10 000 adım at').goals.single.target,
        10000,
      );
      expect(
        parseLocalLife('hedef ekle: 1.5 litre su iç').goals.single.target,
        1.5,
      );
    });

    test('inceleme 3: yıl yalnız bağlamda (2000 TL/kalori yıl değil)', () {
      expect(
        parseLocalLife('hedef ekle: 2000 TL biriktir').goals.single.target,
        2000,
      );
      expect(
        parseLocalLife('hedef ekle: günde 2000 kalori').goals.single.target,
        2000,
      );
      expect(
        parseLocalLife(
          '2026 yılında hedef ekle: 3 sertifika',
        ).goals.single.target,
        3,
      );
      expect(parseLocalLife('Q4 2027 planı oluştur').plans.single.year, 2027);
    });

    test('inceleme 4: "bu çeyrek" çeyrek-rakamından önce', () {
      final q = (DateTime.now().month - 1) ~/ 3 + 1;
      final r = parseLocalLife('bu çeyrek için 2 plan oluştur');
      expect(r.plans.single.quarter, q);
    });

    test(
      'inceleme 5: karışık mesaj → hiçbiri yazılmaz, parçalar bildirilir',
      () {
        for (final t in [
          '500 ml su içtim, şükran: ailem',
          '3 saat uyudum. hedef: 5 kitap',
          'hedef: 5 kitap. 3 saat uyudum',
          'şükran: ailem. 500 ml su içtim',
          'şükran: ailem, 500 ml su içtim',
          '500 ml su içtim, 2026 Q4 planı oluştur',
        ]) {
          final r = parseLocalLife(t);
          expect(r.mixed, isNotEmpty, reason: t);
          expect(
            r.goals.isEmpty && r.plans.isEmpty && r.gratitudes.isEmpty,
            isTrue,
            reason: t,
          );
        }
        expect(parseLocalLife('bugün şükran: ailem').gratitudes, hasLength(1));
        expect(
          parseLocalLife('Şükran: ailem, sağlığım').gratitudes.single.text,
          'ailem, sağlığım',
        );
      },
    );

    test('inceleme 6/7: ifade kalıpları', () {
      for (final t in [
        'Yeni hedefim yok',
        'New goal achieved!',
        'Şükran - doğum günü hediyesi al',
        'Şükran Hanım geldi',
      ]) {
        expect(parseLocalLife(t).recognized, isFalse, reason: t);
      }
      expect(
        parseLocalLife('I am thankful for my team').gratitudes.single.text,
        'my team',
      );
      expect(parseLocalLife('yeni hedef: 4 kitap').goals, hasLength(1));
    });

    test('2. tur 1: virgül bölmez; yalnız başka KALIP mixed', () {
      var r = parseLocalLife('Hedef: günde 8 bardak su iç, her gün');
      expect(r.mixed, isEmpty);
      expect(r.goals.single.target, 8);
      r = parseLocalLife('Hedef: kilo ver, 5 kg');
      expect(r.mixed, isEmpty);
      expect(r.goals.single.target, 5);
      expect(r.goals.single.unit, 'kg');
      r = parseLocalLife('Çeyrek planı oluştur, Q4');
      expect(r.mixed, isEmpty);
      expect(r.plans.single.quarter, 4);
      r = parseLocalLife('hedef: 5 kitap. Hava çok güzel');
      expect(r.mixed, isEmpty);
      expect(r.goals, hasLength(1));
      r = parseLocalLife('hedef: 5 kitap ayrıca 500 ml su içtim');
      expect(r.mixed, isNotEmpty);
      expect(r.goals, isEmpty);
    });

    test('2. tur 2/3: baştaki sıfır ondalık; virgüllü binlik', () {
      expect(parseLocalLife('hedef: 0.750 litre su').goals.single.target, 0.75);
      expect(parseLocalLife('goal: save 1,500 TL').goals.single.target, 1500);
      expect(parseLocalLife('goal: read 2,5 books').goals.single.target, 2.5);
    });

    test('2. tur 4: "2027 için Q1 planı" yılı 2027', () {
      final r = parseLocalLife('2027 için Q1 planı oluştur');
      expect(r.plans.single.title, '2027 Q1');
    });

    test('2. tur 5: alışkanlık yolunda karışık mesaj', () {
      var r = parseLocalLife(
        'bugün 3 saat uyudum. Alışkanlık ekle: meditasyon',
      );
      expect(r.mixed, isNotEmpty);
      expect(r.habitAdds, isEmpty);
      r = parseLocalLife('Merhaba. Alışkanlık ekle: meditasyon');
      expect(r.habitAdds.single.name, 'meditasyon');
      r = parseLocalLife('Alışkanlık ekle: meditasyon. 500 ml su içtim');
      expect(r.mixed, isNotEmpty);
    });

    test('önceki yollar bozulmadı (su/harcama/ilaç/alışkanlık)', () {
      for (final t in [
        '500 ml su ekle',
        '150 TL harcama ekle',
        'İlaç için 150 TL harcama ekle',
        'bugün 7 saat uyudum',
      ]) {
        expect(parseLocalLife(t).recognized, isFalse, reason: t);
      }
      expect(
        parseLocalLife('günde 1 kez 500 mg metformin ekle').meds,
        hasLength(1),
      );
      expect(
        parseLocalLife('alışkanlık ekle: kitap okumak').habitAdds,
        hasLength(1),
      );
    });
  });

  group('sohbet', () {
    testWidgets('hedef: kart, onaysız yazım yok, onayda TEK hedef', (
      tester,
    ) async {
      final e = await _pump(tester, plan: _activePlan());
      await _send(tester, 'hedef ekle: 12 kitap oku');
      expect(find.text('Onayla'), findsOneWidget);
      expect(e.plans.saves, 0);
      await tester.tap(find.text('Onayla'));
      await tester.pumpAndSettle();
      final goals = e.plans.plans.single.goals;
      expect(goals, hasLength(1));
      expect(goals.single.targetValue, 12);
      expect(goals.single.module, 'life');
      // Aynı hedef tekrar: kart yok.
      await _send(tester, 'hedef ekle: 12 kitap oku');
      expect(find.text('Onayla'), findsNothing);
      expect(e.plans.saves, 1);
    });

    testWidgets('hedef: aktif plan yok → yazmaz', (tester) async {
      final e = await _pump(tester);
      await _send(tester, 'hedef ekle: 12 kitap oku');
      expect(find.text('Onayla'), findsNothing);
      expect(e.plans.plans, isEmpty);
    });

    testWidgets('hedef: değer yok → soru, kart yok', (tester) async {
      final e = await _pump(tester, plan: _activePlan());
      await _send(tester, 'hedef ekle: kitap oku');
      expect(find.text('Onayla'), findsNothing);
      expect(find.textContaining('Hiçbir kayıt yazmadım'), findsOneWidget);
      expect(e.plans.saves, 0);
    });

    testWidgets('çeyrek planı: onayda TEK plan; aynı çeyrek tekrar kart yok', (
      tester,
    ) async {
      final e = await _pump(tester, lang: 'en');
      await _send(tester, 'create quarterly plan for Q4 2031');
      expect(find.text('Approve'), findsOneWidget);
      expect(e.plans.saves, 0);
      await tester.tap(find.text('Approve'));
      await tester.pumpAndSettle();
      expect(e.plans.plans.single.title, '2031 Q4');
      expect(e.plans.plans.single.startDate, DateTime(2031, 10, 1));
      await _send(tester, 'create quarterly plan for Q4 2031');
      expect(find.text('Approve'), findsNothing);
      expect(e.plans.saves, 1);
    });

    testWidgets('çeyrek belirsiz → soru, yazım yok', (tester) async {
      final e = await _pump(tester);
      await _send(tester, 'çeyrek planı oluştur');
      expect(find.text('Onayla'), findsNothing);
      expect(find.textContaining('hangi çeyrek'), findsOneWidget);
      expect(e.plans.saves, 0);
    });

    testWidgets('şükran: boş satıra yazar, var olan satırı ezmez', (
      tester,
    ) async {
      final e = await _pump(tester, gratToday: ['ilk', '', '']);
      await _send(tester, 'şükran: ailem sağlıklı');
      expect(find.text('Onayla'), findsOneWidget);
      expect(e.grat.writes, 0);
      await tester.tap(find.text('Onayla'));
      await tester.pumpAndSettle();
      expect(e.grat.days[_today], ['ilk', 'ailem sağlıklı', '']);
      expect(e.grat.writes, 1);
    });

    testWidgets('şükran: kart yazacağı günü gösterir; gece yarısı geçse de '
        'o güne yazar', (tester) async {
      final clock = _MovingClock(DateTime(2025, 3, 14, 23, 58));
      final e = await _pump(tester, clock: clock);
      await _send(tester, 'şükran: ailem');
      final shown = DateFormat.yMMMEd('tr').format(DateTime(2025, 3, 14));
      expect(find.text(shown), findsOneWidget);
      clock.at = DateTime(2025, 3, 15, 0, 2);
      tester.element(find.byType(ChatPage)).markNeedsBuild();
      await tester.pumpAndSettle();
      expect(find.text(shown), findsOneWidget);
      await tester.tap(find.text('Onayla'));
      await tester.pumpAndSettle();
      expect(e.grat.days.keys, ['2025-03-14']);
      expect(e.grat.days['2025-03-14'], ['ailem', '', '']);
    });

    testWidgets('şükran: 3 satır dolu → yazmaz, sorar/uyarır', (tester) async {
      final e = await _pump(tester, gratToday: ['a', 'b', 'c']);
      await _send(tester, 'şükran: d');
      expect(find.text('Onayla'), findsNothing);
      expect(e.grat.writes, 0);
      expect(e.grat.days[_today], ['a', 'b', 'c']);
    });

    testWidgets('şükran: metin yok → soru; Düzelt: yazım yok', (tester) async {
      final e = await _pump(tester);
      await _send(tester, 'şükran günlüğüne ekle');
      expect(find.text('Onayla'), findsNothing);
      expect(e.grat.writes, 0);
      await _send(tester, 'şükran: sıcak bir çay');
      await tester.tap(find.text('Düzelt'));
      await tester.pumpAndSettle();
      expect(e.grat.writes, 0);
    });

    testWidgets('kriz metni yeni yollara girmez', (tester) async {
      final e = await _pump(tester, plan: _activePlan());
      await _send(tester, 'şükran: ailem, intihar etmek istiyorum');
      expect(find.byKey(const ValueKey('crisis-support')), findsOneWidget);
      expect(find.text('Onayla'), findsNothing);
      expect(e.grat.writes, 0);
      expect(e.mem.store.load(), isEmpty);
    });

    testWidgets('regresyon: "500 ml su ekle" yeni yola girmez', (tester) async {
      final e = await _pump(tester, plan: _activePlan());
      await _send(tester, '500 ml su ekle');
      expect(e.plans.saves, 0);
      expect(e.grat.writes, 0);
      expect(e.meds.items, isEmpty);
    });
  });
}
