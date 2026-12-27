// LIFE-UI-08e — AI kapalıyken sohbetten düzelt/sil: yalnız bu oturumda
// sohbetle yazılanlar; onay kartı; onayda yeniden doğrulama; tahmin yok.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/today/domain/capture_commit_service.dart';
import 'package:lifeos/features/today/domain/quick_capture_apply_service.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/features/today/domain/capture_record_eraser.dart';
import '../../support/capture_world.dart';
import '../../support/memory_erase_intents.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/capture_erase_intents.dart';
import 'package:lifeos/core/storage/gratitude_journal_store.dart';
import 'package:lifeos/features/chat/chat_life_providers.dart';
import 'package:lifeos/features/chat/chat_page.dart';
import 'package:lifeos/features/chat/chat_pending_store.dart';
import 'package:lifeos/features/chat/local_edit_intent.dart';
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
  final logged = <String>{};
  int deletes = 0;
  @override
  List<HabitLog> getLogsForHabit(String habitId) => [
    if (logged.contains(habitId))
      HabitLog(habitId: habitId, date: DateTime.now()),
  ];
  @override
  Future<void> deleteHabit(String id) async {
    deletes++;
    habits.removeWhere((h) => h.id == id);
  }
}

class _Mem {
  Object? value;
  late final store = ChatPendingStore(
    read: (_) => value,
    write: (_, v) async => value = v,
  );
}

/// Silmenin bir adımında düşen depo.
class _FaultyWorld extends CaptureWorld {
  bool deleteFails = false;
  bool candidateFails = false;
  void Function()? onDelete;

  @override
  Future<void> deleteHealthEntry(String id, DateTime day) async {
    if (deleteFails) throw StateError('depo');
    await super.deleteHealthEntry(id, day);
    onDelete?.call();
  }

  @override
  Future<void> removeCandidate(String id, String ownerRef) async {
    if (candidateFails) throw StateError('aday deposu');
    await super.removeCandidate(id, ownerRef);
  }
}

class _Env {
  _Env(this.plans, this.grat, this.meds, this.habits, this.mem, this.world);
  final CaptureWorld world;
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

Future<_Env> _pump(
  WidgetTester tester, {
  String lang = 'tr',
  QuarterlyPlan? plan,
  List<String>? gratToday,
  CaptureWorld? stores,
  CaptureEraseIntents? intents,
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
  final world = stores ?? CaptureWorld();
  var network = false;
  final container = ProviderContainer(
    overrides: [
      aiAvailableProvider.overrideWith((ref) async => false),
      currencySymbolProvider.overrideWith((ref) async => '₺'),
      currencyCodeProvider.overrideWith((ref) async => 'TRY'),
      captureCommitProvider.overrideWithValue(
        CaptureCommitService(
          store: world.candidates,
          legacy: QuickCaptureApplyService(world),
        ),
      ),
      captureRecordEraserProvider.overrideWithValue(
        CaptureRecordEraser(world, intents: intents),
      ),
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
  return _Env(plans, grat, meds, habits, mem, world);
}

Future<void> _send(WidgetTester tester, String text) async {
  await tester.enterText(find.byKey(const ValueKey('chat-input')), text);
  await tester.pump();
  await tester.tap(find.byKey(const ValueKey('chat-send')));
  await tester.pumpAndSettle();
}

String get _today => DateTime.now().toIso8601String().substring(0, 10);

/// Kartta sonuç yazısı çıkınca düğmeler aşağı kayar: kullanıcı gibi sona in.
Future<void> _again(WidgetTester tester, String label) async {
  final pos = Scrollable.of(tester.element(find.text(label).last)).position;
  pos.jumpTo(pos.maxScrollExtent);
  await tester.pumpAndSettle();
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

Future<void> _approve(WidgetTester tester, String label) async {
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

Future<void> _addMeds(WidgetTester tester) async {
  await _send(tester, 'günde 1 kez 500 mg metformin ekle');
  await _approve(tester, 'Onayla');
}

void main() {
  group('ayrıştırıcı (saf)', () {
    test('a drink with its own name is not the water', () {
      for (final w in ['maden suyunu 30 lira yap', 'portakal suyunu düzelt']) {
        expect(editKindsOf(w), isNot(contains(EditKind.water)), reason: w);
      }
      expect(editKindsOf('su kaydını düzelt'), contains(EditKind.water));
    });

    test('the mood is named with and without the circumflex', () {
      for (final w in [
        'son ruh hâli kaydını sil',
        'son ruh hali kaydını sil',
      ]) {
        expect(editKindsOf(w), {EditKind.mood}, reason: w);
      }
    });

    test('silme niyeti', () {
      for (final (t, k) in [
        ('az önceki kaydı sil', EditKind.any),
        ('son su kaydını sil', EditKind.water),
        ('son harcamayı sil', EditKind.expense),
        ('metformin ilacını sil', EditKind.med),
        ('şu ilacı bırak', EditKind.med),
        ('alışkanlığı sil', EditKind.habit),
        ('hedefi sil', EditKind.goal),
        ('şükran satırını sil', EditKind.gratitude),
        ('delete the last medication', EditKind.med),
      ]) {
        final r = parseLocalEdit(t);
        expect(r?.op, EditOp.delete, reason: t);
        expect(r?.kind, k, reason: t);
      }
      expect(parseLocalEdit('tüm kayıtlarımı sil')!.bulk, isTrue);
    });

    test('düzeltme niyeti', () {
      var r = parseLocalEdit('yanlış yazdım, 3 değil 2 bardak')!;
      expect((r.op, r.kind, r.newNumber), (EditOp.fix, EditKind.water, 2.0));
      r = parseLocalEdit('uykuyu 7 saat yap')!;
      expect((r.kind, r.newNumber), (EditKind.sleep, 7.0));
      r = parseLocalEdit('hedefi 12 yap')!;
      expect((r.kind, r.newNumber), (EditKind.goal, 12.0));
      r = parseLocalEdit('ilacı 10 mg yap')!;
      expect((r.kind, r.newDose), (EditKind.med, '10 mg'));
      r = parseLocalEdit('hedefi 10.000 olarak düzelt')!;
      expect(r.newNumber, 10000);
    });

    test('olumsuz/soru/geçmiş/başkası/ilgisiz → niyet yok', () {
      for (final t in [
        'silmek istemiyorum',
        'ilacı sil?',
        'annemin kaydını sil',
        'annemin ilacını sil',
        'bildirimleri sil',
        'sil baştan',
        'sil baştan başlayalım',
        'dün ilacı sildim',
        'kaydı silme',
        'ilacı silmedim',
        'ödev yap',
        'hedef ekle: haftada 3 kez spor yap',
        'şükran: yanlış yazdım diye üzülmüyorum',
        'günde 1 kez 500 mg metformin ekle',
        '500 ml su içtim',
        'alışkanlık ekle: yürüyüş',
        'ilaç listemi göster',
      ]) {
        expect(parseLocalEdit(t), isNull, reason: t);
      }
    });

    test('seçim ve iptal', () {
      expect(pickEditChoice('2', ['a b c', 'metformin']), 1);
      expect(pickEditChoice('metformin olan', ['omeprazol', 'metformin']), 1);
      expect(pickEditChoice('9', ['a b c']), isNull);
      expect(pickEditChoice('belki', ['a b c', 'x y z']), isNull);
      expect(isEditCancel('iptal'), isTrue);
      expect(isEditCancel('Vazgeç.'), isTrue);
      expect(isEditCancel('iptal et bunu da'), isFalse);
    });
  });

  group('inceleme turu 1 (saf)', () {
    test('düzeltmede YENİ doz sondaki', () {
      expect(
        parseLocalEdit('ilaç dozunu 10 mg değil 5 mg yap')!.newDose,
        '5 mg',
      );
      expect(
        parseLocalEdit('Vitamin D 1000 IU yanlış, 2000 IU yap')!.newDose,
        '2000 IU',
      );
    });
    test('ekleme cümlesinde kaldır silme sayılmaz; sil kalır', () {
      expect(
        parseLocalEdit('alışkanlık ekle: haftada 3 gün ağırlık kaldır'),
        isNull,
      );
      expect(parseLocalEdit('alışkanlık ekle ama son kaydı sil'), isNotNull);
    });
    test('silme düzeltmeye üstün', () {
      final r = parseLocalEdit('yanlış girdim, ilacı sil')!;
      expect(r.op, EditOp.delete);
      expect(r.kind, EditKind.med);
    });
    test('tür önceliği: alışkanlık > hedef > diğerleri', () {
      expect(parseLocalEdit('uyku alışkanlığını sil')!.kind, EditKind.habit);
      expect(parseLocalEdit('su içme alışkanlığını sil')!.kind, EditKind.habit);
      expect(parseLocalEdit('D vitamini hedefini sil')!.kind, EditKind.goal);
    });
    test('"tüm ilaçları sil" toplu', () {
      expect(parseLocalEdit('tüm ilaçları sil')!.bulk, isTrue);
      expect(parseLocalEdit('bütün alışkanlıkları sil')!.bulk, isTrue);
    });
    test('seçim yanıtı kısa ve fiilsiz olmalı', () {
      const l = ['omega', 'metformin'];
      expect(pickEditChoice('omega', l), 0);
      expect(pickEditChoice("omega'yı silme", l), isNull);
      expect(pickEditChoice('omega dozunu 2000 yap', l), isNull);
      expect(pickEditChoice('omega değil', l), isNull);
    });
  });

  group('inceleme turu 2 (saf)', () {
    test('ekleme cümlesindeki sil ekleme yoluna düşer', () {
      for (final t in [
        'Alışkanlık ekle: gereksiz dosyaları sil',
        'Hedef ekle: eski notları sil',
        'gratitude: I can delete old files',
        'şükran: eski dosyaları silebilmek',
      ]) {
        expect(parseLocalEdit(t, knownNames: ['metformin']), isNull, reason: t);
      }
      // Açık kayıt sözcüğü ya da kayıt adı varsa silmedir.
      expect(parseLocalEdit('ilaç ekle ama son kaydı sil'), isNotNull);
      expect(
        parseLocalEdit(
          'ilaç ekledim, metformin planını sil',
          knownNames: ['metformin'],
        ),
        isNotNull,
      );
    });
    test('ilgisiz uzun cümle aday üretmez; kısa tür cümlesi üretir', () {
      expect(parseLocalEdit('ilaç listemdeki eski notları sil'), isNull);
      expect(parseLocalEdit('ilacı sil'), isNotNull);
      expect(parseLocalEdit('şu ilacı listemden sil'), isNotNull);
      expect(
        parseLocalEdit(
          'ilaç listemdeki metformin satırını sil',
          knownNames: ['metformin'],
        ),
        isNotNull,
      );
    });
    test('doz: sıklık sayısı doz değil', () {
      expect(
        parseLocalEdit('Dozu 500 mg yap, günde 2 tablet')!.newDose,
        '500 mg',
      );
    });
    test('"eklediğim" komut değil; kaldır/remove silme', () {
      for (final t in [
        'Son eklediğim ilacı kaldır',
        'remove the last medication I added',
      ]) {
        final r = parseLocalEdit(t)!;
        expect((r.op, r.kind), (EditOp.delete, EditKind.med), reason: t);
      }
    });
  });

  group('LIFE-UI-11 kayıt türlerini sohbetten sil', () {
    Future<void> deleteFlow(
      WidgetTester tester,
      String write,
      String del,
      void Function(CaptureWorld w) before,
    ) async {
      final e = await _pump(tester);
      await _send(tester, write);
      await _approve(tester, 'Onayla');
      before(e.world);
      await _send(tester, del);
      expect(find.text('Sil'), findsOneWidget); // kart: onaysız silinmez
      expect(find.textContaining('birlikte silinir'), findsOneWidget);
      await _approve(tester, 'Sil');
      expect(await e.world.empty, isTrue);
      // Aynı kayıt ikinci kez aday değil.
      await _send(tester, del);
      expect(find.textContaining('bulamadım'), findsWidgets);
    }

    testWidgets('su', (t) async {
      await deleteFlow(t, '250 ml su içtim', 'son su kaydını sil', (w) {
        expect(w.health, hasLength(1));
      });
    });
    testWidgets('uyku', (t) async {
      await deleteFlow(t, '7 saat uyudum', 'son uyku kaydını sil', (w) {
        expect(w.health, hasLength(1));
      });
    });
    testWidgets('harcama', (t) async {
      await deleteFlow(t, 'market 450 ₺ harcadım', 'son harcamayı sil', (w) {
        expect(w.drift, hasLength(1));
      });
    });
    testWidgets('gelir', (t) async {
      await deleteFlow(t, 'maaş 30000 ₺ yattı', 'son geliri sil', (w) {
        expect(w.drift, hasLength(1));
      });
    });
    testWidgets('ruh hâli', (t) async {
      await deleteFlow(t, 'ruh halim 4', 'son ruh hâli kaydını sil', (w) {});
    });

    testWidgets('iptal: hiçbir depoya dokunulmaz', (tester) async {
      final e = await _pump(tester);
      await _send(tester, 'market 450 ₺ harcadım');
      await _approve(tester, 'Onayla');
      await _send(tester, 'son harcamayı sil');
      await _send(tester, 'vazgeç');
      expect(find.text('Sil'), findsNothing);
      expect(e.world.finance, hasLength(1));
      expect(e.world.drift, hasLength(1));
      expect(e.world.journal, hasLength(1));
      expect(e.world.candidates.length, 1);
      expect(await e.world.brainCount, 1);
    });

    testWidgets('onaydan önce kayıt silinmişse yetim iz temizlenir', (
      tester,
    ) async {
      final e = await _pump(tester);
      await _send(tester, '250 ml su içtim');
      await _approve(tester, 'Onayla');
      await _send(tester, 'son su kaydını sil');
      e.world.health.clear();
      await _approve(tester, 'Sil');
      // Kayıt yok: kullanıcı verisine dokunulmaz, yetim aday/türev temizlenir.
      expect(find.textContaining('artık yok'), findsWidgets);
      expect(e.world.candidates.length, 0);
      expect(await e.world.brainCount, 0);
    });
  });

  // Altı durumdan hiçbiri olmamış bir şeyi söylemez: başlamış bir silmeden
  // sonra "hiçbir şeyi silmedim / değiştirmedim / yazılmadı" denmez.
  group('silmenin sonucu dürüst söylenir', () {
    const denials = [
      'Hiçbir şey',
      'hiçbir şey',
      'Değişiklik yapılmadı',
      'dokunmadım',
      'Kayıt duruyor',
    ];
    const unfinished = 'Silme başladı ama bitmedi';
    void noDenial() {
      for (final d in denials) {
        expect(find.textContaining(d), findsNothing, reason: d);
      }
    }

    Future<(_FaultyWorld, MemoryEraseIntents)> card(WidgetTester tester) async {
      final w = _FaultyWorld();
      final i = MemoryEraseIntents();
      await _pump(tester, stores: w, intents: i);
      await _send(tester, '250 ml su içtim');
      await _approve(tester, 'Onayla');
      await _send(tester, 'son su kaydını sil');
      return (w, i);
    }

    testWidgets('silindi', (tester) async {
      final (w, i) = await card(tester);
      await _approve(tester, 'Sil');
      expect(find.text('Silindi.'), findsOneWidget);
      expect(await w.empty, isTrue);
      expect(i.rows, isEmpty);
      noDenial();
    });

    testWidgets('kayıt yok', (tester) async {
      final (w, _) = await card(tester);
      w.health.clear();
      await _approve(tester, 'Sil');
      expect(find.textContaining('kayıt artık yok'), findsOneWidget);
      expect(find.textContaining(unfinished), findsNothing);
      // Kalan izi silindi: "değişiklik yapılmadı" denmez, kart da kapanır.
      expect(await w.empty, isTrue);
      expect(find.text('Sil'), findsNothing);
      expect(find.text('Vazgeç'), findsNothing);
      await _send(tester, 'iptal');
      noDenial();
    });

    testWidgets('engel: kullanıcının notu', (tester) async {
      final e = await _pump(tester);
      await _send(tester, 'ruh halim 4');
      await _approve(tester, 'Onayla');
      final id = 'mood:$_today';
      final cell = (await e.world.brain.cellById(id))!;
      await e.world.brain.upsertCell(
        cell.copyWith(data: {...cell.data, 'note': 'zor gündü'}),
      );
      await _send(tester, 'son ruh hâli kaydını sil');
      await _approve(tester, 'Sil');
      expect(find.textContaining('senin kendi notun'), findsOneWidget);
      expect(find.textContaining('artık yok'), findsNothing);
      expect(await e.world.brain.cellById(id), isNotNull);
    });

    testWidgets('başlamadan hata: kayıt duruyor, yeniden denenir', (
      tester,
    ) async {
      final (w, i) = await card(tester);
      i.locked = true;
      await _approve(tester, 'Sil');
      expect(find.textContaining('Silmeye başlayamadım'), findsOneWidget);
      expect(find.textContaining(unfinished), findsNothing);
      expect(w.health, hasLength(1));
      i.locked = false;
      await _approve(tester, 'Sil');
      expect(find.text('Silindi.'), findsOneWidget);
      expect(await w.empty, isTrue);
    });

    for (final afterMain in [false, true]) {
      testWidgets('başladıktan sonra hata '
          '(${afterMain ? 'ana kayıt gitti' : 'ana kayıt duruyor'})', (
        tester,
      ) async {
        final (w, i) = await card(tester);
        afterMain ? w.candidateFails = true : w.deleteFails = true;
        await _approve(tester, 'Sil');
        expect(find.textContaining(unfinished), findsOneWidget);
        expect(w.health, hasLength(afterMain ? 0 : 1));
        expect(i.rows, hasLength(1));
        noDenial();

        // Vazgeçmek başlamış silmeyi durdurmaz.
        await _send(tester, 'vazgeç');
        expect(find.textContaining(unfinished), findsNWidgets(2));
        noDenial();

        // Yeniden istenince kalanı silinir.
        w
          ..candidateFails = false
          ..deleteFails = false;
        await _send(tester, 'son su kaydını sil');
        noDenial();
        await _approve(tester, 'Sil');
        expect(find.text('Silindi.'), findsOneWidget);
        expect(await w.empty, isTrue);
        expect(i.rows, isEmpty);
        noDenial();
      });
    }

    testWidgets('Vazgeç düğmesi başlamış silmeyi inkâr etmez', (tester) async {
      final (w, _) = await card(tester);
      w.deleteFails = true;
      await _approve(tester, 'Sil');
      await _again(tester, 'Vazgeç');
      expect(find.text('Sil'), findsNothing);
      expect(find.textContaining(unfinished), findsNWidgets(2));
      noDenial();
    });

    testWidgets('aynı kart başlamış silmeyi bitirir', (tester) async {
      final (w, i) = await card(tester);
      w.candidateFails = true;
      await _approve(tester, 'Sil');
      w.candidateFails = false;
      await _again(tester, 'Sil');
      expect(find.text('Silindi.'), findsOneWidget);
      expect(await w.empty, isTrue);
      expect(i.rows, isEmpty);
      noDenial();
    });

    for (final answer in ['iptal', '9']) {
      testWidgets('seçim sorusunda "$answer": başlamış silme inkâr edilmez', (
        tester,
      ) async {
        final (w, _) = await card(tester);
        w.deleteFails = true;
        await _approve(tester, 'Sil');
        await _again(tester, 'Vazgeç');
        await _send(tester, '300 ml su içtim');
        await _approve(tester, 'Onayla');
        await _send(tester, 'su kaydını sil');
        expect(find.textContaining('hangisini'), findsOneWidget);
        await _send(tester, answer);
        // Eski mesajlar yukarı kayıp çizilmeyebilir: sayı değil, bu cevabın
        // ALTINDAKİ söz aranır.
        double top(Finder f) => tester.getTopLeft(f.last).dy;
        expect(
          top(find.textContaining(unfinished)),
          greaterThan(top(find.text(answer))),
        );
        noDenial();
      });
    }

    testWidgets('silme bitince aynı kaydın öteki kartı kapanır; eş değerli '
        'ikinci kayıt durur', (tester) async {
      final w = _FaultyWorld();
      await _pump(tester, stores: w, intents: MemoryEraseIntents());
      await _send(tester, '250 ml su içtim');
      await _approve(tester, 'Onayla');
      await _send(tester, 'son su kaydını sil');
      await _send(tester, 'son su kaydını sil');
      expect(find.text('Sil'), findsNWidgets(2));
      // Başka yoldan yazılmış, aynı tutarda ikinci kayıt.
      await w.write('250 ml su içtim');
      expect(w.health, hasLength(2));
      await tester.tap(find.text('Sil').last);
      await tester.pumpAndSettle();
      expect(find.text('Silindi.'), findsOneWidget);
      expect(find.text('Sil'), findsNothing);
      expect(w.health, hasLength(1));
      await _send(tester, 'vazgeç');
      expect(find.textContaining(unfinished), findsNothing);
      expect(w.health, hasLength(1));
    });

    testWidgets('yarım kalan silmeyi öteki kart bitirince eski kart "bitmedi" '
        'demez', (tester) async {
      final (w, _) = await card(tester);
      await _send(tester, 'son su kaydını sil');
      w.candidateFails = true;
      await tester.tap(find.text('Sil').first);
      await tester.pumpAndSettle();
      expect(find.textContaining(unfinished), findsOneWidget);
      w.candidateFails = false;
      await _again(tester, 'Sil');
      expect(find.text('Silindi.'), findsOneWidget);
      expect(find.textContaining(unfinished), findsNothing);
      expect(find.text('Sil'), findsNothing);
      noDenial();
    });

    testWidgets('iki karta art arda basmak eş değerli ikinci kaydı silmez', (
      tester,
    ) async {
      final (w, _) = await card(tester);
      await _send(tester, 'son su kaydını sil');
      await w.write('250 ml su içtim');
      expect(w.health, hasLength(2));
      final both = find.text('Sil');
      final first = tester.getCenter(both.first);
      final second = tester.getCenter(both.last);
      await tester.tapAt(first);
      await tester.tapAt(second); // arada ekran çizilmeden
      await tester.pumpAndSettle();
      expect(w.health, hasLength(1));
      expect(find.text('Silindi.'), findsOneWidget);
      expect(find.textContaining('artık yok'), findsOneWidget);
      expect(find.text('Sil'), findsNothing);
      noDenial();
    });

    testWidgets('seçim beklerken öteki karttan silinen kayıt: "dokunmadım" '
        'denmez', (tester) async {
      final (w, _) = await card(tester);
      await _send(tester, '300 ml su içtim');
      await _approve(tester, 'Onayla');
      await _send(tester, 'su kaydını sil');
      expect(find.textContaining('hangisini'), findsOneWidget);
      // L2-054: the done cards carry an undo now, so the first erase card is
      // further up; scroll back to it like a user.
      await tester.scrollUntilVisible(
        find.text('Sil'),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await _approve(tester, 'Sil');
      expect(w.health, hasLength(1));
      await _send(tester, '2'); // en yeni önce: 250 ml ikinci
      expect(find.textContaining('artık yok'), findsOneWidget);
      expect(find.text('Sil'), findsNothing);
      expect(w.health, hasLength(1));
      noDenial();
    });

    testWidgets('yarıda hesap değişti: yeni hesap ne kartı ne yanlış sözü '
        'görür', (tester) async {
      addTearDown(() => ScopeService.setCurrentUserId(null));
      final (w, i) = await card(tester);
      w.onDelete = () => ScopeService.setCurrentUserId('acct-b');
      await _approve(tester, 'Sil');
      expect(i.rows, hasLength(1), reason: 'eski hesabın niyeti durur');
      expect(w.health, isEmpty);
      expect(find.text('Sil'), findsNothing);
      expect(find.textContaining(unfinished), findsNothing);
      noDenial();
    });
  });

  group('sohbette düzelt/sil', () {
    testWidgets('ilaç sil: kart, onay, depodan gider; yeniden silinemez', (
      tester,
    ) async {
      final e = await _pump(tester);
      await _addMeds(tester);
      expect(e.meds.items, hasLength(1));
      await _send(tester, 'metformin ilacını sil');
      expect(find.textContaining('Silinecek'), findsOneWidget);
      expect(find.textContaining('tıbbi öneri değildir'), findsOneWidget);
      expect(e.meds.items, hasLength(1)); // onaysız yazma yok
      await _approve(tester, 'Sil');
      expect(e.meds.items, isEmpty);
      expect(find.text('Silindi.'), findsOneWidget);
      await _send(tester, 'ilacı sil');
      expect(find.textContaining('bulamadım'), findsOneWidget);
    });

    testWidgets('iptal kartı kapatır; vazgeç düğmesi de', (tester) async {
      final e = await _pump(tester);
      await _addMeds(tester);
      await _send(tester, 'ilacı sil');
      await _send(tester, 'iptal');
      expect(find.text('Sil'), findsNothing);
      expect(e.meds.items, hasLength(1));
      await _send(tester, 'ilacı sil');
      await _approve(tester, 'Vazgeç');
      expect(find.text('Sil'), findsNothing);
      expect(e.meds.items, hasLength(1));
    });

    testWidgets('birden çok aday: SORAR, numarayla seçilir, tahmin yok', (
      tester,
    ) async {
      final e = await _pump(tester);
      await _addMeds(tester);
      await _send(tester, 'günde 1 kez 20 mg omeprazol ekle');
      await _approve(tester, 'Onayla');
      expect(e.meds.items, hasLength(2));
      await _send(tester, 'ilacı sil');
      expect(find.textContaining('hangisini'), findsOneWidget);
      expect(find.text('Sil'), findsNothing);
      expect(e.meds.items, hasLength(2));
      await _send(tester, '9');
      expect(find.textContaining('Seçim anlaşılmadı'), findsOneWidget);
      expect(e.meds.items, hasLength(2));
      await _send(tester, 'ilacı sil');
      await _send(tester, 'omeprazol');
      expect(find.textContaining('omeprazol'), findsWidgets);
      await _approve(tester, 'Sil');
      expect(e.meds.items.single.name, 'metformin');
    });

    testWidgets('LIFE-UI-08d: bekleyen düzelt seçimi varken PSS-10 başlamaz', (
      tester,
    ) async {
      final e = await _pump(tester);
      await _addMeds(tester);
      await _send(tester, 'günde 1 kez 20 mg omeprazol ekle');
      await _approve(tester, 'Onayla');
      await _send(tester, 'ilacı sil');
      expect(find.textContaining('hangisini'), findsOneWidget);
      await _send(tester, 'PSS-10 yapalım');
      expect(find.textContaining('Soru 1/10'), findsNothing);
      expect(e.meds.items, hasLength(2));
    });

    testWidgets('onay anında yeniden doğrulama: değişmişse dokunmaz', (
      tester,
    ) async {
      final e = await _pump(tester);
      await _addMeds(tester);
      await _send(tester, 'ilacı sil');
      e.meds.items[0] = e.meds.items[0].copyWith(dose: '1000 mg');
      await _approve(tester, 'Sil');
      expect(e.meds.items, hasLength(1));
      expect(find.textContaining('Değişiklik yapılmadı'), findsOneWidget);
    });

    testWidgets('ilaç dozu düzelt', (tester) async {
      final e = await _pump(tester);
      await _addMeds(tester);
      await _send(tester, 'ilacı 850 mg yap');
      expect(find.textContaining('500 mg → 850 mg'), findsOneWidget);
      expect(e.meds.items.single.dose, '500 mg');
      await _approve(tester, 'Değiştir');
      expect(e.meds.items.single.dose, '850 mg');
      await _send(tester, 'ilacı yap 5');
      await _send(tester, 'ilacı sil');
      expect(find.textContaining('850 mg'), findsWidgets);
    });

    testWidgets('hedef: düzelt ve sil; ilerleme varsa silmez', (tester) async {
      final e = await _pump(tester, plan: _activePlan());
      await _send(tester, 'hedef ekle: 12 kitap oku');
      await _approve(tester, 'Onayla');
      await _send(tester, 'hedefi 15 yap');
      await _approve(tester, 'Değiştir');
      expect(e.plans.plans.single.goals.single.targetValue, 15);
      // ilerleme eklendi
      final p = e.plans.plans.single;
      e.plans.plans[0] = p.copyWith(
        goals: [p.goals.single.copyWith(currentValue: 3)],
      );
      await _send(tester, 'hedefi sil');
      expect(find.textContaining('ilerleme var'), findsOneWidget);
      expect(e.plans.plans.single.goals, hasLength(1));
    });

    testWidgets('hedef sil', (tester) async {
      final e = await _pump(tester, plan: _activePlan());
      await _send(tester, 'hedef ekle: 12 kitap oku');
      await _approve(tester, 'Onayla');
      await _send(tester, 'hedefi sil');
      await _approve(tester, 'Sil');
      expect(e.plans.plans.single.goals, isEmpty);
    });

    testWidgets('şükran satırı sil; başkasının satırına dokunmaz', (
      tester,
    ) async {
      final e = await _pump(tester, gratToday: ['eski satır', '', '']);
      await _send(tester, 'şükran: ailem sağlıklı');
      await _approve(tester, 'Onayla');
      expect(e.grat.days[_today], ['eski satır', 'ailem sağlıklı', '']);
      await _send(tester, 'şükran satırını sil');
      await _approve(tester, 'Sil');
      expect(e.grat.days[_today], ['eski satır', '', '']);
    });

    testWidgets('alışkanlık: sil; işaretli günü varsa silmez', (tester) async {
      final e = await _pump(tester);
      await _send(tester, 'alışkanlık ekle: yürüyüş');
      await _approve(tester, 'Onayla');
      final id = e.habits.habits.single.id;
      e.habits.logged.add(id);
      await _send(tester, 'alışkanlığı sil');
      expect(find.textContaining('işaretlenmiş günleri var'), findsOneWidget);
      expect(e.habits.deletes, 0);
      e.habits.logged.clear();
      await _send(tester, 'alışkanlığı sil');
      await _approve(tester, 'Sil');
      expect(e.habits.habits, isEmpty);
    });

    testWidgets('desteklenmeyen türler: ret mesajı, kart yok, not yok', (
      tester,
    ) async {
      final e = await _pump(tester);
      for (final t in [
        'yanlış yazdım, 3 değil 2 bardak',
        'uykuyu 7 saat yap',
      ]) {
        await _send(tester, t);
        expect(find.textContaining('güvenle geri alınamıyor'), findsWidgets);
      }
      // Silme tanınır ama bu oturumda yazılmış kayıt yoksa aday yoktur.
      for (final t in [
        'son su kaydını sil',
        'son harcamayı sil',
        'tahlil kaydını sil',
      ]) {
        await _send(tester, t);
        expect(find.textContaining('bulamadım'), findsWidgets);
      }
      // Çeyrek planı bilerek kapsam dışı: silinemez.
      await _send(tester, 'çeyrek plan kaydını sil');
      expect(find.textContaining('güvenle geri alınamıyor'), findsWidgets);
      expect(find.text('Sil'), findsNothing);
      expect(e.mem.value, isNull); // bekleyen not üretilmedi
    });

    testWidgets('toplu silme yapılmaz; ilgisiz "sil" kart üretmez', (
      tester,
    ) async {
      final e = await _pump(tester);
      await _addMeds(tester);
      await _send(tester, 'tüm kayıtlarımı sil');
      expect(find.textContaining('Toplu silme yapmam'), findsOneWidget);
      for (final t in [
        'bildirimleri sil',
        'sil baştan',
        'silmek istemiyorum',
      ]) {
        await _send(tester, t);
      }
      expect(find.text('Sil'), findsNothing);
      expect(e.meds.items, hasLength(1));
    });

    testWidgets('bu oturumda yazılmamış kayıt aday değil', (tester) async {
      final e = await _pump(tester);
      e.meds.items.add(
        MedManagementModel(
          id: 'old',
          name: 'eski',
          type: 'med',
          dose: '5 mg',
          frequency: 'daily',
          intakeTiming: const [],
          startDate: DateTime.now(),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );
      await _send(tester, 'ilacı sil');
      expect(find.textContaining('bulamadım'), findsOneWidget);
      expect(e.meds.items, hasLength(1));
    });

    testWidgets('seçim beklerken fiilli cevap seçim sayılmaz, yeni mesajdır', (
      tester,
    ) async {
      final e = await _pump(tester);
      await _addMeds(tester);
      await _send(tester, 'günde 1 kez 20 mg omeprazol ekle');
      await _approve(tester, 'Onayla');
      await _send(tester, 'ilacı sil');
      expect(find.textContaining('hangisini'), findsOneWidget);
      await _send(tester, 'omeprazol dozunu 40 mg yap');
      expect(find.textContaining('20 mg → 40 mg'), findsOneWidget);
      expect(find.text('Sil'), findsNothing);
      expect(e.meds.items, hasLength(2));
    });

    testWidgets('son yazım izlenmeyen türdeyse ilaç adayı çıkmaz', (
      tester,
    ) async {
      final e = await _pump(tester);
      await _addMeds(tester);
      await _send(tester, '500 ml su içtim');
      await _approve(tester, 'Onayla');
      await _send(tester, 'az önceki kaydı sil');
      // Son yazım su: aday su kaydıdır, ilaç değil.
      expect(find.textContaining('500 ml'), findsWidgets);
      expect(find.text('Sil'), findsOneWidget);
      expect(e.meds.items, hasLength(1));
      await _send(tester, 'iptal');
      expect(e.world.health, hasLength(1));
      // Tür açıkça söylenirse ilaç hâlâ silinebilir.
      await _send(tester, 'ilacı sil');
      expect(find.text('Sil'), findsOneWidget);
    });

    testWidgets('son yazım izlenen türdeyse "son kaydı sil" onu önerir', (
      tester,
    ) async {
      final e = await _pump(tester);
      await _addMeds(tester);
      await _send(tester, 'son kaydı sil');
      expect(find.textContaining('metformin'), findsWidgets);
      await _approve(tester, 'Sil');
      expect(e.meds.items, isEmpty);
    });

    testWidgets('cümlede adı geçen kayıt, son-tür filtresinden önce gelir', (
      tester,
    ) async {
      final e = await _pump(tester);
      await _addMeds(tester);
      await _send(tester, '500 ml su içtim');
      await _approve(tester, 'Onayla');
      await _send(tester, 'metformin ilacını sil');
      expect(find.text('Sil'), findsOneWidget);
      await _approve(tester, 'Sil');
      expect(e.meds.items, isEmpty);
    });

    testWidgets('ilgisiz uzun "sil" cümlesi kart üretmez', (tester) async {
      final e = await _pump(tester);
      await _addMeds(tester);
      await _send(tester, 'ilaç listemdeki eski notları sil');
      expect(find.text('Sil'), findsNothing);
      expect(e.meds.items, hasLength(1));
    });
  });

  // L2-054 (b): every saved card has a visible undo that erases exactly the
  // records of that card.
  group('kartta görünür geri al', () {
    Finder undo() => find.byKey(const ValueKey('chat-card-undo'));

    testWidgets('kaydedilince görünür; basınca o kayıt gider', (tester) async {
      final e = await _pump(tester);
      await _send(tester, '250 ml su içtim');
      expect(undo(), findsNothing); // onaydan önce geri al yok
      await _approve(tester, 'Onayla');
      expect(undo(), findsOneWidget);
      expect(e.world.health, hasLength(1));
      await tester.tap(
        find.descendant(of: undo(), matching: find.text('Geri al')),
      );
      await tester.pumpAndSettle();
      expect(await e.world.empty, isTrue);
      expect(find.textContaining('Geri alındı'), findsOneWidget);
      expect(undo(), findsNothing);
    });

    testWidgets('yalnız kendi kartının kaydı gider', (tester) async {
      final e = await _pump(tester);
      await _send(tester, 'market 450 ₺ harcadım');
      await _approve(tester, 'Onayla');
      await _send(tester, '250 ml su içtim');
      await _approve(tester, 'Onayla');
      expect(undo(), findsNWidgets(2));
      final pos = Scrollable.of(tester.element(undo().last)).position;
      pos.jumpTo(pos.maxScrollExtent);
      await tester.pumpAndSettle();
      await tester.tap(undo().last);
      await tester.pumpAndSettle();
      expect(e.world.health, isEmpty);
      expect(e.world.drift, hasLength(1)); // harcama duruyor
      expect(undo(), findsOneWidget);
    });

    testWidgets('sohbetten silinen kaydın kartında geri al kalmaz', (
      tester,
    ) async {
      await _pump(tester);
      await _send(tester, '250 ml su içtim');
      await _approve(tester, 'Onayla');
      await _send(tester, 'son su kaydını sil');
      await _approve(tester, 'Sil');
      expect(undo(), findsNothing);
    });

    testWidgets('silme bitmezse dürüst söyler, kayıt ve düğme kalır', (
      tester,
    ) async {
      final w = _FaultyWorld();
      await _pump(tester, stores: w, intents: MemoryEraseIntents());
      await _send(tester, '250 ml su içtim');
      await _approve(tester, 'Onayla');
      w.deleteFails = true;
      await tester.tap(undo());
      await tester.pumpAndSettle();
      expect(find.textContaining('Geri alındı'), findsNothing);
      expect(find.textContaining('bitmedi'), findsOneWidget);
      expect(w.health, hasLength(1));
      expect(undo(), findsOneWidget);
      w.deleteFails = false;
      await tester.tap(undo());
      await tester.pumpAndSettle();
      expect(await w.empty, isTrue);
      expect(undo(), findsNothing);
    });
  });
}
